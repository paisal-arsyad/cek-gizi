import 'package:flutter/material.dart';
import '../../helper/db_helper.dart';
import '../../helper/fontscale.dart';
import '../../helper/status_gizi.dart';
import '2c_form_edit.dart';
import '2b_detail_ukur.dart';
import '2a_form_ukur.dart';

class DaftarUkur extends StatefulWidget {
  final String nik;
  final String nama;
  final String lahir;
  final String jenkel;
  final String hape;
  const DaftarUkur({
    super.key,
    required this.nik,
    required this.nama,
    required this.lahir,
    required this.jenkel,
    required this.hape,
  });

  @override
  _DaftarUkurState createState() => _DaftarUkurState();
}

class _DaftarUkurState extends State<DaftarUkur> {
  List<Map<String, dynamic>> _pengukuranList = [];

  @override
  void initState() {
    super.initState();
    _loadUkur();
  }

  Future<void> _loadUkur() async {
    final db = await DatabaseHelper().db;
    final data = await db.query(
      "gizi",
      where: "nik = ?",
      whereArgs: [widget.nik],
      orderBy: "tanggal_ukur DESC",
    );
    setState(() {
      _pengukuranList = data;
    });
  }

  // void _deleteKunjungan(int id) async {
  //   final db = await DatabaseHelper().db;
  //   await db.delete("gizi", where: "id = ?", whereArgs: [id]);
  //   _loadUkur();
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Data ${widget.nama}", style: TextStyle(fontSize: fontScale(context, 22))),
        automaticallyImplyLeading: false,
        // ScaffoldMessenger.of(context).showSnackBar(
        //   SnackBar(content: Text("Data diekspor ke $filePath")),
        // );
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle, size: 30),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => FormUkur(nik: widget.nik, nama:widget.nama),
                ),
              ).then((value) {
                if (value == true) _loadUkur();
              });
            },
          ),
        ],
      ),
      body:
          _pengukuranList.isEmpty
              ? const Center(child: Text("Belum ada pengukuran"))
              : ListView.builder(
                itemCount: _pengukuranList.length,
                itemBuilder: (context, index) {
                  final item = _pengukuranList[index];
                  final hasil = hitungGizi(
                    DatabaseHelper.fromDbDate(widget.lahir)!,
                    DatabaseHelper.fromDbDate(item["tanggal_ukur"])!,
                    widget.jenkel,
                    item["tbadan"],
                    item["bbadan"],
                  );
                  String _status = hasil['statusGizi'];

                  return ListTile(
                    title: Text(
                      "${index + 1}. Tanggal Ukur: ${DatabaseHelper.idDate(item["tanggal_ukur"])}",
                      style: TextStyle(
                        fontSize: fontScale(context, 16),
                        fontWeight: FontWeight.normal,
                        color: Colors.grey.shade500,
                      ),
                    ),
                    subtitle: Text(
                      "BB: ${item["bbadan"]} kg, TB: ${item["tbadan"]} cm, $_status",
                      style: TextStyle(
                        fontSize: fontScale(context, 18),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => DetailUkur(
                                id: item["id"],
                                nama: widget.nama,
                                lahir: widget.lahir,
                                jenkel: widget.jenkel,
                                hape: widget.hape,
                              ),
                        ),
                      ).then((_) {
                        _loadUkur();
                      });
                    },
                    onLongPress: () {
                      _showContextMenu(context, item, index);
                    },
                  );
                },
              ),

    );
  }

  void _showContextMenu(
    BuildContext context,
    Map<String, dynamic> item,
    int index,
  ) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.edit, color: Colors.blue),
                title: const Text(
                  'Edit Data Pengukuran',
                  style: TextStyle(color: Colors.blue),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _editItem(item);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text(
                  'Hapus Data',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _deleteItem(item, index);
                },
              ),
              ListTile(
                leading: const Icon(Icons.cancel),
                title: const Text('Batal'),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _editItem(Map<String, dynamic> item) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => FormEdit(id: item['id'], nama:widget.nama)),
    ).then((updated) {
      if (updated == true) {
        _loadUkur(); // refresh tabel
      }
    });
  }

  void _deleteItem(Map<String, dynamic> item, int index) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Konfirmasi Hapus'),
          content: Text(
            'Yakin ingin menghapus data tanggal ${DatabaseHelper.idDate(item["tanggal_ukur"])}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                // Implementasi delete dari database
                final db = await DatabaseHelper().db;
                await db.delete(
                  "gizi",
                  where: "id = ?",
                  whereArgs: [item["id"]],
                );
                // await DatabaseHelper.deletePengukuran(item["id"]);
                _loadUkur(); // Refresh list
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Data berhasil dihapus',
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              },
              child: const Text('Hapus', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }
}
