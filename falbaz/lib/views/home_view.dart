import 'package:falbaz/views/history_view.dart';
import 'package:falbaz/views/upload_photo_view.dart';
import 'package:flutter/material.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Falbaz Ana Sayfa'),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton.icon(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const UploadPhotoView()),
            );
          },
          label: const Text('Fal Gönder'),
          icon: const Icon(Icons.add_a_photo),
        ),
        ElevatedButton.icon(onPressed: ()=>{
          Navigator.push(context,MaterialPageRoute(builder: (_) => const HistoryView()) )
        }, label: const Text("Geçmiş Fallar"),
        icon: const Icon(Icons.history),)
          ],
        )
        
      ),
    );
  }
}
