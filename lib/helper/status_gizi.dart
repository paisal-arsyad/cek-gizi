import 'dart:math';
import 'package:flutter/material.dart';

import '../constant/boy.dart';
import '../constant/girl.dart';

Map<String, dynamic> hitungGizi(
  DateTime tgllahir,
  DateTime tglukur,
  String jenisKelamin, // "1" = laki, "2" = perempuan
  double tinggiBadan, // cm
  double beratBadan, // kg
) {
  // ----------------------------------------------------
  // 1. Hitung usia (tahun, bulan, total bulan)
  // 1 bulan ≈ 30.4375 hari
  // ----------------------------------------------------

  int selisihHari = tglukur.difference(tgllahir).inDays;
  int umurBulanTotal = (selisihHari / 30.4375).floor();
  String umurBulanTahun =
      "${umurBulanTotal ~/ 12} tahun ${umurBulanTotal % 12} bulan";

  // ----------------------------------------------------
  // 2. Hitung IMT
  // ----------------------------------------------------
  double imt = beratBadan / pow(tinggiBadan / 100, 2);

  // ----------------------------------------------------
  // Jika usia > 228 bulan → pakai rumus dewasa
  // ----------------------------------------------------
  if (umurBulanTotal > 228) {
    double bbAtas = pow(tinggiBadan / 100, 2) * 22.9;
    double bbBawah = pow(tinggiBadan / 100, 2) * 18.5;
    double bbTengah = (bbAtas + bbBawah) / 2;

    String status = "";
    String detail = "";
    String gambar = "";
    Color warna = Colors.grey;

    if (imt < 18.5) {
      status = "Gizi Kurang";
      detail = "Kurus, perbanyak makanan sumber protein, vitamin, dan mineral.";
      gambar = "kurus";
      warna = Colors.grey;
    } else if (imt < 23) {
      status = "Gizi Baik";
      detail = "Berat normal, pertahankan pola makan dan aktifitas fisik.";
      gambar = "normal";
      warna = Colors.green;
    } else if (imt < 25) {
      status = "Gizi Lebih";
      detail =
          "Gemuk, kurangi asupan lemak dan karbohidrat, serta rutinkan aktifitas fisik yang cukup.";
      gambar = "gemuk";
      warna = Colors.orange.shade800;
    } else if (imt < 30) {
      status = "Obesitas I";
      detail =
          "Perlu olahraga rutin, kurangi asupan lemak dan karbohidrat. Silakan konsultasi ke Dokter.";
      gambar = "sangatgemuk";
      warna = Colors.red;
    } else {
      status = "Obesitas II";
      detail =
          "Perlu olahraga rutin, kurangi asupan lemak dan karbohidrat. Silakan konsultasi ke Dokter untuk penanganan lanjutan.";
      gambar = "luarbiasagemuk";
      warna = Colors.red;
    }

    return {
      "umurBulan": umurBulanTotal,
      "umur": umurBulanTahun,
      "imt": imt.toStringAsFixed(1),
      "zscore": "",
      "statusGizi": status,
      "detailStatusGizi": detail,
      "bbNormalAtas": bbAtas.toStringAsFixed(1),
      "bbNormalBawah": bbBawah.toStringAsFixed(1),
      "bbNormalTengah": bbTengah.toStringAsFixed(1),
      "gambar": gambar,
      "warna": warna,
    };
  }

  // ----------------------------------------------------
  // 3. Anak (≤ 228 bulan): Hitung Z-score IMT/U (LMS WHO)
  // ----------------------------------------------------
  Map<String, dynamic>? ref =
      (jenisKelamin == "1")
          ? boyData[umurBulanTotal.toString()]
          : girlData[umurBulanTotal.toString()];

  if (ref == null) {
    return {
      "umurBulan": umurBulanTotal,
      "umur": umurBulanTahun,
      "imt": imt.toStringAsFixed(1),
      "zscore": "",
      "statusGizi": "Data WHO LMS tidak tersedia",
      "detailStatusGizi": "Tidak dapat menghitung Z-score",
      "bbNormalAtas": null,
      "bbNormalBawah": null,
      "bbNormalTengah": null,
      "gambar": null,
      "warna": null,
    };
  }

  double L = (ref['L'] as num).toDouble();
  double M = (ref['M'] as num).toDouble();
  double S = (ref['S'] as num).toDouble();

  // rumus LMS WHO
  double z = (L != 0) ? (pow(imt / M, L) - 1) / (L * S) : log(imt / M) / S;

  // ----------------------------------------------------
  // 4. Tentukan kategori gizi WHO
  // ----------------------------------------------------
  String status = "";
  String detail = "";
  String gambar = "";
  Color warna = Colors.grey;

  if (umurBulanTotal <= 60) {
    if (z < -3) {
      status = "Gizi Buruk";
      detail =
          "Sangat kurus, perlu penanganan segera, silakan hubungi petugas kesehatan.";
      gambar = "sangatkurus";
      warna = Colors.grey.shade700;
    } else if (z < -2) {
      status = "Gizi Kurang";
      detail =
          "Kurus, perlu perbaikan gizi. Silakan konsultasi dengan petugas kesehatan.";
      gambar = "kurus";
      warna = Colors.grey;
    } else if (z <= 1) {
      status = "Gizi Baik";
      detail = "Normal, pertahankan pola makan dan aktifitas fisik.";
      gambar = "normal";
      warna = Colors.green;
    } else if (z <= 2) {
      status = "Risiko Gizi Lebih";
      detail =
          "Waspada, ada indikasi gizi lebih. Kurangi asupan lemak dan karbohidrat, tingkatkan aktifitas fisik.";
      gambar = "gemuk";
      warna = Colors.orange.shade800;
    } else if (z <= 3) {
      status = "Gizi Lebih";
      detail =
          "Gizi lebih, kurangi makanan berlemak dan karbohidrat, tingkatkan aktifitas fisik. Konsultasi dengan petugas kesehatan.";
      gambar = "sangatgemuk";
      warna = Colors.red;
    } else {
      status = "Obesitas";
      detail =
          "Obesitas,  kurangi makanan berlemak dan karbohidrat, tingkatkan aktifitas fisik. Konsultasi dengan petugas kesehatan untuk perlu penanganan lanjutan.";
      gambar = "luarbiasagemuk";
      warna = Colors.red;
    }
  } else {
    if (z < -3) {
      status = "Gizi Buruk";
      detail =
          "Sangat kurus, perlu penanganan segera, silakan hubungi petugas kesehatan.";
      gambar = "sangatkurus";
      warna = Colors.grey.shade700;
    } else if (z < -2) {
      status = "Gizi Kurang";
      detail =
          "Kurus, perlu perbaikan gizi. Silakan konsultasi dengan petugas kesehatan.";
      gambar = "kurus";
      warna = Colors.grey;
    } else if (z <= 1) {
      status = "Gizi Baik";
      detail = "Normal, pertahankan pola makan dan aktifitas fisik.";
      gambar = "normal";
      warna = Colors.green;
    } else if (z <= 2) {
      status = "Gizi Lebih";
      detail =
          "Gizi lebih, kurangi makanan berlemak dan karbohidrat, tingkatkan aktifitas fisik. Konsultasi dengan petugas kesehatan.";
      gambar = "sangatgemuk";
      warna = Colors.red;
    } else {
      status = "Obesitas";
      detail =
          "Obesitas,  kurangi makanan berlemak dan karbohidrat, tingkatkan aktifitas fisik. Konsultasi dengan petugas kesehatan untuk perlu penanganan lanjutan.";
      gambar = "luarbiasagemuk";
      warna = Colors.red;
    }
  }

  // ----------------------------------------------------
  // 5. Konversi batas z-score → IMT → Berat badan
  // ----------------------------------------------------
  double zBawah = -2;
  double zAtas = 1;

  double imtBawah =
      (L != 0) ? M * pow(1 + L * S * zBawah, 1 / L) : M * exp(S * zBawah);

  double imtAtas =
      (L != 0) ? M * pow(1 + L * S * zAtas, 1 / L) : M * exp(S * zAtas);

  double bbBawah = imtBawah * pow(tinggiBadan / 100, 2);
  double bbAtas = imtAtas * pow(tinggiBadan / 100, 2);
  double bbTengah = (bbAtas + bbBawah) / 2;

  return {
    "umurBulan": umurBulanTotal,
    "umur": umurBulanTahun,
    "imt": imt.toStringAsFixed(1),
    "zscore": z.toStringAsFixed(1),
    "statusGizi": status,
    "detailStatusGizi": detail,
    "bbNormalAtas": bbAtas.toStringAsFixed(1),
    "bbNormalBawah": bbBawah.toStringAsFixed(1),
    "bbNormalTengah": bbTengah.toStringAsFixed(1),
    "gambar": gambar,
    "warna": warna,
  };
}
