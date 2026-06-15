import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/peer_review_model.dart';
import '../../providers/user_provider.dart';
import '../../providers/peer_review_provider.dart';
import '../../providers/group_provider.dart';
import '../../services/peer_review_service.dart';
import '../../widgets/common/star_rating_widget.dart';
import '../../widgets/common/user_avatar_widget.dart';

// PeerReviewScreen: màn hình đánh giá đồng đội trong nhóm
// 3 tabs: Submit Review (student) / View Results (lecturer)
class PeerReviewScreen extends StatefulWidget {
  const PeerReviewScreen({super.key});

  @override
  State<PeerReviewScreen> createState() => _PeerReviewScreenState();
}

class _PeerReviewScreenState extends State<PeerReviewScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String? _selectedGroupId;
  String? _selectedCourseId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initData();
    });
  }

  void _initData() {
    final userProvider = context.read<UserProvider>();
    final peerProvider = context.read<PeerReviewProvider>();

    // Load user's first registered group (simplified: just use first group)
    final groupProvider = context.read<GroupProvider>();
    if (groupProvider.myGroups.isNotEmpty) {
      final group = groupProvider.myGroups.first;
      _selectedGroupId = group.id;
      _selectedCourseId = group.courseId;

      if (userProvider.currentUser?.isStudent == true) {
        peerProvider.loadMyReviewStatus(group.id, userProvider.currentUser!.id);
      } else if (userProvider.currentUser?.isLecturer == true) {
        peerProvider.loadGroupReviews(group.id);
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final currentUser = userProvider.currentUser;
    if (currentUser == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Đánh giá đồng đội'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: currentUser.isStudent ? 'Gửi đánh giá' : 'Xem kết quả'),
            const Tab(text: 'Kết quả nhóm'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: Submit Review (student) / Results summary (lecturer)
          currentUser.isStudent
              ? _StudentSubmitTab(
                  groupId: _selectedGroupId,
                  courseId: _selectedCourseId,
                )
              : _LecturerResultsTab(groupId: _selectedGroupId),
          // Tab 2: Detailed group results
          _GroupResultsTab(groupId: _selectedGroupId),
        ],
      ),
    );
  }
}

// _StudentSubmitTab: tab gửi đánh giá cho sinh viên
class _StudentSubmitTab extends StatefulWidget {
  final String? groupId;
  final String? courseId;

  const _StudentSubmitTab({this.groupId, this.courseId});

  @override
  State<_StudentSubmitTab> createState() => _StudentSubmitTabState();
}

