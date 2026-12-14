import 'package:flutter/material.dart';
import '../../../models/toko_bunga_model.dart';
import '../../../models/bunga_model.dart';
import '../../../models/paginated_result.dart';
import '../../../services/api_service.dart';

class toko_bungaDetailScreen extends StatefulWidget {
  final int toko_bungaId;
  const toko_bungaDetailScreen({super.key, required this.toko_bungaId});
  @override
  State<toko_bungaDetailScreen> createState() => _toko_bungaDetailScreenState();
}

class _toko_bungaDetailScreenState extends State<toko_bungaDetailScreen> {
  final _apiService = ApiService();
  late Future<toko_bunga> _futuretoko_bunga;
  late Future<PaginatedResult<Bunga>> _futureBunga;

  @override
  void initState() {
    super.initState();
    _futuretoko_bunga = _apiService.gettoko_bungaDetail(widget.toko_bungaId);
    _futureBunga = _apiService.getBungaList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Toko Bunga')),
      body: FutureBuilder<toko_bunga>(
        future: _futuretoko_bunga,
        builder: (context, snapshottoko_bunga) {
          if (snapshottoko_bunga.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshottoko_bunga.hasError) {
            return Center(
                child: Text(
                    'Gagal memuat toko bunga: ${snapshottoko_bunga.error}'));
          }
          final toko = snapshottoko_bunga.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (toko.punyaFoto)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(ApiService.fotoUrl(toko.foto),
                      height: 180, width: double.infinity, fit: BoxFit.cover),
                ),
              const SizedBox(height: 12),
              Text(toko.nama, style: Theme.of(context).textTheme.titleLarge),
              Text(toko.alamat, style: TextStyle(color: Colors.grey[600])),
              const SizedBox(height: 8),
              Text(toko.deskripsi),
              const Divider(height: 32),
              Text('Daftar Bunga',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              FutureBuilder<PaginatedResult<Bunga>>(
                future: _futureBunga,
                builder: (context, snapshotBunga) {
                  if (snapshotBunga.connectionState ==
                      ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (snapshotBunga.hasError) {
                    return Text(
                        'Gagal memuat daftar bunga: ${snapshotBunga.error}');
                  }
                  final bungaList = snapshotBunga.data!.data;
                  if (bungaList.isEmpty) {
                    return const Text('Belum ada data bunga');
                  }
                  return Column(
                    children: bungaList
                        .map((b) => ListTile(
                              leading: const CircleAvatar(
                                backgroundColor: Color(0xFFFFF0F3),
                                child: Icon(
                                  Icons.local_florist_rounded,
                                  color: Color(0xFFFF4066),
                                ),
                              ),
                              title: Text(b.nama),
                              subtitle: Text(
                                  'Warna: ${b.warna} • Stok: ${b.stok} • Rp ${b.harga.toStringAsFixed(0)}'),
                            ))
                        .toList(),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}