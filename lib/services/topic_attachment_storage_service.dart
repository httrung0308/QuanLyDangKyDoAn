import 'dart:io';
import 'dart:math';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path/path.dart' as path;
import '../models/topic_attachment_model.dart';
import 'storage_service.dart';

class TopicAttachmentStorageService {
  TopicAttachmentStorageService._();
  static final TopicAttachmentStorageService instance =
      TopicAttachmentStorageService._();

  final FirebaseStorage _storage = FirebaseStorage.instance;

  static const _allowedExtensions = [
    'pdf',
    'docx',
    'pptx',
    'jpg',
    'jpeg',
    'png',
    'zip',
  ];

  Future<TopicAttachmentModel> upload({
    required String topicId,
    required File file,
    void Function(double)? onProgress,
  }) async {
    final fileName = path.basename(file.path);
    _validateFile(file, fileName);
    final storagePath = _storagePath(topicId, fileName);
    final storageRef = _storage.ref().child(storagePath);
    final uploadTask = storageRef.putFile(
      file,
      SettableMetadata(contentType: _mimeType(fileName)),
    );

    double lastProgress = 0.0;
    uploadTask.snapshotEvents.listen(
      (event) {
        if (event.totalBytes > 0) {
          final progress = event.bytesTransferred / event.totalBytes;
          if (progress != lastProgress) {
            lastProgress = progress;
            onProgress?.call(progress);
          }
        }
      },
      onError: (_) {
        // The awaited upload task surfaces this failure to the caller.
      },
    );

    await uploadTask;
    onProgress?.call(1.0);
    return TopicAttachmentModel(
      id: '',
      topicId: topicId,
      fileName: fileName,
      downloadUrl: await storageRef.getDownloadURL(),
      storagePath: storagePath,
      fileType: path.extension(fileName).replaceFirst('.', '').toLowerCase(),
      sizeBytes: await file.length(),
      uploadedBy: '',
      uploadedAt: DateTime.now(),
    );
  }

  Future<void> delete(String storagePath) =>
      StorageService.instance.deleteStoragePath(storagePath);

  void _validateFile(File file, String fileName) {
    final ext = path.extension(fileName).replaceFirst('.', '').toLowerCase();
    if (!_allowedExtensions.contains(ext)) {
      throw Exception('Loại file không được hỗ trợ.');
    }
    if (file.lengthSync() > StorageService.maxFileSizeBytes) {
      throw Exception('File quá lớn. Dung lượng tối đa: 10MB');
    }
  }

  String _storagePath(String topicId, String fileName) {
    final safeName = fileName.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final nonce =
        '${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(1 << 32)}';
    return 'topics/$topicId/attachments/$nonce-$safeName';
  }

  String _mimeType(String fileName) {
    final ext = path.extension(fileName).replaceFirst('.', '').toLowerCase();
    return switch (ext) {
      'pdf' => 'application/pdf',
      'docx' =>
        'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
      'pptx' =>
        'application/vnd.openxmlformats-officedocument.presentationml.presentation',
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'zip' => 'application/zip',
      _ => 'application/octet-stream',
    };
  }
}
