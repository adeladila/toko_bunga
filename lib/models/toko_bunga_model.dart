class toko_bunga {
  final int id;
  final int userId;
  final String nama;
  final String deskripsi;
  final String alamat;
  final String foto;

  toko_bunga({
    required this.id,
    required this.userId,
    required this.nama,
    required this.deskripsi,
    required this.alamat,
    required this.foto,
  });

  factory toko_bunga.fromJson(Map<String, dynamic> json) {
    return toko_bunga(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      nama: json['nama'] as String,
      deskripsi: json['deskripsi'] as String? ?? '',
      alamat: json['alamat'] as String? ?? '',
      foto: json['foto'] as String? ?? '',
    );
  }

  bool get punyaFoto => foto.isNotEmpty;
}