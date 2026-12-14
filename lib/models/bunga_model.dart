class Bunga {
  final int id;
  final int userId;
  final String nama;
  final String warna;
  final double harga;
  final int stok;
  final String deskripsi;
  final String foto;

  Bunga({
    required this.id,
    required this.userId,
    required this.nama,
    required this.warna,
    required this.harga,
    required this.stok,
    required this.deskripsi,
    required this.foto,
  });

  factory Bunga.fromJson(Map<String, dynamic> json) {
    return Bunga(
      id: json['id'] as int,
      userId: (json['user_id'] ?? 0) as int,
      nama: json['nama'] as String,
      warna: json['warna'] as String? ?? '',
      // Prisma Decimal sering dikirim sebagai String atau num, jadi aman pakai double.parse
      harga: double.tryParse(json['harga'].toString()) ?? 0.0,
      stok: (json['stok'] ?? 0) as int,
      deskripsi: json['deskripsi'] as String? ?? '',
      foto: json['foto'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nama': nama,
      'warna': warna,
      'harga': harga,
      'stok': stok,
      'deskripsi': deskripsi,
      'foto': foto,
    };
  }
}