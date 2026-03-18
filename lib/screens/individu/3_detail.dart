import 'package:flutter/material.dart';
import '../../helper/db_helper.dart';
import '../../helper/fontscale.dart';

class DetailIndividu extends StatelessWidget {
  final Map<String, dynamic> individu;

  const DetailIndividu({Key? key, required this.individu}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Daftar field yang ingin ditampilkan
    final fields = {
      "No. ID": individu["nik"],
      "Nama": individu["nama"],
      "Jenis Kelamin": individu["jenis_kelamin"],
      "Tanggal Lahir": DatabaseHelper.idDate(individu["tanggal_lahir"]),
      "Alamat": individu["alamat"],
      "No. HP": individu["no_hp"],
      "Kelas": individu["kelas"],
      "Keterangan": individu["keterangan"]
    };

    return Scaffold(
      appBar: AppBar(
        title: Text("Detail Data individu", style: TextStyle(fontSize: fontScale(context, 22))),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: fields.entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text(
                          entry.key,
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
                          entry.value?.toString() ?? "-",
                          style: TextStyle(
                            fontSize: fontScale(context, 16),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }
}
