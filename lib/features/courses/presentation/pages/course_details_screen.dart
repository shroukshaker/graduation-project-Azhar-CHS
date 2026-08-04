import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/bloc/course_registration_cubit.dart';
import '../../../../core/bloc/schedule_cubit.dart';
import '../../../../core/models/course_model.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/app_constants.dart';
import '../../../../l10n/app_localizations.dart';

class CourseDetailsScreen extends StatefulWidget {
  final Map<String, dynamic>? course;
  final CourseModel? courseModel;

  const CourseDetailsScreen({super.key, this.course, this.courseModel})
    : assert(
        course != null || courseModel != null,
        'Either course or courseModel must be provided',
      );

  @override
  State<CourseDetailsScreen> createState() => _CourseDetailsScreenState();
}

class _CourseDetailsScreenState extends State<CourseDetailsScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.courseModel != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<ScheduleCubit>().loadSchedule(
          lang: Localizations.localeOf(context).languageCode,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final langCode = Localizations.localeOf(context).languageCode;
    final details = _CourseDetailsData.from(
      courseModel: widget.courseModel,
      course: widget.course ?? AppConstants.courseDetailsMath2,
      languageCode: langCode,
    );

    return BlocListener<CourseRegistrationCubit, CourseRegistrationState>(
      listener: (context, state) {
        if (state is CourseRegistrationUpdated &&
            state.lastError != null &&
            state.lastCourseId == details.id) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.lastError!),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: isDark
            ? AppColors.backgroundDark
            : const Color(0xffF8F9FA),
        appBar: AppBar(
          title: Text(
            l10n.courseDetails,
            style: GoogleFonts.cairo(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : AppColors.primaryDark,
            ),
          ),
          centerTitle: true,
          backgroundColor: isDark ? AppColors.cardDark : Colors.white,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Divider(
              height: 1,
              thickness: 1,
              color: isDark ? AppColors.borderDark : AppColors.dividerLight,
            ),
          ),
          leading: IconButton(
            icon: Icon(
              langCode == 'ar'
                  ? Icons.arrow_forward_ios
                  : Icons.arrow_back_ios,
              color: isDark ? Colors.white : AppColors.primaryDark,
              size: 20,
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: SafeArea(
          top: false,
          child: BlocBuilder<CourseRegistrationCubit, CourseRegistrationState>(
            builder: (context, registrationState) {
              final cubit = context.read<CourseRegistrationCubit>();
              final isRegistered = cubit.isRegistered(details.id);
              final isLoading = cubit.isLoading(details.id);

              return LayoutBuilder(
                builder: (context, constraints) {
                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight - 26,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildHeader(
                                details: details,
                                isRegistered: isRegistered,
                                isDark: isDark,
                                l10n: l10n,
                              ),
                              const SizedBox(height: 20),
                              _buildStatsGrid(
                                details: details,
                                isDark: isDark,
                                l10n: l10n,
                                langCode: langCode,
                              ),
                              const SizedBox(height: 24),
                              _buildInstructorSection(
                                details: details,
                                isDark: isDark,
                                langCode: langCode,
                                l10n: l10n,
                              ),
                              if (details.isFull && !isRegistered) ...[
                                const SizedBox(height: 16),
                                _buildWarning(l10n.courseFull),
                              ],
                              if (details.hasConflict && !isRegistered) ...[
                                const SizedBox(height: 12),
                                _buildWarning(l10n.courseConflict),
                              ],
                              const SizedBox(height: 28),
                              _buildActionButton(
                                details: details,
                                isRegistered: isRegistered,
                                isLoading: isLoading,
                                isDark: isDark,
                                langCode: langCode,
                                l10n: l10n,
                              ),
                              const SizedBox(height: 20),
                              Center(
                                child: Text(
                                  'COURSE MANAGEMENT SYSTEM V2.4',
                                  style: AppTypography.captionS.copyWith(
                                    color: isDark
                                        ? AppColors.textGreyDark
                                        : AppColors.textGrey600,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader({
    required _CourseDetailsData details,
    required bool isRegistered,
    required bool isDark,
    required AppLocalizations l10n,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                details.id,
                style: GoogleFonts.cairo(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                details.name,
                style: GoogleFonts.cairo(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : AppColors.primaryDark,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        _buildStatusPill(isRegistered: isRegistered, isDark: isDark, l10n: l10n),
      ],
    );
  }

  Widget _buildStatusPill({
    required bool isRegistered,
    required bool isDark,
    required AppLocalizations l10n,
  }) {
    final Color backgroundColor = isRegistered
        ? AppColors.success.withValues(alpha: isDark ? 0.18 : 0.12)
        : AppColors.primary.withValues(alpha: isDark ? 0.20 : 0.10);
    final Color contentColor = isRegistered
        ? AppColors.success
        : (isDark ? AppColors.cardLight : AppColors.primary);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: contentColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            isRegistered ? l10n.registered : l10n.register,
            style: GoogleFonts.cairo(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: contentColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid({
    required _CourseDetailsData details,
    required bool isDark,
    required AppLocalizations l10n,
    required String langCode,
  }) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            icon: Icons.access_time,
            label: langCode == 'ar' ? 'الساعات' : 'CREDITS',
            value: '${details.creditHours} ${_hoursLabel(details.creditHours, langCode)}',
            isDark: isDark,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatCard(
            icon: Icons.groups_2_outlined,
            label: langCode == 'ar' ? 'الطلاب' : 'STUDENTS',
            value: details.studentsLabel,
            isDark: isDark,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatCard(
            icon: Icons.description_outlined,
            label: langCode == 'ar' ? 'المتطلب' : 'PREREQ',
            value: details.localizedPrerequisite(langCode),
            isDark: isDark,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required bool isDark,
  }) {
    return Container(
      height: 104,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDark
              ? AppColors.borderDark
              : AppColors.primary.withValues(alpha: 0.05),
        ),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: AppColors.primaryDark.withValues(alpha: 0.06),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.primary.withValues(alpha: 0.18)
                  : AppColors.cardIconPurple,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 17,
              color: isDark ? AppColors.cardLight : AppColors.primary,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            label,
            style: GoogleFonts.cairo(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.textGreyDark : AppColors.textGrey600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: GoogleFonts.cairo(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : AppColors.primaryDark,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildInstructorSection({
    required _CourseDetailsData details,
    required bool isDark,
    required String langCode,
    required AppLocalizations l10n,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          langCode == 'ar' ? 'المُحاضر' : 'INSTRUCTOR',
          style: GoogleFonts.cairo(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
            color: isDark ? Colors.white : AppColors.primaryDark,
          ),
        ),
        const SizedBox(height: 10),
        widget.courseModel == null
            ? _buildInstructorCard(
                name: details.displayInstructor(langCode),
                department: details.displayDepartment(l10n),
                isDark: isDark,
              )
            : BlocBuilder<ScheduleCubit, ScheduleState>(
                builder: (context, state) {
                  var instructorName = details.instructorName ?? '';

                  if (state is ScheduleLoaded) {
                    final names = state
                        .filterByCourseId(details.id)
                        .map((session) => session.instructorName.trim())
                        .where((name) => name.isNotEmpty)
                        .toSet()
                        .toList();
                    if (names.isNotEmpty) {
                      instructorName = names.join(', ');
                    }
                  }

                  return _buildInstructorCard(
                    name: instructorName.isEmpty
                        ? details.displayInstructor(langCode)
                        : instructorName,
                    department: details.displayDepartment(l10n),
                    isDark: isDark,
                    isLoading: state is ScheduleLoading &&
                        instructorName.isEmpty,
                  );
                },
              ),
      ],
    );
  }

  Widget _buildInstructorCard({
    required String name,
    required String department,
    required bool isDark,
    bool isLoading = false,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDark
              ? AppColors.borderDark
              : AppColors.primary.withValues(alpha: 0.04),
        ),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: AppColors.primaryDark.withValues(alpha: 0.05),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.primary.withValues(alpha: 0.18)
                  : AppColors.cardIconPurple,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.person_outline,
              color: isDark ? AppColors.cardLight : AppColors.primary,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: isLoading
                ? const SizedBox(
                    height: 36,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: GoogleFonts.cairo(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: isDark ? Colors.white : AppColors.primaryDark,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        department,
                        style: GoogleFonts.cairo(
                          fontSize: 12,
                          color: isDark
                              ? AppColors.textGreyDark
                              : AppColors.textGrey600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required _CourseDetailsData details,
    required bool isRegistered,
    required bool isLoading,
    required bool isDark,
    required String langCode,
    required AppLocalizations l10n,
  }) {
    final cubit = context.read<CourseRegistrationCubit>();
    final isDisabled = isLoading || (!isRegistered && details.isFull);

    if (!isRegistered) {
      return SizedBox(
        width: double.infinity,
        height: 54,
        child: ElevatedButton(
          onPressed: isDisabled
              ? null
              : () {
                  cubit.registerCourse(courseID: details.id, lang: langCode);
                },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: isLoading
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : Text(
                  l10n.register,
                  style: GoogleFonts.cairo(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      height: 54,
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.error.withValues(alpha: 0.10)
            : const Color(0xFFFFF5F5),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.error.withValues(alpha: isDark ? 0.32 : 0.18),
        ),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: AppColors.primaryDark.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        onPressed: isLoading
            ? null
            : () {
                cubit.dropCourse(courseID: details.id, lang: langCode);
              },
        child: isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: AppColors.error,
                  strokeWidth: 2,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.delete_outline,
                    color: AppColors.error,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    langCode == 'ar' ? l10n.drop : 'Drop Course',
                    style: GoogleFonts.cairo(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.error,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildWarning(String text) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.24)),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: AppColors.error, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: AppTypography.bodyS.copyWith(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  String _hoursLabel(int hours, String langCode) {
    if (langCode == 'ar') return 'ساعات';
    return hours == 1 ? 'Hour' : 'Hours';
  }
}

class _CourseDetailsData {
  final String id;
  final String name;
  final int creditHours;
  final String prerequisite;
  final int? enrolled;
  final int? capacity;
  final bool hasConflict;
  final String? instructorName;
  final String? department;

  const _CourseDetailsData({
    required this.id,
    required this.name,
    required this.creditHours,
    required this.prerequisite,
    required this.enrolled,
    required this.capacity,
    required this.hasConflict,
    this.instructorName,
    this.department,
  });

  String get studentsLabel {
    if (enrolled == null || capacity == null) return '-- / --';
    return '$enrolled / $capacity';
  }

  bool get isFull {
    if (enrolled == null || capacity == null || capacity == 0) return false;
    return enrolled! >= capacity!;
  }

  String localizedPrerequisite(String langCode) {
    if (prerequisite.toLowerCase() == 'none') {
      return langCode == 'ar' ? 'لا يوجد' : 'None';
    }
    return prerequisite;
  }

  String displayInstructor(String langCode) {
    if (instructorName != null && instructorName!.trim().isNotEmpty) {
      return instructorName!.trim();
    }
    return langCode == 'ar' ? 'غير متوفر' : 'Not available';
  }

  String displayDepartment(AppLocalizations l10n) {
    if (department != null && department!.trim().isNotEmpty) {
      return department!.trim();
    }
    return l10n.department;
  }

  factory _CourseDetailsData.from({
    required CourseModel? courseModel,
    required Map<String, dynamic> course,
    required String languageCode,
  }) {
    if (courseModel != null) {
      return _CourseDetailsData(
        id: courseModel.courseID,
        name: courseModel.localizedName(languageCode),
        creditHours: courseModel.creditHours,
        prerequisite: courseModel.prerequisiteMessage ?? 'None',
        enrolled: _toInt(course['enrolled']),
        capacity: _toInt(course['capacity']),
        hasConflict: course['hasConflict'] == true,
        instructorName: _parseInstructor(course['instructors'] ?? course['instructor']),
        department: _firstNonEmptyString([
          course['department'],
          course['instructorDepartment'],
        ]),
      );
    }

    return _CourseDetailsData(
      id: (course['code'] ?? course['id'] ?? 'CODE').toString(),
      name: _localizedCourseField(course, languageCode),
      creditHours: _toInt(course['creditHours']) ?? 0,
      prerequisite: _firstNonEmptyString([course['prerequisite']]) ?? 'None',
      enrolled: _toInt(course['enrolled']),
      capacity: _toInt(course['capacity']),
      hasConflict: course['hasConflict'] == true,
      instructorName: _parseInstructor(course['instructors'] ?? course['instructor']),
      department: _firstNonEmptyString([
        course['department'],
        course['instructorDepartment'],
      ]),
    );
  }

  static String? _parseInstructor(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    if (text.isEmpty) return null;
    return text.split('\n').first.trim();
  }

  static String _localizedCourseField(
    Map<String, dynamic> course,
    String languageCode,
  ) {
    final enKeys = [
      'nameEn',
      'nameEN',
      'englishName',
      'courseNameEn',
      'courseNameEN',
      'name_en',
    ];
    final arKeys = [
      'nameAr',
      'nameAR',
      'arabicName',
      'courseNameAr',
      'courseNameAR',
      'name_ar',
    ];

    final values = <dynamic>[];
    if (languageCode == 'ar') {
      values.addAll(arKeys.map((key) => course[key]));
      values.addAll(enKeys.map((key) => course[key]));
    } else {
      values.addAll(enKeys.map((key) => course[key]));
      values.addAll(arKeys.map((key) => course[key]));
    }
    values.add(course['name']);

    return _firstNonEmptyString(values) ?? 'Course Name';
  }

  static String? _firstNonEmptyString(List<dynamic> values) {
    for (final value in values) {
      final text = value?.toString().trim();
      if (text != null && text.isNotEmpty) return text;
    }
    return null;
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value.trim());
    return int.tryParse(value.toString());
  }
}
