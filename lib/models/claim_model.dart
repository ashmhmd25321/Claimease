import 'package:hive/hive.dart';

part 'claim_model.g.dart';

@HiveType(typeId: 0)
enum ClaimStatus {
  @HiveField(0)
  draft,
  @HiveField(1)
  pending,
  @HiveField(2)
  synced,
  @HiveField(3)
  submitted,
  @HiveField(4)
  approved,
  @HiveField(5)
  rejected,
}

@HiveType(typeId: 1)
enum IncidentType {
  @HiveField(0)
  accident,
  @HiveField(1)
  theft,
  @HiveField(2)
  fire,
  @HiveField(3)
  naturalDisaster,
  @HiveField(4)
  vandalism,
  @HiveField(5)
  waterDamage,
  @HiveField(6)
  other,
}

@HiveType(typeId: 2)
class ClaimModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String userId;

  @HiveField(2)
  String policyNumber;

  @HiveField(3)
  IncidentType incidentType;

  @HiveField(4)
  String description;

  @HiveField(5)
  List<String> photoUrls;

  @HiveField(6)
  ClaimStatus status;

  @HiveField(7)
  DateTime createdAt;

  @HiveField(8)
  DateTime? updatedAt;

  @HiveField(9)
  bool isOffline;

  @HiveField(10)
  String? firestoreId;

  ClaimModel({
    required this.id,
    required this.userId,
    required this.policyNumber,
    required this.incidentType,
    required this.description,
    this.photoUrls = const [],
    this.status = ClaimStatus.draft,
    required this.createdAt,
    this.updatedAt,
    this.isOffline = false,
    this.firestoreId,
  });

  // Convert to JSON for Supabase (mapped to existing table schema)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId, // This should be a UUID string
      'title': policyNumber, // Map policy_number to title
      'description': description,
      'category': incidentType.name, // Map incident_type to category
      'amount': 0.0, // Default amount since we don't have this field
      'status': status.name,
      'priority': 'medium', // Default priority
      'incident_date': createdAt.toIso8601String().split('T')[0], // Date only
      'submission_date': createdAt.toIso8601String(),
      'photo_urls': photoUrls,
      'notes': '', // Empty notes field
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String() ?? createdAt.toIso8601String(),
    };
  }

  // Create from JSON (Supabase - mapped from existing table schema)
  factory ClaimModel.fromJson(Map<String, dynamic> data) {
    return ClaimModel(
      id: data['id'] ?? '',
      userId: data['user_id'] ?? '',
      policyNumber: data['title'] ?? '', // Map title back to policy_number
      incidentType: IncidentType.values.firstWhere(
        (e) => e.name == data['category'],
        orElse: () => IncidentType.other,
      ),
      description: data['description'] ?? '',
      photoUrls: List<String>.from(data['photo_urls'] ?? []),
      status: ClaimStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => ClaimStatus.draft,
      ),
      createdAt: DateTime.parse(
          data['created_at'] ?? DateTime.now().toIso8601String()),
      updatedAt: data['updated_at'] != null
          ? DateTime.parse(data['updated_at'])
          : null,
      isOffline: false, // Not stored in existing table
    );
  }

  // Copy with method
  ClaimModel copyWith({
    String? id,
    String? userId,
    String? policyNumber,
    IncidentType? incidentType,
    String? description,
    List<String>? photoUrls,
    ClaimStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isOffline,
    String? firestoreId,
  }) {
    return ClaimModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      policyNumber: policyNumber ?? this.policyNumber,
      incidentType: incidentType ?? this.incidentType,
      description: description ?? this.description,
      photoUrls: photoUrls ?? this.photoUrls,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isOffline: isOffline ?? this.isOffline,
      firestoreId: firestoreId ?? this.firestoreId,
    );
  }

  // Helper methods
  String get statusDisplayName {
    switch (status) {
      case ClaimStatus.draft:
        return 'Draft';
      case ClaimStatus.pending:
        return 'Pending';
      case ClaimStatus.synced:
        return 'Synced';
      case ClaimStatus.submitted:
        return 'Submitted';
      case ClaimStatus.approved:
        return 'Approved';
      case ClaimStatus.rejected:
        return 'Rejected';
    }
  }

  String get incidentTypeDisplayName {
    switch (incidentType) {
      case IncidentType.accident:
        return 'Accident';
      case IncidentType.theft:
        return 'Theft';
      case IncidentType.fire:
        return 'Fire';
      case IncidentType.naturalDisaster:
        return 'Natural Disaster';
      case IncidentType.vandalism:
        return 'Vandalism';
      case IncidentType.waterDamage:
        return 'Water Damage';
      case IncidentType.other:
        return 'Other';
    }
  }

  bool get isDraft => status == ClaimStatus.draft;
  bool get isPending => status == ClaimStatus.pending;
  bool get isSynced => status == ClaimStatus.synced;
  bool get isSubmitted => status == ClaimStatus.submitted;
  bool get isApproved => status == ClaimStatus.approved;
  bool get isRejected => status == ClaimStatus.rejected;

  @override
  String toString() {
    return 'ClaimModel(id: $id, policyNumber: $policyNumber, incidentType: $incidentType, status: $status)';
  }
}

// Extension for ClaimStatus display names
extension ClaimStatusExtension on ClaimStatus {
  String get statusDisplayName {
    switch (this) {
      case ClaimStatus.draft:
        return 'Draft';
      case ClaimStatus.pending:
        return 'Pending';
      case ClaimStatus.synced:
        return 'Synced';
      case ClaimStatus.submitted:
        return 'Submitted';
      case ClaimStatus.approved:
        return 'Approved';
      case ClaimStatus.rejected:
        return 'Rejected';
    }
  }
}
