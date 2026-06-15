import 'package:flutter/widgets.dart';
import '../models/registration_model.dart';
import '../services/registration_service.dart';

// RegistrationProvider: quản lý trạng thái danh sách đăng ký đề tài
class RegistrationProvider extends ChangeNotifier {
  List<RegistrationModel> _registrations = [];
  bool _isLoading = false;
  String? _error;

  List<RegistrationModel> get registrations =>
      List.unmodifiable(_registrations);
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Getter lọc theo trạng thái — dùng cho RegistrationApprovalScreen tabs
  List<RegistrationModel> get pending =>
      _registrations.where((r) => r.isPending).toList();
  List<RegistrationModel> get approved =>
      _registrations.where((r) => r.isApproved).toList();
  List<RegistrationModel> get rejected =>
      _registrations.where((r) => r.isRejected).toList();

  // loadAll: tải tất cả đơn đăng ký (giảng viên dùng để duyệt)
  Future<void> loadAll() async {
    _isLoading = true;
    _error = null;
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
    try {
      _registrations = await RegistrationService.instance.getAllRegistrations();
    } catch (e) {
      _error = 'Không thể tải danh sách đăng ký';
    }
    _isLoading = false;
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
  }

  // reload: tải lại (dùng cho pull-to-refresh)
  Future<void> reload() => loadAll();

  // getActiveForGroup: lấy đơn đang hoạt động của nhóm (không lưu state)
  Future<RegistrationModel?> getActiveForGroup(String groupId) =>
      RegistrationService.instance.getActiveRegistrationForGroup(groupId);

  // submit: nộp đơn đăng ký, trả về ID document mới
  Future<String> submit(RegistrationModel reg) =>
      RegistrationService.instance.submitRegistration(reg);

  // approve: duyệt đơn, cập nhật state local ngay để UI phản hồi nhanh
  // topicId dùng để tăng currentGroups của đề tài tương ứng
  Future<void> approve(String id, String lecturerId) async {
    final idx = _registrations.indexWhere((r) => r.id == id);
    final topicId = idx != -1 ? _registrations[idx].topicId : '';
    await RegistrationService.instance.approveRegistration(
      id,
      lecturerId,
      topicId,
    );
    if (idx != -1) {
      _registrations[idx].status = 'approved';
      _registrations[idx].reviewedBy = lecturerId;
      WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
    }
  }

  // reject: từ chối đơn, cập nhật state local ngay
  Future<void> reject(String id, String lecturerId, String reason) async {
    await RegistrationService.instance.rejectRegistration(
      id,
      lecturerId,
      reason,
    );
    final idx = _registrations.indexWhere((r) => r.id == id);
    if (idx != -1) {
      _registrations[idx].status = 'rejected';
      _registrations[idx].rejectionReason = reason;
      WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
    }
  }

  // cancel: hủy đơn đăng ký
  Future<void> cancel(String id) async {
    await RegistrationService.instance.cancelRegistration(id);
    final idx = _registrations.indexWhere((r) => r.id == id);
    if (idx != -1) {
      _registrations[idx].status = 'cancelled';
      WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
    }
  }
}
