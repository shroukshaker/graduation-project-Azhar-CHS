import 'package:equatable/equatable.dart';

class CourseGradeModel extends Equatable {
  final String courseID;
  final String courseName;
  final num numericGrade;
  final String letterGrade;
  final num gradePoints;
  final num percentage;

  const CourseGradeModel({
    required this.courseID,
    required this.courseName,
    required this.numericGrade,
    required this.letterGrade,
    required this.gradePoints,
    required this.percentage,
  });

  factory CourseGradeModel.fromJson(Map<String, dynamic> json) {
    return CourseGradeModel(
      courseID: (json['courseID'] ?? '').toString(),
      courseName: json['courseName'] ?? '',
      numericGrade: json['numericGrade'] ?? 0,
      letterGrade: json['letterGrade'] ?? '-',
      gradePoints: json['gradePoints'] ?? 0,
      percentage: json['percentage'] ?? 0,
    );
  }

  @override
  List<Object?> get props => [
        courseID,
        courseName,
        numericGrade,
        letterGrade,
        gradePoints,
        percentage,
      ];
}

class SemesterGradesModel extends Equatable {
  final int academicYear;
  final int semester;
  final String termLabel;
  final int semesterHours;
  final int cumulativeHours;
  final num gpa;
  final num cgpa;
  final num gpau;
  final num cgpau;
  final List<CourseGradeModel> courses;

  const SemesterGradesModel({
    required this.academicYear,
    required this.semester,
    required this.termLabel,
    required this.semesterHours,
    required this.cumulativeHours,
    required this.gpa,
    required this.cgpa,
    required this.gpau,
    required this.cgpau,
    required this.courses,
  });

  factory SemesterGradesModel.fromJson(Map<String, dynamic> json) {
    final coursesList = json['courses'] as List? ?? [];
    return SemesterGradesModel(
      academicYear: json['academicYear'] ?? 0,
      semester: json['semester'] ?? 0,
      termLabel: json['termLabel'] ?? '',
      semesterHours: json['semesterHours'] ?? 0,
      cumulativeHours: json['cumulativeHours'] ?? 0,
      gpa: json['gpa'] ?? 0,
      cgpa: json['cgpa'] ?? 0,
      gpau: json['gpau'] ?? 0,
      cgpau: json['cgpau'] ?? 0,
      courses: coursesList.map((c) => CourseGradeModel.fromJson(c)).toList(),
    );
  }

  @override
  List<Object?> get props => [
        academicYear,
        semester,
        termLabel,
        semesterHours,
        cumulativeHours,
        gpa,
        cgpa,
        gpau,
        cgpau,
        courses,
      ];
}

class GradesSummaryModel extends Equatable {
  final int studentID;
  final String studentName;
  final String studentLevel;
  final num gpa;
  final num cgpa;
  final num totalGradePoints;
  final num totalPercentage;
  final String overallLetter;
  final List<SemesterGradesModel> academicHistory;

  const GradesSummaryModel({
    required this.studentID,
    required this.studentName,
    required this.studentLevel,
    required this.gpa,
    required this.cgpa,
    required this.totalGradePoints,
    required this.totalPercentage,
    required this.overallLetter,
    required this.academicHistory,
  });

  factory GradesSummaryModel.fromJson(Map<String, dynamic> json) {
    final academicHistoryList = json['academicHistory'] as List? ?? [];
    return GradesSummaryModel(
      studentID: json['studentID'] ?? 0,
      studentName: json['studentName'] ?? '',
      studentLevel: (json['studentLevel'] ?? '').toString(),
      gpa: json['gpa'] ?? 0,
      cgpa: json['cgpa'] ?? 0,
      totalGradePoints: json['totalGradePoints'] ?? 0,
      totalPercentage: json['totalPercentage'] ?? 0,
      overallLetter: json['overallLetter'] ?? '-',
      academicHistory: academicHistoryList
          .map((s) => SemesterGradesModel.fromJson(s))
          .toList(),
    );
  }

  @override
  List<Object?> get props => [
        studentID,
        studentName,
        studentLevel,
        gpa,
        cgpa,
        totalGradePoints,
        totalPercentage,
        overallLetter,
        academicHistory,
      ];
}
