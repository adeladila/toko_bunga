import 'package:flutter/material.dart';

import '../../../models/bunga_model.dart';
import '../../../models/paginated_result.dart';
import '../../../models/toko_bunga_model.dart';
import '../../../services/api_service.dart';
import 'produk_form_screen.dart';
import 'toko_bunga_form_screen.dart';

class MyTokoBungaScreen extends StatefulWidget {
  const MyTokoBungaScreen({super.key});

  @override
  State<MyTokoBungaScreen> createState() => _MyTokoBungaScreenState();
}

class _MyTokoBungaScreenState extends State<MyTokoBungaScreen> {
  final _apiService = ApiService();
  late Future<toko_bunga?> _futureToko;
  late Future<PaginatedResult<Bunga>> _futureBunga;

  @override
  void initState() {
    super.initState();
    _muatData();
  }

  void _muatData() {
    setState(() {
      _futureToko = _apiService.gettoko_bungaSaya();
      _futureBunga = _apiService.getBungaList();
    });
  }

  Future<void> _bukaFormToko([toko_bunga? toko]) async {
    final tersimpan = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => toko_bungaFormScreen(tokoBungaItem: toko),
      ),
    );
    if (tersimpan == true) _muatData();
  }

  Future<void> _bukaFormBunga([Bunga? bunga]) async {
    final tersimpan = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ProdukFormScreen(bunga: bunga),
      ),
    );
    if (tersimpan == true) _muatData();
  }

  Future<void> _konfirmasiHapusBunga(int id) async {
    final setuju = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Bunga?'),
        content: const Text('Data bunga ini akan dihapus dari database.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF4066),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (setuju == true) {
      try {
        await _apiService.hapusBunga(id);
        _muatData();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bunga berhasil dihapus')),
        );
      } on ApiException catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F3F0),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Toko Bunga Saya',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Color(0xFF2E2426),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: () => _bukaFormBunga(),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF6B8B), Color(0xFFFF4066)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.add_rounded, size: 18, color: Colors.white),
                    SizedBox(width: 4),
                    Text(
                      'Tambah',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: FutureBuilder<toko_bunga?>(
        future: _futureToko,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFFF5277)),
            );
          }
          final toko = snapshot.data;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (toko != null) ...[
                  Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // FOTO BANNER TOKO
                        Image.network(
                          ApiService.fotoUrl(toko.foto),
                          height: 170,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            height: 170,
                            color: const Color(0xFFFFF0F3),
                            child: const Center(
                              child: Icon(
                                Icons.storefront_rounded,
                                size: 48,
                                color: Color(0xFFFF4066),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      toko.nama,
                                      style: const TextStyle(
                                        fontSize: 19,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF2E2426),
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.edit_outlined,
                                        color: Color(0xFFFF5277)),
                                    onPressed: () => _bukaFormToko(toko),
                                  ),
                                ],
                              ),
                              Text(
                                toko.alamat,
                                style: TextStyle(
                                    fontSize: 13, color: Colors.grey.shade600),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                toko.deskripsi,
                                style: TextStyle(
                                    fontSize: 13, color: Colors.grey.shade700),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Daftar Bunga',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF2E2426),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => _bukaFormBunga(),
                      icon: const Icon(Icons.add, color: Color(0xFFFF4066)),
                      label: const Text(
                        'Tambah Bunga',
                        style: TextStyle(
                          color: Color(0xFFFF4066),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                FutureBuilder<PaginatedResult<Bunga>>(
                  future: _futureBunga,
                  builder: (context, bungaSnap) {
                    if (bungaSnap.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: CircularProgressIndicator(
                              color: Color(0xFFFF5277)),
                        ),
                      );
                    }
                    if (bungaSnap.hasError) {
                      return Center(
                        child: Text(
                          'Gagal memuat bunga: ${bungaSnap.error}',
                          style: const TextStyle(color: Colors.red),
                        ),
                      );
                    }
                    final listBunga = bungaSnap.data?.data ?? [];
                    if (listBunga.isEmpty) {
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Text(
                          'Belum ada data bunga. Klik "+ Tambah" untuk menambahkan bunga.',
                          textAlign: TextAlign.center,
                        ),
                      );
                    }

                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: listBunga.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final item = listBunga[index];
                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Row(
                            children: [
                              // FOTO BUNGA DARI DATABASE
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Image.network(
                                  ApiService.fotoUrl(item.foto),
                                  width: 64,
                                  height: 64,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    width: 64,
                                    height: 64,
                                    color: const Color(0xFFFFF0F3),
                                    child: const Icon(
                                      Icons.local_florist_rounded,
                                      color: Color(0xFFFF4066),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.nama,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Warna: ${item.warna} • Stok: ${item.stok}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Rp ${item.harga.toStringAsFixed(0)}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFFFF4066),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit_outlined,
                                    color: Colors.orange),
                                onPressed: () => _bukaFormBunga(item),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    color: Colors.red),
                                onPressed: () => _konfirmasiHapusBunga(item.id),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}