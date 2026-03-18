import 'package:flutter/cupertino.dart';
import 'package:bmi/screens/bagi_bulan.dart';
import 'package:bmi/screens/bantuan.dart';
import 'package:bmi/screens/export_bulan.dart';
import 'package:bmi/screens/individu/1_daftar.dart';

import 'package:flutter/material.dart';
import 'package:bmi/screens/stgizi/form_status.dart';

import 'helper/fontscale.dart';

class SECOND extends StatefulWidget {
  const SECOND({super.key});

  @override
  State<SECOND> createState() => _SECONDState();
}

class _SECONDState extends State<SECOND> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            // mainAxisSize: MainAxisSize.min,
            children: [
              // Teks "Aplikasi Posyandu" di atas GridView
              // const SizedBox(height: 30),
              Image.asset('images/weight.png', height: 60, fit: BoxFit.contain),
              SizedBox(height: 3),

              Padding(
                padding: EdgeInsets.only(top: 0.0, bottom: 0.0),
                child: Text(
                  'Cek Status Gizi',
                  style: TextStyle(
                    fontSize: fontScale(context, 25),
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ),
              // GridView menu
              GridView.count(
                crossAxisCount: 3,
                crossAxisSpacing: 5,
                mainAxisSpacing: 5,
                shrinkWrap: true,
                children: [
                  _buildMenuCard(
                    context,
                    Icons.person,
                    'Status Gizi',
                    Colors.blue,
                    () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => formStatus()),
                      );
                    },
                  ),

                  _buildMenuCard(
                    context,
                    Icons.data_thresholding_outlined,
                    'Data Gizi',
                    Colors.green,
                    () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DaftarIndividu(),
                        ),
                      );
                    },
                  ),
                  _buildMenuCard(
                    context,
                    Icons.note_alt,
                    'Lap Bulanan',
                    Colors.red.shade200,
                    _onTapLapBulanan,
                  ),
                  _buildMenuCard(
                    context,
                    Icons.forward_to_inbox,
                    'Masukan',
                    Colors.red.shade200,
                    () {
                      // Navigator.push(
                      //   context,
                      //   MaterialPageRoute(builder: (context) => MASUKAN()),
                      // );
                    },
                  ),

                  _buildMenuCard(
                    context,
                    Icons.help_outline,
                    'Bantuan',
                    Colors.orange,
                    () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => BANTUAN()),
                      );
                    },
                  ),

                  _buildMenuCard(
                    context,
                    Icons.cloud_done,
                    'Backup',
                    Colors.orange,
                    () {
                      // Navigator.push(
                      //   context,
                      //   MaterialPageRoute(builder: (context) => BACKUP()),
                      // );
                    },
                  ),
                ],
              ),
            ],
          ),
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
          padding: const EdgeInsets.all(5.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: color),
              const SizedBox(height: 3),
              Text(
                title,
                style: TextStyle(
                  fontSize: fontScale(context, 16.0),
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  _onTapLapBulanan() async {
    final result = await pilihBulanTahun(context);

    if (result == null) return;

    final bulan = result["bulan"]!;
    final tahun = result["tahun"]!;

    final filePath = await ExportHelper.exportBulan("$tahun-$bulan");

    if (context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => BagiBulan(filePath: filePath)),
      );
    }
  }

  Future<Map<String, String>?> pilihBulanTahun(BuildContext context) async {
    final List<String> bulanList = [
      "01",
      "02",
      "03",
      "04",
      "05",
      "06",
      "07",
      "08",
      "09",
      "10",
      "11",
      "12",
    ];

    final List<String> tahunList = [
      "2023",
      "2024",
      "2025",
      "2026",
      "2027",
      "2028",
      "2029",
      "2030",
      "2031",
      "2032",
      "2033",
      "2034",
      "2035",
      "2036",
      "2037",
      "2038",
      "2039",
      "2040",
      "2041",
      "2042",
      "2043",
      "2044",
      "2045",
      "2046",
      "2047",
      "2048",
      "2049",
      "2050",
    ];

    int indexBulan = DateTime.now().month - 1;
    int indexTahun = tahunList.indexOf(DateTime.now().year.toString());

    String bulan = bulanList[indexBulan];
    String tahun = tahunList[indexTahun];

    return await showCupertinoModalPopup<Map<String, String>>(
      context: context,
      builder: (_) {
        return Container(
          height: 260,
          color: Colors.white,
          child: Column(
            children: [
              Expanded(
                child: Row(
                  children: [
                    // Picker Bulan
                    Expanded(
                      child: CupertinoPicker(
                        itemExtent: 36,
                        scrollController: FixedExtentScrollController(
                          initialItem: indexBulan,
                        ),
                        onSelectedItemChanged: (val) {
                          bulan = bulanList[val];
                        },
                        children:
                            bulanList
                                .map((b) => Center(child: Text(b)))
                                .toList(),
                      ),
                    ),

                    // Picker Tahun
                    Expanded(
                      child: CupertinoPicker(
                        itemExtent: 36,
                        scrollController: FixedExtentScrollController(
                          initialItem: indexTahun,
                        ),
                        onSelectedItemChanged: (val) {
                          tahun = tahunList[val];
                        },
                        children:
                            tahunList
                                .map((t) => Center(child: Text(t)))
                                .toList(),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 0.0, bottom: 10.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: const Text("Batal"),
                    ),
                    SizedBox(width: 20.0),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                      ),
                      onPressed: () {
                        Navigator.pop(context, {
                          "bulan": bulan,
                          "tahun": tahun,
                        });
                      },
                      child: const Text("OK"),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
