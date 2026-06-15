import 'package:flutter/material.dart';
import '../../models/topic_model.dart';
import 'status_badge_widget.dart';

// StatelessWidget: widget không có trạng thái
// TopicCardWidget hiển thị thẻ tóm tắt một đề tài nghiên cứu/dự án
// Bao gồm: độ khó, trạng thái, tên, công nghệ và số nhóm đã đăng ký
class TopicCardWidget extends StatelessWidget {
  final TopicModel topic; // dữ liệu đề tài cần hiển thị
  final VoidCallback? onTap; // hàm gọi khi nhấn vào thẻ
  final VoidCallback? onDelete; // hàm gọi khi nhấn nút xóa

  const TopicCardWidget({
    super.key,
    required this.topic,
    this.onTap,
    this.onDelete,
  });

  // build(): tạo ra thẻ đề tài
  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: badge độ khó, badge trạng thái, số nhóm đã đăng ký
              _buildHeader(),
              const SizedBox(height: 8),
              // Tên đề tài, tối đa 2 dòng
              Text(
                topic.title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              // Các chip công nghệ sử dụng (Flutter, Firebase, ...)
              _buildTechTags(),
              const SizedBox(height: 8),
              // Footer: tên giảng viên và thanh tiến độ slot
              _buildFooter(),
            ],
          ),
        ),
      ),
    );
  }

  // _buildHeader: tạo hàng đầu gồm badge độ khó, trạng thái và số nhóm
  Widget _buildHeader() {
    // Khi topic đã đầy (isFull=true), hiển thị badge "Đầy chỗ" bất kể status field
    // Lý do: status field có thể vẫn là 'available' khi currentGroups >= maxGroups
    final effectiveStatus = topic.isFull ? 'full' : topic.status;
    return Row(
      children: [
        // Badge độ khó: "Dễ", "Trung bình", "Khó"
        StatusBadgeWidget(status: topic.difficulty),
        const SizedBox(width: 8),
        // Badge trạng thái: "Còn chỗ", "Đầy chỗ", "Đã đóng" (dựa vào effectiveStatus)
        StatusBadgeWidget(status: effectiveStatus),
        // Spacer: đẩy thông tin số nhóm sang phải
        const Spacer(),
        // Nút xóa chỉ hiển thị khi có callback onDelete
        if (onDelete != null)
          IconButton(
            icon: const Icon(Icons.delete_outline, size: 20),
            onPressed: onDelete,
            tooltip: 'Xóa đề tài',
            color: Colors.red[400],
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        const SizedBox(width: 8),
        // Số nhóm hiện tại / tổng số nhóm tối đa
        Text(
          '${topic.currentGroups}/${topic.maxGroups} nhóm',
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
      ],
    );
  }

  // _buildTechTags: tạo hàng các chip công nghệ của đề tài
  Widget _buildTechTags() {
    final techs = topic.technologies;
    // Hiển thị tối đa 3 tag; nếu có nhiều hơn thì hiện "+N"
    final displayCount = techs.length > 3 ? 3 : techs.length;
    // Số tag bị ẩn đi
    final overflow = techs.length - displayCount;

    // Wrap: giống Row nhưng tự xuống dòng khi hết không gian ngang
    return Wrap(
      spacing: 6, // khoảng cách ngang giữa các chip
      runSpacing: 4, // khoảng cách dọc giữa các hàng chip
      children: [
        // Tạo chip cho mỗi công nghệ (tối đa 3 cái)
        ...techs
            .take(displayCount)
            .map(
              (tech) => Chip(
                label: Text(tech),
                labelStyle: const TextStyle(fontSize: 11, color: Colors.black87),
                backgroundColor: Colors.grey[200],
                // EdgeInsets.zero: bỏ padding mặc định của Chip để chip nhỏ hơn
                padding: EdgeInsets.zero,
                // VisualDensity.compact: giảm kích thước chip
                visualDensity: VisualDensity.compact,
              ),
            ),
        // Chip "+N" nếu có tag bị ẩn
        if (overflow > 0)
          Chip(
            label: Text('+$overflow'),
            labelStyle: const TextStyle(fontSize: 11, color: Colors.black87),
            backgroundColor: Colors.grey[200],
            padding: EdgeInsets.zero,
            visualDensity: VisualDensity.compact,
          ),
      ],
    );
  }

  // _buildFooter: thanh tiến độ slot nhóm (không hiển thị số nhóm vì đã có ở header)
  Widget _buildFooter() {
    return Row(
      children: [
        // Icon placeholder để căn chỉnh
        Icon(Icons.group_outlined, size: 14, color: Colors.grey[500]),
        const SizedBox(width: 8),
        // Thanh tiến độ hiển thị tỉ lệ slot đã được đăng ký
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: topic.maxGroups > 0
                  ? topic.currentGroups / topic.maxGroups
                  : 0,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(
                topic.isFull ? Colors.red : Colors.green,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
