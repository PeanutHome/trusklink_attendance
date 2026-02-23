import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../constant/app_colors.dart';
import '../../../constant/app_strings.dart';
import '../../../utils/date_formatters.dart';
import '../../../widgets/primary_button.dart';
import '../home_provider.dart';

class CheckinTab extends ConsumerStatefulWidget {
  const CheckinTab({super.key});

  @override
  ConsumerState<CheckinTab> createState() => _CheckinTabState();
}

class _CheckinTabState extends ConsumerState<CheckinTab> {
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(homeProvider);

    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(homeProvider.notifier).loadData(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 40),

            // Status icon
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: state.isCheckedIn
                    ? AppColors.success.withValues(alpha: 0.1)
                    : AppColors.textSecondary.withValues(alpha: 0.1),
              ),
              child: Icon(
                state.isCheckedIn
                    ? Icons.check_circle_outline
                    : Icons.radio_button_unchecked,
                size: 64,
                color: state.isCheckedIn
                    ? AppColors.success
                    : AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),

            // Status text
            Text(
              state.isCheckedIn ? AppStrings.checkedIn : AppStrings.checkedOut,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: state.isCheckedIn
                    ? AppColors.success
                    : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),

            // Time info
            if (state.activeRecord != null) ...[
              Text(
                'Since ${DateFormatters.formatTime(state.activeRecord!.checkIn)}',
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              if (state.activeRecord!.checkInLatitude != null)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.location_on,
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Location recorded',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
            ],
            const SizedBox(height: 32),

            // Notes field (only show when checking in)
            if (!state.isCheckedIn) ...[
              TextField(
                controller: _notesController,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: AppStrings.addNote,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.all(16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.divider),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.divider),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Check In / Check Out button
            PrimaryButton(
              label: state.isCheckedIn
                  ? AppStrings.checkOut
                  : AppStrings.checkIn,
              isLoading: state.isActionLoading,
              backgroundColor: state.isCheckedIn
                  ? AppColors.error
                  : AppColors.success,
              onPressed: () {
                if (state.isCheckedIn) {
                  ref.read(homeProvider.notifier).checkOut();
                } else {
                  final notes = _notesController.text.trim().isNotEmpty
                      ? _notesController.text.trim()
                      : null;
                  ref.read(homeProvider.notifier).checkIn(notes: notes);
                  _notesController.clear();
                }
              },
            ),

            // Error message
            if (state.errorMessage != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: AppColors.error,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        state.errorMessage!,
                        style: const TextStyle(
                          color: AppColors.error,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
