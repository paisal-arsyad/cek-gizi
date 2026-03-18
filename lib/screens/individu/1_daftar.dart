import 'package:flutter/material.dart';
import '../../helper/db_helper.dart';
import '../../helper/fontscale.dart';
import '2a_formulir.dart';
import '2b_layanan.dart';

class DaftarIndividu extends StatefulWidget {
  const DaftarIndividu({Key? key}) : super(key: key);

  @override
  State<DaftarIndividu> createState() => _DaftarIndividuState();
}

class _DaftarIndividuState extends State<DaftarIndividu> {
  List<Map<String, dynamic>> individuaList = [];
  List<Map<String, dynamic>> filteredList = [];
  TextEditingController searchCtrl = TextEditingController();
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final data = await DatabaseHelper().getAll();
    setState(() {
      individuaList = data;
      filteredList = data;
      isLoading = false;
    });
  }

  Future<void> deleteData(int id) async {
    await DatabaseHelper().delete(id);
    loadData();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Data berhasil dihapus",
      textAlign: TextAlign.center,)));
  }

  void filterSearch(String query) {
    if (query.isEmpty) {
      setState(() {
        filteredList = individuaList; // kalau kosong tampil semua
      });
    } else {
      final results =
          individuaList.where((l) {
            final nama = (l["nama"] ?? "").toString().toLowerCase();
            final nik = (l["nik"] ?? "").toString().toLowerCase();
            return nama.contains(query.toLowerCase()) ||
                nik.contains(query.toLowerCase());
          }).toList();

      setState(() {
        filteredList = results;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Data Individu', style: TextStyle(fontSize: fontScale(context, 22))),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle, size: 30),
            tooltip: "Tambah Individu",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => FormIndividu()),
              ).then((_) {
                // otomatis dipanggil setelah pop / back dari FormindividuPage
                loadData();
              });
            },
          ),
          SizedBox(width: 5),
        ],
      ),
      body:
          isLoading
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15.0),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: TextField(
                        controller: searchCtrl,
                        decoration: InputDecoration(
                          labelText: "Cari Nama atau ID",
                          prefixIcon: const Icon(Icons.search),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onChanged: filterSearch,
                      ),
                    ),
                    // 📋 List Data
                    Expanded(
                      child:
                          filteredList.isEmpty
                              ? Center(
                                child: Text(
                                  "Belum ada data atau tidak ditemukan",
                                  style: TextStyle(
                                    fontSize: fontScale(context, 16),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              )
                              : ListView.builder(
                                itemCount: filteredList.length,
                                itemBuilder: (context, index) {
                                  final individu = filteredList[index];
                                  return ListTile(
                                    title: Text(
                                      "${index + 1}. ${individu['nama']}" ?? '',
                                      style: TextStyle(
                                        fontSize: fontScale(context, 18),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    subtitle: Text(
                                      'ID: ${individu['nik'] ?? ''}',
                                      style: TextStyle(fontSize: fontScale(context, 16)),
                                    ),
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder:
                                              (context) => LayananIndividu(
                                                id: individu["id"],
                                              ),
                                        ),
                                      ).then((_) {
                                        loadData();
                                      });
                                    },
                                  );
                                },
                              ),
                    ),
                  ],
                ),
              ),
    );
  }
}
