import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class HistoryView extends StatefulWidget {
  const HistoryView({super.key});

  @override
  State<HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends State<HistoryView> {
  List<dynamic> falHistory = [];
  bool isLoading = true;
  String errorMessage = "";

  @override
  void initState() {
    super.initState();
    fetchHistory();
  }

  Future<void> fetchHistory() async {
    try {
      var uri = Uri.parse("http://10.0.2.2:8000/history");
      // Android Emulator: 10.0.2.2
      // iOS Simulator: 127.0.0.1
      // Fiziksel cihaz: Bilgisayar IP'si

      var response = await http.get(uri);

      if (response.statusCode == 200) {
        setState(() {
          falHistory = jsonDecode(response.body);
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = "Sunucu hatası: ${response.statusCode}";
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = "Bağlantı hatası: $e";
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Geçmiş Fallar"),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
      ),
      body:
          isLoading
              ? const Center(child: CircularProgressIndicator())
              : errorMessage.isNotEmpty
              ? Center(child: Text(errorMessage))
              : falHistory.isEmpty
              ? const Center(child: Text("Henüz fal geçmişi yok."))
              : ListView.builder(
                itemCount: falHistory.length,
                itemBuilder: (context, index) {
                  final fal = falHistory[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: ListTile(
                      leading: Icon(Icons.coffee, color: Colors.brown.shade400),
                      title: Text(fal["fal"]),
                      subtitle: Text(
                        "${fal["category"]} • ${fal["timestamp"]}",
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () async {
                          final id = fal["id"];
                          final uri = Uri.parse(
                            "http://10.0.2.2:8000/history/$id",
                          ); // cihazına göre URL

                          final response = await http.delete(uri);

                          if (response.statusCode == 200) {
                            setState(() {
                              falHistory.removeAt(index); // Listeden kaldır
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Fal silindi.")),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  "Silme hatası: ${response.statusCode}",
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    ),
                  );
                },
              ),
    );
  }
}
