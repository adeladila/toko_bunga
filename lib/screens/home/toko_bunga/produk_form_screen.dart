import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../models/bunga_model.dart';
import '../../../services/api_service.dart';

class ProdukFormScreen extends StatefulWidget {
  final Bunga? bunga;

  const ProdukFormScreen({super.key, this.bunga});

  @override
  State<ProdukFormScreen> createState() => _ProdukFormScreenState();
}

class _ProdukFormScreenState extends State<ProdukFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _apiService = ApiService();
  final _picker = ImagePicker();

  late final TextEditingController _namaController;
  late final TextEditingController _warnaController;
  late final TextEditingController _hargaController;
  late final TextEditingController _stokController;
  late final TextEditingController _deskripsiController;

  XFile? _fotoTerpilih;
  Uint8List? _fotoBytes;
  bool _sedangMenyimpan = false;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(text: widget.bunga?.nama ?? '');
    _warnaController = TextEditingController(text: widget.bunga?.warna ?? '');
    _hargaController = TextEditingController(
      text: widget.bunga != null ? widget.bunga!.harga.toStringAsFixed(0) : '',
    );
    _stokController = TextEditingController(
      text: widget.bunga != null ? widget.bunga!.stok.toString() : '',
    );
    _deskripsiController =
        TextEditingController(text: widget.bunga?.deskripsi ?? '');
  }

  @override
  void dispose() {
    _namaController.dispose();
    _warnaController.dispose();
    _hargaController.dispose();
    _stokController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  Future<void> _pilihFoto() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() {
        _fotoTerpilih = picked;
        _fotoBytes = bytes;
      });
    }
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _sedangMenyimpan = true);
    try {
      await _apiService.simpanBunga(
        id: widget.bunga?.id,
        nama: _namaController.text,
        warna: _warnaController.text,
        harga: double.tryParse(_hargaController.text.trim()) ?? 0,
        stok: int.tryParse(_stokController.text.trim()) ?? 0,
        deskripsi: _deskripsiController.text,
        fotoFile: _fotoTerpilih,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.bunga == null
              ? 'Bunga berhasil ditambahkan'
              : 'Bunga berhasil diperbarui'),
        ),
      );
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } finally {
      if (mounted) setState(() => _sedangMenyimpan = false);
    }
  }

  Widget _buildPreviewGambar() {
    if (_fotoBytes != null) {
      return Image.memory(_fotoBytes!, fit: BoxFit.cover);
    }

    final fotoLama = widget.bunga?.foto;
    if (fotoLama != null && fotoLama.isNotEmpty) {
      return Image.network(
        ApiService.fotoUrl(fotoLama),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const Center(
          child: Icon(Icons.broken_image_outlined, size: 40, color: Colors.grey),
        ),
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.add_photo_alternate_outlined,
            size: 46, color: Colors.pink.shade300),
        const SizedBox(height: 8),
        Text(
          'Ketuk untuk Pilih Foto Bunga',
          style: TextStyle(
            color: Colors.grey.shade700,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Format JPG, PNG, atau WEBP (Maks. 5MB)',
          style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.bunga != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F3F0),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          isEdit ? 'Edit Bunga' : 'Tambah Bunga',
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            color: Color(0xFF2E2426),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // 1. KOTAK PREVIEW & PILIH GAMBAR PALING ATAS
              GestureDetector(
                onTap: _pilihFoto,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    height: 190,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: _buildPreviewGambar(),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _pilihFoto,
                icon: const Icon(Icons.photo_library_outlined,
                    color: Color(0xFFFF4066)),
                label: Text(
                  _fotoTerpilih != null ? 'Ganti Foto' : 'Pilih Foto dari Galeri',
                  style: const TextStyle(
                    color: Color(0xFFFF4066),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFFF4066)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 2. NAMA BUNGA
              TextFormField(
                controller: _namaController,
                decoration: InputDecoration(
                  labelText: 'Nama Bunga',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Nama bunga wajib diisi'
                    : null,
              ),
              const SizedBox(height: 16),

              // 3. WARNA
              TextFormField(
                controller: _warnaController,
                decoration: InputDecoration(
                  labelText: 'Warna',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Warna wajib diisi' : null,
              ),
              const SizedBox(height: 16),

              // 4. HARGA
              TextFormField(
                controller: _hargaController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Harga',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Harga wajib diisi';
                  if (double.tryParse(v.trim()) == null) {
                    return 'Harga harus berupa angka';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // 5. STOK
              TextFormField(
                controller: _stokController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Stok',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Stok wajib diisi';
                  if (int.tryParse(v.trim()) == null) {
                    return 'Stok harus berupa angka bulat';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // 6. DESKRIPSI
              TextFormField(
                controller: _deskripsiController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Deskripsi',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // 7. TOMBOL SIMPAN
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF4066),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: _sedangMenyimpan ? null : _simpan,
                  child: _sedangMenyimpan
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Simpan',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}