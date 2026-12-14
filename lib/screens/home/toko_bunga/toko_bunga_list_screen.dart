import 'package:flutter/material.dart';

import '../../../models/paginated_result.dart';
import '../../../models/toko_bunga_model.dart';
import '../../../services/api_service.dart';
import 'toko_bunga_detail_screen.dart';

class toko_bungaListScreen extends StatefulWidget {
  const toko_bungaListScreen({super.key});

  @override
  State<toko_bungaListScreen> createState() => _toko_bungaListScreenState();
}

class _toko_bungaListScreenState extends State<toko_bungaListScreen> {
  final _apiService = ApiService();
  late Future<PaginatedResult<toko_bunga>> _futuretoko_bunga;

  @override
  void initState() {
    super.initState();
    _futuretoko_bunga = _apiService.gettoko_bungaList();
  }

  Future<void> _muatUlang() async {
    setState(() {
      _futuretoko_bunga = _apiService.gettoko_bungaList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F3F0), // Clay Canvas
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Semua Toko Bunga',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Color(0xFF2E2426),
          ),
        ),
      ),
      body: FutureBuilder<PaginatedResult<toko_bunga>>(
        future: _futuretoko_bunga,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFFF5277)),
            );
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Gagal memuat: ${snapshot.error}'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF5277),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: _muatUlang,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          final hasil = snapshot.data!;
          if (hasil.data.isEmpty) {
            return const Center(
              child: Text(
                'Belum ada toko bunga yang terdaftar',
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          return RefreshIndicator(
            color: const Color(0xFFFF5277),
            onRefresh: _muatUlang,
            child: ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              itemCount: hasil.data.length,
              itemBuilder: (context, i) {
                final toko = hasil.data[i];
                return _buildClayTokoCard(toko);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildClayTokoCard(toko_bunga toko) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE5DCD6).withOpacity(0.75),
            offset: const Offset(6, 8),
            blurRadius: 18,
          ),
          const BoxShadow(
            color: Colors.white,
            offset: Offset(-6, -6),
            blurRadius: 16,
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(26),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => toko_bungaDetailScreen(toko_bungaId: toko.id),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner Foto Toko
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(26),
              ),
              child: Image.network(
                ApiService.fotoUrl(toko.foto),
                height: 150,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 150,
                  color: const Color(0xFFFFF0F3),
                  child: const Center(
                    child: Icon(
                      Icons.storefront_rounded,
                      size: 48,
                      color: Color(0xFFFF5277),
                    ),
                  ),
                ),
              ),
            ),

            // Informasi Toko
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          toko.nama,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF2E2426),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF0F3),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Buka',
                          style: TextStyle(
                            color: Color(0xFFFF4066),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 15,
                        color: Color(0xFFFF5277),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          toko.alamat,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    toko.deskripsi,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade700,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Tombol Pill "Kunjungi Toko"
                  Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF6B8B), Color(0xFFFF4066)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFF4066).withOpacity(0.3),
                            offset: const Offset(0, 4),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Kunjungi Toko',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 14,
                            color: Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
