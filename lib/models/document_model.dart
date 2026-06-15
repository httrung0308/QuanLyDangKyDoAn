import 'package:cloud_firestore/cloud_firestore.dart';

// DocumentModel: data model for a group document uploaded to Firebase Storage
class DocumentModel {
  String id;
  String name;
  String url;
  String fileType;
  int size; // in bytes
  String uploadedBy; // userId
  String uploadedByName;
  String groupId;
  String storagePath;
  DateTime createdAt;

  DocumentModel({
    this.id = '',
    this.name = '',
    this.url = '',
    this.fileType = '',
    this.size = 0,
    this.uploadedBy = '',
    this.uploadedByName = '',
    this.groupId = '',
    this.storagePath = '',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  // Computed: formatted size string (e.g., "1.2 MB")
  String get sizeFormatted {
    if (size < 1024) return '$size B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(1)} KB';
    return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  // Computed: extension from fileType or name
  String get extension {
    if (fileType.isNotEmpty) return fileType.toLowerCase();
    final dot = name.lastIndexOf('.');
    return dot >= 0 ? name.substring(dot + 1).toLowerCase() : '';
  }

  // fromFirestore: create DocumentModel from Firestore document
  static DocumentModel fromFirestore(Map<String, dynamic> data, String docId) {
    return DocumentModel(
      id: docId,
      name: data['name'] ?? '',
      url: data['url'] ?? '',
      fileType: data['fileType'] ?? '',
      size: data['size'] ?? 0,
      uploadedBy: data['uploadedBy'] ?? '',
      uploadedByName: data['uploadedByName'] ?? '',
      groupId: data['groupId'] ?? '',
      storagePath: data['storagePath'] ?? '',
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] is Timestamp
                ? (data['createdAt'] as Timestamp).toDate()
                : DateTime.tryParse(data['createdAt'].toString()) ??
                      DateTime.now())
          : DateTime.now(),
    );
  }

  static DocumentModel fromRestJson(Map<String, dynamic> data) {
    return DocumentModel(
      id: data['id']?.toString() ?? '',
      name: data['name'] ?? '',
      url: data['downloadUrl'] ?? data['url'] ?? '',
      fileType: data['fileType'] ?? '',
      size:
          (data['sizeBytes'] as num?)?.toInt() ??
          (data['size'] as num?)?.toInt() ??
          0,
      uploadedBy: data['uploadedBy'] ?? '',
      uploadedByName: data['uploadedByName'] ?? '',
      groupId: data['groupId']?.toString() ?? '',
      storagePath: data['storagePath'] ?? '',
      createdAt: data['createdAt'] != null
          ? DateTime.tryParse(data['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toRestJson() {
    return {
      'name': name,
      'downloadUrl': url,
      'fileType': fileType,
      'sizeBytes': size,
      'uploadedByName': uploadedByName,
      'storagePath': storagePath,
    };
  }

  // toFirestore: convert to Firestore map
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'url': url,
      'fileType': fileType,
      'size': size,
      'uploadedBy': uploadedBy,
      'uploadedByName': uploadedByName,
      'groupId': groupId,
      'storagePath': storagePath,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  @override
  String toString() =>
      'DocumentModel(id: $id, name: $name, size: $sizeFormatted)';
}
