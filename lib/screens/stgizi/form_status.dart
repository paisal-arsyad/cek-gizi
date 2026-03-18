import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:bmi/screens/stgizi/hasil_status.dart';
import 'dart:async';

import '../../helper/db_helper.dart';
import '../../helper/fontscale.dart';

class formStatus extends StatefulWidget {
  const formStatus({Key? key}) : super(key: key);

  @override
  _formStatusState createState() => _formStatusState();
}

class _formStatusState extends State<formStatus> {
  final TextEditingController sexController = TextEditingController();
  final TextEditingController heightController = TextEditingController();
  final TextEditingController weightController = TextEditingController();
  final TextEditingController lahirController = TextEditingController();

  String jeniskelaminString = "";
  bool _messageVisible = false;

  int? versibaru;
  int versiini = 2; // selalu ganti setiap update

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  void dispose() {
    // Clean up the controller when the widget is disposed.
    sexController.dispose();
    heightController.dispose();
    weightController.dispose();
    lahirController.dispose();
    super.dispose();
  }

  void _sexChoice() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        String jeniskelamin = '';
        return StatefulBuilder(
          builder: (context, setState) {
            // return object of type Dialog
            return AlertDialog(
              title: const Text('Jenis Kelamin', textAlign: TextAlign.center),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            jeniskelamin = "1";
                          });
                          Navigator.of(context).pop(jeniskelamin);
                        },
                        child: Column(
                          children: [
                            Container(
                              width: 80.0,
                              height: 80.0,
                              decoration: BoxDecoration(
                                color:
                                    jeniskelamin == '1'
                                        ? Colors.blue
                                        : Color(0xFFC8C8C8),
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child: Icon(FontAwesomeIcons.mars),
                              ),
                            ),
                            SizedBox(height: 3,),
                            FittedBox(child: Text("Laki-laki")),
                          ],
                        ),
                      ),
                      const SizedBox(width: 20.0),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            jeniskelamin = "2";
                          });
                          Navigator.of(context).pop(jeniskelamin);
                        },
                        child: Column(
                          children: [
                            Container(
                              width: 80.0,
                              height: 80.0,
                              decoration: BoxDecoration(
                                color:
                                    jeniskelamin == '2'
                                        ? Colors.pink.shade300
                                        : Color(0xFFC8C8C8),
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child: Icon(FontAwesomeIcons.venus),
                              ),
                            ),
                            SizedBox(height: 3,),
                            FittedBox(child: Text("Perempuan")),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15.0),
                ],
              ),
            );
          },
        );
      },
    ).then((val) {
      setState(() {
        jeniskelaminString = val;
      });
    });
  }

  void _telentang() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Perhatian ...', textAlign: TextAlign.center),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                "Anak masih berusia 2 tahun atau kurang, ukur tinggi badan dalam keadaan telentang",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: fontScale(context, 18)),
              ),
              const SizedBox(height: 15.0),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: const Text("OK"),
              ),
            ],
          ),
        );
      },
    );
  }

  // MEMANGGIL KALENDER
  // Future<void> _selectDate1() async {
  //   DateTime? picked1 = await showDatePicker(
  //     context: context,
  //     initialDate: DateTime.now(),
  //     firstDate: DateTime(1935),
  //     lastDate: DateTime(2030),
  //   );
  //   if (picked1 != null) {
  //     setState(() {
  //       tanggalController.text = formatTanggal!.format(picked1);
  //     });
  //   }
  // }

  String tinggiBadan = "Tinggi Badan (cm)";
  String lahir = "";
  Future<void> _selectDate1() async {
    DateTime? picked1 = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1935),
      lastDate: DateTime(2030),
    );

    if (picked1 != null) {
      setState(() {
        lahir = DatabaseHelper.toDbDate(picked1);
        lahirController.text = DatabaseHelper.idDate(lahir);

        DateTime today = DateTime.now();
        int selisihHari = today.difference(picked1).inDays;
        int usiaBulanTotal = (selisihHari / 30.4375).floor();

        if (usiaBulanTotal <= 24) {
          _telentang();
          tinggiBadan = "Panjang Badan (cm)";
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (jeniskelaminString == '1') {
      sexController.text = 'Laki-laki';
    } else if (jeniskelaminString == '2') {
      sexController.text = 'Perempuan';
    } else {
      sexController.text = '';
    }
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Container(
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(
            top: 130,
            bottom: 180,
            right: 20,
            left: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.max,
            children: <Widget>[
              // const SizedBox(height: 150.0),
              Text(
                "Cek Status Gizi",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: fontScale(context, 27),
                  fontWeight: FontWeight.bold,
                ),
              ),

              Text(
                "= Semua Umur =",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: fontScale(context, 23),
                  fontWeight: FontWeight.normal,
                ),
              ),

              const SizedBox(height: 20.0),
              InkWell(
                onTap: () {
                  _sexChoice();
                },
                child: IgnorePointer(
                  child: TextField(
                    controller: sexController,
                    keyboardType: TextInputType.number,
                    style: TextStyle(color: Colors.white54, fontSize: fontScale(context, 22)),
                    decoration: InputDecoration(
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: Colors.white24,
                          width: 2.0,
                        ),
                      ),
                      labelText: 'Jenis Kelamin', //"Gender",
                      labelStyle: TextStyle(color: Colors.white, fontSize: fontScale(context, 22)),
                      icon: Icon(FontAwesomeIcons.person, color: Colors.white),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 15.0),
              InkWell(
                onTap: () {
                  _selectDate1();
                },
                child: IgnorePointer(
                  child: TextField(
                    controller: lahirController,
                    keyboardType: TextInputType.number,
                    style: TextStyle(color: Colors.white54, fontSize: fontScale(context, 22)),
                    decoration: InputDecoration(
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: Colors.white24,
                          width: 2.0,
                        ),
                      ),
                      labelText: 'Tanggal Lahir', //"Gender",
                      labelStyle: TextStyle(color: Colors.white, fontSize: fontScale(context, 22)),
                      icon: Icon(
                        FontAwesomeIcons.calendar,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 15.0),

              InkWell(
                onTap: () async {
                  final textController = TextEditingController(
                    text: heightController.text,
                  );

                  final result = await showDialog<String>(
                    context: context,
                    builder: (ctx) {
                      return AlertDialog(
                        title: Text(tinggiBadan),
                        content: TextField(
                          controller: textController,
                          textCapitalization: TextCapitalization.characters,
                          decoration: InputDecoration(
                            hintText: "Isi $tinggiBadan",
                          ),
                          keyboardType: TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: <TextInputFormatter>[
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9.,]'),
                            ),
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
                            onPressed: () {
                              // Konversi final sebelum menyimpan
                              final convertedText = textController.text
                                  .replaceAll(',', '.');
                              Navigator.pop(ctx, convertedText);
                            },
                            child: const Text("OK"),
                          ),
                        ],
                      );
                    },
                  );

                  if (result != null && result.isNotEmpty) {
                    setState(() {
                      heightController.text = result;
                    });
                  }
                },
                child: IgnorePointer(
                  child: TextFormField(
                    controller: heightController,
                    style: TextStyle(color: Colors.white54, fontSize: fontScale(context, 22)),
                    decoration: InputDecoration(
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: Colors.white24,
                          width: 2.0,
                        ),
                      ),
                      labelText: tinggiBadan,
                      labelStyle: TextStyle(color: Colors.white, fontSize: fontScale(context, 22)),
                      icon: Icon(
                        FontAwesomeIcons.chartColumn,
                        color: Colors.white,
                      ),
                    ),
                    readOnly: true,
                    validator:
                        (val) =>
                            val == null || val.isEmpty ? "Wajib diisi" : null,
                  ),
                ),
              ),

              const SizedBox(height: 15.0),

              InkWell(
                onTap: () async {
                  final textController = TextEditingController(
                    text: weightController.text,
                  );

                  final result = await showDialog<String>(
                    context: context,
                    builder: (ctx) {
                      return AlertDialog(
                        title: const Text("Berat Badan (kg)"),
                        content: TextField(
                          controller: textController,
                          textCapitalization: TextCapitalization.characters,
                          decoration: const InputDecoration(
                            hintText: "Isi Berat Badan (kg)",
                          ),
                          keyboardType: TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: <TextInputFormatter>[
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9.,]'),
                            ),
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
                            onPressed: () {
                              // Konversi final sebelum menyimpan
                              final convertedText = textController.text
                                  .replaceAll(',', '.');
                              Navigator.pop(ctx, convertedText);
                            },
                            child: const Text("OK"),
                          ),
                        ],
                      );
                    },
                  );

                  if (result != null && result.isNotEmpty) {
                    setState(() {
                      weightController.text = result;
                    });
                  }
                },
                child: IgnorePointer(
                  child: TextFormField(
                    controller: weightController,
                    style: TextStyle(color: Colors.white54, fontSize: fontScale(context, 22)),
                    decoration: InputDecoration(
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: Colors.white24,
                          width: 2.0,
                        ),
                      ),
                      labelText: 'Berat Badan (kg)', //"Height (cm)",
                      labelStyle: TextStyle(color: Colors.white, fontSize: fontScale(context, 22)),
                      icon: Icon(
                        FontAwesomeIcons.weightScale,
                        color: Colors.white,
                      ),
                    ),
                    readOnly: true,
                    validator:
                        (val) =>
                            val == null || val.isEmpty ? "Wajib diisi" : null,
                  ),
                ),
              ),

              const SizedBox(height: 15.0),
              // Calculate Button
              FractionallySizedBox(
                widthFactor: 0.4,
                child: GestureDetector(
                  onTap: () {
                    if (heightController.text != '' &&
                        weightController.text != '' &&
                        jeniskelaminString != '' &&
                        lahirController.text != '') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => hasilStatus(
                                jenkel: jeniskelaminString,
                                lahir: lahir,
                                tbadan: heightController.text,
                                bbadan: weightController.text,
                              ),
                        ),
                      );
                    } else {
                      showMessage();
                    }
                  },
                  child: Container(
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.amber,
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    child: Center(
                      child: Text(
                        "C E K", //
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
              const SizedBox(height: 16.0),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30.0),
                child: AnimatedOpacity(
                  opacity: _messageVisible ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 300),
                  child: Center(
                    child: Text(
                      "Silakan cek kelengkapan data yang Anda masukkan", //"Silakan cek kelengkapan data yang Anda masukkan",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: fontScale(context, 18.0), color: Colors.white),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Displays a message and schedule a hide after a while...
  void showMessage() {
    setState(() => _messageVisible = !_messageVisible);

    // Begin the countdown to hide the message...
    Timer(const Duration(seconds: 4), () {
      setState(() => _messageVisible = !_messageVisible);
    });
  }
}
