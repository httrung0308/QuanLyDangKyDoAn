import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import '../../models/group_model.dart';
import '../../models/document_model.dart';
import '../../providers/document_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/common/confirm_dialog_actions.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/common/loading_widget.dart';

// GroupDocumentsScreen: màn hình quản lý tài liệu của nhóm
class GroupDocumentsScreen extends StatefulWidget {
  final GroupModel? group;

  const GroupDocumentsScreen({super.key, this.group});

  @override
  State<GroupDocumentsScreen> createState() => _GroupDocumentsScreenState();
}

class _GroupDocumentsScreenState extends State<GroupDocumentsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final group = widget.group;
      if (group != null) {
        context.read<DocumentProvider>().loadDocuments(group.id);
      }
    });
  }

  Future<void> _pickAndUploadFile() async {
    final group = widget.group;
    if (group == null) return;

    final user = context.read<UserProvider>().currentUser;
    if (user == null) return;
    final provider = context.read<DocumentProvider>();

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: [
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
        ],
        withData: true,
      );

      if (result == null || result.files.isEmpty) return;

      final pickedFile = result.files.first;
      final filePath = pickedFile.path;
      if (filePath == null) {
        _showSnackBar('Không thể đọc file đã chọn');
        return;
      }

      final file = File(filePath);
      final sizeMB = pickedFile.size / (1024 * 1024);
      if (sizeMB > 10) {
        _showSnackBar('File quá lớn. Dung lượng tối đa: 10MB');
        return;
      }

      final success = await provider.uploadFile(
        file: file,
        groupId: group.id,
        uploaderId: user.id,
        uploaderName: user.displayName.isNotEmpty
            ? user.displayName
            : user.email,
      );

      if (success) {
        _showSnackBar('Upload thành công!');
      } else {
        _showSnackBar(provider.error ?? 'Upload thất bại');
      }
    } catch (e) {
      _showSnackBar('Lỗi khi chọn file: $e');
    }
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _confirmDelete(DocumentModel doc) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa tài liệu'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Bạn có chắc muốn xóa "${doc.name}"?'),
            const SizedBox(height: 20),
            ConfirmDialogActions(
              confirmText: 'Xóa',
              destructive: true,
              onCancel: () => Navigator.pop(ctx, false),
              onConfirm: () => Navigator.pop(ctx, true),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true && mounted) {
      final success = await context.read<DocumentProvider>().deleteFile(doc);
      if (success) {
        _showSnackBar('Đã xóa tài liệu');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.group;

    return Scaffold(
      appBar: AppBar(title: Text('Tài liệu - ${g?.name ?? ""}')),
      body: Consumer<DocumentProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const LoadingWidget(message: 'Đang tải tài liệu...');
          }

          if (provider.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    provider.error!,
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => provider.loadDocuments(g?.id ?? ''),
                    child: const Text('Thử lại'),
                  ),
                ],
              ),
            );
          }

          final docs = provider.documents;

          if (docs.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.folder_open_outlined,
              title: 'Chưa có tài liệu nào',
              subtitle: 'Upload tài liệu của nhóm tại đây.',
            );
          }

          return Stack(
            children: [
              ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: docs.length,
                separatorBuilder: (_, __) =>
                    const Divider(height: 1, indent: 56),
                itemBuilder: (_, i) => _buildDocTile(context, docs[i]),
              ),
              if (provider.isUploading)
                Container(
                  color: Colors.black26,
                  child: Center(
                    child: Card(
                      margin: const EdgeInsets.all(32),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(
                              value: provider.uploadProgress,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Đang upload... ${(provider.uploadProgress * 100).toStringAsFixed(0)}%',
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: _pickAndUploadFile,
        icon: const Icon(Icons.upload_outlined),
        label: const Text('Upload'),
      ),
    );
  }

  Widget _buildDocTile(BuildContext context, DocumentModel doc) {
    return ListTile(
      leading: Icon(
        _iconFor(doc.extension),
        color: _colorFor(doc.extension),
        size: 32,
      ),
      title: Text(doc.name, style: const TextStyle(fontSize: 13)),
      subtitle: Text(
        '${doc.uploadedByName} • ${DateFormat('dd/MM/yyyy').format(doc.createdAt)} • ${doc.sizeFormatted}',
        style: TextStyle(fontSize: 11, color: Colors.grey[600]),
      ),
      trailing: IconButton(
        icon: const Icon(Icons.download_outlined, size: 20),
        onPressed: () async {
          final ok = await context.read<DocumentProvider>().openDocument(doc);
          if (!context.mounted) return;
          if (!ok) {
            _showSnackBar(
              context.read<DocumentProvider>().error ?? 'Không thể mở tài liệu',
            );
          }
        },
      ),
      onLongPress: () => _confirmDelete(doc),
    );
  }

  IconData _iconFor(String ext) {
    switch (ext) {
      case 'pdf':
        return Icons.picture_as_pdf_outlined;
      case 'pptx':
        return Icons.slideshow_outlined;
      case 'xls':
      case 'xlsx':
        return Icons.table_chart_outlined;
      case 'txt':
        return Icons.notes_outlined;
      case 'zip':
        return Icons.archive_outlined;
      case 'png':
      case 'jpg':
      case 'jpeg':
        return Icons.image_outlined;
      case 'docx':
        return Icons.description_outlined;
      default:
        return Icons.insert_drive_file_outlined;
    }
  }

  Color _colorFor(String ext) {
    switch (ext) {
      case 'pdf':
        return Colors.red;
      case 'pptx':
        return Colors.orange;
      case 'xls':
      case 'xlsx':
        return Colors.green;
      case 'txt':
        return Colors.blueGrey;
      case 'zip':
        return Colors.brown;
      case 'png':
      case 'jpg':
      case 'jpeg':
        return Colors.green;
      case 'docx':
        return Colors.blue;
      default:
        return Colors.blueGrey;
    }
  }
}
