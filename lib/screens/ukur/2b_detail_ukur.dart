import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';
import '../../helper/db_helper.dart';
import '../../helper/fontscale.dart';
import '../../helper/status_gizi.dart';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'dart:ui' as ui;
import 'package:path/path.dart' as path;

class DetailUkur extends StatefulWidget {
  final int id;
  final String nama;
  final String lahir;
  final String jenkel;
  final String hape;
  const DetailUkur({
    super.key,
    required this.id,
    required this.nama,
    required this.lahir,
    required this.jenkel,
    required this.hape,
  });

  @override
  State<DetailUkur> createState() => _DetailUkurState();
}

class _DetailUkurState extends State<DetailUkur> {
  late int id;
  Map<String, dynamic>? _pengukuran;

  @override
  void initState() {
    super.initState();
    id = widget.id;
    _loadIdKunj();
  }

  double _tbadan = 0.0;
  double _bbadan = 0.0;
  String _status = '';
  String _statusDetail = "";
  String _bmi = "";
  String _atas = "";
  String _bawah = "";
  String _bbi = "";
  String _zScore = "";
  String _gambar = "";
  Color _warna = Colors.grey;
  String _umur = "";

  Future<void> _loadIdKunj() async {
    final db = await DatabaseHelper().db;
    final data = await db.query(
      "gizi",
      where: "id = ?",
      whereArgs: [widget.id],
      limit: 1,
    );
    setState(() {
      _pengukuran = data.isNotEmpty ? data.first : null;
    });

    _tbadan = _pengukuran!["tbadan"];
    _bbadan = _pengukuran!["bbadan"];

    final hasil = hitungGizi(
      DatabaseHelper.fromDbDate(widget.lahir)!,
      DatabaseHelper.fromDbDate(_pengukuran!["tanggal_ukur"])!,
      widget.jenkel,
      _tbadan,
      _bbadan,
    );
    _status = hasil['statusGizi'];
    _statusDetail = hasil['detailStatusGizi'];
    _bmi = hasil['imt'];
    _atas = hasil['bbNormalAtas'];
    _bawah = hasil['bbNormalBawah'];
    _bbi = hasil['bbNormalTengah'];
    _zScore = hasil['zscore'];
    _gambar = hasil['gambar'];
    _warna = hasil['warna'];
    _umur = hasil['umur'];
  }

  final GlobalKey _globalKey = GlobalKey();
  // Ambil widget sebagai gambar (Uint8List)
  Future<Uint8List?> _captureColumnToImage() async {
    try {
      RenderRepaintBoundary boundary =
          _globalKey.currentContext!.findRenderObject()
              as RenderRepaintBoundary;

      ui.Image image = await boundary.toImage(
        pixelRatio: ui.window.devicePixelRatio,
      );
      ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      return byteData?.buffer.asUint8List();
    } catch (e) {
      print("Error capture: $e");
      return null;
    }
  }

  // Simpan hasil capture sebagai file PNG di folder temporary
  Future<File?> _simpanColumnAsImage() async {
    Uint8List? imageBytes = await _captureColumnToImage();
    if (imageBytes == null) return null;

    Directory tempDir = await getTemporaryDirectory();
    String tempPath = "${tempDir.path}/gizi.png";
    File file = File(tempPath);
    await file.writeAsBytes(imageBytes);
    return file;
  }

  // Share menggunakan share_plus (umum)
  Future<void> _shareUmum() async {
    File? file = await _simpanColumnAsImage();
    if (file == null) return;

    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'image/png', name: path.basename(file.path))],
      subject: 'Status Gizi',
      text: 'Status Gizi an. ${widget.nama}',
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_pengukuran == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: Container(
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.1, 0.5, 0.7, 0.9],
            colors: [
              Colors.blue[800]!,
              Colors.blue[700]!,
              Colors.blue[600]!,
              Colors.blue[400]!,
            ],
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  RepaintBoundary(
                    key: _globalKey,
                    child: Container(
                      padding: const EdgeInsets.all(7.0),
                      decoration: BoxDecoration(
                        color: Color(0xFFF2F2F2),
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: <Widget>[
                          SizedBox(height: 5.0),
                          Text(
                            widget.nama,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: fontScale(context, 18.0),
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            "= $_umur =",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: fontScale(context, 17.0),
                              color: Colors.black,
                            ),
                          ),
                          Text(
                            _zScore != ""
                                ? "IMT : $_bmi & Z-score : $_zScore"
                                : "IMT : $_bmi",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: fontScale(context, 18.0),
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 15.0,
                            ),
                            child: Divider(color: Colors.grey.shade700),
                          ),
                          // const Text(
                          //   "Status Berat Badan ", // Your weight
                          //   textAlign: TextAlign.center,
                          //   style: TextStyle(
                          //     fontSize: fontScale(context, 22.0,
                          //     fontWeight: FontWeight.normal,
                          //   ),
                          // ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: _warna,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _status,
                              style: TextStyle(
                                fontSize: fontScale(context, 20.0),
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Stack(
                            alignment: AlignmentDirectional.bottomCenter,
                            children: <Widget>[
                              Image(
                                image: AssetImage('images/$_gambar.png'),
                                height: 130.0,
                                width: 65.0,
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 3.0,
                                  horizontal: 7.0,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.orange,
                                  borderRadius: BorderRadius.circular(12.0),
                                ),
                                child: Text(
                                  '$_tbadan cm | $_bbadan kg',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: fontScale(context, 18.0),
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 7.0),
                          const Text(
                            "Berat badan yang NORMAL antara",
                          ), // normal weight
                          Text(
                            '$_bawah - $_atas kg',
                            style: TextStyle(
                              fontSize: fontScale(context, 25.0),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 3.0),
                          const Text(
                            "Berat badan NORMAL pertengahan",
                          ), // ideal weight
                          Text(
                            '$_bbi kg',
                            style: TextStyle(
                              fontSize: fontScale(context, 25.0),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "Saran",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: fontScale(context, 18.0),
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          Text(
                            _statusDetail,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: fontScale(context, 18.0),
                              color: Colors.black,
                            ),
                          ),
                          SizedBox(height: 3.0),
                          Text(
                            "Tanggal Pengukuran ${DatabaseHelper.idDate(_pengukuran!["tanggal_ukur"])}",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: fontScale(context, 14.0),
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  GestureDetector(
                    onTap: () {
                      _shareUmum();
                    },
                    child: Card(
                      color: Colors.cyan,
                      elevation: 5.0,

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      child: Container(
                        margin: const EdgeInsets.all(5),
                        width: 50,
                        height: 35,
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: const Icon(
                          Icons.share,
                          size: 28,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String converHape(String phone) {
    if (phone.startsWith('0')) {
      return '62${phone.substring(1)}';
    } else if (phone.startsWith('62')) {
      return phone;
    } else if (phone.startsWith('+62')) {
      return phone.substring(1);
    } else {
      return phone;
    }
  }
}
