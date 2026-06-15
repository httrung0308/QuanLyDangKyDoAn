import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/course_model.dart';
import '../../models/topic_model.dart';
import '../../providers/topic_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/course_service.dart' as svc;
import '../../utils/app_constants.dart';
import '../../widgets/common/filter_chip_bar_widget.dart';
import '../../widgets/common/confirm_dialog_actions.dart';
import '../../widgets/common/search_bar_widget.dart';
import '../../widgets/common/topic_card_widget.dart';

// TopicListScreen: màn hình danh sách đề tài với bộ lọc độ khó và trạng thái
// Có thể nhận course để lọc đề tài theo môn học, hoặc hiện tất cả
class TopicListScreen extends StatefulWidget {
  // course nullable: nếu truyền vào sẽ lọc theo môn học đó
  final CourseModel? course;
  const TopicListScreen({super.key, this.course});

  @override
  State<TopicListScreen> createState() => _TopicListScreenState();
}

class _TopicListScreenState extends State<TopicListScreen> {
  // Bộ lọc theo độ khó và trạng thái slot
  String _diffFilter = 'Tất cả';
  String _statusFilter = 'Tất cả';
  String _searchQuery = '';

  static const _diffFilters = ['Tất cả', 'Dễ', 'Trung bình', 'Khó'];
  static const _statusFilters = ['Tất cả', 'Còn slot', 'Đầy'];

  // _localProvider: mỗi TopicListScreen có provider riêng để tránh state collision
  late final TopicProvider _localProvider;