class _StudentSubmitTabState extends State<_StudentSubmitTab> {
  final Map<String, Map<String, int>> _ratings = {};
  final Map<String, TextEditingController> _comments = {};
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized && widget.groupId != null) {
      _initializeRatings();
      _initialized = true;
    }
  }

  void _initializeRatings() {
    final groupProvider = context.read<GroupProvider>();
    final userProvider = context.read<UserProvider>();
    final currentUserId = userProvider.currentUser?.id ?? '';

    final group = groupProvider.myGroups
        .where((g) => g.id == widget.groupId)
        .firstOrNull;
    if (group == null) return;

    final members = group.memberIds.where((id) => id != currentUserId).toList();
    for (final id in members) {
      _ratings[id] = {'contribution': 3, 'cooperation': 3, 'punctuality': 3};
      _comments[id] = TextEditingController();
    }
  }

  @override
  void dispose() {
    for (final c in _comments.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    final peerProvider = context.read<PeerReviewProvider>();
    final userProvider = context.read<UserProvider>();
    final currentUser = userProvider.currentUser;
    if (currentUser == null ||
        widget.groupId == null ||
        widget.courseId == null) {
      return;
    }

    final memberReviews = _ratings.entries.map((entry) {
      return GroupMemberReview(
        revieweeId: entry.key,
        displayName:
            entry.key, // Fallback, actual lookup would need UserService
        contribution: entry.value['contribution'] ?? 3,
        cooperation: entry.value['cooperation'] ?? 3,
        punctuality: entry.value['punctuality'] ?? 3,
        comment: _comments[entry.key]?.text ?? '',
      );
    }).toList();

    final success = await peerProvider.submitReviews(
      groupId: widget.groupId!,
      courseId: widget.courseId!,
      reviewerId: currentUser.id,
      memberReviews: memberReviews,
    );

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã gửi đánh giá thành công!')),
        );
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Lỗi: ${peerProvider.error}')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final peerProvider = context.watch<PeerReviewProvider>();
    final userProvider = context.watch<UserProvider>();
    final currentUserId = userProvider.currentUser?.id ?? '';

    if (peerProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (peerProvider.hasSubmitted) {
      return _buildSubmittedState();
    }

    if (widget.groupId == null) {
      return const Center(child: Text('Bạn chưa tham gia nhóm nào'));
    }

    final groupProvider = context.read<GroupProvider>();
    final group = groupProvider.myGroups
        .where((g) => g.id == widget.groupId)
        .firstOrNull;
    if (group == null) return const SizedBox();

    final members = group.memberIds.where((id) => id != currentUserId).toList();
    if (members.isEmpty) {
      return const Center(child: Text('Không có thành viên để đánh giá'));
    }

    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: members.length,
            separatorBuilder: (_, __) => const Divider(height: 24),
            itemBuilder: (_, i) {
              final memberId = members[i];
              final memberUser = userProvider.currentUser; // Simplified
              return _buildMemberCard(
                memberId,
                memberUser?.displayName ?? 'Thành viên',
              );
            },
          ),
        ),
        _buildBottomBar(),
      ],
    );
  }

  Widget _buildMemberCard(String memberId, String displayName) {
    final r = _ratings[memberId];
    if (r == null) return const SizedBox();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                UserAvatarWidget(displayName: displayName, size: 40),
                const SizedBox(width: 10),
                Text(
                  displayName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            StarRatingWidget(
              label: 'Đóng góp',
              rating: r['contribution']!,
              onChanged: (v) => setState(() => r['contribution'] = v),
            ),
            const SizedBox(height: 10),
            StarRatingWidget(
              label: 'Hợp tác',
              rating: r['cooperation']!,
              onChanged: (v) => setState(() => r['cooperation'] = v),
            ),
            const SizedBox(height: 10),
            StarRatingWidget(
              label: 'Đúng giờ',
              rating: r['punctuality']!,
              onChanged: (v) => setState(() => r['punctuality'] = v),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _comments[memberId],
              decoration: const InputDecoration(
                labelText: 'Nhận xét (tùy chọn)',
                hintText: 'Nhập nhận xét...',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: ElevatedButton(
          onPressed: _submit,
          child: const Text('Gửi đánh giá'),
        ),
      ),
    );
  }

  Widget _buildSubmittedState() {
    final submitted = context.watch<PeerReviewProvider>().mySubmittedReviews;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Icon(Icons.check_circle, size: 64, color: Colors.green),
        const SizedBox(height: 16),
        const Center(
          child: Text(
            'Bạn đã gửi đánh giá',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 8),
        const Center(child: Text('Cảm ơn bạn đã đánh giá đồng đội!')),
        if (submitted.isNotEmpty) ...[
          const SizedBox(height: 24),
          const Text(
            'Đánh giá đã gửi',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          ...submitted.map(_buildSubmittedReviewCard),
        ],
      ],
    );
  }

  Widget _buildSubmittedReviewCard(PeerReviewModel review) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: const Icon(Icons.rate_review_outlined),
        title: Text('Thành viên: ${review.revieweeId}'),
        subtitle: Text(
          'Đóng góp ${review.contribution}/5 • Hợp tác ${review.cooperation}/5 • Đúng giờ ${review.punctuality}/5',
        ),
      ),
    );
  }
}

// _LecturerResultsTab: tab xem kết quả cho giảng viên (bar chart summary)
class _LecturerResultsTab extends StatelessWidget {
  final String? groupId;

  const _LecturerResultsTab({this.groupId});

