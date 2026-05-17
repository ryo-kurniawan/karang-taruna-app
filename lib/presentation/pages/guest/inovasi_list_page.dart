import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../logic/inovasi/inovasi_bloc.dart';
import '../../../logic/inovasi/inovasi_event.dart';
import '../../../logic/inovasi/inovasi_state.dart';
import '../../../data/models/inovasi_model.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';

class InovasiListPage extends StatefulWidget {
  const InovasiListPage({super.key});
  @override
  State<InovasiListPage> createState() => _InovasiListPageState();
}

class _InovasiListPageState extends State<InovasiListPage> {
  @override
  void initState() {
    super.initState();
    context.read<InovasiBloc>().add(LoadInovasi());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inovasi Karang Taruna'),
        actions: [
          IconButton(
            icon: const Icon(Icons.login),
            tooltip: 'Login',
            onPressed: () => context.go('/login'),
          ),
        ],
      ),
      body: BlocBuilder<InovasiBloc, InovasiState>(
        builder: (context, state) {
          if (state is InovasiLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is InovasiError) {
            return Center(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 8),
                Text(state.message),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => context.read<InovasiBloc>().add(LoadInovasi()),
                  child: const Text('Coba lagi'),
                ),
              ]),
            );
          }
          if (state is InovasiLoaded) {
            if (state.inovasiList.isEmpty) {
              return const Center(child: Text('Belum ada inovasi'));
            }
            return RefreshIndicator(
              onRefresh: () async => context.read<InovasiBloc>().add(LoadInovasi()),
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: state.inovasiList.length,
                itemBuilder: (_, i) => _InovasiCard(
                  inovasi: state.inovasiList[i],
                  onTap: () => context.go('/inovasi/${state.inovasiList[i].id}'),
                ),
              ),
            );
          }
          return const SizedBox();
        },
      ),
    );
  }
}

class _InovasiCard extends StatelessWidget {
  final InovasiModel inovasi;
  final VoidCallback onTap;
  const _InovasiCard({required this.inovasi, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final foto = inovasi.fotoInovasi.isNotEmpty
        ? AppConstants.imageUrl(inovasi.fotoInovasi.first.fileUrl)
        : null;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (foto != null)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              child: CachedNetworkImage(
                imageUrl: foto,
                height: 160,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                  height: 160,
                  color: Colors.grey.shade200,
                  child: const Center(child: CircularProgressIndicator()),
                ),
                errorWidget: (_, __, ___) => Container(
                  height: 160,
                  color: Colors.grey.shade200,
                  child: const Icon(Icons.image_not_supported, size: 48),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    inovasi.kategori?.nama ?? 'Umum',
                    style: TextStyle(fontSize: 11, color: AppTheme.secondary, fontWeight: FontWeight.w500),
                  ),
                ),
                const Spacer(),
                Text(
                  inovasi.tanggalDiajukan,
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                ),
              ]),
              const SizedBox(height: 8),
              Text(inovasi.judul,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(inovasi.deskripsi,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
              const SizedBox(height: 8),
              Text('Oleh: ${inovasi.user?.nama ?? '-'}',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
            ]),
          ),
        ]),
      ),
    );
  }
}