import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/user_model.dart';
import '../../../logic/auth/auth_bloc.dart';
import '../../../logic/auth/auth_state.dart';
import '../../../logic/user_management/user_management_bloc.dart';
import '../../../logic/user_management/user_management_event.dart';
import '../../../logic/user_management/user_management_state.dart';
import 'tambah_user_page.dart';

class ManajemenUserPage extends StatefulWidget {
  const ManajemenUserPage({super.key});

  @override
  State<ManajemenUserPage> createState() => _ManajemenUserPageState();
}

class _ManajemenUserPageState extends State<ManajemenUserPage> {
  final _searchController = TextEditingController();
  String _search = '';
  String _roleFilter = 'all';

  @override
  void initState() {
    super.initState();
    context.read<UserManagementBloc>().add(LoadUsersRequested());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<UserModel> _applyFilter(List<UserModel> users) {
    return users.where((u) {
      if (_roleFilter != 'all' && u.role != _roleFilter) return false;
      if (_search.isNotEmpty) {
        final q = _search.toLowerCase();
        if (!u.nama.toLowerCase().contains(q) &&
            !u.email.toLowerCase().contains(q)) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final currentUserId = authState is AuthSuccess ? authState.user.id : '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen User'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () =>
                context.read<UserManagementBloc>().add(LoadUsersRequested()),
          ),
        ],
      ),
      floatingActionButton: (authState is AuthSuccess &&
          authState.user.role == AppConstants.roleKetuaUmum)
      ? FloatingActionButton.extended(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BlocProvider.value(
                  value: context.read<UserManagementBloc>(),
                  child: const TambahUserPage(),
                ),
              ),
            );
          },
          icon: const Icon(Icons.person_add),
          label: const Text('Tambah User'),
        )
      : null,
      body: Column(
        children: [
          // Search
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari nama atau email...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixIcon: _search.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _search = '');
                        },
                      )
                    : null,
              ),
              onChanged: (v) => setState(() => _search = v),
            ),
          ),

          // Filter chips
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _filterChip('Semua', 'all'),
                const SizedBox(width: 8),
                _filterChip('Ketua Umum', AppConstants.roleKetuaUmum),
                const SizedBox(width: 8),
                _filterChip('Ketua Divisi', 'ketua_divisi'),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // List
          Expanded(
            child: BlocConsumer<UserManagementBloc, UserManagementState>(
              listener: (context, state) {
                if (state is UserManagementActionSuccess) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: Colors.green,
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }
                if (state is UserManagementFailure) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              buildWhen: (prev, curr) =>
                  curr is UserManagementLoaded ||
                  curr is UserManagementLoading ||
                  curr is UserManagementInitial,
              builder: (context, state) {
                if (state is UserManagementLoading ||
                    state is UserManagementInitial) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is UserManagementLoaded) {
                  final filtered = _applyFilter(state.users);
                  if (filtered.isEmpty) {
                    return const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off,
                              size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text(
                            'Tidak ada user ditemukan',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: () async {
                      context
                          .read<UserManagementBloc>()
                          .add(LoadUsersRequested());
                    },
                    child: ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final user = filtered[index];
                        final isMe = user.id == currentUserId;
                        return _UserCard(
                          user: user,
                          isMe: isMe,
                          onAction: (action) =>
                              _handleAction(context, user, action),
                        );
                      },
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label, String value) {
    final selected = _roleFilter == value;
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _roleFilter = value),
    );
  }

  Future<void> _handleAction(
    BuildContext context,
    UserModel user,
    _UserAction action,
  ) async {
    final bloc = context.read<UserManagementBloc>();

    if (action == _UserAction.changeRole) {
      // Perbaikan opsional: Samakan polanya agar aman menggunakan dialogContext
      final newRole = await showModalBottomSheet<String>(
        context: context,
        builder: (sheetContext) => _RoleSelectionSheet(currentRole: user.role),
      );
      if (newRole != null && newRole != user.role) {
        bloc.add(UpdateUserRoleRequested(userId: user.id, role: newRole));
      }
    } else if (action == _UserAction.toggleStatus) {
      final isActive = user.status == 'active';
      final newStatus = isActive ? 'inactive' : 'active';
      
      final confirmed = await showDialog<bool>(
        context: context,
        // KUNCI PERBAIKAN: Ubah '_' menjadi 'dialogContext'
        builder: (dialogContext) => AlertDialog(
          title: Text(isActive ? 'Nonaktifkan User?' : 'Aktifkan User?'),
          content: Text(
            isActive
                ? '${user.nama} tidak akan bisa login lagi sampai diaktifkan kembali.'
                : '${user.nama} akan bisa login kembali ke aplikasi.',
          ),
          actions: [
            TextButton(
              // GUNAKAN dialogContext untuk menutup dialog secara presisi
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            TextButton(
              // GUNAKAN dialogContext untuk menutup dialog secara presisi
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(
                isActive ? 'Nonaktifkan' : 'Aktifkan',
                style: TextStyle(
                  color: isActive ? Colors.red : Colors.green,
                ),
              ),
            ),
          ],
        ),
      );
      
      // Dialog sudah tertutup dengan aman, sekarang eksekusi Bloc dengan context halaman utama
      if (confirmed == true) {
        bloc.add(UpdateUserStatusRequested(
          userId: user.id,
          status: newStatus,
        ));
      }
    }
  }
}

enum _UserAction { changeRole, toggleStatus }

class _UserCard extends StatelessWidget {
  final UserModel user;
  final bool isMe;
  final void Function(_UserAction) onAction;

  const _UserCard({
    required this.user,
    required this.isMe,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = user.status == 'active';
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: Colors.grey.shade200,
              backgroundImage: (user.foto != null && user.foto!.isNotEmpty)
                  ? NetworkImage(user.foto!)
                  : null,
              child: (user.foto == null || user.foto!.isEmpty)
                  ? const Icon(Icons.person, color: Colors.grey)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          user.nama,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isMe) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Anda',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.blue.shade700,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    user.email,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    children: [
                      _badge(_formatRole(user.role), Colors.indigo),
                      _badge(
                        isActive ? 'Aktif' : 'Nonaktif',
                        isActive ? Colors.green : Colors.red,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (!isMe)
              PopupMenuButton<_UserAction>(
                icon: const Icon(Icons.more_vert),
                onSelected: onAction,
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: _UserAction.changeRole,
                    child: ListTile(
                      leading: Icon(Icons.swap_horiz),
                      title: Text('Ubah Role'),
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  PopupMenuItem(
                    value: _UserAction.toggleStatus,
                    child: ListTile(
                      leading: Icon(
                        isActive ? Icons.block : Icons.check_circle_outline,
                        color: isActive ? Colors.red : Colors.green,
                      ),
                      title: Text(
                        isActive ? 'Nonaktifkan' : 'Aktifkan',
                        style: TextStyle(
                          color: isActive ? Colors.red : Colors.green,
                        ),
                      ),
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  String _formatRole(String role) {
    switch (role) {
      case 'ketua_umum':
        return 'Ketua Umum';
      case 'ketua_divisi':
        return 'Ketua Divisi';
      default:
        return role;
    }
  }
}

class _RoleSelectionSheet extends StatelessWidget {
  final String currentRole;
  const _RoleSelectionSheet({required this.currentRole});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Text(
                'Pilih Role',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const Divider(),
            _option(
              context,
              role: 'ketua_umum',
              label: 'Ketua Umum',
              icon: Icons.star,
              isSelected: currentRole == 'ketua_umum',
            ),
            _option(
              context,
              role: 'ketua_divisi',
              label: 'Ketua Divisi',
              icon: Icons.person,
              isSelected: currentRole == 'ketua_divisi',
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _option(
    BuildContext context, {
    required String role,
    required String label,
    required IconData icon,
    required bool isSelected,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      trailing: isSelected
          ? const Icon(Icons.check_circle, color: Colors.green)
          : null,
      onTap: () => Navigator.pop(context, role),
    );
  }
}