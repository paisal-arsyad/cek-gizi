import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../helper/db_helper.dart';

class FormIndividu extends StatefulWidget {
  final Map<String, dynamic>? individu;

  FormIndividu({this.individu});

  @override
  _FormIndividuState createState() => _FormIndividuState();
}

class _FormIndividuState extends State<FormIndividu> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nikCtrl = TextEditingController();
  final TextEditingController namaCtrl = TextEditingController();
  final TextEditingController kelaminCtrl = TextEditingController();
  final TextEditingController tanggalLahirCtrl = TextEditingController();
  final TextEditingController alamatCtrl = TextEditingController();
  final TextEditingController noHpCtrl = TextEditingController();
  final TextEditingController kelasCtrl = TextEditingController();
  final TextEditingController keteranganCtrl = TextEditingController();
  String? tanggalLahirValue; // untuk disimpan ke database

  @override
  void initState() {
    super.initState();
    if (widget.individu != null) {
      final l = widget.individu!;
      nikCtrl.text = l["nik"] ?? "";
      namaCtrl.text = l["nama"] ?? "";
      kelaminCtrl.text = l["jenis_kelamin"];
      tanggalLahirValue = l["tanggal_lahir"] ?? "";
      tanggalLahirCtrl.text = DatabaseHelper.idDate(tanggalLahirValue!);
      alamatCtrl.text = l["alamat"] ?? "";
      noHpCtrl.text = l["no_hp"] ?? "";
      kelasCtrl.text = l["kelas"] ?? "";
      keteranganCtrl.text = l["keterangan"] ?? "";
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.individu != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? "Edit Data individu" : "Tambah Data individu"),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
                  controller: nikCtrl,
                  decoration: const InputDecoration(labelText: "No. ID *"),
                  readOnly: true,
                  validator:
                      (val) =>
                          val == null || val.isEmpty ? "Wajib diisi" : null,
                  onTap: () async {
                    final textController = TextEditingController(
                      text: nikCtrl.text,
                    );

                    final result = await showDialog<String>(
                      context: context,
                      builder: (ctx) {
                        return AlertDialog(
                          title: const Text("No ID"),
                          content: TextField(
                            controller: textController,
                            decoration: const InputDecoration(
                              hintText: "Masukkan Nomor ID",
                            ),
                            keyboardType: TextInputType.number,
                            inputFormatters: <TextInputFormatter>[
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            maxLength: 16, // opsional: biar sesuai panjang NIK
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx), // batal
                              child: const Text("Batal"),
                            ),
                            ElevatedButton(
                              onPressed:
                                  () => Navigator.pop(ctx, textController.text),
                              child: const Text("OK"),
                            ),
                          ],
                        );
                      },
                    );

                    if (result != null && result.isNotEmpty) {
                      setState(() {
                        nikCtrl.text = result;
                      });
                    }
                  },
                ),

                TextFormField(
                  controller: namaCtrl,
                  decoration: const InputDecoration(labelText: "Nama *"),
                  readOnly: true,
                  validator:
                      (val) =>
                          val == null || val.isEmpty ? "Wajib diisi" : null,
                  onTap: () async {
                    final textController = TextEditingController(
                      text: namaCtrl.text,
                    );

                    final result = await showDialog<String>(
                      context: context,
                      builder: (ctx) {
                        return AlertDialog(
                          title: const Text("Nama"),
                          content: TextField(
                            controller: textController,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              hintText: "Isi nama",
                            ),
                            maxLines: 1,
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx), // batal
                              child: const Text("Batal"),
                            ),
                            ElevatedButton(
                              onPressed:
                                  () => Navigator.pop(ctx, textController.text),
                              child: const Text("OK"),
                            ),
                          ],
                        );
                      },
                    );

                    if (result != null && result.isNotEmpty) {
                      setState(() {
                        namaCtrl.text = result;
                      });
                    }
                  },
                ),

                TextFormField(
                  controller: kelaminCtrl,
                  decoration: const InputDecoration(
                    labelText: "Pilih Jenis Kelamin *",
                  ),
                  readOnly: true,
                  validator:
                      (v) =>
                          v == null || v.isEmpty
                              ? "Wajib diisi"
                              : null, // ✅ validasi
                  onTap: () async {
                    final pilihan = await showDialog<String>(
                      context: context,
                      builder:
                          (ctx) => SimpleDialog(
                            title: const Text("Jenis Kelamin *"),
                            children: [
                              SimpleDialogOption(
                                onPressed:
                                    () => Navigator.pop(ctx, "Laki-laki"),
                                child: const Text("Laki-laki"),
                              ),
                              SimpleDialogOption(
                                onPressed:
                                    () => Navigator.pop(ctx, "Perempuan"),
                                child: const Text("Perempuan"),
                              ),
                            ],
                          ),
                    );

                    if (pilihan != null) {
                      setState(() {
                        kelaminCtrl.text = pilihan;
                      });
                    }
                  },
                ),

                TextFormField(
                  controller: tanggalLahirCtrl,
                  decoration: const InputDecoration(
                    labelText: "Tanggal Lahir *",
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  readOnly: true, // ✅ supaya keyboard tidak muncul
                  validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
                  onTap: () async {
                    final pickedDate = await showDatePicker(
                      context: context,
                      initialDate:
                          DateTime.tryParse(tanggalLahirValue ?? '') ??
                          DateTime.now(),
                      firstDate: DateTime(1900), // batas bawah
                      lastDate: DateTime(2100), // batas atas
                    );

                    if (pickedDate != null) {
                      final dbFormat = DatabaseHelper.toDbDate(pickedDate);
                      final displayFormat = DatabaseHelper.idDate(dbFormat);

                      setState(() {
                        tanggalLahirCtrl.text = displayFormat;
                        // simpan ke variabel database
                        tanggalLahirValue = dbFormat;
                      });
                    }
                  },
                ),
                TextFormField(
                  controller: kelasCtrl,
                  decoration: const InputDecoration(labelText: "Kelas"),
                  readOnly: true,
                  // validator:
                  //     (val) =>
                  //         val == null || val.isEmpty ? "Wajib diisi" : null,
                  onTap: () async {
                    final textController = TextEditingController(
                      text: kelasCtrl.text,
                    );

                    final result = await showDialog<String>(
                      context: context,
                      builder: (ctx) {
                        return AlertDialog(
                          title: const Text("Kelas"),
                          content: TextField(
                            controller: textController,
                            textCapitalization: TextCapitalization.characters,
                            decoration: const InputDecoration(
                              hintText: "Isi Kelas",
                            ),
                            maxLines: 1,
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx), // batal
                              child: const Text("Batal"),
                            ),
                            ElevatedButton(
                              onPressed:
                                  () => Navigator.pop(ctx, textController.text),
                              child: const Text("OK"),
                            ),
                          ],
                        );
                      },
                    );

                    if (result != null && result.isNotEmpty) {
                      setState(() {
                        kelasCtrl.text = result;
                      });
                    }
                  },
                ),
                TextFormField(
                  controller: alamatCtrl,
                  decoration: const InputDecoration(labelText: "Alamat"),
                  readOnly: true,
                  maxLines: 2,
                  // validator:
                  //     (val) =>
                  //         val == null || val.isEmpty ? "Wajib diisi" : null,
                  onTap: () async {
                    final textController = TextEditingController(
                      text: alamatCtrl.text,
                    );

                    final result = await showDialog<String>(
                      context: context,
                      builder: (ctx) {
                        return AlertDialog(
                          title: const Text("Alamat"),
                          content: TextField(
                            controller: textController,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: const InputDecoration(
                              hintText: "Isi Alamat",
                            ),
                            maxLines: 1,
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx), // batal
                              child: const Text("Batal"),
                            ),
                            ElevatedButton(
                              onPressed:
                                  () => Navigator.pop(ctx, textController.text),
                              child: const Text("OK"),
                            ),
                          ],
                        );
                      },
                    );

                    if (result != null && result.isNotEmpty) {
                      setState(() {
                        alamatCtrl.text = result;
                      });
                    }
                  },
                ),
                TextFormField(
                  controller: noHpCtrl,
                  decoration: const InputDecoration(labelText: "Nomor HP"),
                  readOnly: true,
                  // validator:
                  //     (val) =>
                  //         val == null || val.isEmpty ? "Wajib diisi" : null,
                  onTap: () async {
                    final textController = TextEditingController(
                      text: noHpCtrl.text,
                    );

                    final result = await showDialog<String>(
                      context: context,
                      builder: (ctx) {
                        return AlertDialog(
                          title: const Text("No. HP (Cth: 0811000000)"),
                          content: TextField(
                            controller: textController,
                            decoration: const InputDecoration(
                              hintText: "Masukkan nomor HP",
                            ),
                            keyboardType:
                                TextInputType
                                    .number, // menampilkan keyboard angka
                            inputFormatters: <TextInputFormatter>[
                              FilteringTextInputFormatter
                                  .digitsOnly, // hanya angka
                            ],
                            maxLength: 16, // opsional: biar sesuai panjang NIK
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx), // batal
                              child: const Text("Batal"),
                            ),
                            ElevatedButton(
                              onPressed:
                                  () => Navigator.pop(ctx, textController.text),
                              child: const Text("OK"),
                            ),
                          ],
                        );
                      },
                    );

                    if (result != null && result.isNotEmpty) {
                      setState(() {
                        noHpCtrl.text = result;
                      });
                    }
                  },
                ),

                TextFormField(
                  controller: keteranganCtrl,
                  decoration: const InputDecoration(labelText: "Keterangan"),
                  readOnly: true,
                  maxLines: 3,
                  // validator:
                  //     (val) =>
                  //         val == null || val.isEmpty ? "Wajib diisi" : null,
                  onTap: () async {
                    final textController = TextEditingController(
                      text: keteranganCtrl.text,
                    );

                    final result = await showDialog<String>(
                      context: context,
                      builder: (ctx) {
                        return AlertDialog(
                          title: const Text("Keterangan"),
                          content: TextField(
                            controller: textController,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: const InputDecoration(
                              hintText: "Isi Keterangan",
                            ),
                            maxLines: 1,
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx), // batal
                              child: const Text("Batal"),
                            ),
                            ElevatedButton(
                              onPressed:
                                  () => Navigator.pop(ctx, textController.text),
                              child: const Text("OK"),
                            ),
                          ],
                        );
                      },
                    );

                    if (result != null && result.isNotEmpty) {
                      setState(() {
                        keteranganCtrl.text = result;
                      });
                    }
                  },
                ),

                SizedBox(height: 20),
                ElevatedButton(
                  child: Text(isEdit ? "Update" : "Simpan"),
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      final nik = nikCtrl.text.trim();
                      final nama = namaCtrl.text.trim();

                      //  validasi wajib isi
                      if (nik.isEmpty || nama.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              "ID dan Nama wajib diisi",
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                        return;
                      }

                      //  validasi cek NIK unik (hanya saat tambah)
                      if (!isEdit) {
                        final exists = await DatabaseHelper().checkNikExists(
                          nik,
                        );
                        if (exists) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                "ID $nik sudah terdaftar",
                                textAlign: TextAlign.center,
                              ),
                            ),
                          );
                          return;
                        }
                      }

                      final data = {
                        "nik": nik,
                        "nama": nama,
                        "jenis_kelamin": kelaminCtrl.text,
                        "tanggal_lahir": tanggalLahirValue,
                        "alamat": alamatCtrl.text,
                        "no_hp": noHpCtrl.text,
                        "kelas": kelasCtrl.text,
                        "keterangan": keteranganCtrl.text,
                      };

                      if (isEdit) {
                        await DatabaseHelper().update(
                          data,
                          widget.individu!["id"],
                        );
                      } else {
                        await DatabaseHelper().insert(data);
                      }

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isEdit
                                ? "Data berhasil diperbarui"
                                : "Data berhasil disimpan",
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );

                      Navigator.pop(context, true); // kirim sinyal refresh
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
