import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'fal_result_view.dart';

class UploadPhotoView extends StatefulWidget {
  const UploadPhotoView({super.key});

  @override
  State<UploadPhotoView> createState() => _UploadPhotoViewState();
}

class _UploadPhotoViewState extends State<UploadPhotoView> {
  File? selectedImage;
  String? selectedCategory;



  final List<Map<String, dynamic>> categories = [
    {"label": "Aşk"},
    {"label": "Para"},
    {"label": "İş"},
    {"label": "Sağlık"},
    {"label": "Aile"},
    {"label": "Sürpriz"},
  ];

  Future<void> pickImage() async {
    final picker = ImagePicker();

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder:
          (context) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.photo_library),
                  title: const Text("Galeriden Seç"),
                  onTap: () => Navigator.pop(context, ImageSource.gallery),
                ),
                ListTile(
                  leading: const Icon(Icons.camera_alt),
                  title: const Text('Kamerayla Çek'),
                  onTap: () => Navigator.pop(context, ImageSource.camera),
                ),
              ],
            ),
          ),
    );
    if (source == null) return;

    final image = await picker.pickImage(
      source: source,
      imageQuality: 75,
      maxWidth: 1024,
      maxHeight: 1024,
    );
    if (image != null) {
      setState(() {
        selectedImage = File(image.path);
      });
    }
  }

void proceedToFal() async {
  if (selectedImage != null && selectedCategory != null) {
    try {
      final uri = Uri.parse("http://10.0.2.2:8000/get_fal"); // cihazına göre değiştir
      final normalizedCategory = selectedCategory!.trim().toLowerCase();

      final request = http.MultipartRequest('POST', uri)
        ..fields['category'] = normalizedCategory
        ..files.add(await http.MultipartFile.fromPath('image', selectedImage!.path));

      final resp = await request.send();

      if (resp.statusCode == 200) {
        final body = await resp.stream.bytesToString();
        final data = jsonDecode(body);

        // Ekranda güzel görünmesi için seçilen etiketi kullan (Aşk/Para vs.)
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FalResultView(
              category: selectedCategory!,     // <- burada orijinal label
              falText: data["fal"],
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Sunucu hatası: ${resp.statusCode}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Bağlantı hatası: $e")),
      );
    }
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Fotoğraf ve kategori seçin.")),
    );
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Fal Gönder"),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            selectedImage != null
                ? Image.file(selectedImage!, height: 200)
                : Container(
                  height: 200,
                  color: Colors.brown.shade100,
                  child: const Center(child: Text("Fincan fotoğrafı yok")),
                ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: pickImage,
              icon: const Icon(Icons.photo_camera),
              label: const Text("Fotoğraf Seç / Çek"),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  selectedImage = null;
                });
              },
              label: const Text("Fotoğrafı Kaldır"),
              icon: Icon(Icons.delete),
            ),

            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              children:
                  categories.map((cat) {
                    final label = cat["label"];
                    final isSelected = selectedCategory == label;
                    return ChoiceChip(
                      label: Text("$label"),
                      selected: isSelected,
                      onSelected: (_) {
                        setState(() => selectedCategory = label);
                      },
                      selectedColor: Colors.brown.shade200,
                    );
                  }).toList(),
            ),
            const Spacer(),
            ElevatedButton.icon(
              onPressed: proceedToFal,
              icon: const Icon(Icons.check),
              label: const Text("Falı Gönder"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.brown,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(50),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
