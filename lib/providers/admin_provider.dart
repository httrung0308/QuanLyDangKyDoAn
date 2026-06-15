import 'package:flutter/widgets.dart';
import '../services/admin_service.dart';

// AdminStats: dữ liệu thống kê cho admin dashboard
class AdminStats {
  final int studentCount;
  final int lecturerCount;
  final int courseCount;
  final int pendingCount;
  final int registeredCount;
  final int unregisteredCount;

  AdminStats({
    this.studentCount = 0,
    this.lecturerCount = 0,
    this.courseCount = 0,
    this.pendingCount = 0,
    this.registeredCount = 0,
    this.unregisteredCount = 0,
  });
}

// AdminProvider: quản lý thống kê admin từ REST backend
class AdminProvider extends ChangeNotifier {
  AdminStats _stats = AdminStats();
  bool _isLoading = false;
  String? _error;

  AdminStats get stats => _stats;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
    try {
      final data = await AdminService.instance.getDashboardStats();
      final students = _readInt(data, 'students');
      final totalGroups = _readInt(data, 'totalGroups');
      final registeredGroups = _readInt(data, 'registeredGroups');
      _stats = AdminStats(
        studentCount: students,
        lecturerCount: _readInt(data, 'lecturers'),
        courseCount: _readInt(data, 'activeCourses'),
        pendingCount: _readInt(data, 'pendingRegistrations'),
        registeredCount: registeredGroups,
        unregisteredCount: totalGroups > registeredGroups
            ? totalGroups - registeredGroups
            : 0,
      );
    } catch (e) {
      _error = 'Không thể tải thống kê';
    }
    _isLoading = false;
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
  }

  Future<void> reload() => load();

  int _readInt(Map<String, dynamic> data, String key) {
    return (data[key] as num?)?.toInt() ?? 0;
  }
}
