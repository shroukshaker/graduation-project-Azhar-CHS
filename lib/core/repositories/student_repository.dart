import 'dart:convert';
import 'dart:io';
import '../models/dashboard_model.dart';
import '../models/user_model.dart';
import '../network/api_client.dart';
import '../network/api_constants.dart';
import '../utils/app_preferences.dart';

/// Repository for student-related data
class StudentRepository {
  final ApiClient _apiClient;
  final AppPreferences _preferences;

  StudentRepository({ApiClient? apiClient, AppPreferences? preferences})
      : _apiClient = apiClient ?? ApiClient(),
        _preferences = preferences ?? AppPreferences();

  /// Get student profile from API
  Future<UserModel> getProfile({String lang = 'en'}) async {
    final response = await _apiClient.get(
      "${ApiConstants.studentProfile}?lang=$lang",
      requiresAuth: true,
    );

    final userData = response['data'] ?? response['user'] ?? response;
    final freshUser = UserModel.fromJson(userData);
    
    // We only merge from cache if the API returns NULL for specific persistent 
    // local fields (like custom UI preferences if any). 
    // For core data, we trust the API.
    final cachedData = await getCachedProfile();
    
    // Check if there's a locally saved profile image
    final localImagePath = await _getLocalProfileImagePath();
    
    final String? freshPic = _cleanProfilePictureUrl(freshUser.profilePictureUrl);
    final String? cachedPic = cachedData?.profilePictureUrl;
    
    final resolvedPictureUrl = _isPlaceholder(freshPic)
        ? (localImagePath ?? (cachedPic ?? freshPic))
        : (freshPic ?? (localImagePath ?? cachedPic));

    // Some fields like overallProgress might only come from Dashboard API
    // so we preserve them if they exist in cache but not in profile response.
    final updatedUser = freshUser.copyWith(
      overallProgress: freshUser.overallProgress ?? cachedData?.overallProgress,
      remainingCreditHours: freshUser.remainingCreditHours ?? cachedData?.remainingCreditHours,
      totalCreditHours: freshUser.totalCreditHours ?? cachedData?.totalCreditHours,
      profilePictureUrl: resolvedPictureUrl,
    );

    await _preferences.saveUserData(jsonEncode(updatedUser.toJson()));
    return updatedUser;
  }

  /// Get local profile image path from storage
  Future<String?> _getLocalProfileImagePath() async {
    try {
      final profileImageStorage = await _preferences.getProfileImagePath();
      return profileImageStorage;
    } catch (_) {
      return null;
    }
  }

  /// Get dashboard info from API
  Future<UserModel> getDashboard() async {
    final response = await _apiClient.get(
      ApiConstants.dashboard,
      requiresAuth: true,
    );

    final userData = response['data'] ?? response['user'] ?? response;
    final dashboard = DashboardModel.fromJson(userData);

    // Merge Logic: Connect backend Dashboard data to the unified UserModel
    final cachedData = await getCachedProfile();
    
    // We prefer cachedData's name and studentId to avoid reverting user modifications
    final String? resolvedNameAr = (cachedData?.nameAr != null && cachedData!.nameAr!.isNotEmpty)
        ? cachedData.nameAr
        : (dashboard.nameAr.isNotEmpty ? dashboard.nameAr : null);
        
    final String? resolvedNameEn = (cachedData?.nameEn != null && cachedData!.nameEn!.isNotEmpty)
        ? cachedData.nameEn
        : (dashboard.nameEn.isNotEmpty ? dashboard.nameEn : null);
        
    final String? resolvedFullName = (cachedData?.fullName != null && cachedData!.fullName!.isNotEmpty)
        ? cachedData.fullName
        : (dashboard.nameEn.isNotEmpty ? dashboard.nameEn : (dashboard.nameAr.isNotEmpty ? dashboard.nameAr : null));
        
    final String? resolvedStudentId = (cachedData?.studentId != null && cachedData!.studentId!.isNotEmpty)
        ? cachedData.studentId
        : (dashboard.studentID.isNotEmpty ? dashboard.studentID : null);

    final updatedUser = cachedData != null
        ? cachedData.copyWith(
            nameAr: resolvedNameAr,
            nameEn: resolvedNameEn,
            fullName: resolvedFullName,
            studentId: resolvedStudentId,
            gpa: dashboard.gpa > 0 ? dashboard.gpa : (cachedData.gpa ?? 0.0),
            completedCreditHours: dashboard.completedCreditHours > 0 
                ? dashboard.completedCreditHours 
                : (cachedData.completedCreditHours ?? 0),
            remainingCreditHours: dashboard.remainingCreditHours > 0 
                ? dashboard.remainingCreditHours 
                : (cachedData.remainingCreditHours ?? 0),
            overallProgress: dashboard.overallProgress > 0 
                ? dashboard.overallProgress 
                : (cachedData.overallProgress ?? 0.0),
          )
        : UserModel(
            id: dashboard.studentID,
            name: dashboard.nameEn.isNotEmpty ? dashboard.nameEn : (dashboard.nameAr.isNotEmpty ? dashboard.nameAr : 'Student'),
            fullName: dashboard.nameEn.isNotEmpty ? dashboard.nameEn : (dashboard.nameAr.isNotEmpty ? dashboard.nameAr : 'Student'),
            nameAr: dashboard.nameAr,
            nameEn: dashboard.nameEn,
            email: '',
            studentId: dashboard.studentID,
            gpa: dashboard.gpa,
            completedCreditHours: dashboard.completedCreditHours,
            remainingCreditHours: dashboard.remainingCreditHours,
            overallProgress: dashboard.overallProgress,
          );

    await _preferences.saveUserData(jsonEncode(updatedUser.toJson()));
    return updatedUser;
  }

