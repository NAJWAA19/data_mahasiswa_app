import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class EditMahasiswaPage extends StatefulWidget {
  final Map mahasiswa;
  const EditMahasiswaPage({super.key, required this.mahasiswa});

  @override
  State<EditMahasiswaPage> createState() => _EditMahasiswaPageState();
}

class _EditMahasiswaPageState extends State<EditMahasiswaPage> {
  final supabase = Supabase.instance.client;

  late TextEditingController nama;
  late TextEditingController nim;
  late TextEditingController jurusan;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    nama = TextEditingController(text: widget.mahasiswa['nama'] ?? '');
    nim = TextEditingController(text: widget.mahasiswa['nim'] ?? '');
    jurusan = TextEditingController(text: widget.mahasiswa['jurusan'] ?? '');
  }

  Future<void> updateMahasiswa() async {
    if (nama.text.isEmpty ||
        nim.text.isEmpty ||
        jurusan.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua field wajib diisi')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      await supabase
          .from('mahasiswa')
          .update({
            'nama': nama.text,
            'nim': nim.text,
            'jurusan': jurusan.text,
          })
          .eq('id', widget.mahasiswa['id']);

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal update: $e')),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Mahasiswa'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            buildInput('Nama Mahasiswa', Icons.person, nama),
            buildInput('NIM', Icons.badge, nim,
                keyboard: TextInputType.number),
            buildInput('Jurusan', Icons.school, jurusan),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: isLoading ? null : updateMahasiswa,
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('UPDATE DATA'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildInput(
    String label,
    IconData icon,
    TextEditingController controller, {
    TextInputType keyboard = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        keyboardType: keyboard,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
