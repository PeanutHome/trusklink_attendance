import 'package:supabase_flutter/supabase_flutter.dart';
import '../constant/supabase_constants.dart';
import '../models/attendance.dart';

class AttendanceService {
  final SupabaseClient _client;

  AttendanceService(this._client);

  /// Returns the current user's ID, or throws if not authenticated.
  String get _userId {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw StateError('No authenticated user. Please sign in again.');
    }
    return user.id;
  }

  /// Fetch all attendance records for the current user, newest first.
  Future<List<Attendance>> fetchAll() async {
    final data = await _client
        .from(SupabaseConstants.attendanceTable)
        .select()
        .eq('user_id', _userId)
        .order('check_in', ascending: false);

    return data.map((json) => Attendance.fromJson(json)).toList();
  }

  /// Get the latest open (not checked-out) record, if any.
  Future<Attendance?> fetchActiveRecord() async {
    final data = await _client
        .from(SupabaseConstants.attendanceTable)
        .select()
        .eq('user_id', _userId)
        .isFilter('check_out', null)
        .order('check_in', ascending: false)
        .limit(1)
        .maybeSingle();

    return data != null ? Attendance.fromJson(data) : null;
  }

  /// Clock in — creates a new attendance row.
  Future<Attendance> checkIn({
    double? latitude,
    double? longitude,
    String? notes,
  }) async {
    final data = await _client
        .from(SupabaseConstants.attendanceTable)
        .insert({
          'user_id': _userId,
          'check_in_latitude': latitude,
          'check_in_longitude': longitude,
          'notes': notes,
        })
        .select()
        .single();

    return Attendance.fromJson(data);
  }

  /// Clock out — updates the existing open record.
  Future<Attendance> checkOut({
    required String attendanceId,
    double? latitude,
    double? longitude,
  }) async {
    final data = await _client
        .from(SupabaseConstants.attendanceTable)
        .update({
          'check_out': DateTime.now().toUtc().toIso8601String(),
          'check_out_latitude': latitude,
          'check_out_longitude': longitude,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', attendanceId)
        .select()
        .single();

    return Attendance.fromJson(data);
  }

  /// Update an existing attendance record (edit use case).
  Future<Attendance> update({
    required String attendanceId,
    String? notes,
  }) async {
    final data = await _client
        .from(SupabaseConstants.attendanceTable)
        .update({
          'notes': notes,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', attendanceId)
        .select()
        .single();

    return Attendance.fromJson(data);
  }

  /// Delete an attendance record.
  Future<void> delete(String attendanceId) async {
    await _client
        .from(SupabaseConstants.attendanceTable)
        .delete()
        .eq('id', attendanceId);
  }
}
