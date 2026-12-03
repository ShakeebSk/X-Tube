// import 'dart:io';

// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:frontend/services/upload_video_service.dart';
// import 'package:path/path.dart' show dirname;
// import 'package:path_provider/path_provider.dart';

// part 'upload_video_state.dart';

// class UploadVideoCubit extends Cubit<UploadVideoState> {
//   UploadVideoCubit() : super(UploadVideoInitial());
//   final uploadVideoService = UploadVideoService();

//   Future<void> uploadVideo({
//     required File videoFile,
//     required File thumbnailFile,
//     required String title,
//     required String description,
//     required String visibility,
//   }) async {
//     emit(UploadVideoLoading());
//     try {
//       final videoData = await uploadVideoService.getPresignedUrlForVideo();
//       final thumbnailData = await uploadVideoService
//           .getPresignedUrlForThumbnail(videoData['video_id']);

//       final appDir = await getApplicationDocumentsDirectory();

//       // if (!appDir.existsSync()) {
//       //   appDir.createSync(recursive: true);
//       // }

//       // // Rename the thumbnail file

//       // thumbnailFile = await thumbnailFile.copy(
//       //   "${appDir.path}/${thumbnailData['thumbnail_id']}",
//       // );

//       // // Rename the thumbnail file

//       // videoFile = await videoFile.copy("${appDir.path}/${videoData['video_id']}");

//       if (!appDir.existsSync()) {
//         appDir.createSync(recursive: true);
//       }

//       final newThumbnailPath =
//           "${appDir.path}/${thumbnailData['thumbnail_id']}";
//       final newVideoPath = "${appDir.path}/${videoData['video_id']}";

//       final thumbnailDir = Directory(dirname(newThumbnailPath));
//       final videoDir = Directory(dirname(newVideoPath));

//       if (!thumbnailDir.existsSync()) {
//         thumbnailDir.createSync(recursive: true);
//       }

//       if (!videoDir.existsSync()) {
//         videoDir.createSync(recursive: true);
//       }

//       File newThumbnailFile = await thumbnailFile.copy(newThumbnailPath);
//       File newVideoFile = await videoFile.copy(newVideoPath);

//       // upload to meta data
//       // upload to S3
//       final isThumbnailUploaded = await uploadVideoService.uploadFileToS3(
//         presignedUrl: thumbnailData['url'],
//         file: thumbnailFile,
//         isVideo: false,
//       );

//       final isVideoUploaded = await uploadVideoService.uploadFileToS3(
//         presignedUrl: videoData['url'],
//         file: videoFile,
//         isVideo: true,
//       );
//       //
//       if (isThumbnailUploaded && isVideoUploaded) {
//         final isMetadataUploaded = await uploadVideoService.uploadMetadata(
//           title: title,
//           description: description,
//           visibility: visibility,
//           s3Key: videoData['video_id'],
//         );

//         emit(UploadVideoSuccess());

//         if (isMetadataUploaded) {
//           emit(UploadVideoSuccess());
//         } else {
//           emit(UploadVideoError('Metadata not uploaded to backend'));
//         }

//       } else {
//         emit(UploadVideoError('Files not uploaded to S3'));
//       }
//     } catch (e) {
//       emit(UploadVideoError(e.toString()));
//     }
//   }
// }

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/cubits/auth/auth_cubit.dart';
import 'package:frontend/services/upload_video_service.dart';
import 'package:path/path.dart' show dirname;
import 'dart:io';

import 'package:path_provider/path_provider.dart';
part 'upload_video_state.dart';

class UploadVideoCubit extends Cubit<UploadVideoState> {
  UploadVideoCubit() : super(UploadVideoInitial());
  final uploadVideoService = UploadVideoService();

  Future<void> uploadVideo({
    required File videoFile,
    required File thumbnailFile,
    required String title,
    required String description,
    required String visibility,
  }) async {
    emit(UploadVideoLoading());
    try {
      final videoData = await uploadVideoService.getPresignedUrlForVideo();
      final thumbnailData = await uploadVideoService
          .getPresignedUrlForThumbnail(videoData['video_id']);

      final appDir = await getApplicationDocumentsDirectory();
      if (!appDir.existsSync()) {
        appDir.createSync(recursive: true);
      }

      final newThumbnailPath =
          "${appDir.path}/${thumbnailData['thumbnail_id']}";
      final newVideoPath = "${appDir.path}/${videoData['video_id']}";

      final thumbnailDir = Directory(dirname(newThumbnailPath));
      final videoDir = Directory(dirname(newVideoPath));

      if (!thumbnailDir.existsSync()) {
        thumbnailDir.createSync(recursive: true);
      }

      if (!videoDir.existsSync()) {
        videoDir.createSync(recursive: true);
      }

      File newThumbnailFile = await thumbnailFile.copy(newThumbnailPath);
      File newVideoFile = await videoFile.copy(newVideoPath);

      final isThumbnailUploaded = await uploadVideoService.uploadFileToS3(
        presignedUrl: thumbnailData['url'],
        file: newThumbnailFile,
        isVideo: false,
      );

      final isVideoUploaded = await uploadVideoService.uploadFileToS3(
        presignedUrl: videoData['url'],
        file: newVideoFile,
        isVideo: true,
      );

      if (isThumbnailUploaded && isVideoUploaded) {
        final isMetadataUploaded = await uploadVideoService.uploadMetadata(
          title: title,
          description: description,
          visibility: visibility,
          s3Key: videoData['video_id'],
        );

        if (isMetadataUploaded) {
          emit(UploadVideoSuccess());
        } else {
          emit(UploadVideoError('Metadata not uploaded to backend!'));
        }
      } else {
        emit(UploadVideoError('Files not uploaded to S3!'));
      }

      try {
        if (newThumbnailFile.existsSync()) {
          await newThumbnailFile.delete();
        }
        if (newVideoFile.existsSync()) {
          await newVideoFile.delete();
        }
      } catch (e) {
        print('Error cleaning up temp files: $e');
      }
    } catch (e) {
      print('Upload error: $e');
      emit(UploadVideoError(e.toString()));
    }
  }
}
