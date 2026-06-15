import 'topic_attachment_model.dart';

/* TopicModel: class đại diện cho một đề tài (topic) trong hệ thống.
   Mỗi đề tài thuộc về một môn học, do giảng viên tạo hoặc sinh viên đề xuất.
   Theo dõi số nhóm đã đăng ký và còn trống để kiểm soát việc đăng ký. */
class TopicModel {
  // Private fields — bên ngoài chỉ đọc qua getter
  String _id;
  String _courseId;
  String _title;
  String _description;
  // List<String>: danh sách tên công nghệ sử dụng (Flutter, Firebase, ...)
  List<String> _technologies;
  String _difficulty; // 'easy' | 'medium' | 'hard'
  int _maxGroups; // số nhóm tối đa được đăng ký đề tài này
  int _currentGroups; // số nhóm đã đăng ký hiện tại
  String _lecturerId;
  bool _isCustom; // true = đề tài do sinh viên đề xuất, false = đề tài chuẩn
  String _proposedBy; // uid sinh viên đề xuất theo backend REST
  String _status; // 'available' | 'full' | 'closed'
  String _proposingGroupId; // ID nhóm đề xuất (chỉ dùng khi isCustom = true)
  String _proposingGroupName; // tên nhóm đề xuất do backend trả về
  List<TopicAttachmentModel> _attachments;

  // Default constructor: đề tài rỗng với độ khó mặc định 'medium'
  TopicModel()
    : _id = '',
      _courseId = '',
      _title = '',
      _description = '',
      _technologies = [],
      _difficulty = 'medium',
      _maxGroups = 3,
      _currentGroups = 0,
      _lecturerId = '',
      _isCustom = false,
      _proposedBy = '',
      _status = 'available',
      _proposingGroupId = '',
      _proposingGroupName = '',
      _attachments = [];

  /* Named constructor .full(): tạo đề tài với đầy đủ thông tin.
     `const []` là default value an toàn cho List (tránh shared mutable state). */
  TopicModel.full({
    required String id,
    required String courseId,
    required String title,
    String description = '',
    List<String> technologies = const [],
    String difficulty = 'medium',
    int maxGroups = 3,
    int currentGroups = 0,
    String lecturerId = '',
    bool isCustom = false,
    String proposedBy = '',
    String status = 'available',
    String proposingGroupId = '',
    String proposingGroupName = '',
    List<TopicAttachmentModel> attachments = const [],
  }) : _id = id,
       _courseId = courseId,
       _title = title,
       _description = description,
       // List.from(): tạo bản sao mới để tránh chia sẻ tham chiếu với list gốc
       _technologies = List<String>.from(technologies),
       _difficulty = difficulty,
       _maxGroups = maxGroups,
       _currentGroups = currentGroups,
       _lecturerId = lecturerId,
       _isCustom = isCustom,
       _proposedBy = proposedBy,
       _status = status,
       _proposingGroupId = proposingGroupId,
       _proposingGroupName = proposingGroupName,
       _attachments = List<TopicAttachmentModel>.from(attachments);

  // Getters cơ bản: cho phép đọc từng field từ bên ngoài
  String get id => _id;
  String get courseId => _courseId;
  String get title => _title;
  String get description => _description;
  // List.unmodifiable(): ngăn code bên ngoài gọi .add()/.remove() trực tiếp
  List<String> get technologies => List.unmodifiable(_technologies);
  String get difficulty => _difficulty;
  int get maxGroups => _maxGroups;
  int get currentGroups => _currentGroups;
  String get lecturerId => _lecturerId;
  bool get isCustom => _isCustom;
  String get proposedBy => _proposedBy;
  String get status => _status;
  String get proposingGroupId => _proposingGroupId;
  String get proposingGroupName => _proposingGroupName;
  List<TopicAttachmentModel> get attachments => List.unmodifiable(_attachments);

  /* Computed getters (getters tính toán từ các field khác):
     isFull: true khi đã đủ số nhóm đăng ký
     isAvailable: còn chỗ VÀ trạng thái đang 'available'
     remainingSlots: số chỗ còn trống để tính toán UI */
  bool get isFull => _currentGroups >= _maxGroups;
  bool get isAvailable => _status == 'available' && !isFull;
  int get remainingSlots => _maxGroups - _currentGroups;

  // Setters với validation
  set title(String value) {
    // Tiêu đề không được rỗng
    if (value.isNotEmpty) _title = value;
  }

  // Setters đơn giản
  set description(String value) => _description = value;
  set lecturerId(String value) => _lecturerId = value;
  set isCustom(bool value) => _isCustom = value;
  set proposedBy(String value) => _proposedBy = value;

  set difficulty(String value) {
    // Chỉ chấp nhận 3 mức độ: easy, medium, hard
    if (['easy', 'medium', 'hard'].contains(value)) _difficulty = value;
  }

  set status(String value) {
    // Chỉ chấp nhận 3 trạng thái hợp lệ
    if (['available', 'full', 'closed'].contains(value)) _status = value;
  }

  set maxGroups(int value) {
    // Số nhóm tối đa phải là số dương
    if (value > 0) _maxGroups = value;
  }

  set currentGroups(int value) {
    // Số nhóm hiện tại không thể âm
    if (value >= 0) _currentGroups = value;
  }

  /* Method addTechnology(): thêm công nghệ vào danh sách.
     Kiểm tra: chuỗi không rỗng VÀ chưa tồn tại trong list (tránh trùng). */
  void addTechnology(String tech) {
    if (tech.isNotEmpty && !_technologies.contains(tech)) {
      _technologies.add(tech);
    }
  }

  // fromFirestore: tạo TopicModel từ dữ liệu Firestore document
  static TopicModel fromFirestore(Map<String, dynamic> data, String id) {
    return TopicModel.full(
      id: id,
      courseId: data['courseId'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      technologies: List<String>.from(data['technologies'] ?? []),
      difficulty: data['difficulty'] ?? 'medium',
      maxGroups: (data['maxGroups'] as num?)?.toInt() ?? 3,
      currentGroups: (data['currentGroups'] as num?)?.toInt() ?? 0,
      lecturerId: data['lecturerId'] ?? '',
      isCustom: data['isCustom'] ?? false,
      proposedBy: data['proposedBy'] ?? '',
      status: data['status'] ?? 'available',
      proposingGroupId: data['proposingGroupId'] ?? '',
      proposingGroupName: data['proposingGroupName'] ?? '',
      attachments: const [],
    );
  }

  // toFirestore: chuyển TopicModel thành Map để ghi lên Firestore
  Map<String, dynamic> toFirestore() => {
    'courseId': _courseId,
    'title': _title,
    'description': _description,
    'technologies': _technologies,
    'difficulty': _difficulty,
    'maxGroups': _maxGroups,
    'currentGroups': _currentGroups,
    'lecturerId': _lecturerId,
    'isCustom': _isCustom,
    'proposedBy': _proposedBy,
    'status': _status,
    'proposingGroupId': _proposingGroupId,
    'proposingGroupName': _proposingGroupName,
  };

  // @override toString(): dùng để debug, in ra thông tin chính của đề tài
  @override
  String toString() =>
      'TopicModel(id: $_id, title: $_title, difficulty: $_difficulty, status: $_status)';
}
