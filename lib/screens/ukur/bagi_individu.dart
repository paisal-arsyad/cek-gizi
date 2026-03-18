import 'package:flutter/material.dart';
import 'package:open_file/open_file.dart';
import 'package:share_plus/share_plus.dart';

class BagiIndividu extends StatelessWidget {
  final String filePath;
  const BagiIndividu({super.key, required this.filePath});

  @override
  Widget build(BuildContext context) {
    final fileName = filePath.split("/").last;

    return Scaffold(
      appBar: AppBar(title: const Text("Bagi File")),
      body: Center(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "File berhasil disimpan:",
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            Text(fileName, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 30),

            // Tombol buka file
            ElevatedButton.icon(
              onPressed: () {
                OpenFile.open(filePath);
              },
              icon: const Icon(Icons.folder_open),
              label: const Text("Buka File"),
            ),
            const SizedBox(height: 15),

            // Tombol share file
            ElevatedButton.icon(
              onPressed: () {
                Share.shareXFiles([
                  XFile(filePath),
                ], text: "Data Status Gizi");
              },
              icon: const Icon(Icons.share),
              label: const Text("Bagikan File"),
            ),
          ],
        ),
      ),
    );
  }
}
