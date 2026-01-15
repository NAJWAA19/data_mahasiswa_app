import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FormPage extends StatefulWidget {
  final Map<String, dynamic>? mahasiswa;

  const FormPage({super.key, this.mahasiswa});

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final supabase = Supabase.instance.client;

  final nim = TextEditingController();
  final nama = TextEditingController();
  final jurusan = TextEditingController();

  bool isEdit = false;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.mahasiswa != null) {
      isEdit = true;
      nim.text = widget.mahasiswa!['nim'] ?? '';
      nama.text = widget.mahasiswa!['nama'] ?? '';
      jurusan.text = widget.mahasiswa!['jurusan'] ?? '';
    }
  }

  Future<void> simpanData() async {
    if (nim.text.isEmpty ||
        nama.text.isEmpty ||
        jurusan.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua field wajib diisi')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      if (isEdit) {
        await supabase
            .from('mahasiswa')
            .update({
              'nim': nim.text,
              'nama': nama.text,
              'jurusan': jurusan.text,
            })
            .eq('id', widget.mahasiswa!['id']);
      } else {
        final userId = supabase.auth.currentUser!.id;
        await supabase.from('mahasiswa').insert({
          'nim': nim.text,
          'nama': nama.text,
          'jurusan': jurusan.text,
          'user_id': userId,
        });
      }

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan: $e')),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Mahasiswa' : 'Tambah Mahasiswa'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nama,
              decoration: const InputDecoration(
                labelText: 'Nama Mahasiswa',
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: nim,
              decoration: const InputDecoration(
                labelText: 'NIM',
                prefixIcon: Icon(Icons.badge),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: jurusan,
              decoration: const InputDecoration(
                labelText: 'Jurusan',
                prefixIcon: Icon(Icons.school),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: isLoading ? null : simpanData,
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(isEdit ? 'Update' : 'Simpan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
