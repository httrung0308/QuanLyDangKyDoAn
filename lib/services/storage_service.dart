import 'dart:io';
import 'dart:math';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path/path.dart' as path;
import '../models/document_model.dart';

// StorageService: handles Firebase Storage file uploads/downloads for group documents
class StorageService {
  StorageService._();
  static final StorageService instance = StorageService._();

  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Allowed file extensions
  static const _allowedExtensions = [
    'pdf',
    'docx',
    'pptx',
    'xls',
    'xlsx',
    'txt',
    'jpg',
    'jpeg',
    'png',
    'zip',
  ];
  // Max file size: 10MB
  static const int maxFileSizeBytes = 10 * 1024 * 1024;

  // _storagePath: build Storage path for a group document
  String _storagePath(String groupId, String fileName) {
    final safeName = fileName.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final nonce =
        '${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(1 << 32)}';
    return 'groups/$groupId/documents/$nonce-$safeName';
  }

  // validateFile: checks extension and size, throws on failure
  void _validateFile(File file, String fileName) {
    final ext = path.extension(fileName).replaceFirst('.', '').toLowerCase();
    if (!_allowedExtensions.contains(ext)) {
      throw Exception(
        'Loại file không được hỗ trợ. Chỉ chấp nhận: ${_allowedExtensions.join(", ")}',
      );
    }
    final fileSize = file.lengthSync();
    if (fileSize > maxFileSizeBytes) {
      throw Exception('File quá lớn. Dung lượng tối đa: 10MB');
    }
  }

  // uploadFile: uploads binary to Storage and returns metadata for REST persistence
  Future<DocumentModel> uploadFile({
    required String groupId,
    required File file,
    required String uploaderId,
    required String uploaderName,
    void Function(double)? onProgress,
  }) async {
    final fileName = path.basename(file.path);
    _validateFile(file, fileName);

    final storagePath = _storagePath(groupId, fileName);
    final storageRef = _storage.ref().child(storagePath);

    // Upload with progress tracking - listen BEFORE awaiting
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
        // The awaited upload task surfaces this failure to the provider.
      },
    );

    await uploadTask;
    onProgress?.call(1.0); // Ensure final progress is called

    final downloadUrl = await storageRef.getDownloadURL();
    final fileSize = await file.length();

    return DocumentModel(
      name: fileName,
      url: downloadUrl,
      fileType: path.extension(fileName).replaceFirst('.', '').toLowerCase(),
      size: fileSize,
      uploadedBy: uploaderId,
      uploadedByName: uploaderName,
      groupId: groupId,
      storagePath: storagePath,
      createdAt: DateTime.now(),
    );
  }

  // deleteFile: removes binary from Storage; backend owns metadata
  Future<void> deleteFile(DocumentModel document) async {
    await deleteStoragePath(document.storagePath);
  }

  Future<void> deleteStoragePath(String storagePath) async {
    try {
      final storageRef = _storage.ref().child(storagePath);
      await storageRef.delete();
    } on FirebaseException catch (e) {
      if (e.code != 'object-not-found') {
        rethrow;
      }
    }
  }

  // getFileUrl: returns download URL for a storage path
  Future<String> getFileUrl(String storagePath) async {
    return _storage.ref().child(storagePath).getDownloadURL();
  }

  // _mimeType: map file extension to MIME type string
  String _mimeType(String fileName) {
    final ext = path.extension(fileName).replaceFirst('.', '').toLowerCase();
    switch (ext) {
      case 'pdf':
        return 'application/pdf';
      case 'docx':
        return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      case 'pptx':
        return 'application/vnd.openxmlformats-officedocument.presentationml.presentation';
      case 'xls':
        return 'application/vnd.ms-excel';
      case 'xlsx':
        return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
      case 'txt':
        return 'text/plain';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'zip':
        return 'application/zip';
      default:
        return 'application/octet-stream';
    }
  }

  // uploadAvatar: uploads user avatar to Storage, returns download URL
  // Path: avatars/{userId}/avatar.jpg
  Future<String> uploadAvatar({
    required String userId,
    required File file,
    void Function(double)? onProgress,
  }) async {
    final storagePath = 'avatars/$userId/avatar.jpg';
    final storageRef = _storage.ref().child(storagePath);

    // Upload with progress tracking
    final uploadTask = storageRef.putFile(
      file,
      SettableMetadata(contentType: 'image/jpeg'),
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

    final downloadUrl = await storageRef.getDownloadURL();
    final separator = downloadUrl.contains('?') ? '&' : '?';
    return '$downloadUrl${separator}v=${DateTime.now().millisecondsSinceEpoch}';
  }
}
