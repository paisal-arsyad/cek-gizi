import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';

import '../helper/fontscale.dart';

class BANTUAN extends StatefulWidget {
  BANTUAN({super.key});

  @override
  State<BANTUAN> createState() => _BANTUANState();
}

class _BANTUANState extends State<BANTUAN> {
  SharedPreferences? prefs;
  var _isLoading = true;
  var posts;

  String tempDir = "";

  @override
  void initState() {
    super.initState();
    _fetchData();
    _getTempDir();
  }

  _getTempDir() async {
    tempDir = (await getTemporaryDirectory()).path;
  }

  _kedokterbagus(url) async {
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'Could not launch $url';
    }
  }

  //Function to fetch data from SP
  _fetchData() async {
    prefs = await SharedPreferences.getInstance();
    String artikelSP = prefs!.getString('BANTUANDB') ?? "";
    // mengembalikan ke MAP lalu parser menurut item
    final Map artikel = json.decode(artikelSP);
    var post = artikel['feed']['entry'];
    setState(() {
      _isLoading = false;
      posts = post;
    });
    //  }
  }

  _simpanGambar(String imgUrl) async {
    print(imgUrl);
    var namafile = imgUrl.split('/').last;
    // print(namafile);

    final http.Response responseData = await http.get(Uri.parse(imgUrl));
    var uint8list = responseData.bodyBytes;
    var buffer = uint8list.buffer;
    ByteData byteData = ByteData.view(buffer);
    final image = File('${(await getTemporaryDirectory()).path}/$namafile');
    print('file image');
    print(image);
    await image.writeAsBytes(
      byteData.buffer.asUint8List(
        byteData.offsetInBytes,
        byteData.lengthInBytes,
      ),
    );
    print("berhasil simpan");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            margin: const EdgeInsets.only(
              top: 70,
              bottom: 3,
              left: 15,
              right: 15,
            ),
            child:
                _isLoading
                    ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: <Widget>[
                          CircularProgressIndicator(),
                          SizedBox(height: 7.0),
                          Text("Periksa Koneksi Internet Anda"),
                        ],
                      ),
                    )
                    : CustomScrollView(
                      slivers: <Widget>[
                        SliverList(
                          delegate: SliverChildBuilderDelegate((
                            BuildContext context,
                            int i,
                          ) {
                            final Post = posts[i];
                            final title = Post['title']['\$t'];
                            List<dynamic> isientry = Post['link'];
                            int jumlahitem = isientry.length - 1;
                            final gatau = Post['link'][jumlahitem];
                            final urlart = gatau['href'];
                            String urlGambar = Post['media\$thumbnail']['url'];
                            List<String> parts = urlGambar.split('/');
                            int secondLastSlash = parts.length - 2;
                            if (secondLastSlash >= 0 &&
                                secondLastSlash < parts.length) {
                              parts[secondLastSlash] = "s400";
                            }
                            String imageUrl = parts.join('/');
                            String namaGambar = imageUrl.split('/').last;
                            var namafile = "$tempDir/$namaGambar";
                            _simpanGambar(imageUrl);

                            return GestureDetector(
                              onTap: () {
                                _kedokterbagus(urlart);
                              },
                              child: Card(
                                elevation: 5.0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5.0),
                                ),
                                margin: const EdgeInsets.symmetric(
                                  vertical: 5.0,
                                  horizontal: 5.0,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.fromLTRB(
                                    16.0,
                                    10.0,
                                    16.0,
                                    12.0,
                                  ),
                                  child: Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceAround,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: <Widget>[
                                      const SizedBox(height: 3),
                                      Stack(
                                        children: [
                                          AspectRatio(
                                            aspectRatio: 1.0,
                                            child: Container(
                                              width: double.infinity,
                                              child: FadeInImage.assetNetwork(
                                                placeholder:
                                                    'images/loading.png',
                                                image: imageUrl,
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                          ),
                                          Positioned.fill(
                                            child: Align(
                                              alignment: Alignment.bottomCenter,
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 16,
                                                      vertical: 8,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: Colors.black
                                                      .withOpacity(0.5),
                                                  borderRadius:
                                                      BorderRadius.circular(0),
                                                ),
                                                child: Text(
                                                  title,
                                                  style: TextStyle(
                                                    fontSize: fontScale(context, 24),
                                                    fontWeight:
                                                        FontWeight.normal,
                                                    color: Colors.white,
                                                  ),
                                                  textAlign: TextAlign.center,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Container(
                                              height: 40,
                                              decoration: BoxDecoration(
                                                border: Border.all(
                                                  color: Colors.grey.shade300,
                                                  width: 2.0,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(5.0),
                                                color: Colors.transparent,
                                              ),
                                              child: Padding(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 10.0,
                                                ),
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.center,
                                                  children: <Widget>[
                                                    Text(
                                                      "LANJUT BACA",
                                                      style: TextStyle(
                                                        color: Colors.orange,
                                                        fontSize: fontScale(context, 16),
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                    Icon(
                                                      Icons.arrow_forward_ios,
                                                      size: 20.0,
                                                      color: Colors.red,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),

                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }, childCount: posts != null ? posts.length : 0),
                        ),
                        SliverList(
                          delegate: SliverChildListDelegate([
                            const SizedBox(height: 20.0),
                          ]),
                        ),
                      ],
                    ),
          ),
        ],
      ),
    );
  }
}
