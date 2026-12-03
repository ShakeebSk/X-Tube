// import 'package:better_player/better_player.dart';
// import 'package:flutter/material.dart';

// class VideoPlayerPage extends StatefulWidget {
//   static route(Map<String, dynamic> video) =>
//       MaterialPageRoute(builder: (context) => VideoPlayerPage(video: video));
//   final Map<String, dynamic> video;
//   const VideoPlayerPage({super.key, required this.video});

//   @override
//   State<VideoPlayerPage> createState() => _VideoPlayerPageState();
// }

// class _VideoPlayerPageState extends State<VideoPlayerPage> {
//   late BetterPlayerController betterPlayerController;

//   @override
//   void initState() {
//     super.initState();
//     betterPlayerController = BetterPlayerController(
//       BetterPlayerConfiguration(
//         aspectRatio: 16 / 9,
//         fit: BoxFit.contain,
//         autoPlay: true,
//         controlsConfiguration: BetterPlayerControlsConfiguration(
//           enableFullscreen: true,
//           enablePlayPause: true,
//           enableProgressBar: true,
//           enablePlaybackSpeed: true,
//           enableQualities: true,
//         ),
//       ),
//       betterPlayerDataSource: BetterPlayerDataSource.network(
//         "https://d3dx0pnn9nn9gq.cloudfront.net/${widget.video['video_s3_key']}/manifest.mpd",
//         videoFormat: BetterPlayerVideoFormat.dash,
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     betterPlayerController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           BetterPlayer(controller: betterPlayerController),
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 10),
//             child: Text(
//               widget.video['title'],
//               style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.all(10.0),
//             child: Text(widget.video['description']),
//           ),
//         ],
//       ),
//     );
//   }
// }


import 'package:better_player/better_player.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart'; // for sharing
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import 'dart:io';

class VideoPlayerPage extends StatefulWidget {
  static route(Map<String, dynamic> video) =>
      MaterialPageRoute(builder: (context) => VideoPlayerPage(video: video));

  final Map<String, dynamic> video;
  const VideoPlayerPage({super.key, required this.video});

  @override
  State<VideoPlayerPage> createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends State<VideoPlayerPage> {
  late BetterPlayerController betterPlayerController;
  bool isLiked = false;
  bool isDisliked = false;
  bool isSubscribed = false;
  bool isDownloading = false;

  List<Map<String, String>> comments = [
    {"name": "User123", "comment": "Great video! 🔥"},
    {"name": "Eren", "comment": "Loved the editing 👏"},
  ];

  TextEditingController commentController = TextEditingController();

  List<Map<String, dynamic>> relatedVideos = [
    {"title": "Related Video 1", "thumbnail": "https://via.placeholder.com/150"},
    {"title": "Related Video 2", "thumbnail": "https://via.placeholder.com/150"},
    {"title": "Related Video 3", "thumbnail": "https://via.placeholder.com/150"},
  ];

  @override
  void initState() {
    super.initState();
    betterPlayerController = BetterPlayerController(
      BetterPlayerConfiguration(
        aspectRatio: 16 / 9,
        fit: BoxFit.contain,
        autoPlay: true,
        controlsConfiguration: const BetterPlayerControlsConfiguration(
          enableFullscreen: true,
          enablePlayPause: true,
          enableProgressBar: true,
          enablePlaybackSpeed: true,
          enableQualities: true,
        ),
      ),
      betterPlayerDataSource: BetterPlayerDataSource.network(
        "https://d3dx0pnn9nn9gq.cloudfront.net/${widget.video['video_s3_key']}/manifest.mpd",
        videoFormat: BetterPlayerVideoFormat.dash,
      ),
    );
  }

  @override
  void dispose() {
    betterPlayerController.dispose();
    commentController.dispose();
    super.dispose();
  }

  Future<void> _shareVideo() async {
    final url =
        "https://d3dx0pnn9nn9gq.cloudfront.net/${widget.video['video_s3_key']}/manifest.mpd";
    await Share.share("Check out this video: $url");
  }

  Future<void> _downloadVideo() async {
    setState(() => isDownloading = true);

    try {
      final url =
          "https://d3dx0pnn9nn9gq.cloudfront.net/${widget.video['video_s3_key']}/manifest.mpd";
      final res = await http.get(Uri.parse(url));

      if (res.statusCode == 200) {
        final dir = await getApplicationDocumentsDirectory();
        final file = File("${dir.path}/${widget.video['title']}.mpd");
        await file.writeAsBytes(res.bodyBytes);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Video downloaded successfully!")),
        );
      } else {
        throw Exception("Failed to download video");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Download failed: $e")),
      );
    } finally {
      setState(() => isDownloading = false);
    }
  }

