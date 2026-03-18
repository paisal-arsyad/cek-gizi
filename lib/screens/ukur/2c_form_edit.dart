import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../helper/db_helper.dart';

class FormEdit extends StatefulWidget {
  final int id;
  final String nama;

  const FormEdit({super.key, required this.id, required this.nama});

  @override
  _FormEditState createState() => _FormEditState();
}

class _FormEditState extends State<FormEdit> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController tanggalCtrl, tbadanCtrl, bbadanCtrl;

  bool loading = true;

  @override
  void initState() {
    super.initState();

    tanggalCtrl = TextEditingController();
    tbadanCtrl = TextEditingController();
    bbadanCtrl = TextEditingController();

    _loadData();
  }

  String tglUkur = "";

  /// 🔹 Ambil data berdasarkan ID
  Future<void> _loadData() async {
    final db = await DatabaseHelper().db;

    final res = await db.query("gizi", where: "id = ?", whereArgs: [widget.id]);

    if (res.isNotEmpty) {
      final row = res.first;

      tglUkur = row['tanggal_ukur'].toString();
      tanggalCtrl.text = DatabaseHelper.idDate(row['tanggal_ukur'].toString());
      tbadanCtrl.text = row['tbadan'].toString();
      bbadanCtrl.text = row['bbadan'].toString();
    }

    setState(() => loading = false);
  }

  /// 🔹 Simpan perubahan
  void _simpanPerubahan() async {
    if (!_formKey.currentState!.validate()) return;

    final db = await DatabaseHelper().db;

    await db.update(
      "gizi",
      {
        "tanggal_ukur": tglUkur,
        "tbadan": double.tryParse(tbadanCtrl.text),
        "bbadan": double.tryParse(bbadanCtrl.text),
      },
      where: "id = ?",
      whereArgs: [widget.id],
    );

    Navigator.pop(context, true); // kembali sambil memberi tanda sukses
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.nama} (Edit)"),
        automaticallyImplyLeading: false,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ---------------------------
            // TANGGAL
            // ---------------------------
            TextFormField(
              controller: tanggalCtrl,
              decoration: const InputDecoration(
                labelText: "Tanggal Pengukuran",
                suffixIcon: Icon(Icons.calendar_today),
              ),
              readOnly: true,
              validator: (v) => v == null || v.isEmpty ? "Wajib diisi" : null,
              onTap: () async {
                final initialDate =
                    DatabaseHelper.fromDbDate(tanggalCtrl.text) ??
                    DateTime.now();

                final pickedDate = await showDatePicker(
                  context: context,
                  initialDate: initialDate,
                  firstDate: DateTime(1900),
                  lastDate: DateTime(2100),
                );

                if (pickedDate != null) {
                  final formatted = DatabaseHelper.toDbDate(pickedDate);
                  setState(() {
                    tglUkur = formatted;
                    tanggalCtrl.text = DatabaseHelper.idDate(formatted);
                  });
                }
              },
            ),

            // ---------------------------
            // TINGGI BADAN
            // ---------------------------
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
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                        ],
                        onChanged: (value) {
                          final converted = value.replaceAll(',', '.');
                          if (converted != value) {
                            textController.value = textController.value
                                .copyWith(
                                  text: converted,
                                  selection: TextSelection.collapsed(
                                    offset: converted.length,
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
                  setState(() => tbadanCtrl.text = result);
                }
              },
            ),

            // ---------------------------
            // BERAT BADAN
            // ---------------------------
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
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                        ],
                        onChanged: (value) {
                          final converted = value.replaceAll(',', '.');
                          if (converted != value) {
                            textController.value = textController.value
                                .copyWith(
                                  text: converted,
                                  selection: TextSelection.collapsed(
                                    offset: converted.length,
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
                  setState(() => bbadanCtrl.text = result);
                }
              },
            ),

            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _simpanPerubahan,
              child: const Text("Simpan Perubahan"),
            ),
          ],
        ),
      ),
    );
  }
}
