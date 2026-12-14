import 'dart:io';

import 'package:flutter/foundation.dart'; // untuk kIsWeb
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:toko_bunga_app/models/toko_bunga_model.dart';
import 'package:toko_bunga_app/services/api_service.dart';

class toko_bungaFormScreen extends StatefulWidget {
  final toko_bunga? tokoBungaItem; // null = membuat baru, terisi = mode edit
  const toko_bungaFormScreen({super.key, this.tokoBungaItem});

  @override
  State<toko_bungaFormScreen> createState() => _toko_bungaFormScreenState();
}

class _toko_bungaFormScreenState extends State<toko_bungaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _apiService = ApiService();
  late final _namaController = TextEditingController(
    text: widget.tokoBungaItem?.nama ?? '',
  );
  late final _deskripsiController = TextEditingController(
    text: widget.tokoBungaItem?.deskripsi ?? '',
  );
  late final _alamatController = TextEditingController(
    text: widget.tokoBungaItem?.alamat ?? '',
  );
  XFile? _fotoBaru;
  bool _saving = false;

  Future<void> _pilihFoto() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (file != null) setState(() => _fotoBaru = file);
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await _apiService.simpantoko_bunga(
        id: widget.tokoBungaItem?.id,
        nama: _namaController.text,
        deskripsi: _deskripsiController.text,
        alamat: _alamatController.text,
        fotoPath: _fotoBaru?.path,
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _buildPreviewFoto(bool sedangEdit) {
    if (_fotoBaru != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: kIsWeb
            ? Image.network(_fotoBaru!.path, height: 160, fit: BoxFit.cover)
            : Image.file(File(_fotoBaru!.path), height: 160, fit: BoxFit.cover),
      );
    }

    if (sedangEdit && widget.tokoBungaItem!.punyaFoto) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          ApiService.fotoUrl(widget.tokoBungaItem!.foto),
          height: 160,
          fit: BoxFit.cover,
        ),
      );
    }

    return Container(
      height: 160,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Center(child: Icon(Icons.add_a_photo_outlined, size: 32)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sedangEdit = widget.tokoBungaItem != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(sedangEdit ? 'Edit Toko Bunga' : 'Buat Toko Bunga'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            GestureDetector(
              onTap: _pilihFoto,
              child: _buildPreviewFoto(sedangEdit),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _namaController,
              decoration: const InputDecoration(
                labelText: 'Nama Toko Bunga',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Nama wajib diisi' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _deskripsiController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Deskripsi',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _alamatController,
              decoration: const InputDecoration(
                labelText: 'Alamat',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : _simpan,
                child: Text(_saving ? 'Menyimpan...' : 'Simpan'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _namaController.dispose();
    _deskripsiController.dispose();
    _alamatController.dispose();
    super.dispose();
  }
}
