import 'package:flutter/material.dart';

import '../../helper/db_helper.dart';
import '2b_detail_ukur.dart';

class CHART extends StatefulWidget {
  final String nik;
  final String nama;
  final String lahir;
  final String jenkel;
  final String hape;
  const CHART({
    super.key,
    required this.nik,
    required this.nama,
    required this.lahir,
    required this.jenkel,
    required this.hape,
  });

  @override
  State<CHART> createState() => _CHARTState();
}

class _CHARTState extends State<CHART> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: GrafikBeratBadanVertikalNoPlugin(
              nik: widget.nik,
              nama: widget.nama,
              lahir: widget.lahir,
              jenkel: widget.jenkel,
              hape:widget.hape,
            ),
          ),
        ),
      ),
    );
  }
}

class GrafikBeratBadanVertikalNoPlugin extends StatefulWidget {
  final String nik;
  final String nama;
  final String lahir;
  final String jenkel;
  final String hape;
  const GrafikBeratBadanVertikalNoPlugin({
    super.key,
    required this.nik,
    required this.nama,
    required this.lahir,
    required this.jenkel,
    required this.hape,
  });

  @override
  State<GrafikBeratBadanVertikalNoPlugin> createState() =>
      _GrafikBeratBadanVertikalNoPluginState();
}

class _GrafikBeratBadanVertikalNoPluginState
    extends State<GrafikBeratBadanVertikalNoPlugin> {
  final List<Rect> barRects = [];
  List<Map<String, dynamic>> _pengukuranList = [];
  bool _isLoading = true;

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
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_pengukuranList.isEmpty) {
      return const Center(
        child: Text('Tidak ada data pengukuran'),
      );
    }

    List<double> bbList = _pengukuranList
        .map((e) => double.parse(e['bbadan'].toString()))
        .toList();

    // PERBAIKAN: Handle empty list untuk reduce()
    double maxVal = bbList.isNotEmpty
        ? bbList.reduce((a, b) => a > b ? a : b)
        : 0;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: GestureDetector(
        onTapDown: (details) {
          _handleTap(details.localPosition);
        },
        child: SizedBox(
          width: bbList.length * 40,
          height: 300,
          child: CustomPaint(
            painter: BarChartPainter(
              values: bbList,
              maxValue: maxVal + 5,
              barWidth: 25,
              barRects: barRects,
            ),
          ),
        ),
      ),
    );
  }

  void _handleTap(Offset position) {
    for (int i = 0; i < barRects.length; i++) {
      if (barRects[i].contains(position)) {
        // Batang ke-i ditekan
        final item = _pengukuranList[i];
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetailUkur(
              id: item["id"],
              nama: widget.nama,
              lahir: widget.lahir,
              jenkel: widget.jenkel,
              hape: widget.hape,
            ),
          ),
        );
        break;
      }
    }
  }
}

class BarChartPainter extends CustomPainter {
  final List<double> values;
  final double barWidth;
  final double maxValue;
  final List<Rect> barRects;

  BarChartPainter({
    required this.values,
    this.barWidth = 20,
    required this.maxValue,
    required this.barRects,
  });

  @override
  void paint(Canvas canvas, Size size) {
    barRects.clear();

    const bottomLabelHeight = 20;
    const topLabelHeight = 15;

    final textPainter = TextPainter(
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );

    for (int i = 0; i < values.length; i++) {
      double value = values[i];

      Paint paint = Paint()..color = _getCategoryColor(value);

      double barHeight =
          (value / maxValue) *
              (size.height - bottomLabelHeight - topLabelHeight);

      double x = i * (barWidth + 10);
      double topY = size.height - bottomLabelHeight - barHeight;
      double bottomY = size.height - bottomLabelHeight;

      // Simpan area batang, untuk deteksi tap
      barRects.add(Rect.fromLTWH(x, topY, barWidth, barHeight));

      // Gambar batang
      canvas.drawRect(Rect.fromLTWH(x, topY, barWidth, barHeight), paint);

      // Label atas
      textPainter.text = TextSpan(
        text: value.toStringAsFixed(value % 1 == 0 ? 0 : 1),
        style: const TextStyle(fontSize: 10, color: Colors.black),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x + barWidth / 2 - textPainter.width / 2, topY - 12),
      );

      // Label nomor urut
      textPainter.text = TextSpan(
        text: '${i + 1}',
        style: const TextStyle(fontSize: 11, color: Colors.black),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x + barWidth / 2 - textPainter.width / 2, bottomY + 2),
      );
    }
  }

  Color _getCategoryColor(double val) {
    if (val < 10) return Colors.red;
    if (val < 20) return Colors.orange;
    return Colors.green;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}