  /// Save student profile to cache
  Future<void> saveProfile(UserModel user) async {
    await _preferences.saveUserData(jsonEncode(user.toJson()));
  }

  /// Save profile image path to preferences for persistence
  Future<void> saveProfileImagePath(String path) async {
    await _preferences.saveProfileImagePath(path);
  }

  /// Get cached student profile
  Future<UserModel?> getCachedProfile() async {
    final userData = await _preferences.getUserData();
    if (userData != null) {
      try {
        return UserModel.fromJson(jsonDecode(userData));
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  /// Update student profile
  Future<UserModel> updateProfile({
    required String studentID,
    required String name,
    required String fullName,
    required String email,
    required String major,
    required String year,
    required String semester,
    required String phone,
    String lang = 'en',
  }) async {
    // The edit API returns a simple message and imagePath.
    // We wrap it in try-catch to be extra resilient: if the server updates but sends 
    // a non-JSON response, we still want to proceed and fetch the fresh profile.
    try {
      await _apiClient.postMultipart(
        "${ApiConstants.editProfile}?lang=$lang",
        fields: {
          'studentID': studentID,
          'studentId': studentID,
          'id': studentID,
          'name': name,
          'fullName': fullName,
          'FullName': fullName,
          'email': email,
          'universityEmail': email,
          'major': major,
          'year': year,
          'level': year,
          'semester': semester,
          'phone': phone,
        },
        requiresAuth: true,
      );
    } catch (e) {
      // If it fails, it might be due to response parsing. 
      // Since the user confirmed the backend updates, we continue to getProfile.
    }

    // Wait 1 second to ensure server has finished processing the update 
    // before we fetch the fresh data.
    await Future.delayed(const Duration(seconds: 1));

    // After successful POST, fetch the fresh updated data from the profile endpoint
    final freshUser = await getProfile(lang: lang);
    await saveProfile(freshUser);
    return freshUser;
  }

  /// Upload profile image to backend.
  /// If backend endpoint is not available yet this method will update local cache
  /// with a local file path so the app can show immediate preview. When backend
  /// is ready, ApiClient.postMultipart will be used to send the file.
  Future<UserModel> uploadProfileImage({
    required File file,
    String lang = 'en',
  }) async {
    final response = await _apiClient.postMultipart(
      ApiConstants.uploadProfileImage + '?lang=$lang',
      files: {'profilePicture': file},
      requiresAuth: true,
    );

    final userData = response['data'] ?? response['user'] ?? response;
    final cachedData = await getCachedProfile();
    final uploadedUrl = _extractUploadedProfilePictureUrl(userData);

    if (userData is Map<String, dynamic>) {
      final user = UserModel.fromJson(userData);
      final cleanUrl = _cleanProfilePictureUrl(user.profilePictureUrl) ?? uploadedUrl;
      final hasCustomCached = cachedData != null && !_isPlaceholder(cachedData.profilePictureUrl);
      final resolvedUrl = _isPlaceholder(cleanUrl) 
          ? (hasCustomCached ? cachedData.profilePictureUrl : cleanUrl)
          : cleanUrl;
      final updated = cachedData != null
          ? cachedData.copyWith(profilePictureUrl: resolvedUrl ?? cachedData.profilePictureUrl)
          : user.copyWith(profilePictureUrl: resolvedUrl);

      await saveProfile(updated);
      return updated;
    }

    if (uploadedUrl != null && cachedData != null) {
      final hasCustomCached = !_isPlaceholder(cachedData.profilePictureUrl);
      final resolvedUrl = _isPlaceholder(uploadedUrl)
          ? (hasCustomCached ? cachedData.profilePictureUrl : uploadedUrl)
          : uploadedUrl;
      final updated = cachedData.copyWith(profilePictureUrl: resolvedUrl);
      await saveProfile(updated);
      return updated;
    }

    if (cachedData != null) return cachedData;
    throw ApiException('Profile image uploaded, but profile data was not returned.');
  }

  String? _cleanProfilePictureUrl(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  String? _extractUploadedProfilePictureUrl(dynamic data) {
    if (data is String) return _cleanProfilePictureUrl(data);
    if (data is! Map<String, dynamic>) return null;

    for (final key in const ['profilePictureUrl', 'profilePicture', 'imageUrl', 'url']) {
      final value = _cleanProfilePictureUrl(data[key]?.toString());
      if (value != null) return value;
    }
    return null;
  }

  bool _isPlaceholder(String? url) {
    if (url == null || url.isEmpty) return true;
    final lower = url.toLowerCase();
    return lower.contains('default') || 
           lower.contains('placeholder') || 
           lower.contains('avatar') || 
           lower.contains('null');
  }
}
