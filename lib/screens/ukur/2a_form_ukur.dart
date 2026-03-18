import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../helper/db_helper.dart';

class FormUkur extends StatefulWidget {
  final String nik;
  final String nama;
  const FormUkur({super.key, required this.nik, required this.nama});

  @override
  _FormUkurState createState() => _FormUkurState();
}

class _FormUkurState extends State<FormUkur> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController tanggalCtrl, tbadanCtrl, bbadanCtrl;
  String tglUkur = "";

  @override
  void initState() {
    super.initState();
    tanggalCtrl = TextEditingController(
      text: DatabaseHelper.idDate(DatabaseHelper.toDbDate(DateTime.now())),
    );
    tglUkur = DatabaseHelper.toDbDate(DateTime.now());
    tbadanCtrl = TextEditingController();
    bbadanCtrl = TextEditingController();
  }

  void _simpan() async {
    // ✅ validasi form
    if (!_formKey.currentState!.validate()) return;

    final db = await DatabaseHelper().db;
    final data = {
      "nik": widget.nik,
      "tanggal_ukur": tglUkur,
      "tbadan": double.tryParse(tbadanCtrl.text),
      "bbadan": double.tryParse(bbadanCtrl.text),
    };

    await db.insert("gizi", data);

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.nama} (Tambah)"),
        automaticallyImplyLeading: false,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: tanggalCtrl,
              decoration: const InputDecoration(
                labelText: "Tanggal Pengukuran",
                suffixIcon: Icon(Icons.calendar_today),
              ),
              readOnly: true,
              validator: (v) => v == null || v.isEmpty ? "Wajib diisi" : null,
              onTap: () async {
                final pickedDate = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(1900), // batas bawah
                  lastDate: DateTime(2100), // batas atas
                );

                if (pickedDate != null) {
                  // Format pakai helper kita
                  final formatted = DatabaseHelper.toDbDate(pickedDate);
                  setState(() {
                    tglUkur = formatted;
                    tanggalCtrl.text = DatabaseHelper.idDate(formatted);
                  });
                }
              },
            ),

            TextFormField(
              controller: tbadanCtrl,
              decoration: const InputDecoration(
                labelText: "Tinggi Badan (cm) *",
              ),
              readOnly: true,
              validator: (v) => v == null || v.isEmpty ? "Wajib diisi" : null,
              onTap: () async {
                final textController = TextEditingController(
                  text: tbadanCtrl.text,
                );

                final result = await showDialog<String>(
                  context: context,
                  builder: (ctx) {
                    return AlertDialog(
                      title: const Text("Isi Tinggi Badan"),
                      content: TextField(
                        controller: textController,
                        decoration: const InputDecoration(
                          hintText: "Masukkan Tinggi Badan",
                        ),
                        keyboardType: TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: <TextInputFormatter>[
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                        ],
                        onChanged: (value) {
                          // Otomatis ganti koma dengan titik saat mengetik
                          final convertedValue = value.replaceAll(',', '.');
                          if (value != convertedValue) {
                            textController.value = textController.value
                                .copyWith(
                                  text: convertedValue,
                                  selection: TextSelection.collapsed(
                                    offset: convertedValue.length,
                                  ),
                                );
                          }
                        },
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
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
                    tbadanCtrl.text = result;
                  });
                }
              },
            ),

            TextFormField(
              controller: bbadanCtrl,
              decoration: const InputDecoration(
                labelText: "Berat Badan (kg) *",
              ),
              readOnly: true,
              validator: (v) => v == null || v.isEmpty ? "Wajib diisi" : null,
              onTap: () async {
                final textController = TextEditingController(
                  text: bbadanCtrl.text,
                );

                final result = await showDialog<String>(
                  context: context,
                  builder: (ctx) {
                    return AlertDialog(
                      title: const Text("Isi Berat Badan"),
                      content: TextField(
                        controller: textController,
                        decoration: const InputDecoration(
                          hintText: "Masukkan Berat Badan",
                        ),
                        keyboardType: TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: <TextInputFormatter>[
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                        ],
                        onChanged: (value) {
                          // Otomatis ganti koma dengan titik saat mengetik
                          final convertedValue = value.replaceAll(',', '.');
                          if (value != convertedValue) {
                            textController.value = textController.value
                                .copyWith(
                                  text: convertedValue,
                                  selection: TextSelection.collapsed(
                                    offset: convertedValue.length,
                                  ),
                                );
                          }
                        },
                        maxLines: 1,
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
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
                    bbadanCtrl.text = result;
                  });
                }
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _simpan, child: const Text("Simpan")),
          ],
        ),
      ),
    );
  }
}
