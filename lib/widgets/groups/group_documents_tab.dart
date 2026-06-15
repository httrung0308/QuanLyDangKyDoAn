import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/document_model.dart';
import '../../providers/document_provider.dart';
import '../../widgets/common/confirm_dialog_actions.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/common/loading_widget.dart';

// GroupDocumentsTab: tab hiển thị danh sách tài liệu đã upload của nhóm
class GroupDocumentsTab extends StatefulWidget {
  final String groupId;

  const GroupDocumentsTab({super.key, required this.groupId});

  @override
  State<GroupDocumentsTab> createState() => _GroupDocumentsTabState();
}

class _GroupDocumentsTabState extends State<GroupDocumentsTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DocumentProvider>().loadDocuments(widget.groupId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DocumentProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const LoadingWidget(message: 'Đang tải tài liệu...');
        }

        final docs = provider.documents;

        if (docs.isEmpty) {
          return EmptyStateWidget(
            icon: Icons.folder_open_outlined,
            title: 'Chưa có tài liệu nào',
            subtitle: 'Ảnh và file gửi trong trò chuyện sẽ xuất hiện tại đây.',
          );
        }

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                children: [
                  Text(
                    '${docs.length} tài liệu',
                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
                  ),
                  const Spacer(),
                  if (provider.isUploading)
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        value: provider.uploadProgress,
                      ),
                    ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.separated(
                itemCount: docs.length,
                separatorBuilder: (_, __) =>
                    const Divider(height: 1, indent: 72),
                itemBuilder: (context, i) => _buildDocTile(context, docs[i]),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDocTile(BuildContext context, DocumentModel doc) {
    return ListTile(
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: _iconColor(doc.extension).withAlpha(20),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          _iconFor(doc.extension),
          color: _iconColor(doc.extension),
          size: 24,
        ),
      ),
      title: Text(
        doc.name,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        '${doc.sizeFormatted} • ${DateFormat('dd/MM/yyyy').format(doc.createdAt)}',
        style: TextStyle(fontSize: 12, color: Colors.grey[500]),
      ),
      trailing: IconButton(
        icon: const Icon(Icons.download_outlined),
        onPressed: () async {
          final ok = await context.read<DocumentProvider>().openDocument(doc);
          if (!ok && context.mounted) {
            final error = context.read<DocumentProvider>().error;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(error ?? 'Không thể mở tài liệu')),
            );
          }
        },
      ),
      onLongPress: () => _confirmDelete(context, doc),
    );
  }

  Future<void> _confirmDelete(BuildContext context, DocumentModel doc) async {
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

    if (confirmed == true && context.mounted) {
      await context.read<DocumentProvider>().deleteFile(doc);
    }
  }

  IconData _iconFor(String ext) {
    switch (ext) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'pptx':
        return Icons.slideshow;
      case 'xls':
      case 'xlsx':
        return Icons.table_chart_outlined;
      case 'txt':
        return Icons.notes_outlined;
      case 'zip':
        return Icons.folder_zip;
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

  Color _iconColor(String ext) {
    switch (ext) {
      case 'pdf':
        return Colors.red[600]!;
      case 'pptx':
        return Colors.orange[600]!;
      case 'xls':
      case 'xlsx':
        return Colors.green[600]!;
      case 'txt':
        return Colors.blueGrey[600]!;
      case 'zip':
        return Colors.brown[600]!;
      case 'png':
      case 'jpg':
      case 'jpeg':
        return Colors.purple[600]!;
      case 'docx':
        return Colors.blue[600]!;
      default:
        return Colors.blue[600]!;
    }
  }
}
