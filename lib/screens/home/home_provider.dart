import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../../models/attendance.dart';
import '../../providers/service_providers.dart';
import '../../services/location_service.dart';

class HomeState {
  final bool isLoading;
  final bool isActionLoading;
  final String? errorMessage;
  final Attendance? activeRecord;
  final List<Attendance> history;

  const HomeState({
    this.isLoading = false,
    this.isActionLoading = false,
    this.errorMessage,
    this.activeRecord,
    this.history = const [],
  });

  bool get isCheckedIn => activeRecord != null;

  HomeState copyWith({
    bool? isLoading,
    bool? isActionLoading,
    String? errorMessage,
    Attendance? activeRecord,
    List<Attendance>? history,
    bool clearActiveRecord = false,
    bool clearError = false,
  }) {
    return HomeState(
      isLoading: isLoading ?? this.isLoading,
      isActionLoading: isActionLoading ?? this.isActionLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      activeRecord: clearActiveRecord
          ? null
          : (activeRecord ?? this.activeRecord),
      history: history ?? this.history,
    );
  }
}

class HomeNotifier extends Notifier<HomeState> {
  @override
  HomeState build() {
    // Schedule initial load after the synchronous build phase completes.
    // Using Future() ensures state mutations happen outside the build cycle.
    Future(loadData);
    return const HomeState(isLoading: true);
  }

  Future<void> loadData() async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final service = ref.read(attendanceServiceProvider);
      final results = await Future.wait([
        service.fetchActiveRecord(),
        service.fetchAll(),
      ]);

      state = state.copyWith(
        isLoading: false,
        activeRecord: results[0] as Attendance?,
        history: results[1] as List<Attendance>,
        clearActiveRecord: results[0] == null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load attendance data.',
      );
    }
  }

  Future<void> checkIn({String? notes}) async {
    state = state.copyWith(isActionLoading: true, clearError: true);

    try {
      Position? position;
      try {
        position = await ref.read(locationServiceProvider).getCurrentPosition();
      } on LocationServiceException {
        // Location not available — proceed without it.
      }

      final record = await ref
          .read(attendanceServiceProvider)
          .checkIn(
            latitude: position?.latitude,
            longitude: position?.longitude,
            notes: notes,
          );

      state = state.copyWith(
        isActionLoading: false,
        activeRecord: record,
        history: [record, ...state.history],
      );
    } catch (e) {
      state = state.copyWith(
        isActionLoading: false,
        errorMessage: 'Failed to check in. Please try again.',
      );
    }
  }

  Future<void> checkOut() async {
    if (state.activeRecord == null) return;

    state = state.copyWith(isActionLoading: true, clearError: true);

    try {
      Position? position;
      try {
        position = await ref.read(locationServiceProvider).getCurrentPosition();
      } on LocationServiceException {
        // Location not available — proceed without it.
      }

      final record = await ref
          .read(attendanceServiceProvider)
          .checkOut(
            attendanceId: state.activeRecord!.id,
            latitude: position?.latitude,
            longitude: position?.longitude,
          );

      final updatedHistory = state.history.map((item) {
        return item.id == record.id ? record : item;
      }).toList();

      state = state.copyWith(
        isActionLoading: false,
        clearActiveRecord: true,
        history: updatedHistory,
      );
    } catch (e) {
      state = state.copyWith(
        isActionLoading: false,
        errorMessage: 'Failed to check out. Please try again.',
      );
    }
  }

  Future<void> updateNote({
    required String attendanceId,
    required String notes,
  }) async {
    try {
      final record = await ref
          .read(attendanceServiceProvider)
          .update(attendanceId: attendanceId, notes: notes);

      final updatedHistory = state.history.map((item) {
        return item.id == record.id ? record : item;
      }).toList();

      state = state.copyWith(history: updatedHistory);

      if (state.activeRecord?.id == record.id) {
        state = state.copyWith(activeRecord: record);
      }
    } catch (e) {
      state = state.copyWith(errorMessage: 'Failed to update note.');
    }
  }

  Future<void> deleteRecord(String attendanceId) async {
    try {
      await ref.read(attendanceServiceProvider).delete(attendanceId);

      final updatedHistory = state.history
          .where((item) => item.id != attendanceId)
          .toList();

      state = state.copyWith(
        history: updatedHistory,
        clearActiveRecord: state.activeRecord?.id == attendanceId,
      );
    } catch (e) {
      state = state.copyWith(errorMessage: 'Failed to delete record.');
    }
  }
}

final homeProvider = NotifierProvider.autoDispose<HomeNotifier, HomeState>(
  HomeNotifier.new,
);
