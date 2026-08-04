import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../repositories/course_repository.dart';
import '../utils/app_preferences.dart';
import '../network/api_client.dart';

// States
abstract class CourseRegistrationState extends Equatable {
  final Set<String> registeredCourseIds;
  final Set<String> waitingCourseIds;
  final Map<String, bool> loadingCourseIds;

  const CourseRegistrationState({
    required this.registeredCourseIds,
    required this.waitingCourseIds,
    required this.loadingCourseIds,
  });

  @override
  List<Object?> get props => [registeredCourseIds, waitingCourseIds, loadingCourseIds];
}

class CourseRegistrationInitial extends CourseRegistrationState {
  const CourseRegistrationInitial()
    : super(registeredCourseIds: const {}, waitingCourseIds: const {}, loadingCourseIds: const {});
}

class CourseRegistrationUpdated extends CourseRegistrationState {
  final String? lastError;
  final String? lastCourseId;
  final ApiException? lastException;

  const CourseRegistrationUpdated({
    required super.registeredCourseIds,
    required super.waitingCourseIds,
    required super.loadingCourseIds,
    this.lastError,
    this.lastCourseId,
    this.lastException,
  });

  @override
  List<Object?> get props => [
    super.props,
    lastError,
    lastCourseId,
    lastException,
  ];
}

// Cubit
class CourseRegistrationCubit extends Cubit<CourseRegistrationState> {
  final CourseRepository _repository;
  final AppPreferences _prefs;

  CourseRegistrationCubit({
    required CourseRepository repository,
    required AppPreferences prefs,
  }) : _repository = repository,
       _prefs = prefs,
       super(const CourseRegistrationInitial()) {
    _loadPersistedState();
  }

  void _loadPersistedState() {
    final ids = _prefs.getRegisteredCourses();
    emit(
      CourseRegistrationUpdated(
        registeredCourseIds: ids.toSet(),
        waitingCourseIds: const {},
        loadingCourseIds: const {},
        lastException: null,
      ),
    );
  }

  Future<void> registerCourse({
    required String courseID,
    required String lang,
  }) async {
    final previousRegistered = Set<String>.from(state.registeredCourseIds);
    final previousWaiting = Set<String>.from(state.waitingCourseIds);
    final currentLoading = Map<String, bool>.from(state.loadingCourseIds);

    // Optimistic UI update - add to waiting list
    final newWaiting = Set<String>.from(previousWaiting)..add(courseID);
    currentLoading[courseID] = true;

    emit(
      CourseRegistrationUpdated(
        registeredCourseIds: previousRegistered,
        waitingCourseIds: newWaiting,
        loadingCourseIds: currentLoading,
      ),
    );

    try {
      final success = await _repository.registerCourse(
        courseID: courseID,
        lang: lang,
      );

      currentLoading.remove(courseID);
      if (success) {
        // Save to registered courses for persistence
        final allRegistered = [...previousRegistered, ...newWaiting];
        await _prefs.setRegisteredCourses(allRegistered.toList());
        emit(
          CourseRegistrationUpdated(
            registeredCourseIds: previousRegistered,
            waitingCourseIds: newWaiting,
            loadingCourseIds: currentLoading,
            lastCourseId: courseID,
            lastException: null,
          ),
        );
      } else {
        // Rollback
        emit(
          CourseRegistrationUpdated(
            registeredCourseIds: previousRegistered,
            waitingCourseIds: previousWaiting,
            loadingCourseIds: currentLoading,
            lastError: "Failed to register $courseID",
            lastException: null,
            lastCourseId: courseID,
          ),
        );
      }
    } catch (e) {
      currentLoading.remove(courseID);
      // Rollback on error
      String errorMsg = e.toString();
      if (e is ApiException) {
        errorMsg = e.message;
        emit(
          CourseRegistrationUpdated(
            registeredCourseIds: previousRegistered,
            waitingCourseIds: previousWaiting,
            loadingCourseIds: currentLoading,
            lastError: errorMsg,
            lastCourseId: courseID,
            lastException: e,
          ),
        );
      } else {
        if (e is Exception) {
          errorMsg = e.toString().replaceAll('Exception: ', '');
        }
        emit(
          CourseRegistrationUpdated(
            registeredCourseIds: previousRegistered,
            waitingCourseIds: previousWaiting,
            loadingCourseIds: currentLoading,
            lastError: errorMsg,
            lastCourseId: courseID,
            lastException: null,
          ),
        );
      }
    }
  }

  Future<void> dropCourse({
    required String courseID,
    required String lang,
  }) async {
    final previousRegistered = Set<String>.from(state.registeredCourseIds);
    final previousWaiting = Set<String>.from(state.waitingCourseIds);
    final currentLoading = Map<String, bool>.from(state.loadingCourseIds);

    // Optimistic UI update - remove from both registered and waiting
    final newRegistered = Set<String>.from(previousRegistered)..remove(courseID);
    final newWaiting = Set<String>.from(previousWaiting)..remove(courseID);
    currentLoading[courseID] = true;

    emit(
      CourseRegistrationUpdated(
        registeredCourseIds: newRegistered,
        waitingCourseIds: newWaiting,
        loadingCourseIds: currentLoading,
      ),
    );

    try {
      final success = await _repository.dropCourse(
        courseID: courseID,
        lang: lang,
      );

      currentLoading.remove(courseID);
      if (success) {
        await _prefs.setRegisteredCourses(newRegistered.toList());
        emit(
          CourseRegistrationUpdated(
            registeredCourseIds: newRegistered,
            waitingCourseIds: newWaiting,
            loadingCourseIds: currentLoading,
            lastCourseId: courseID,
            lastException: null,
          ),
        );
      } else {
        // Rollback
        emit(
          CourseRegistrationUpdated(
            registeredCourseIds: previousRegistered,
            waitingCourseIds: previousWaiting,
            loadingCourseIds: currentLoading,
            lastError: "Failed to drop $courseID",
            lastException: null,
            lastCourseId: courseID,
          ),
        );
      }
    } catch (e) {
      currentLoading.remove(courseID);
      // Rollback on error
      String errorMsg = e.toString();
      if (e is ApiException) {
        errorMsg = e.message;
        emit(
          CourseRegistrationUpdated(
            registeredCourseIds: previousRegistered,
            waitingCourseIds: previousWaiting,
            loadingCourseIds: currentLoading,
            lastError: errorMsg,
            lastCourseId: courseID,
            lastException: e,
          ),
        );
      } else {
        if (e is Exception) {
          errorMsg = e.toString().replaceAll('Exception: ', '');
        }
        emit(
          CourseRegistrationUpdated(
            registeredCourseIds: previousRegistered,
            waitingCourseIds: previousWaiting,
            loadingCourseIds: currentLoading,
            lastError: errorMsg,
            lastCourseId: courseID,
            lastException: null,
          ),
        );
      }
    }
  }

  bool isRegistered(String courseID) {
    return state.registeredCourseIds.contains(courseID);
  }

  bool isWaiting(String courseID) {
    return state.waitingCourseIds.contains(courseID);
  }

  bool isLoading(String courseID) {
    return state.loadingCourseIds[courseID] ?? false;
  }
}
