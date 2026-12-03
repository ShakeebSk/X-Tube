import 'package:flutter/material.dart';
// import 'package:frontend/services/video_service.dart';
import 'package:frontend/services/media_service.dart';

class UserPage extends StatelessWidget {
  const UserPage({super.key});

  @override
  Widget build(BuildContext context) {
    final videosFuture = MediaService().getUserVideos();

    return Scaffold(
      backgroundColor: Colors.black,
      body: FutureBuilder(
        future: videosFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString(), style: const TextStyle(color: Colors.white)));
          }
          final videos = snapshot.data ?? [];
          if (videos.isEmpty) {
            return const Center(child: Text('No videos uploaded yet', style: TextStyle(color: Colors.white70)));
          }
          return ListView.builder(
            itemCount: videos.length,
            itemBuilder: (context, index) {
              final video = videos[index];
              return ListTile(
                leading: const Icon(Icons.video_library, color: Colors.white),
                title: Text(video['title'], style: const TextStyle(color: Colors.white)),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                  onPressed: () => MediaService().deleteVideo(video['id']),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
