import 'package:url_launcher/url_launcher.dart';
import '../core/api/api_client.dart';
import '../core/api/api_endpoints.dart';
import '../models/document_model.dart';

class DocumentService {
  DocumentService._();
  static final DocumentService instance = DocumentService._();

  Future<List<DocumentModel>> listGroupDocuments(String groupId) async {
    final response = await ApiClient.instance.get(
      ApiEndpoints.groupDocuments(groupId),
    );
    final data = response.data['data'] as List? ?? [];
    return data
        .map((e) => DocumentModel.fromRestJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<DocumentModel> createMetadata(
    String groupId,
    DocumentModel document,
  ) async {
    final response = await ApiClient.instance.post(
      ApiEndpoints.groupDocumentMetadata(groupId),
      data: document.toRestJson(),
    );
    return DocumentModel.fromRestJson(
      response.data['data'] as Map<String, dynamic>,
    );
  }

  Future<void> deleteMetadata(String documentId) async {
    await ApiClient.instance.delete(ApiEndpoints.groupDocumentById(documentId));
  }

  Future<void> openDocument(DocumentModel document) async {
    final uri = Uri.tryParse(document.url);
    if (uri == null ||
        !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Không thể mở tài liệu');
    }
  }
}
