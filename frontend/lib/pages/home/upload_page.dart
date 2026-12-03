import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/cubits/upload_video/upload_video_cubit.dart';
import 'package:frontend/utils/utils.dart';

class UploadPage extends StatefulWidget {
  static route() => MaterialPageRoute(builder: (context) => UploadPage());
  const UploadPage({super.key});

  @override
  State<UploadPage> createState() => _UploadPageState();
}

class _UploadPageState extends State<UploadPage> {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  String visibility = 'PRIVATE';
  File? imageFile;
  File? videoFile;

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    titleController.dispose();
    descriptionController.dispose();
  }

  void selectImage() async {
    final _imageFile = await pickImage();

    setState(() {
      imageFile = _imageFile;
    });
  }

  void selectVideo() async {
    final _videoFile = await pickVideo();

    setState(() {
      videoFile = _videoFile;
    });
  }

  void uploadVideo() async {
    if (titleController.text.trim().isNotEmpty &&
        descriptionController.text.trim().isNotEmpty &&
        videoFile != null &&
        imageFile != null) {
      await context.read<UploadVideoCubit>().uploadVideo(
        videoFile: videoFile!,
        thumbnailFile: imageFile!,
        title: titleController.text.trim(),
        description: descriptionController.text.trim(),
        visibility: visibility,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Upload Page"),
        // actions:  [IconButton(onPressed: () {Navigator.push(context, UploadPage.route());}, icon: const Icon(Icons.add))],
      ),
      body: BlocConsumer<UploadVideoCubit, UploadVideoState>(
        listener: (context, state) {
          // TODO: implement listener
          if (state is UploadVideoSuccess) {
            showSnackBar("Video Uploaded Successfully", context);
            Navigator.pop(context);
          } else if (state is UploadVideoError) {
            showSnackBar(state.error, context);
          }
        },
        builder: (context, state) {
          if (state is UploadVideoLoading) {
            return Center(child: CircularProgressIndicator.adaptive());
          }
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: selectImage,
                    child: imageFile != null
                        ? Container(
                            height: 150,
                            width: double.infinity,
                            // decoration: BoxDecoration(),
                            child: Image.file(imageFile!, fit: BoxFit.cover),
                          )
                        : DottedBorder(
                            dashPattern: [10, 5],
                            color: Colors.white,
                            borderType: BorderType.RRect,
                            strokeCap: StrokeCap.round,
                            radius: Radius.circular(10),
                            child: SizedBox(
                              height: 150,
                              width: double.infinity,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.image_outlined, size: 40),
                                  Text(
                                    "Select the thumbnail for you videos",
                                    style: TextStyle(fontSize: 16),
                                  ),
                                ],
                              ),
                            ),
                          ),
                  ),
                  SizedBox(height: 15),
                  GestureDetector(
                    onTap: selectVideo,
                    child: videoFile != null
                        ? Text(videoFile!.path)
                        : DottedBorder(
                            dashPattern: [10, 5],
                            color: Colors.white,
                            borderType: BorderType.RRect,
                            strokeCap: StrokeCap.round,
                            radius: Radius.circular(10),
                            child: SizedBox(
                              height: 150,
                              width: double.infinity,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.video_file_outlined, size: 40),
                                  Text(
                                    "Select your videos files",
                                    style: TextStyle(fontSize: 16),
                                  ),
                                ],
                              ),
                            ),
                          ),
                  ),
                  SizedBox(height: 15),
                  TextField(
                    controller: titleController,
                    style: const TextStyle(color: Colors.white), // text color
                    decoration: InputDecoration(
                      hintText: 'Title',
                      hintStyle: const TextStyle(
                        color: Color.fromARGB(211, 255, 255, 255),
                      ), // hint color
                      filled: true,
                      fillColor: Colors.black, // background
                      enabledBorder: OutlineInputBorder(
                        borderSide: const BorderSide(
                          color: Colors.white,
                        ), // border when not focused
                        borderRadius: BorderRadius.circular(8),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: const BorderSide(
                          color: Colors.white,
                          width: 2,
                        ), // border when focused
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: descriptionController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Description',
                      hintStyle: const TextStyle(color: Colors.white70),
                      filled: true,
                      fillColor: Colors.black,
                      enabledBorder: OutlineInputBorder(
                        borderSide: const BorderSide(color: Colors.white),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: const BorderSide(
                          color: Colors.white,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    maxLines: null,
                  ),

                  SizedBox(height: 15),
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300, width: 3),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: DropdownButton(
                      value: visibility,
                      padding: EdgeInsets.all(15),
                      underline: SizedBox(),
                      items: ['PUBLIC', 'PRIVATE', 'UNLISTED']
                          .map(
                            (elem) => DropdownMenuItem(
                              value: elem,
                              child: Text(elem),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        setState(() {
                          visibility = val!;
                        });
                      },
                    ),
                  ),
                  SizedBox(height: 15),
                  ElevatedButton(
                    onPressed: uploadVideo,
                    child: Text(
                      'UPLOAD',
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// import 'dart:io';
// import 'package:dotted_border/dotted_border.dart';
// import 'package:flutter/material.dart';
// import 'package:frontend/utils/utils.dart';
// import 'package:video_player/video_player.dart'; // 👈 Add this for video preview

// class UploadPage extends StatefulWidget {
//   static route() => MaterialPageRoute(builder: (context) => const UploadPage());
//   const UploadPage({super.key});

//   @override
//   State<UploadPage> createState() => _UploadPageState();
// }

// class _UploadPageState extends State<UploadPage> {
//   final titleController = TextEditingController();
//   final descriptionController = TextEditingController();
//   String visibility = 'PRIVATE';
//   File? imageFile;
//   File? videoFile;
//   VideoPlayerController? _videoController; // 👈 added

//   @override
//   void dispose() {
//     titleController.dispose();
//     descriptionController.dispose();
//     _videoController?.dispose(); // 👈 dispose video controller
//     super.dispose();
//   }

//   void selectImage() async {
//     final _imageFile = await pickImage();
//     if (_imageFile != null) {
//       setState(() {
//         imageFile = _imageFile;
//       });
//     }
//   }

//   void selectVideo() async {
//     final _videoFile = await pickVideo();
//     if (_videoFile != null) {
//       setState(() {
//         videoFile = _videoFile;
//         _videoController = VideoPlayerController.file(videoFile!)
//           ..initialize().then((_) {
//             setState(() {}); // refresh UI after video loads
//           });
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Upload Page")),
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.all(20.0),
//           child: Column(
//             children: [
//               // ✅ Thumbnail selector
//               GestureDetector(
//                 onTap: selectImage,
//                 child: imageFile != null
//                     ? Container(
//                         height: 150,
//                         width: double.infinity,
//                         child: Image.file(imageFile!, fit: BoxFit.cover),
//                       )
//                     : DottedBorder(
//                         dashPattern: const [10, 5],
//                         color: Colors.white,
//                         borderType: BorderType.RRect,
//                         strokeCap: StrokeCap.round,
//                         radius: const Radius.circular(10),
//                         child: const SizedBox(
//                           height: 150,
//                           width: double.infinity,
//                           child: Column(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               Icon(Icons.image_outlined, size: 40),
//                               Text(
//                                 "Select the thumbnail for your videos",
//                                 style: TextStyle(fontSize: 16),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//               ),
//               const SizedBox(height: 15),

//               // ✅ Video selector
//               GestureDetector(
//                 onTap: selectVideo,
//                 child: videoFile != null
//                     ? Container(
//                         height: 200,
//                         width: double.infinity,
//                         decoration: BoxDecoration(
//                           borderRadius: BorderRadius.circular(10),
//                           border: Border.all(color: Colors.white, width: 2),
//                           color: Colors.black,
//                         ),
//                         child: Column(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             if (_videoController != null &&
//                                 _videoController!.value.isInitialized)
//                               AspectRatio(
//                                 aspectRatio:
//                                     _videoController!.value.aspectRatio,
//                                 child: VideoPlayer(_videoController!),
//                               )
//                             else
//                               const Icon(
//                                 Icons.videocam,
//                                 color: Colors.white,
//                                 size: 50,
//                               ),
//                             const SizedBox(height: 10),
//                             Text(
//                               videoFile!.path.split('/').last,
//                               style: const TextStyle(
//                                 color: Colors.white,
//                                 fontSize: 14,
//                               ),
//                               overflow: TextOverflow.ellipsis,
//                             ),
//                             const SizedBox(height: 5),
//                             Text(
//                               "Tap to change video",
//                               style: TextStyle(
//                                 color: Colors.grey.shade400,
//                                 fontSize: 12,
//                               ),
//                             ),
//                           ],
//                         ),
//                       )
//                     : DottedBorder(
//                         dashPattern: const [10, 5],
//                         color: Colors.white,
//                         borderType: BorderType.RRect,
//                         strokeCap: StrokeCap.round,
//                         radius: const Radius.circular(10),
//                         child: const SizedBox(
//                           height: 150,
//                           width: double.infinity,
//                           child: Column(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               Icon(Icons.video_file_outlined, size: 40),
//                               Text(
//                                 "Select your video file",
//                                 style: TextStyle(fontSize: 16),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//               ),
//               const SizedBox(height: 15),

//               // ✅ Title field
//               TextField(
//                 controller: titleController,
//                 style: const TextStyle(color: Colors.white),
//                 decoration: InputDecoration(
//                   hintText: 'Title',
//                   hintStyle: const TextStyle(
//                     color: Color.fromARGB(211, 255, 255, 255),
//                   ),
//                   filled: true,
//                   fillColor: Colors.black,
//                   enabledBorder: OutlineInputBorder(
//                     borderSide: const BorderSide(color: Colors.white),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   focusedBorder: OutlineInputBorder(
//                     borderSide: const BorderSide(color: Colors.white, width: 2),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 15),

//               // ✅ Description field
//               TextField(
//                 controller: descriptionController,
//                 style: const TextStyle(color: Colors.white),
//                 decoration: InputDecoration(
//                   hintText: 'Description',
//                   hintStyle: const TextStyle(color: Colors.white70),
//                   filled: true,
//                   fillColor: Colors.black,
//                   enabledBorder: OutlineInputBorder(
//                     borderSide: const BorderSide(color: Colors.white),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   focusedBorder: OutlineInputBorder(
//                     borderSide: const BorderSide(color: Colors.white, width: 2),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                 ),
//                 maxLines: null,
//               ),

//               const SizedBox(height: 15),

//               // ✅ Visibility dropdown
//               Container(
//                 width: double.infinity,
//                 decoration: BoxDecoration(
//                   border: Border.all(color: Colors.white, width: 2),
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: DropdownButton<String>(
//                   dropdownColor: Colors.black,
//                   value: visibility,
//                   padding: const EdgeInsets.all(15),
//                   underline: const SizedBox(),
//                   style: const TextStyle(color: Colors.white, fontSize: 16),
//                   items: ['PUBLIC', 'PRIVATE', 'UNLISTED']
//                       .map(
//                         (elem) =>
//                             DropdownMenuItem(value: elem, child: Text(elem)),
//                       )
//                       .toList(),
//                   onChanged: (val) {
//                     setState(() {
//                       visibility = val!;
//                     });
//                   },
//                 ),
//               ),

//               const SizedBox(height: 20),
//               ElevatedButton(
//                 onPressed: () {},
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.white,
//                   foregroundColor: Colors.black,
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 40,
//                     vertical: 14,
//                   ),
//                 ),
//                 child: const Text('UPLOAD', style: TextStyle(fontSize: 16)),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// import 'dart:io';
// import 'package:dotted_border/dotted_border.dart';
// import 'package:flutter/material.dart';
// import 'package:frontend/utils/utils.dart';
// import 'package:video_player/video_player.dart'; // for video preview

// class UploadPage extends StatefulWidget {
//   static route() => MaterialPageRoute(builder: (context) => const UploadPage());
//   const UploadPage({super.key});

//   @override
//   State<UploadPage> createState() => _UploadPageState();
// }

// class _UploadPageState extends State<UploadPage> {
//   final titleController = TextEditingController();
//   final descriptionController = TextEditingController();
//   String visibility = 'PRIVATE';
//   File? imageFile;
//   File? videoFile;
//   VideoPlayerController? _videoController;

//   @override
//   void dispose() {
//     titleController.dispose();
//     descriptionController.dispose();
//     _videoController?.dispose();
//     super.dispose();
//   }

//   void selectImage() async {
//     final _imageFile = await pickImage();
//     if (_imageFile != null) {
//       setState(() => imageFile = _imageFile);
//     }
//   }

//   void selectVideo() async {
//     final _videoFile = await pickVideo();
//     if (_videoFile != null) {
//       setState(() {
//         videoFile = _videoFile;
//       });
//       _initializeVideoPlayer();
//     }
//   }

//   void _initializeVideoPlayer() {
//     _videoController?.dispose();
//     _videoController = VideoPlayerController.file(videoFile!)
//       ..initialize().then((_) {
//         _videoController!.setLooping(true);
//         _videoController!.play(); // autoplay on select
//         setState(() {});
//       });
//   }

//   void _togglePlayPause() {
//     if (_videoController == null) return;
//     setState(() {
//       if (_videoController!.value.isPlaying) {
//         _videoController!.pause();
//       } else {
//         _videoController!.play();
//       }
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Upload Page")),
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.all(20.0),
//           child: Column(
//             children: [
//               // ✅ Thumbnail Selector
//               GestureDetector(
//                 onTap: selectImage,
//                 child: imageFile != null
//                     ? Container(
//                         height: 150,
//                         width: double.infinity,
//                         decoration: BoxDecoration(
//                           borderRadius: BorderRadius.circular(10),
//                           border: Border.all(color: Colors.white, width: 2),
//                         ),
//                         child: ClipRRect(
//                           borderRadius: BorderRadius.circular(8),
//                           child: Image.file(imageFile!, fit: BoxFit.cover),
//                         ),
//                       )
//                     : DottedBorder(
//                         dashPattern: const [10, 5],
//                         color: Colors.white,
//                         borderType: BorderType.RRect,
//                         strokeCap: StrokeCap.round,
//                         radius: const Radius.circular(10),
//                         child: const SizedBox(
//                           height: 150,
//                           width: double.infinity,
//                           child: Column(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               Icon(Icons.image_outlined, size: 40),
//                               Text(
//                                 "Select the thumbnail for your video",
//                                 style: TextStyle(fontSize: 16),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//               ),
//               const SizedBox(height: 15),

//               // ✅ Video Selector with Play/Pause
//               GestureDetector(
//                 onTap: selectVideo,
//                 child: videoFile != null
//                     ? Container(
//                         height: 220,
//                         width: double.infinity,
//                         decoration: BoxDecoration(
//                           color: Colors.black,
//                           borderRadius: BorderRadius.circular(10),
//                           border: Border.all(color: Colors.white, width: 2),
//                         ),
//                         child: Stack(
//                           alignment: Alignment.center,
//                           children: [
//                             if (_videoController != null &&
//                                 _videoController!.value.isInitialized)
//                               ClipRRect(
//                                 borderRadius: BorderRadius.circular(8),
//                                 child: AspectRatio(
//                                   aspectRatio:
//                                       _videoController!.value.aspectRatio,
//                                   child: VideoPlayer(_videoController!),
//                                 ),
//                               )
//                             else
//                               const Center(
//                                 child: Icon(
//                                   Icons.videocam,
//                                   color: Colors.white,
//                                   size: 50,
//                                 ),
//                               ),

//                             // ▶️ Play/Pause overlay
//                             if (_videoController != null)
//                               GestureDetector(
//                                 onTap: _togglePlayPause,
//                                 child: AnimatedOpacity(
//                                   opacity: _videoController!.value.isPlaying
//                                       ? 0.0
//                                       : 1.0,
//                                   duration: const Duration(milliseconds: 200),
//                                   child: Container(
//                                     decoration: BoxDecoration(
//                                       color: Colors.black54,
//                                       shape: BoxShape.circle,
//                                     ),
//                                     padding: const EdgeInsets.all(10),
//                                     child: const Icon(
//                                       Icons.play_arrow,
//                                       color: Colors.white,
//                                       size: 50,
//                                     ),
//                                   ),
//                                 ),
//                               ),

//                             // 📁 File name at bottom
//                             Positioned(
//                               bottom: 8,
//                               left: 8,
//                               right: 8,
//                               child: Text(
//                                 videoFile!.path.split('/').last,
//                                 textAlign: TextAlign.center,
//                                 style: const TextStyle(
//                                   color: Colors.white,
//                                   fontSize: 13,
//                                   overflow: TextOverflow.ellipsis,
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       )
//                     : DottedBorder(
//                         dashPattern: const [10, 5],
//                         color: Colors.white,
//                         borderType: BorderType.RRect,
//                         strokeCap: StrokeCap.round,
//                         radius: const Radius.circular(10),
//                         child: const SizedBox(
//                           height: 150,
//                           width: double.infinity,
//                           child: Column(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               Icon(Icons.video_file_outlined, size: 40),
//                               Text(
//                                 "Select your video file",
//                                 style: TextStyle(fontSize: 16),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//               ),
//               const SizedBox(height: 15),

//               // ✅ Title Field
//               TextField(
//                 controller: titleController,
//                 style: const TextStyle(color: Colors.white),
//                 decoration: InputDecoration(
//                   hintText: 'Title',
//                   hintStyle: const TextStyle(
//                     color: Color.fromARGB(211, 255, 255, 255),
//                   ),
//                   filled: true,
//                   fillColor: Colors.black,
//                   enabledBorder: OutlineInputBorder(
//                     borderSide: const BorderSide(color: Colors.white),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   focusedBorder: OutlineInputBorder(
//                     borderSide: const BorderSide(color: Colors.white, width: 2),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 15),

//               // ✅ Description Field
//               TextField(
//                 controller: descriptionController,
//                 style: const TextStyle(color: Colors.white),
//                 decoration: InputDecoration(
//                   hintText: 'Description',
//                   hintStyle: const TextStyle(color: Colors.white70),
//                   filled: true,
//                   fillColor: Colors.black,
//                   enabledBorder: OutlineInputBorder(
//                     borderSide: const BorderSide(color: Colors.white),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   focusedBorder: OutlineInputBorder(
//                     borderSide: const BorderSide(color: Colors.white, width: 2),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                 ),
//                 maxLines: null,
//               ),
//               const SizedBox(height: 15),

//               // ✅ Visibility Dropdown
//               Container(
//                 width: double.infinity,
//                 decoration: BoxDecoration(
//                   border: Border.all(color: Colors.white, width: 2),
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: DropdownButton<String>(
//                   dropdownColor: Colors.black,
//                   value: visibility,
//                   padding: const EdgeInsets.all(15),
//                   underline: const SizedBox(),
//                   style: const TextStyle(color: Colors.white, fontSize: 16),
//                   items: ['PUBLIC', 'PRIVATE', 'UNLISTED']
//                       .map(
//                         (elem) =>
//                             DropdownMenuItem(value: elem, child: Text(elem)),
//                       )
//                       .toList(),
//                   onChanged: (val) => setState(() => visibility = val!),
//                 ),
//               ),
//               const SizedBox(height: 20),

//               ElevatedButton(
//                 onPressed: () {},
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.white,
//                   foregroundColor: Colors.black,
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 40,
//                     vertical: 14,
//                   ),
//                 ),
//                 child: const Text('UPLOAD', style: TextStyle(fontSize: 16)),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// import 'dart:io';
// import 'package:dotted_border/dotted_border.dart';
// import 'package:flutter/material.dart';
// import 'package:frontend/utils/utils.dart';
// import 'package:video_player/video_player.dart';


// class UploadPage extends StatefulWidget {
//   static route() => MaterialPageRoute(builder: (context) => UploadPage());
//   const UploadPage({super.key});

//   @override
//   State<UploadPage> createState() => _UploadPageState();
// }

// class _UploadPageState extends State<UploadPage> {
//   final titleController = TextEditingController();
//   final descriptionController = TextEditingController();
//   String visibility = 'PRIVATE';
//   File? imageFile;
//   File? videoFile;
  
//   VideoPlayerController? _videoController;

//   @override
//   void dispose() {
//     titleController.dispose();
//     descriptionController.dispose();
//     _videoController?.dispose();
//     super.dispose();
//   }

//   void selectImage() async {
//     final _imageFile = await pickImage();
//     setState(() {
//       imageFile = _imageFile;
//     });
//   }

//   // void selectVideo() async {
//   //   final _videoFile = await pickVideo();
//   //   if (_videoFile == null) return;

//   //   // Dispose old controller if a new video is selected
//   //   _videoController?.dispose();

//   //   _videoController = VideoPlayerController.file(_videoFile)
//   //     ..initialize().then((_) {
//   //       _videoController!.setLooping(true);
//   //       setState(() {
//   //         videoFile = _videoFile;
//   //       });
//   //     });
//   // }

//   void selectVideo() async {
//     final _videoFile = await pickVideo();
//     if (_videoFile == null) return;

//     try {
//       // Dispose old controller if any
//       _videoController?.dispose();

//       // Check if Flutter engine is ready
//       WidgetsFlutterBinding.ensureInitialized();

//       final controller = VideoPlayerController.file(_videoFile);
//       // await controller.setUseTextureView(false);
//       await controller.initialize();

//       controller.setLooping(true);
//       setState(() {
//         videoFile = _videoFile;
//         _videoController = controller;
//       });
//     } catch (e) {
//       debugPrint("Error initializing video player: $e");
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Failed to load video. Please try again.")),
//       );
//     }
//   }

//   void togglePlayPause() {
//     if (_videoController == null) return;
//     setState(() {
//       if (_videoController!.value.isPlaying) {
//         _videoController!.pause();
//       } else {
//         _videoController!.play();
//       }
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Upload Page")),
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.all(20.0),
//           child: Column(
//             children: [
//               /// -------- Thumbnail Picker --------
//               GestureDetector(
//                 onTap: selectImage,
//                 child: imageFile != null
//                     ? Container(
//                         height: 150,
//                         width: double.infinity,
//                         decoration: BoxDecoration(
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                         child: Image.file(imageFile!, fit: BoxFit.cover),
//                       )
//                     : DottedBorder(
//                         dashPattern: [10, 5],
//                         color: Colors.white,
//                         borderType: BorderType.RRect,
//                         strokeCap: StrokeCap.round,
//                         radius: const Radius.circular(10),
//                         child: const SizedBox(
//                           height: 150,
//                           width: double.infinity,
//                           child: Column(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               Icon(Icons.image_outlined, size: 40),
//                               Text(
//                                 "Select the thumbnail for your video",
//                                 style: TextStyle(fontSize: 16),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//               ),

//               const SizedBox(height: 15),

//               /// -------- Video Picker & Preview --------
//               GestureDetector(
//                 onTap: selectVideo,
//                 child: videoFile != null && _videoController != null
//                     ? AspectRatio(
//                         aspectRatio: _videoController!.value.aspectRatio,
//                         child: Stack(
//                           alignment: Alignment.center,
//                           children: [
//                             VideoPlayer(_videoController!),
//                             Positioned.fill(
//                               child: GestureDetector(
//                                 onTap: togglePlayPause,
//                                 child: AnimatedOpacity(
//                                   opacity: _videoController!.value.isPlaying
//                                       ? 0
//                                       : 1,
//                                   duration: const Duration(milliseconds: 200),
//                                   child: Container(
//                                     color: Colors.black38,
//                                     child: const Icon(
//                                       Icons.play_circle_fill,
//                                       color: Colors.white,
//                                       size: 60,
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       )
//                     : DottedBorder(
//                         dashPattern: [10, 5],
//                         color: Colors.white,
//                         borderType: BorderType.RRect,
//                         strokeCap: StrokeCap.round,
//                         radius: const Radius.circular(10),
//                         child: const SizedBox(
//                           height: 150,
//                           width: double.infinity,
//                           child: Column(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               Icon(Icons.video_file_outlined, size: 40),
//                               Text(
//                                 "Select your video file",
//                                 style: TextStyle(fontSize: 16),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//               ),

//               const SizedBox(height: 15),

//               /// -------- Title Field --------
//               TextField(
//                 controller: titleController,
//                 style: const TextStyle(color: Colors.white),
//                 decoration: InputDecoration(
//                   hintText: 'Title',
//                   hintStyle: const TextStyle(
//                     color: Color.fromARGB(211, 255, 255, 255),
//                   ),
//                   filled: true,
//                   fillColor: Colors.black,
//                   enabledBorder: OutlineInputBorder(
//                     borderSide: const BorderSide(color: Colors.white),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   focusedBorder: OutlineInputBorder(
//                     borderSide: const BorderSide(color: Colors.white, width: 2),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                 ),
//               ),

//               const SizedBox(height: 15),

//               /// -------- Description Field --------
//               TextField(
//                 controller: descriptionController,
//                 style: const TextStyle(color: Colors.white),
//                 decoration: InputDecoration(
//                   hintText: 'Description',
//                   hintStyle: const TextStyle(color: Colors.white70),
//                   filled: true,
//                   fillColor: Colors.black,
//                   enabledBorder: OutlineInputBorder(
//                     borderSide: const BorderSide(color: Colors.white),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   focusedBorder: OutlineInputBorder(
//                     borderSide: const BorderSide(color: Colors.white, width: 2),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                 ),
//                 maxLines: null,
//               ),

//               const SizedBox(height: 15),

//               /// -------- Visibility Dropdown --------
//               Container(
//                 width: double.infinity,
//                 decoration: BoxDecoration(
//                   border: Border.all(color: Colors.grey.shade300, width: 3),
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: DropdownButton(
//                   value: visibility,
//                   padding: const EdgeInsets.all(15),
//                   underline: const SizedBox(),
//                   items: ['PUBLIC', 'PRIVATE', 'UNLISTED']
//                       .map(
//                         (elem) =>
//                             DropdownMenuItem(value: elem, child: Text(elem)),
//                       )
//                       .toList(),
//                   onChanged: (val) {
//                     setState(() {
//                       visibility = val!;
//                     });
//                   },
//                 ),
//               ),

//               const SizedBox(height: 15),

//               /// -------- Upload Button --------
//               ElevatedButton(
//                 onPressed: () {},
//                 child: const Text(
//                   'UPLOAD',
//                   style: TextStyle(fontSize: 16, color: Colors.white),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
