import 'dart:io';
import 'package:syncfusion_flutter_xlsio/xlsio.dart' as xls;
import 'package:path_provider/path_provider.dart';
import '../../helper/db_helper.dart';
import '../../helper/status_gizi.dart';
import 'package:intl/intl.dart';

class ExportHelper {

  static Future<String> exportBulan(String tahunBulan) async {
    // tahunBulan = "2025-01"
    final db = await DatabaseHelper().db;

    // =============================
    // 1. Ambil seluruh data gizi di bulan tsb
    // =============================
    final ukur = await db.rawQuery('''
      SELECT gizi.*, individu.nama, individu.jenis_kelamin, individu.tanggal_lahir, individu.kelas
      FROM gizi
      LEFT JOIN individu ON individu.nik = gizi.nik
      WHERE gizi.tanggal_ukur LIKE '$tahunBulan%'
      ORDER BY gizi.tanggal_ukur ASC
    ''');

    // =============================
    // 2. Buat workbook
    // =============================
    final workbook = xls.Workbook();
    final sheet = workbook.worksheets[0];
    sheet.name = "Lap Bulanan";

    int row = 1;

    DateTime date = DateFormat('yyyy-MM').parse(tahunBulan);
    String blnThn = DateFormat('MMMM yyyy', 'id_ID').format(date);
    sheet.getRangeByIndex(row, 1).setText("Laporan Pengukuran $blnThn");
    row++;

    row++;
    // =============================
    // 3. Header tabel
    // =============================
    sheet.getRangeByIndex(row, 1).setText("No.");
    sheet.getRangeByIndex(row, 2).setText("Tgl Pengukuran");
    sheet.getRangeByIndex(row, 3).setText("No. ID");
    sheet.getRangeByIndex(row, 4).setText("Nama");
    sheet.getRangeByIndex(row, 5).setText("Jenis Kelamin");
    sheet.getRangeByIndex(row, 6).setText("Tanggal Lahir");
    sheet.getRangeByIndex(row, 7).setText("Kelas");
    sheet.getRangeByIndex(row, 8).setText("TB");
    sheet.getRangeByIndex(row, 9).setText("BB");
    sheet.getRangeByIndex(row, 10).setText("IMT");
    sheet.getRangeByIndex(row, 11).setText("Z-score");
    sheet.getRangeByIndex(row, 12).setText("Status Gizi");

    final header = sheet.getRangeByIndex(row, 1, row, 12);
    header.cellStyle.bold = true;
    header.cellStyle.hAlign = xls.HAlignType.center;
    header.cellStyle.vAlign = xls.VAlignType.center;
    header.cellStyle.wrapText = true;
    sheet.autoFitRow(row);

    row++;

    // =============================
    // 4. Isi baris data
    // =============================
    for (int i = 0; i < ukur.length; i++) {
      final item = ukur[i];

      final nama = item["nama"]?.toString() ?? "";
      final nik = item["nik"]?.toString() ?? "";
      final jk = item["jenis_kelamin"]?.toString() ?? "";
      final tglLahir = item["tanggal_lahir"]?.toString() ?? "";
      final kelas = item["kelas"]?.toString() ?? "";
      final tglUkur = item["tanggal_ukur"].toString();

      final tb = double.tryParse(item["tbadan"].toString()) ?? 0;
      final bb = double.tryParse(item["bbadan"].toString()) ?? 0;

      // jika data lahir tidak kosong → hitung IMT, zscore, status
      String imt = "";
      String zscore = "";
      String status = "";

      if (tglLahir.isNotEmpty) {
        final hasil = hitungGizi(
          DatabaseHelper.fromDbDate(tglLahir)!,
          DatabaseHelper.fromDbDate(tglUkur)!,
          jk,
          tb,
          bb,
        );

        imt = hasil["imt"];
        zscore = hasil["zscore"];
        status = hasil["statusGizi"];
      }

      // set style baris
      final r = sheet.getRangeByIndex(row, 1, row, 12);
      r.cellStyle.hAlign = xls.HAlignType.center;
      r.cellStyle.vAlign = xls.VAlignType.center;

      sheet.getRangeByIndex(row, 1).setText("${i + 1}");
      sheet.getRangeByIndex(row, 2).setText(DatabaseHelper.idDate(tglUkur));
      sheet.getRangeByIndex(row, 3).setText(nik);
      sheet.getRangeByIndex(row, 4).setText(nama);
      sheet.getRangeByIndex(row, 5).setText(jk);
      sheet.getRangeByIndex(row, 6).setText(DatabaseHelper.idDate(tglLahir));
      sheet.getRangeByIndex(row, 7).setText(kelas);
      sheet.getRangeByIndex(row, 8).setNumber(tb);
      sheet.getRangeByIndex(row, 9).setNumber(bb);
      sheet.getRangeByIndex(row, 10).setText(imt);
      sheet.getRangeByIndex(row, 11).setText(zscore);
      sheet.getRangeByIndex(row, 12).setText(status);

      row++;
    }

    // =============================
    // 5. Autofit kolom
    // =============================
    // Autofit / atur lebar kolom
    sheet.setColumnWidthInPixels(1, 60);
    sheet.setColumnWidthInPixels(2, 160);
    sheet.setColumnWidthInPixels(3, 150);
    sheet.setColumnWidthInPixels(4, 250);
    sheet.setColumnWidthInPixels(5, 100);
    sheet.setColumnWidthInPixels(6, 160);
    sheet.setColumnWidthInPixels(7, 100);
    sheet.setColumnWidthInPixels(8, 100);
    sheet.setColumnWidthInPixels(9, 100);
    sheet.setColumnWidthInPixels(10, 100);
    sheet.setColumnWidthInPixels(11, 100);
    sheet.setColumnWidthInPixels(12, 170);

    // =============================
    // 6. Simpan file
    // =============================
    final baseDir = await getApplicationDocumentsDirectory();
    final filePath = "${baseDir.path}/laporan-$tahunBulan.xlsx";

    final bytes = workbook.saveAsStream();
    workbook.dispose();

    final file = File(filePath)
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes, flush: true);

    return filePath;
  }
}
