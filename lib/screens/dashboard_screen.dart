// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../models/mahasiswa.dart';
import '../models/mata_kuliah.dart';
import '../services/database_helper.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const Color red = Color(0xFFEF5350);
  static const Color blue = Color(0xFF2962FF);
  static const Color navy = Color(0xFF172B4D);
  static const Color background = Color(0xFFF3F6FC);

  List<Mahasiswa> mahasiswaList = [];
  List<MataKuliah> mataKuliahList = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    try {
      final db = DatabaseHelper.instance;
      var mahasiswa = await db.getAllMahasiswa();
      var mataKuliah = await db.getAllMataKuliah();

      if (mahasiswa.isEmpty && mataKuliah.isEmpty) {
        await db.insertMahasiswa(
          Mahasiswa(
            nama: 'Contoh Mahasiswa',
            nim: '00001',
            ipk: 3.50,
            semester: 3,
          ),
        );

        await db.insertMataKuliah(
          MataKuliah(
            nama: 'Pemrograman Mobile',
            kode: 'PM001',
            sks: 3,
          ),
        );

        mahasiswa = await db.getAllMahasiswa();
        mataKuliah = await db.getAllMataKuliah();
      }

      if (!mounted) return;

      setState(() {
        mahasiswaList = mahasiswa;
        mataKuliahList = mataKuliah;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      showMessage('Gagal memuat data: $e');
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: navy,
      ),
    );
  }

  Widget inputField(
    TextEditingController controller,
    String label, {
    bool number = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: TextField(
        controller: controller,
        keyboardType: number
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: background,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Future<void> tambahMahasiswa() async {
    final nama = TextEditingController();
    final nim = TextEditingController();
    final ipk = TextEditingController();
    final semester = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambah Mahasiswa'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              inputField(nama, 'Nama Mahasiswa'),
              inputField(nim, 'NIM'),
              inputField(ipk, 'IPK', number: true),
              inputField(semester, 'Semester', number: true),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: blue),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (result == true) {
      final nilaiIpk = double.tryParse(ipk.text);
      final nilaiSemester = int.tryParse(semester.text);

      if (nama.text.trim().isEmpty ||
          nim.text.trim().isEmpty ||
          nilaiIpk == null ||
          nilaiIpk < 0 ||
          nilaiIpk > 4 ||
          nilaiSemester == null ||
          nilaiSemester < 1) {
        showMessage('Periksa kembali data mahasiswa.');
      } else {
        try {
          await DatabaseHelper.instance.insertMahasiswa(
            Mahasiswa(
              nama: nama.text.trim(),
              nim: nim.text.trim(),
              ipk: nilaiIpk,
              semester: nilaiSemester,
            ),
          );
          await loadData();
          if (mounted) showMessage('Mahasiswa berhasil ditambahkan!');
        } catch (e) {
          if (mounted) showMessage('Gagal menambahkan data: $e');
        }
      }
    }

    nama.dispose();
    nim.dispose();
    ipk.dispose();
    semester.dispose();
  }

  Future<void> editMahasiswa(Mahasiswa m) async {
    final ipk = TextEditingController(text: m.ipk.toString());
    final semester = TextEditingController(
      text: m.semester.toString(),
    );

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Mahasiswa'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            inputField(ipk, 'IPK', number: true),
            inputField(semester, 'Semester', number: true),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: blue),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (result == true) {
      final nilaiIpk = double.tryParse(ipk.text);
      final nilaiSemester = int.tryParse(semester.text);

      if (nilaiIpk == null ||
          nilaiIpk < 0 ||
          nilaiIpk > 4 ||
          nilaiSemester == null ||
          nilaiSemester < 1) {
        showMessage('IPK atau semester tidak valid.');
      } else {
        try {
          await DatabaseHelper.instance.updateMahasiswa(
            Mahasiswa(
              id: m.id,
              nama: m.nama,
              nim: m.nim,
              ipk: nilaiIpk,
              semester: nilaiSemester,
            ),
          );
          await loadData();
          if (mounted) showMessage('Data berhasil diperbarui!');
        } catch (e) {
          if (mounted) showMessage('Gagal memperbarui data: $e');
        }
      }
    }

    ipk.dispose();
    semester.dispose();
  }

  Future<void> hapusMahasiswa(Mahasiswa m) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Mahasiswa?'),
        content: Text('Yakin ingin menghapus ${m.nama}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (yakin == true) {
      try {
        await DatabaseHelper.instance.deleteMahasiswa(m.id!);
        await loadData();
        if (mounted) showMessage('Data berhasil dihapus.');
      } catch (e) {
        if (mounted) showMessage('Gagal menghapus data: $e');
      }
    }
  }

  Future<void> tambahMataKuliah() async {
    final nama = TextEditingController();
    final kode = TextEditingController();
    final sks = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambah Mata Kuliah'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              inputField(nama, 'Nama Mata Kuliah'),
              inputField(kode, 'Kode Mata Kuliah'),
              inputField(sks, 'Jumlah SKS', number: true),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: blue),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (result == true) {
      final jumlahSks = int.tryParse(sks.text);

      if (nama.text.trim().isEmpty ||
          kode.text.trim().isEmpty ||
          jumlahSks == null ||
          jumlahSks < 1) {
        showMessage('Periksa kembali data mata kuliah.');
      } else {
        try {
          await DatabaseHelper.instance.insertMataKuliah(
            MataKuliah(
              nama: nama.text.trim(),
              kode: kode.text.trim(),
              sks: jumlahSks,
            ),
          );
          await loadData();
          if (mounted) showMessage('Mata kuliah berhasil ditambahkan!');
        } catch (e) {
          if (mounted) showMessage('Gagal menambahkan data: $e');
        }
      }
    }

    nama.dispose();
    kode.dispose();
    sks.dispose();
  }

  Widget summaryCard(
    String title,
    int count,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.08),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 13),
            Text(
              '$count',
              style: const TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),
            Text(
              title,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget sectionTitle(String title, int count, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(top: 27, bottom: 13),
      child: Row(
        children: [
          Icon(icon, color: blue, size: 23),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: navy,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Text(
            '$count data',
            style: const TextStyle(
              color: blue,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget mahasiswaCard(Mahasiswa m) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 9,
        ),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [red, Color(0xFFFF8A80)],
            ),
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(
            Icons.person_rounded,
            color: Colors.white,
            size: 27,
          ),
        ),
        title: Text(
          m.nama,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: navy,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 7),
          child: Text(
            'NIM: ${m.nim}\nIPK: ${m.ipk}  •  Semester ${m.semester}',
            style: TextStyle(
              color: Colors.grey.shade600,
              height: 1.6,
              fontSize: 12,
            ),
          ),
        ),
        isThreeLine: true,
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') editMahasiswa(m);
            if (value == 'hapus') hapusMahasiswa(m);
          },
          itemBuilder: (context) => const [
            PopupMenuItem(
              value: 'edit',
              child: Text('Edit Data'),
            ),
            PopupMenuItem(
              value: 'hapus',
              child: Text('Hapus Data'),
            ),
          ],
          icon: const Icon(Icons.more_vert, color: navy),
        ),
      ),
    );
  }

  Widget mataKuliahCard(MataKuliah m) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 9,
        ),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [blue, Color(0xFF64B5F6)],
            ),
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(
            Icons.menu_book_rounded,
            color: Colors.white,
            size: 25,
          ),
        ),
        title: Text(
          m.nama,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: navy,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 7),
          child: Text(
            'Kode: ${m.kode}  •  ${m.sks} SKS',
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ),
      ),
    );
  }

  Widget emptyState(String message) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Center(
        child: Text(
          message,
          style: TextStyle(color: Colors.grey.shade600),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.school_rounded, color: blue, size: 27),
            SizedBox(width: 10),
            Text(
              'ACADEMIC',
              style: TextStyle(
                color: navy,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.3,
                fontSize: 19,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: loadData,
            icon: const Icon(Icons.refresh_rounded, color: blue),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: blue),
            )
          : RefreshIndicator(
              onRefresh: loadData,
              color: blue,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
                children: [
                  Container(
                    padding: const EdgeInsets.all(23),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          red,
                          Color(0xFFEA596E),
                          blue,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: blue.withValues(alpha: 0.20),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.auto_awesome_rounded,
                              color: Colors.white,
                              size: 30,
                            ),
                            SizedBox(height: 17),
                            Text(
                              'Welcome Back!',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 25,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 7),
                            Text(
                              'Manage your academic data easily.',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Icon(
                            Icons.school_rounded,
                            color: Colors.white.withValues(alpha: 0.20),
                            size: 76,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 21),

                  Row(
                    children: [
                      summaryCard(
                        'Mahasiswa',
                        mahasiswaList.length,
                        Icons.people_alt_rounded,
                        red,
                      ),
                      const SizedBox(width: 13),
                      summaryCard(
                        'Mata Kuliah',
                        mataKuliahList.length,
                        Icons.menu_book_rounded,
                        blue,
                      ),
                    ],
                  ),

                  sectionTitle(
                    'Data Mahasiswa',
                    mahasiswaList.length,
                    Icons.people_alt_rounded,
                  ),

                  if (mahasiswaList.isEmpty)
                    emptyState('Belum ada data mahasiswa')
                  else
                    ...mahasiswaList.map(mahasiswaCard),

                  sectionTitle(
                    'Data Mata Kuliah',
                    mataKuliahList.length,
                    Icons.menu_book_rounded,
                  ),

                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: tambahMataKuliah,
                      icon: const Icon(Icons.add_circle_outline),
                      label: const Text('Tambah Mata Kuliah'),
                      style: TextButton.styleFrom(
                        foregroundColor: blue,
                      ),
                    ),
                  ),

                  if (mataKuliahList.isEmpty)
                    emptyState('Belum ada mata kuliah')
                  else
                    ...mataKuliahList.map(mataKuliahCard),

                  const SizedBox(height: 24),

                  Center(
                    child: Text(
                      'ACADEMIC MANAGEMENT • SQLITE',
                      style: TextStyle(
                        color: Colors.blueGrey.shade300,
                        fontSize: 10,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: tambahMahasiswa,
        backgroundColor: red,
        foregroundColor: Colors.white,
        elevation: 5,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text(
          'Tambah Mahasiswa',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
