import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddMahasiswaPage extends StatefulWidget {
  const AddMahasiswaPage({super.key});

  @override
  State<AddMahasiswaPage> createState() => _AddMahasiswaPageState();
}

class _AddMahasiswaPageState extends State<AddMahasiswaPage> {
  final nama = TextEditingController();
  final nim = TextEditingController();
  final jurusan = TextEditingController();
  final supabase = Supabase.instance.client;

  Future<void> save() async {
    final user = supabase.auth.currentUser;

    await supabase.from('mahasiswa').insert({
      'user_id': user!.id,
      'nama': nama.text,
      'nim': nim.text,
      'jurusan': jurusan.text,
    });

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Mahasiswa')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: nama, decoration: const InputDecoration(labelText: 'Nama')),
            TextField(controller: nim, decoration: const InputDecoration(labelText: 'NIM')),
            TextField(controller: jurusan, decoration: const InputDecoration(labelText: 'Jurusan')),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: save, child: const Text('Simpan')),
          ],
        ),
      ),
    );
  }
}
