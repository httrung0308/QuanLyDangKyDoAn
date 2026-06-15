import 'dart:io';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import '../models/document_model.dart';
import '../services/document_service.dart';
import '../services/storage_service.dart';

// DocumentProvider: state management for group documents
class DocumentProvider extends ChangeNotifier {
  final StorageService _storageService = StorageService.instance;
  final DocumentService _documentService = DocumentService.instance;

  List<DocumentModel> _documents = [];
  bool _isLoading = false;
  bool _isUploading = false;
  double _uploadProgress = 0.0;
  String? _error;
  String? _documentsGroupId;
  int _documentsRevision = 0;
  int _latestLoadRequestId = 0;

  List<DocumentModel> get documents => _documents;
  bool get isLoading => _isLoading;
  bool get isUploading => _isUploading;
  double get uploadProgress => _uploadProgress;
  String? get error => _error;
  bool get hasError => _error != null;

  void _notifyStateChanged() {
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => notifyListeners());
      return;
    }
    notifyListeners();
  }

  void _selectGroup(String groupId) {
    if (_documentsGroupId == groupId) return;
    _documentsGroupId = groupId;
    _documents = [];
    _isLoading = false;
    _error = null;
    _documentsRevision++;
  }

  Future<void> loadDocuments(String groupId) async {
    _selectGroup(groupId);
    final requestId = ++_latestLoadRequestId;
    final revisionAtStart = _documentsRevision;
    _isLoading = true;
    _error = null;
    _notifyStateChanged();

    try {
      final documents = await _documentService.listGroupDocuments(groupId);
      if (requestId == _latestLoadRequestId &&
          _documentsGroupId == groupId &&
          revisionAtStart == _documentsRevision) {
        _documents = documents;
      }
    } catch (e) {
      if (requestId == _latestLoadRequestId && _documentsGroupId == groupId) {
        _error = 'Không thể tải danh sách tài liệu: $e';
        debugPrint('[DocumentProvider] loadDocuments error: $_error');
      }
    }

    if (requestId == _latestLoadRequestId && _documentsGroupId == groupId) {
      _isLoading = false;
      _notifyStateChanged();
    }
  }

  // uploadFile: upload binary to Storage, persist metadata through REST
  Future<bool> uploadFile({
    required File file,
    required String groupId,
    required String uploaderId,
    required String uploaderName,
  }) async {
    final doc = await uploadFileAndCreateMetadata(
      file: file,
      groupId: groupId,
      uploaderId: uploaderId,
      uploaderName: uploaderName,
    );
    return doc != null;
  }

  Future<DocumentModel?> uploadFileAndCreateMetadata({
    required File file,
    required String groupId,
    required String uploaderId,
    required String uploaderName,
  }) async {
    if (_isUploading) return null;

    _isUploading = true;
    _uploadProgress = 0.0;
    _error = null;
    _notifyStateChanged();

    DocumentModel? uploaded;
    try {
      uploaded = await _storageService.uploadFile(
        groupId: groupId,
        file: file,
        uploaderId: uploaderId,
        uploaderName: uploaderName,
        onProgress: (progress) {
          _uploadProgress = progress;
          _notifyStateChanged();
        },
      );

      final doc = await _documentService.createMetadata(groupId, uploaded);
      _selectGroup(groupId);
      _documents.insert(0, doc);
      _documentsRevision++;
      _uploadProgress = 1.0;
      _notifyStateChanged();
      return doc;
    } catch (e) {
      if (uploaded != null) {
        try {
          await _storageService.deleteFile(uploaded);
        } catch (_) {
          // Best effort cleanup; backend metadata remains source of truth.
        }
      }
      _error = 'Upload thất bại: $e';
      debugPrint('[DocumentProvider] uploadFile error: $_error');
      _notifyStateChanged();
      return null;
    } finally {
      _isUploading = false;
      _uploadProgress = 0.0;
      _notifyStateChanged();
    }
  }

  // deleteFile: remove metadata from backend and binary from Storage
  Future<bool> deleteFile(DocumentModel document) async {
    try {
      await _storageService.deleteFile(document);
      await _documentService.deleteMetadata(document.id);
      final previousCount = _documents.length;
      _documents.removeWhere((d) => d.id == document.id);
      if (_documents.length != previousCount) {
        _documentsRevision++;
      }
      _notifyStateChanged();
      return true;
    } catch (e) {
      _error = 'Xóa thất bại: $e';
      debugPrint('[DocumentProvider] deleteFile error: $_error');
      _notifyStateChanged();
      return false;
    }
  }

  Future<bool> openDocument(DocumentModel document) async {
    try {
      await _documentService.openDocument(document);
      return true;
    } catch (e) {
      _error = 'Không thể mở tài liệu: $e';
      debugPrint('[DocumentProvider] openDocument error: $_error');
      _notifyStateChanged();
      return false;
    }
  }

  // clearError: reset error state
  void clearError() {
    _error = null;
    _notifyStateChanged();
  }
}
