import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/bloc/grades_cubit.dart';
import '../../../../core/models/grades_model.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/app_localizations.dart';

class GradesScreen extends StatefulWidget {
  const GradesScreen({super.key});

  @override
  State<GradesScreen> createState() => _GradesScreenState();
}

class _GradesScreenState extends State<GradesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchGrades();
    });
  }

  void _fetchGrades() {
    final lang = Localizations.localeOf(context).languageCode;
    context.read<GradesCubit>().fetchGrades(lang: lang);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: BlocBuilder<GradesCubit, GradesState>(
              builder: (context, state) {
                return RefreshIndicator(
                  onRefresh: () async {
                    _fetchGrades();
                  },
                  child: CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTypography.spacingL,
                          vertical: AppTypography.spacingXL,
                        ),
                        sliver: SliverList(
                          delegate: SliverChildListDelegate([
                            _buildHeader(context),
                            const SizedBox(height: AppTypography.spacing3XL),
                            if (state is GradesLoading)
                              const Center(child: CircularProgressIndicator())
                            else if (state is GradesError)
                              _buildErrorState(state.message, l10n)
                            else if (state is GradesLoaded) ...[
                              _buildStudentCard(isDark, state.summary),
                              const SizedBox(height: AppTypography.spacingXL),
                              _buildStatsGrid(isDark, state.summary),
                              const SizedBox(height: AppTypography.spacing3XL),
                              _buildAcademicHistoryHeader(l10n),
                              const SizedBox(height: AppTypography.spacingL),
                              if (state.summary.academicHistory.isEmpty)
                                _buildEmptyState(context)
                              else
                                _buildTermsList(
                                  state.summary.academicHistory,
                                  isDark,
                                  l10n,
                                ),
                            ],
                          ]),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppColors.cardLight,
            borderRadius: BorderRadius.circular(AppTypography.radiusM),
          ),
          child: IconButton(
            icon: const Icon(
              Icons.arrow_back,
              color: AppColors.primary,
              size: 22,
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        const SizedBox(width: AppTypography.spacingM),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)!.myGrades,
                style: AppTypography.headingM.copyWith(
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(height: AppTypography.spacingXS),
              Text('Student Portal', style: AppTypography.bodyMSubtle()),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildErrorState(String message, AppLocalizations l10n) {
    return Center(
      child: Column(
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.red),
          const SizedBox(height: 16),
          Text(message, style: const TextStyle(color: Colors.red)),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: _fetchGrades, child: const Text('Retry')),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40.0),
        child: Text(
          Localizations.localeOf(context).languageCode == 'ar' 
              ? 'لا توجد درجات متاحة' 
              : 'No grades available',
          style: AppTypography.bodyMSubtle(),
        ),
      ),
    );
  }

  // ─── Student Info Card (Blue gradient with avatar) ───
  Widget _buildStudentCard(bool isDark, GradesSummaryModel summary) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  AppColors.primary.withValues(alpha: 0.8),
                  AppColors.primaryDark,
                ]
              : [
                  AppColors.primary,
                  AppColors.primaryDark,
                ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          // Avatar circle
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.3),
                width: 2,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              summary.studentName.isNotEmpty
                  ? summary.studentName[0].toUpperCase()
                  : 'S',
              style: AppTypography.headingM.copyWith(
                color: Colors.white,
                fontSize: 22,
              ),
            ),
          ),
          const SizedBox(width: 14),
          // Name + info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  summary.studentName,
                  style: AppTypography.subheadingL.copyWith(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _infoChipWhite(
                      Icons.badge_outlined,
                      summary.studentID.toString(),
                    ),
                    const SizedBox(width: 8),
                    _infoChipWhite(
                      Icons.school_outlined,
                      summary.studentLevel,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Grade badge
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.4),
                width: 2,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              summary.overallLetter.isNotEmpty ? summary.overallLetter : '-',
              style: AppTypography.headingS.copyWith(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoChipWhite(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white70, size: 14),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              text,
              style: AppTypography.captionM.copyWith(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Stats Grid (GPA, CGPA, Grade Points, Percentage) ───
  Widget _buildStatsGrid(bool isDark, GradesSummaryModel summary) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _statBox(
                label: 'GPA',
                value: summary.gpa.toStringAsFixed(2),
                icon: Icons.star_outline_rounded,
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _statBox(
                label: 'CGPA',
                value: summary.cgpa.toStringAsFixed(2),
                icon: Icons.trending_up_rounded,
                isDark: isDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _statBox(
                label: 'Grade Points',
                value: summary.totalGradePoints.toStringAsFixed(1),
                icon: Icons.emoji_events_outlined,
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _statBox(
                label: 'Percentage',
                value: '${summary.totalPercentage.toStringAsFixed(1)}%',
                icon: Icons.percent_rounded,
                isDark: isDark,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _statBox({
    required String label,
    required String value,
    required IconData icon,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.primary.withValues(alpha: 0.25)
            : AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? AppColors.primary.withValues(alpha: 0.4)
              : AppColors.primary.withValues(alpha: 0.15),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 16,
                color: isDark
                    ? AppColors.primary.withValues(alpha: 0.7)
                    : AppColors.primary.withValues(alpha: 0.5),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.captionM.copyWith(
                    color: isDark
                        ? Colors.white60
                        : AppColors.primary.withValues(alpha: 0.6),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTypography.statisticL.copyWith(
              color: isDark ? Colors.white : AppColors.primaryDark,
              fontSize: 22,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Academic History Header ───
  Widget _buildAcademicHistoryHeader(AppLocalizations l10n) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.history_edu_rounded,
            color: AppColors.primary,
            size: 20,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          'Academic History',
          style: AppTypography.headingS.copyWith(
            color: AppColors.primaryDark,
          ),
        ),
      ],
    );
  }

  // ─── Terms List ───
  Widget _buildTermsList(
    List<SemesterGradesModel> semesters,
    bool isDark,
    AppLocalizations l10n,
  ) {
    return Column(
      children: semesters.map((semester) {
        return Container(
          margin: const EdgeInsets.only(bottom: AppTypography.spacingL),
          decoration: BoxDecoration(
            color: isDark ? AppColors.cardDark : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark
                  ? AppColors.primary.withValues(alpha: 0.2)
                  : Colors.grey.withValues(alpha: 0.15),
              width: 1,
            ),
            boxShadow: isDark
                ? []
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              initiallyExpanded: true,
              tilePadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 6,
              ),
              childrenPadding: EdgeInsets.zero,
              title: Row(
                children: [
                  // Semester number badge
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${semester.semester}',
                      style: AppTypography.subheadingM.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          semester.termLabel,
                          style: AppTypography.subheadingM.copyWith(
                            color: isDark ? Colors.white : AppColors.primaryDark,
                            fontSize: 14,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today_outlined,
                              size: 12,
                              color: isDark ? Colors.grey[400] : Colors.grey[500],
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${semester.academicYear}',
                              style: AppTypography.captionS.copyWith(
                                color: isDark ? Colors.grey[400] : Colors.grey[500],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Icon(
                              Icons.menu_book_outlined,
                              size: 12,
                              color: isDark ? Colors.grey[400] : Colors.grey[500],
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${semester.courses.length} courses',
                              style: AppTypography.captionS.copyWith(
                                color: isDark ? Colors.grey[400] : Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.only(
                    left: 16,
                    right: 16,
                    bottom: 16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Semester stats grid
                      _buildSemesterStatsGrid(semester, isDark),
                      const SizedBox(height: 16),
                      // Courses header
                      Row(
                        children: [
                          Icon(
                            Icons.list_alt_rounded,
                            size: 18,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Courses',
                            style: AppTypography.subheadingS.copyWith(
                              color: isDark ? Colors.grey[300] : Colors.grey[700],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Course list
                      ...semester.courses.map((course) {
                        return _buildCourseGradeCard(course, isDark, l10n);
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  // ─── Semester Stats Grid (with icons) ───
  Widget _buildSemesterStatsGrid(SemesterGradesModel semester, bool isDark) {
    final stats = [
      _SemesterStat('GPA', semester.gpa.toStringAsFixed(2), Icons.star_outline_rounded),
      _SemesterStat('CGPA', semester.cgpa.toStringAsFixed(2), Icons.trending_up_rounded),
      _SemesterStat('GPAU', semester.gpau.toStringAsFixed(2), Icons.bar_chart_rounded),
      _SemesterStat('CGPAU', semester.cgpau.toStringAsFixed(2), Icons.stacked_bar_chart_rounded),
      _SemesterStat('Sem. Hours', semester.semesterHours.toString(), Icons.access_time_rounded),
      _SemesterStat('Cumul. Hours', semester.cumulativeHours.toString(), Icons.hourglass_bottom_rounded),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 2.6,
      ),
      itemCount: stats.length,
      itemBuilder: (context, index) {
        final stat = stats[index];
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.primary.withValues(alpha: 0.1)
                : const Color(0xFFF7F8FC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark
                  ? AppColors.primary.withValues(alpha: 0.2)
                  : Colors.grey.withValues(alpha: 0.12),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                stat.icon,
                size: 18,
                color: isDark
                    ? AppColors.primary.withValues(alpha: 0.6)
                    : AppColors.primary.withValues(alpha: 0.45),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      stat.label,
                      style: AppTypography.captionS.copyWith(
                        color: isDark ? Colors.grey[400] : Colors.grey[500],
                        fontSize: 10,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      stat.value,
                      style: AppTypography.subheadingM.copyWith(
                        color: isDark ? Colors.white : AppColors.primaryDark,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ─── Course Grade Card ───
  Widget _buildCourseGradeCard(
    CourseGradeModel course,
    bool isDark,
    AppLocalizations l10n,
  ) {
    final gradeColor = _getGradeColor(course.letterGrade);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.cardDark
            : gradeColor.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark
              ? AppColors.primary.withValues(alpha: 0.15)
              : gradeColor.withValues(alpha: 0.12),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: grade circle + course name/code
          Row(
            children: [
              // Grade circle
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: gradeColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: gradeColor.withValues(alpha: 0.25),
                    width: 1.5,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  course.letterGrade,
                  style: AppTypography.subheadingM.copyWith(
                    color: gradeColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Course name + code
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.courseName,
                      style: AppTypography.bodyM.copyWith(
                        color: isDark ? Colors.white : AppColors.primaryDark,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.08)
                            : Colors.grey.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        course.courseID,
                        style: AppTypography.captionS.copyWith(
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Bottom row: score chips
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _scoreChip(
                '${course.numericGrade}',
                gradeColor,
                isDark,
              ),
              _scoreChip(
                '${course.percentage}%',
                gradeColor,
                isDark,
              ),
              _scoreChip(
                '${course.gradePoints} pts',
                isDark ? Colors.grey : Colors.grey[600]!,
                isDark,
                isSubtle: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _scoreChip(String text, Color color, bool isDark, {bool isSubtle = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isSubtle
            ? (isDark ? Colors.white.withValues(alpha: 0.06) : Colors.grey.withValues(alpha: 0.08))
            : color.withValues(alpha: isDark ? 0.15 : 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isSubtle
              ? (isDark ? Colors.white.withValues(alpha: 0.1) : Colors.grey.withValues(alpha: 0.15))
              : color.withValues(alpha: isDark ? 0.25 : 0.2),
          width: 1,
        ),
      ),
      child: Text(
        text,
        style: AppTypography.captionM.copyWith(
          color: isSubtle
              ? (isDark ? Colors.grey[400] : Colors.grey[600])
              : color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }

  Color _getGradeColor(String grade) {
    if (grade.startsWith("A")) return const Color(0xFF10B981); // Green
    if (grade.startsWith("B")) return const Color(0xFF3B82F6); // Blue
    if (grade.startsWith("C")) return const Color(0xFFF59E0B); // Amber
    if (grade.startsWith("D")) return const Color(0xFFF97316); // Orange
    return const Color(0xFFEF4444); // Red/F
  }
}

// Helper class for semester stats
class _SemesterStat {
  final String label;
  final String value;
  final IconData icon;

  const _SemesterStat(this.label, this.value, this.icon);
}