  void _toggleLike() {
    setState(() {
      isLiked = !isLiked;
      if (isLiked) isDisliked = false;
    });
  }

  void _toggleDislike() {
    setState(() {
      isDisliked = !isDisliked;
      if (isDisliked) isLiked = false;
    });
  }

  void _toggleSubscribe() {
    setState(() => isSubscribed = !isSubscribed);
  }

  void _addComment() {
    if (commentController.text.trim().isEmpty) return;
    setState(() {
      comments.insert(0, {
        "name": "You",
        "comment": commentController.text.trim(),
      });
      commentController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final videoTitle = widget.video['title'] ?? "Untitled Video";
    final videoDesc = widget.video['description'] ?? "";

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Video Stream"),
        backgroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BetterPlayer(controller: betterPlayerController),

            // ---------- Video Info ----------
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Text(
                videoTitle,
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                videoDesc,
                style: const TextStyle(color: Colors.white70),
              ),
            ),
            const Divider(color: Colors.white24),

            // ---------- Like/Subscribe/Share Row ----------
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildActionButton(
                    icon: Icons.thumb_up,
                    label: "Like",
                    color: isLiked ? Colors.blue : Colors.white,
                    onTap: _toggleLike,
                  ),
                  _buildActionButton(
                    icon: Icons.thumb_down,
                    label: "Dislike",
                    color: isDisliked ? Colors.red : Colors.white,
                    onTap: _toggleDislike,
                  ),
                  _buildActionButton(
                    icon: Icons.share,
                    label: "Share",
                    onTap: _shareVideo,
                  ),
                  _buildActionButton(
                    icon: Icons.download,
                    label: isDownloading ? "..." : "Download",
                    onTap: isDownloading ? null : _downloadVideo,
                  ),
                ],
              ),
            ),

            const Divider(color: Colors.white24),

            // ---------- Subscribe ----------
            Center(
              child: ElevatedButton.icon(
                onPressed: _toggleSubscribe,
                icon: Icon(
                  isSubscribed ? Icons.notifications_active : Icons.add_alert,
                ),
                label: Text(isSubscribed ? "Subscribed" : "Subscribe"),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      isSubscribed ? Colors.grey[800] : Colors.redAccent,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ),

            const Divider(color: Colors.white24),

            // ---------- Comments ----------
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Text("Comments",
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: commentController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: "Add a comment...",
                        hintStyle: const TextStyle(color: Colors.grey),
                        filled: true,
                        fillColor: Colors.grey[900],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _addComment,
                    icon: const Icon(Icons.send, color: Colors.blueAccent),
                  ),
                ],
              ),
            ),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: comments.length,
              itemBuilder: (context, index) {
                final comment = comments[index];
                return ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.blueAccent,
                    child: Icon(Icons.person, color: Colors.white),
                  ),
                  title: Text(comment["name"]!,
                      style: const TextStyle(color: Colors.white)),
                  subtitle: Text(comment["comment"]!,
                      style: const TextStyle(color: Colors.white70)),
                );
              },
            ),

            const Divider(color: Colors.white24),

            // ---------- Related Videos ----------
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Text("Related Videos",
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
            ),
            relatedVideos.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text("No related videos available.",
                          style: TextStyle(color: Colors.white54)),
                    ),
                  )
                : SizedBox(
                    height: 160,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: relatedVideos.length,
                      itemBuilder: (context, index) {
                        final video = relatedVideos[index];
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  video["thumbnail"],
                                  width: 150,
                                  height: 90,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(video["title"],
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 14)),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    Color color = Colors.white,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }
}
