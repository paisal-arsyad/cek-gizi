import 'package:flutter/material.dart';
import '../../helper/fontscale.dart';
import '../ukur/1_chart.dart';
import '../ukur/1_daftar_ukur.dart';
import '../ukur/bagi_individu.dart';
import '../ukur/export_individu.dart';
import '2a_formulir.dart';
import '../../helper/db_helper.dart';
import '3_detail.dart';

class LayananIndividu extends StatefulWidget {
  final int id;
  const LayananIndividu({super.key, required this.id});

  @override
  State<LayananIndividu> createState() => _LayananIndividuState();
}

class _LayananIndividuState extends State<LayananIndividu> {
  late int id;
  Map<String, dynamic>? individu; // nullable

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    id = widget.id;
    loadData();
  }

  Future<void> loadData() async {
    final data = await DatabaseHelper().view(id);
    setState(() {
      individu = data!;
    });
  }

  Future<void> deleteData(int id) async {
    await DatabaseHelper().delete(id);
    if (!mounted) return;
    Navigator.pop(context); // kembali setelah hapus
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Data berhasil dihapus",
      textAlign: TextAlign.center,)));
  }

  @override
  Widget build(BuildContext context) {
    if (individu == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    String tanggalLahir = DatabaseHelper.idDate(individu!["tanggal_lahir"]);
    return Scaffold(
      appBar: AppBar(
        title: FittedBox(
          child: Text(individu!["nama"], style: TextStyle(fontSize: fontScale(context, 22))),
        ),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: Icon(Icons.delete, color: Colors.red.shade200),
            tooltip: "Hapus Data",
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder:
                    (ctx) => AlertDialog(
                      title: const Text("Konfirmasi Hapus"),
                      content: Text(
                        "Apakah Anda yakin ingin menghapus semua data ${individu!["nama"]}?",
                      ),
                      actions: [
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                          ),
                          child: const Text("Hapus"),
                          onPressed: () => Navigator.of(ctx).pop(true),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                          ),
                          child: const Text("Batal"),
                          onPressed: () => Navigator.of(ctx).pop(false),
                        ),
                      ],
                    ),
              );

              if (confirm == true) {
                deleteData(id);
              }
            },
          ),
          // IconButton(
          //   icon: Icon(Icons.edit, color: Colors.green.shade200),
          //   tooltip: "Edit Data",
          //   onPressed: () async {
          //     final result = await Navigator.push(
          //       context,
          //       MaterialPageRoute(
          //         builder: (_) => FormIndividu(individu: individu),
          //       ),
          //     );
          //     if (result == true) {
          //       setState(() {
          //         loadData();
          //       });
          //     }
          //   },
          // ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.only(top: 0.0, left: 16.0, right: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Data Dasar
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DetailIndividu(individu: individu!),
                  ),
                );
              },
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 3,
                              child: Text(
                                "No. ID",
                                style: TextStyle(
                                  fontSize: fontScale(context, 15),
                                  fontWeight: FontWeight.normal,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 5,
                              child: Text(
                                "${individu!["nik"] ?? "-"}",
                                style: TextStyle(
                                  fontSize: fontScale(context, 16),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 3,
                              child: Text(
                                "Nama",
                                style: TextStyle(
                                  fontSize: fontScale(context, 15),
                                  fontWeight: FontWeight.normal,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 5,
                              child: Text(
                                "${individu!["nama"] ?? "-"}",
                                style: TextStyle(
                                  fontSize: fontScale(context, 16),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 3,
                              child: Text(
                                "Tanggal Lahir",
                                style: TextStyle(
                                  fontSize: fontScale(context, 15),
                                  fontWeight: FontWeight.normal,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 5,
                              child: Text(
                                tanggalLahir,
                                style: TextStyle(
                                  fontSize: fontScale(context, 16),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 3,
                              child: Text(
                                "Kelas",
                                style: TextStyle(
                                  fontSize: fontScale(context, 15),
                                  fontWeight: FontWeight.normal,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 5,
                              child: Text(
                                "${individu!["kelas"] ?? "-"}",
                                style: TextStyle(
                                  fontSize: fontScale(context, 16),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            SizedBox(height: 10.0),

            // Grid Menu
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                children: [
                  _buildMenuCard(
                    context,
                    Icons.assignment,
                    'HASIL PENGUKURAN',
                    Colors.orange,
                    () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => DaftarUkur(
                                nik: individu!["nik"],
                                nama: individu!["nama"],
                                lahir: individu!["tanggal_lahir"],
                                jenkel: individu!["jenis_kelamin"],
                                hape: individu!["no_hp"],
                              ),
                        ),
                      );
                    },
                  ),
                  _buildMenuCard(
                    context,
                    Icons.auto_graph,
                    'GRAFIK STATUS GIZI',
                    Colors.blue,
                    () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => CHART(
                                nik: individu!["nik"],
                                nama: individu!["nama"],
                                lahir: individu!["tanggal_lahir"],
                                jenkel: individu!["jenis_kelamin"],
                                hape: individu!["no_hp"],
                              ),
                        ),
                      );
                    },
                  ),
                  _buildMenuCard(
                    context,
                    Icons.book,
                    'LAPORAN INDIVIDU',
                    Colors.green,
                    () async {
                      final filePath = await ExportHelper.exportIndividu(
                        individu!["nik"],
                      );

                      if (context.mounted) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BagiIndividu(filePath: filePath),
                          ),
                        );
                      }
                    },
                  ),

                  _buildMenuCard(
                    context,
                    Icons.edit_note,
                    'EDIT DATA INDIVIDU',
                    Colors.grey,
                    () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FormIndividu(individu: individu),
                        ),
                      );
                      if (result == true) {
                        setState(() {
                          loadData();
                        });
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context,
    IconData icon,
    String title,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 48, color: color),
              const SizedBox(height: 12),
              FittedBox(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: fontScale(context, 16),
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
