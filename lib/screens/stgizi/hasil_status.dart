import 'package:flutter/material.dart';
import 'package:bmi/helper/db_helper.dart';

import '../../helper/fontscale.dart';
import '../../helper/status_gizi.dart';

class hasilStatus extends StatefulWidget {
  final String jenkel;
  final String lahir;
  final String tbadan;
  final String bbadan;

  const hasilStatus({
    super.key,
    required this.jenkel,
    required this.lahir,
    required this.tbadan,
    required this.bbadan,
  });

  @override
  State<hasilStatus> createState() => _hasilStatusState();
}

class _hasilStatusState extends State<hasilStatus> {
  double _tbadan = 0;
  double _bbadan = 0;
  String _status = '';
  String _statusDetail = "";
  String _bmi = "";
  String _atas = "";
  String _bawah = "";
  String _bbi = "";
  String _zScore = "";
  String _gambar = "";
  Color _warna = Colors.grey;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _tbadan = double.parse(widget.tbadan);
    _bbadan = double.parse(widget.bbadan);
    _hitungGizi();
  }

  _hitungGizi() {
    final hasil = hitungGizi(
      DatabaseHelper.fromDbDate(widget.lahir)!,
      DateTime.now(),
      widget.jenkel,
      double.parse(widget.tbadan),
      double.parse(widget.bbadan),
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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: double.infinity,
        padding: const EdgeInsets.all(5.0),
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
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Container(
                  margin: const EdgeInsets.only(
                    left: 15.0,
                    right: 15.0,
                    top: 0.0,
                    bottom: 10.0,
                  ),
                  padding: const EdgeInsets.all(7.0),
                  decoration: BoxDecoration(
                    color: Color(0xFFF2F2F2),
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      Text(
                        _zScore != ""
                            ? "IMT : $_bmi & Z-score : $_zScore"
                            : "IMT : $_bmi",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: fontScale(context, 20.0),
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 15.0),
                        child: Divider(color: Colors.grey.shade700),
                      ),
                      Text(
                        "Status Berat Badan ", // Your weight
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: fontScale(context, 19.0),
                          fontWeight: FontWeight.normal,
                        ),
                      ),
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
                    ],
                  ),
                ),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Container(
                          margin: const EdgeInsets.only(
                            left: 15.0,
                            right: 15.0,
                            top: 0.0,
                            bottom: 10.0,
                          ),
                          padding: const EdgeInsets.all(7.0),
                          decoration: BoxDecoration(
                            color: Colors.amber,
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                          child: SizedBox(
                            height: 40.0,
                            child: Center(
                              child: Text(
                                "HITUNG LAGI", // CALCULATE AGAIN
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: fontScale(context, 17.0),
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 50.0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
