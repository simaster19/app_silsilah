import '../core/database/tables/activity_log_table.dart';

class ActivityLogModel {
  final int? id;
  final int userId;
  final String activity;
  final String? ipAddress;
  final String? userAgent;

  const ActivityLogModel({
    this.id,
    required this.userId,
    required this.activity,
    this.ipAddress,
    this.userAgent,
  });

  factory ActivityLogModel.fromMap(Map<String, dynamic> map) {
    return ActivityLogModel(
      id: map[ActivityLogTable.colId] as int?,
      userId: (map[ActivityLogTable.colUserId] as int?) ?? 0,
      activity: (map[ActivityLogTable.colActivity] as String?) ?? '',
      ipAddress: map[ActivityLogTable.colIpAddress] as String?,
      userAgent: map[ActivityLogTable.colUserAgent] as String?,
    );
  }

  Map<String, dynamic> toMap({bool includeId = false}) {
    return {
      if (includeId && id != null) ActivityLogTable.colId: id,
      ActivityLogTable.colUserId: userId,
      ActivityLogTable.colActivity: activity,
      ActivityLogTable.colIpAddress: ipAddress,
      ActivityLogTable.colUserAgent: userAgent,
    };
  }
}