  @override
  void initState() {
    super.initState();
    _localProvider = TopicProvider();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final courseId = widget.course?.id ?? '';
      // Nếu không có courseId, không tải — màn hình này luôn cần course
      if (courseId.isNotEmpty) _localProvider.load(courseId);
    });
  }

  @override
  void dispose() {
    _localProvider.dispose();
    super.dispose();
  }

  bool get _isLecturer {
    final user = context.read<UserProvider>().currentUser;
    return user != null && (user.isLecturer || user.isAdmin);
  }

  Future<void> _handleDeleteTopic(TopicModel topic) async {
    final requiresReason =
        topic.currentGroups > 0 && topic.status != 'rejected';
    final cancellationReason = await showDialog<String>(
      context: context,
      builder: (ctx) {
        var reason = '';
        var showReasonError = false;
        return StatefulBuilder(
          builder: (ctx, setDialogState) => AlertDialog(
            title: const Text('Xóa đề tài'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bạn có chắc muốn xóa đề tài "${topic.title}" không?\n'
                  '${requiresReason ? 'Các nhóm đã đăng ký sẽ được thông báo về việc hủy đề tài.' : 'Hành động này không thể hoàn tác.'}',
                ),
                if (requiresReason) ...[
                  const SizedBox(height: 16),
                  TextField(
                    autofocus: true,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: 'Lý do hủy đề tài',
                      alignLabelWithHint: true,
                      errorText: showReasonError ? 'Vui lòng nhập lý do' : null,
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (value) => reason = value,
                  ),
                ],
                const SizedBox(height: 20),
                ConfirmDialogActions(
                  confirmText: 'Xóa',
                  destructive: true,
                  onCancel: () => Navigator.pop(ctx),
                  onConfirm: () {
                    final trimmedReason = reason.trim();
                    if (requiresReason && trimmedReason.isEmpty) {
                      setDialogState(() => showReasonError = true);
                      return;
                    }
                    FocusScope.of(ctx).unfocus();
                    Navigator.pop(ctx, trimmedReason);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );

    if (cancellationReason == null) return;
    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    try {
      await svc.CourseService.instance.deleteTopic(
        topic.id,
        notifyGroups: requiresReason,
        cancellationReason: cancellationReason,
      );
      if (context.mounted) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              requiresReason
                  ? 'Đã xóa đề tài và thông báo cho các nhóm.'
                  : 'Đã xóa đề tài.',
            ),
          ),
        );
        _localProvider.reload(widget.course?.id ?? '');
      }
    } catch (e) {
      if (context.mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  // _applyFilters: lọc danh sách đề tài theo bộ lọc hiện tại
  List<TopicModel> _applyFilters(List<TopicModel> topics) {
    var list = topics;

    // Lọc theo độ khó (so sánh với giá trị tiếng Anh trong model)
    if (_diffFilter == 'Dễ') {
      list = list.where((t) => t.difficulty == 'easy').toList();
    }
    if (_diffFilter == 'Trung bình') {
      list = list.where((t) => t.difficulty == 'medium').toList();
    }
    if (_diffFilter == 'Khó') {
      list = list.where((t) => t.difficulty == 'hard').toList();
    }

    // Lọc theo trạng thái slot
    if (_statusFilter == 'Còn slot') {
      list = list.where((t) => !t.isFull).toList(); // ! = phủ định
    }
    if (_statusFilter == 'Đầy') list = list.where((t) => t.isFull).toList();

    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list.where((t) => t.title.toLowerCase().contains(q)).toList();
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    // Tiêu đề động: nếu có course thì hiện tên môn, không thì hiện "Danh sách Đề tài"
    final title = widget.course != null
        ? 'Đề tài - ${widget.course!.code}'
        : 'Danh sách Đề tài';

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      // FloatingActionButton: nút tròn nổi ở góc dưới phải
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        onPressed: () async {
          // Truyền courseId để form biết đề tài thuộc môn học nào
          final added = await Navigator.pushNamed(
            context,
            '/topics/form',
            arguments: widget.course?.id ?? '',
          );
          // Nếu đã lưu (added == true), reload danh sách đề tài
          if (added == true && widget.course != null) {
            _localProvider.reload(widget.course!.id);
          }
        },
        tooltip: 'Thêm đề tài',
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: SearchBarWidget(
              hintText: 'Tìm đề tài...',
              onChanged: (q) => setState(() => _searchQuery = q),
            ),
          ),
          const SizedBox(height: 6),
          // 2 hàng FilterChip: lọc theo độ khó
          FilterChipBarWidget(
            options: _diffFilters,
            selected: _diffFilter,
            onSelected: (f) => setState(() => _diffFilter = f),
          ),
          const SizedBox(height: 4),
          // lọc theo trạng thái slot
          FilterChipBarWidget(
            options: _statusFilters,
            selected: _statusFilter,
            onSelected: (f) => setState(() => _statusFilter = f),
          ),
          const SizedBox(height: 8),
          Expanded(child: _buildList()),
        ],
      ),
    );
  }

  // _buildList: dùng _localProvider cục bộ — tránh collision với màn hình khác
  Widget _buildList() {
    return ListenableBuilder(
      listenable: _localProvider,
      builder: (context, _) {
        if (_localProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (_localProvider.error != null) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _localProvider.error!,
                  style: TextStyle(color: Colors.red[700]),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () =>
                      _localProvider.reload(widget.course?.id ?? ''),
                  child: const Text('Thử lại'),
                ),
              ],
            ),
          );
        }
        final topics = _applyFilters(_localProvider.topics);
        if (topics.isEmpty) {
          return const Center(child: Text('Không tìm thấy đề tài.'));
        }
        return RefreshIndicator(
          onRefresh: () => _localProvider.reload(widget.course?.id ?? ''),
          child: ListView.builder(
            itemCount: topics.length,
            itemBuilder: (context, index) => TopicCardWidget(
              topic: topics[index],
              onTap: () => Navigator.pushNamed(
                context,
                AppConstants.routeTopicDetail,
                arguments: topics[index],
              ),
              onDelete: _isLecturer
                  ? () => _handleDeleteTopic(topics[index])
                  : null,
            ),
          ),
        );
      },
    );
  }
}
