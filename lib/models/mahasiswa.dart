
class Mahasiswa {
  final int? id;
  final String nama;
  final String nim;
  final double ipk;
  final int semester;

  Mahasiswa({
    this.id,
    required this.nama,
    required this.nim,
    required this.ipk,
    required this.semester,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'nim': nim,
      'ipk': ipk,
      'semester': semester,
    };
  }

  factory Mahasiswa.fromMap(Map<String, dynamic> map) {
    return Mahasiswa(
      id: map['id'] as int?,
      nama: map['nama'] as String,
      nim: map['nim'] as String,
      ipk: (map['ipk'] as num).toDouble(),
      semester: map['semester'] as int,
    );
  }
}
