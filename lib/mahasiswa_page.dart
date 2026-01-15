import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'add_mahasiswa_page.dart';
import 'edit_mahasiswa_page.dart';
import 'login_page.dart';

class MahasiswaPage extends StatefulWidget {
  const MahasiswaPage({super.key});

  @override
  State<MahasiswaPage> createState() => _MahasiswaPageState();
}

class _MahasiswaPageState extends State<MahasiswaPage> {
  final supabase = Supabase.instance.client;

  /// ================= FETCH DATA =================
  Future<List<Map<String, dynamic>>> fetchMahasiswa() async {
    final userId = supabase.auth.currentUser!.id;

    final data = await supabase
        .from('mahasiswa')
        .select()
        .eq('user_id', userId) // 🔥 WAJIB
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(data);
  }

  /// ================= DELETE =================
  Future<void> deleteMahasiswa(String id) async {
    final userId = supabase.auth.currentUser!.id;

    await supabase
        .from('mahasiswa')
        .delete()
        .eq('id', id)
        .eq('user_id', userId); // 🔥 WAJIB

    setState(() {});
  }

  /// ================= LOGOUT =================
  void logout() async {
    await supabase.auth.signOut();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  }

  /// ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Mahasiswa'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: logout,
          ),
        ],
      ),

      /// ➕ TAMBAH DATA
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddMahasiswaPage()),
          ).then((_) => setState(() {}));
        },
      ),

      /// 📄 LIST DATA
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: fetchMahasiswa(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'Belum ada data mahasiswa',
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          final data = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: data.length,
            itemBuilder: (context, index) {
              final mhs = data[index];

              return Card(
                elevation: 3,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.indigo,
                    child: Text(
                      mhs['nama'][0].toUpperCase(),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  title: Text(
                    mhs['nama'],
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'NIM: ${mhs['nim']}\nJurusan: ${mhs['jurusan']}',
                    ),
                  ),

                  /// ✏️ EDIT & 🗑 DELETE
                  trailing: PopupMenuButton(
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                        value: 'edit',
                        child: Text('Edit'),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text('Hapus'),
                      ),
                    ],
                    onSelected: (value) {
                      if (value == 'edit') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                EditMahasiswaPage(mahasiswa: mhs),
                          ),
                        ).then((_) => setState(() {}));
                      } else {
                        deleteMahasiswa(mhs['id']);
                      }
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