  @override
  Widget build(BuildContext context) {
    final peerProvider = context.watch<PeerReviewProvider>();

    if (peerProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final stats = peerProvider.groupStats;
    if (stats == null || stats.totalReviews == 0) {
      return const Center(child: Text('Chưa có đánh giá nào'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStatsCard(stats),
          const SizedBox(height: 16),
          _buildBarChart(stats),
        ],
      ),
    );
  }

  Widget _buildStatsCard(PeerReviewStats stats) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tổng quan nhóm',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem('Tổng đánh giá', stats.totalReviews.toString()),
                _buildStatItem(
                  'Đóng góp',
                  stats.avgContribution.toStringAsFixed(1),
                ),
                _buildStatItem(
                  'Hợp tác',
                  stats.avgCooperation.toStringAsFixed(1),
                ),
                _buildStatItem(
                  'Đúng giờ',
                  stats.avgPunctuality.toStringAsFixed(1),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildBarChart(PeerReviewStats stats) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Điểm trung bình theo tiêu chí',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            _buildBarRow('Đóng góp', stats.avgContribution),
            const SizedBox(height: 8),
            _buildBarRow('Hợp tác', stats.avgCooperation),
            const SizedBox(height: 8),
            _buildBarRow('Đúng giờ', stats.avgPunctuality),
          ],
        ),
      ),
    );
  }

  Widget _buildBarRow(String label, double value) {
    return Row(
      children: [
        SizedBox(
          width: 80,
          child: Text(label, style: const TextStyle(fontSize: 13)),
        ),
        Expanded(
          child: Stack(
            children: [
              Container(
                height: 20,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              FractionallySizedBox(
                widthFactor: (value / 5.0).clamp(0.0, 1.0),
                child: Container(
                  height: 20,
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 30,
          child: Text(
            value.toStringAsFixed(1),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

// _GroupResultsTab: tab chi tiết kết quả đánh giá theo từng thành viên
class _GroupResultsTab extends StatelessWidget {
  final String? groupId;

  const _GroupResultsTab({this.groupId});

  @override
  Widget build(BuildContext context) {
    final peerProvider = context.watch<PeerReviewProvider>();

    if (peerProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final reviewsByReviewee = peerProvider.reviewsByReviewee;
    if (reviewsByReviewee.isEmpty) {
      return const Center(child: Text('Chưa có đánh giá nào'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: reviewsByReviewee.length,
      itemBuilder: (context, index) {
        final revieweeId = reviewsByReviewee.keys.elementAt(index);
        final reviews = reviewsByReviewee[revieweeId]!;
        return _buildRevieweeCard(revieweeId, reviews);
      },
    );
  }

  Widget _buildRevieweeCard(String revieweeId, List<PeerReviewModel> reviews) {
    // Calculate average for this reviewee
    double avgContrib = 0, avgCoop = 0, avgPunct = 0;
    for (final r in reviews) {
      avgContrib += r.contribution;
      avgCoop += r.cooperation;
      avgPunct += r.punctuality;
    }
    final count = reviews.length;
    if (count > 0) {
      avgContrib /= count;
      avgCoop /= count;
      avgPunct /= count;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                UserAvatarWidget(displayName: revieweeId, size: 40),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Thành viên (ẩn danh)',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        '$count đánh giá',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildScoreRow('Đóng góp', avgContrib),
            const SizedBox(height: 4),
            _buildScoreRow('Hợp tác', avgCoop),
            const SizedBox(height: 4),
            _buildScoreRow('Đúng giờ', avgPunct),
            if (reviews.isNotEmpty && reviews.first.comment.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                '"${reviews.first.comment}"',
                style: TextStyle(
                  fontStyle: FontStyle.italic,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildScoreRow(String label, double value) {
    return Row(
      children: [
        SizedBox(
          width: 80,
          child: Text(label, style: const TextStyle(fontSize: 13)),
        ),
        ...List.generate(5, (i) {
          return Icon(
            i < value.round() ? Icons.star : Icons.star_border,
            size: 16,
            color: Colors.amber,
          );
        }),
        const SizedBox(width: 4),
        Text(
          value.toStringAsFixed(1),
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),
      ],
    );
  }
}
