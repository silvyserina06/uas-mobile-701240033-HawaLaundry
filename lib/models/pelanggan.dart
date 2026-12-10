
class Pelanggan {
  final int? id;
  final String nama;
  final String noHp;
  final String createdAt;

  Pelanggan({
    this.id,
    required this.nama,
    required this.noHp,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'no_hp': noHp,
      'created_at': createdAt,
    };
  }

  factory Pelanggan.fromMap(Map<String, dynamic> map) {
    return Pelanggan(
      id: map['id'],
      nama: map['nama'],
      noHp: map['no_hp'],
      createdAt: map['created_at'],
    );
  }
}
