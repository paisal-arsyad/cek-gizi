import 'dart:io';
import 'package:syncfusion_flutter_xlsio/xlsio.dart' as xls;
import 'package:path_provider/path_provider.dart';
import '../../helper/db_helper.dart';
import '../../helper/status_gizi.dart';

class ExportHelper {
  static Future<String> exportIndividu(String nik) async {
    final db = await DatabaseHelper().db;

    // ambil biodata pasien
    final pasien = await db.query(
      "individu",
      where: "nik = ?",
      whereArgs: [nik],
      limit: 1,
    );

    // ambil data kunjungan
    final ukur = await db.query(
      "gizi",
      where: "nik = ?",
      whereArgs: [nik],
      orderBy: "tanggal_ukur ASC",
    );

    // buat workbook baru
    final workbook = xls.Workbook();
    final sheet = workbook.worksheets[0];
    sheet.name = "gizi";

    int row = 1;

    // Header biodata
    String lahir = "";
    String jenkel = "";

    if (pasien.isNotEmpty) {
      final p = pasien.first;

      lahir = p["tanggal_lahir"].toString();
      jenkel = p["jenis_kelamin"].toString();

      sheet.getRangeByIndex(row, 1).setText("No. ID");
      sheet.getRangeByIndex(row, 3).setText(p["nik"].toString());
      row++;

      sheet.getRangeByIndex(row, 1).setText("Nama");
      sheet.getRangeByIndex(row, 3).setText(p["nama"].toString());
      row++;

      sheet.getRangeByIndex(row, 1).setText("Jenis Kelamin");
      sheet.getRangeByIndex(row, 3).setText(p["jenis_kelamin"].toString());
      row++;

      sheet.getRangeByIndex(row, 1).setText("Tanggal Lahir");
      sheet.getRangeByIndex(row, 3).setText(DatabaseHelper.idDate(p["tanggal_lahir"].toString()));
      row++;

      sheet.getRangeByIndex(row, 1).setText("Alamat");
      sheet.getRangeByIndex(row, 3).setText(p["alamat"].toString());
      row++;

      sheet.getRangeByIndex(row, 1).setText("No. HP");
      sheet.getRangeByIndex(row, 3).setText(p["no_hp"].toString());
      row++;

      sheet.getRangeByIndex(row, 1).setText("Kelas");
      sheet.getRangeByIndex(row, 3).setText(p["kelas"].toString());
      row++;

      sheet.getRangeByIndex(row, 1).setText("Keterangan");
      sheet.getRangeByIndex(row, 3).setText(p["keterangan"].toString());
      row++;

      row++; // spasi
    }

    // row header (misalnya di baris ke-1)
    sheet.getRangeByIndex(row, 1).setText("No.");
    sheet.getRangeByIndex(row, 2).setText("Tgl Pengukuran");
    sheet.getRangeByIndex(row, 3).setText("Tinggi Badan");
    sheet.getRangeByIndex(row, 4).setText("Berat Badan");
    sheet.getRangeByIndex(row, 5).setText("IMT");
    sheet.getRangeByIndex(row, 6).setText("Z-score");
    sheet.getRangeByIndex(row, 7).setText("Status Gizi");

    // Style header tabel
    final headerRange = sheet.getRangeByIndex(row, 1, row, 7);
    headerRange.cellStyle.bold = true;
    headerRange.cellStyle.hAlign = xls.HAlignType.center;
    headerRange.cellStyle.vAlign = xls.VAlignType.center;
    headerRange.cellStyle.wrapText = true; // ✅ aktifkan wrap text

    // Sesuaikan tinggi baris otomatis
    sheet.autoFitRow(row);

    row++;
    // Header tabel kunjungan
    // sheet.getRangeByIndex(row, 1).setText("1");
    // sheet.getRangeByIndex(row, 2).setText("2");
    // sheet.getRangeByIndex(row, 3).setText("3");
    // sheet.getRangeByIndex(row, 4).setText("4");
    // sheet.getRangeByIndex(row, 5).setText("5");
    // sheet.getRangeByIndex(row, 6).setText("6");
    // sheet.getRangeByIndex(row, 7).setText("7");

    // Style header tabel
    // final headerNo = sheet.getRangeByIndex(row, 1, row, 7);
    // headerNo.cellStyle.hAlign = xls.HAlignType.center;
    // headerNo.cellStyle.vAlign = xls.VAlignType.center;
    // row++;

    // Isi data kunjungan
    for (int i = 0; i < ukur.length; i++) {
      final item = ukur[i];
      int no = i+1;

      final hasil = hitungGizi(
        DatabaseHelper.fromDbDate(lahir)!,
        DatabaseHelper.fromDbDate(item["tanggal_ukur"].toString())!,
        jenkel,
        double.parse(item["tbadan"].toString()),
        double.parse(item["bbadan"].toString()),
      );
      String _imt = hasil['imt'];
      String _zscore = hasil['zscore'];
      String _status = hasil['statusGizi'];

      final range = sheet.getRangeByIndex(row, 1, row, 7); // seluruh baris
      range.cellStyle.hAlign = xls.HAlignType.center; // rata tengah horizontal
      range.cellStyle.vAlign = xls.VAlignType.center; // rata tengah vertikal

      sheet.getRangeByIndex(row, 1).setText("${no.toString()}.");
      sheet
          .getRangeByIndex(row, 2)
          .setText(DatabaseHelper.idDate(item["tanggal_ukur"].toString()));
      sheet.getRangeByIndex(row, 3).setText(item["tbadan"].toString());
      sheet.getRangeByIndex(row, 4).setText(item["bbadan"].toString());
      sheet.getRangeByIndex(row, 5).setText(_imt);
      sheet.getRangeByIndex(row, 6).setText(_zscore);
      sheet.getRangeByIndex(row, 7).setText(_status);

      row++;
    }

    // Autofit / atur lebar kolom
    sheet.setColumnWidthInPixels(1, 60);
    sheet.setColumnWidthInPixels(2, 160);
    sheet.setColumnWidthInPixels(3, 100);
    sheet.setColumnWidthInPixels(4, 100);
    sheet.setColumnWidthInPixels(5, 100);
    sheet.setColumnWidthInPixels(6, 100);
    sheet.setColumnWidthInPixels(7, 170);

    // === Simpan ke Application Documents Directory (aman tanpa izin) ===
    final baseDir = await getApplicationDocumentsDirectory();
    final filePath = "${baseDir.path}/gizi.xlsx";

    final bytes = workbook.saveAsStream();
    workbook.dispose();

    final file =
        File(filePath)
          ..createSync(recursive: true)
          ..writeAsBytesSync(bytes, flush: true);

    return filePath;
  }
}
