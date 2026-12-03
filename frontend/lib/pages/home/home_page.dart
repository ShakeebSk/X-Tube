// import 'package:flutter/material.dart';
// import 'package:frontend/pages/home/upload_page.dart';
// import 'package:frontend/pages/home/video_player_page.dart';
// import 'package:frontend/services/video_service.dart';

// class HomePage extends StatefulWidget {
//   const HomePage({super.key});

//   @override
//   State<HomePage> createState() => _HomePageState();
// }

// class _HomePageState extends State<HomePage> {
//   // final VideoService videoService = VideoService();
//   final videosFuture = VideoService().getVideos();
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Video Stream'),
//         actions: [
//           IconButton(
//             onPressed: () {
//               Navigator.push(context, UploadPage.route());
//             },
//             icon: Icon(Icons.add),
//           ),
//         ],
//       ),
//       body: FutureBuilder(
//         future: videosFuture,
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return Center(child: CircularProgressIndicator.adaptive());
//           }
//           if (snapshot.hasError) {
//             return Center(child: Text(snapshot.error.toString()));
//           }
//           final videos = snapshot.data!;
// // https://shakeebshaikh-video-thumbnails.s3.ap-south-1.amazonaws.com/thumbnails/91a3fdba-20f1-7081-bbbc-1ba4fd40062f/1371e3c5-9cff-4ad6-8a77-3cf28b5b5226
//           return ListView.builder(
//             itemCount: videos.length,
//             itemBuilder: (context, index) {
//               final video = videos[index];
//               final thumbnail =
//                   "https://shakeebshaikh-video-thumbnails.s3.ap-south-1.amazonaws.com/${video['video_s3_key'].replaceAll('.mp4', "").replaceAll("videos/", "thumbnails/")}";

//               return GestureDetector(
//                 onTap: () {
//                   Navigator.push(context, VideoPlayerPage.route(video));
//                 },
//                 child: Padding(
//                   padding: const EdgeInsets.all(15.0),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       ClipRRect(
//                         borderRadius: BorderRadius.circular(15),
//                         child: AspectRatio(
//                           aspectRatio: 16 / 9,
//                           child: Image.network(
//                             thumbnail,
//                             fit: BoxFit.cover,
//                             headers: {'Content-Type': 'image/jpg'},
//                           ),
//                         ),
//                       ),
//                       Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 10),
//                         child: Text(
//                           video['title'],
//                           style: TextStyle(
//                             fontSize: 20,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:frontend/pages/home/upload_page.dart';
import 'package:frontend/pages/home/video_player_page.dart';
import 'package:frontend/pages/user/user_page.dart';
import 'package:frontend/pages/settings/settings_page.dart';
import 'package:frontend/services/video_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final videosFuture = VideoService().getVideos();
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [_buildHome(), const UserPage(), const SettingsPage()];

    return Scaffold(
      appBar: AppBar(
        title: const Text('X-Tube'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => Navigator.push(context, UploadPage.route()),
          ),
        ],
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        backgroundColor: Colors.black,
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.white,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'User'),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  Widget _buildHome() {
    return FutureBuilder(
      future: videosFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator.adaptive());
        }
        if (snapshot.hasError) {
          return Center(child: Text(snapshot.error.toString()));
        }
        final videos = snapshot.data!;
        return ListView.builder(
          itemCount: videos.length,
          itemBuilder: (context, index) {
            final video = videos[index];
            final thumbnail =
                "https://shakeebshaikh-video-thumbnails.s3.ap-south-1.amazonaws.com/${video['video_s3_key'].replaceAll('.mp4', "").replaceAll("videos/", "thumbnails/")}";
            return GestureDetector(
              onTap: () =>
                  Navigator.push(context, VideoPlayerPage.route(video)),
              child: Padding(
                padding: const EdgeInsets.all(15.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
                        child: Image.network(thumbnail, fit: BoxFit.cover),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        video['title'],
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
