
class MataKuliah {
  final int? id;
  final String nama;
  final String kode;
  final int sks;

  MataKuliah({
    this.id,
    required this.nama,
    required this.kode,
    required this.sks,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'kode': kode,
      'sks': sks,
    };
  }

  factory MataKuliah.fromMap(Map<String, dynamic> map) {
    return MataKuliah(
      id: map['id'] as int?,
      nama: map['nama'] as String,
      kode: map['kode'] as String,
      sks: map['sks'] as int,
    );
  }
}
