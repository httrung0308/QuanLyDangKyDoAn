class TopicAttachmentModel {
  final String id;
  final String topicId;
  final String fileName;
  final String downloadUrl;
  final String storagePath;
  final String fileType;
  final int sizeBytes;
  final String uploadedBy;
  final DateTime? uploadedAt;

  const TopicAttachmentModel({
    required this.id,
    required this.topicId,
    required this.fileName,
    required this.downloadUrl,
    required this.storagePath,
    required this.fileType,
    required this.sizeBytes,
    required this.uploadedBy,
    this.uploadedAt,
  });

  factory TopicAttachmentModel.fromRestJson(Map<String, dynamic> data) {
    return TopicAttachmentModel(
      id: data['id']?.toString() ?? '',
      topicId: data['topicId']?.toString() ?? '',
      fileName: data['fileName'] ?? data['name'] ?? '',
      downloadUrl: data['downloadUrl'] ?? data['url'] ?? '',
      storagePath: data['storagePath'] ?? '',
      fileType: data['fileType'] ?? '',
      sizeBytes: (data['sizeBytes'] as num?)?.toInt() ?? 0,
      uploadedBy: data['uploadedBy'] ?? '',
      uploadedAt: data['uploadedAt'] == null
          ? null
          : DateTime.tryParse(data['uploadedAt'].toString()),
    );
  }

  String get extension {
    if (fileType.isNotEmpty) return fileType.toLowerCase();
    final dot = fileName.lastIndexOf('.');
    return dot >= 0 ? fileName.substring(dot + 1).toLowerCase() : '';
  }
}
