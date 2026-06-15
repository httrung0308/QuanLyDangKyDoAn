import 'package:cloud_firestore/cloud_firestore.dart';
import 'user_model.dart';

/* FriendshipStatus: enum representing friendship relationship states.
   - pending: request sent, awaiting acceptance
   - accepted: friendship confirmed
   - declined: request rejected */
enum FriendshipStatus { pending, accepted, declined }

/* FriendshipModel: class representing friend relationship between two users.
   When student A sends friend request to B, a FriendshipModel is created
   with status = 'pending'. After B accepts, status becomes 'accepted'.
   This is a directional relationship: senderId is the requester. */
class FriendshipModel {
  // Private fields
  String _id;
  String _senderId;
  String _receiverId;
  FriendshipStatus _status;
  DateTime _createdAt;
  DateTime _updatedAt;
  UserModel? _otherUser;

  // Default constructor
  FriendshipModel()
    : _id = '',
      _senderId = '',
      _receiverId = '',
      _status = FriendshipStatus.pending,
      _createdAt = DateTime.now(),
      _updatedAt = DateTime.now(),
      _otherUser = null;

  // Named constructor .full()
  FriendshipModel.full({
    required String id,
    required String senderId,
    required String receiverId,
    FriendshipStatus status = FriendshipStatus.pending,
    DateTime? createdAt,
    DateTime? updatedAt,
    UserModel? otherUser,
  }) : _id = id,
       _senderId = senderId,
       _receiverId = receiverId,
       _status = status,
       _createdAt = createdAt ?? DateTime.now(),
       _updatedAt = updatedAt ?? DateTime.now(),
       _otherUser = otherUser;

  // Getters
  String get id => _id;
  String get senderId => _senderId;
  String get receiverId => _receiverId;
  FriendshipStatus get status => _status;
  DateTime get createdAt => _createdAt;
  DateTime get updatedAt => _updatedAt;
  UserModel? get otherUser => _otherUser;

  // String status for Firestore compatibility
  String get statusString {
    switch (_status) {
      case FriendshipStatus.pending:
        return 'pending';
      case FriendshipStatus.accepted:
        return 'accepted';
      case FriendshipStatus.declined:
        return 'declined';
    }
  }

  // Computed getters for UI checks
  bool get isPending => _status == FriendshipStatus.pending;
  bool get isAccepted => _status == FriendshipStatus.accepted;
  bool get isDeclined => _status == FriendshipStatus.declined;

  set status(FriendshipStatus value) {
    _status = value;
    _updatedAt = DateTime.now();
  }

  // fromFirestore: create FriendshipModel from Firestore document data
  static FriendshipModel fromFirestore(Map<String, dynamic> data, String id) {
    return FriendshipModel.full(
      id: id,
      senderId: data['senderId'] ?? '',
      receiverId: data['receiverId'] ?? '',
      status: _statusFromString(data['status']),
      createdAt: _parseDateTime(data['createdAt']),
      updatedAt: _parseDateTime(data['updatedAt']),
    );
  }

  // toFirestore: convert to Map for Firestore storage
  Map<String, dynamic> toFirestore() => {
    'senderId': _senderId,
    'receiverId': _receiverId,
    'status': statusString,
    'createdAt': Timestamp.fromDate(_createdAt),
    'updatedAt': Timestamp.fromDate(_updatedAt),
  };

  // copyWith: create a copy with optional field updates
  FriendshipModel copyWith({
    String? id,
    String? senderId,
    String? receiverId,
    FriendshipStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    UserModel? otherUser,
  }) {
    return FriendshipModel.full(
      id: id ?? _id,
      senderId: senderId ?? _senderId,
      receiverId: receiverId ?? _receiverId,
      status: status ?? _status,
      createdAt: createdAt ?? _createdAt,
      updatedAt: updatedAt ?? _updatedAt,
      otherUser: otherUser ?? _otherUser,
    );
  }

  // Helper: parse status string to enum
  static FriendshipStatus _statusFromString(String? status) {
    switch (status) {
      case 'accepted':
        return FriendshipStatus.accepted;
      case 'declined':
      case 'rejected':
        return FriendshipStatus.declined;
      default:
        return FriendshipStatus.pending;
    }
  }

  // Helper: parse Firestore Timestamp or DateTime
  static DateTime _parseDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }

  @override
  String toString() =>
      'FriendshipModel(id: $_id, senderId: $_senderId, receiverId: $_receiverId, status: $statusString)';
}
