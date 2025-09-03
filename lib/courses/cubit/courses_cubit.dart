import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:learnify/Helpers/hive_helper.dart';
import 'package:learnify/home/cubit/home_cubit.dart';
import 'package:learnify/home/models/courses_model.dart';
import 'package:learnify/widgets/qr_viewer.dart';

import '../../Helpers/dio_helper.dart';

part 'courses_state.dart';

class CoursesCubit extends Cubit<CoursesState> {
  final HomeCubit homeCubit;

  CoursesCubit({required this.homeCubit}) : super(CoursesInitial());

  List<CoursesModel> _currentCourses = [];

  List<int> get saved => HiveHelper.getSavedCourses() ?? [];

  void reset(List<CoursesModel> courses) {
    _currentCourses = courses;
    emit(CoursesSuccess(courses: courses, selectedCategory: null));
  }

  void changeCat({required String cat, required List<CoursesModel> courses}) {
    emit(CoursesLoading());
    try {
      final filteredCourses =
          homeCubit.getCoursesByCategory(cat, courses: courses);
      _currentCourses = filteredCourses;
      emit(CoursesSuccess(courses: filteredCourses, selectedCategory: cat));
    } catch (e) {
      emit(CoursesFailed());
    }
  }

  Future<void> saveCourse(int id) async {
    emit(CoursesLoading());
    try {
      if (await HiveHelper.isSaved(id)) {
        emit(CoursesSuccess(courses: _currentCourses));
      } else {
        await HiveHelper.setSavedCourses(id);
        emit(CoursesSuccess(courses: _currentCourses));
      }
    } catch (e) {
      emit(CoursesFailed());
    }
  }

  Future<void> unSaveCourse(int id) async {
    emit(CoursesLoading());
    try {
      await HiveHelper.unSaveCourse(id);
      emit(CoursesSuccess(courses: _currentCourses));
    } catch (e) {
      emit(CoursesFailed());
    }
  }

  Future<void> setEnrolled(
      {required String userId,
      required int courseId,
      required int points,
      required bool isCode,
      String? code}) async {
    emit(CoursesLoading());

    if (isCode) {
      if (code == null || code.isEmpty) {
        emit(CoursesFailed());
        return;
      }

      try {
        final response =
            await DioHelper.postData(path: 'rpc/enroll_with_qr', body: {
          'p_qr_code': code,
          'p_user_id': userId,
          'p_course_id': courseId,
        });
        final status = response.statusCode ?? 0;
        final isSuccess = status >= 200 && status < 300;

        if (isSuccess) {
          await HiveHelper.setEnrolledCourses(enrolledcourse: courseId);
          emit(CoursesSuccess());
        } else {
          emit(CoursesFailed());
        }
      } catch (e) {
        emit(CoursesFailed());
      }
      return;
    }
    Get.to(
      () => QrViewer(
        points: points,
        courseId: courseId,
        userId: userId,
        onResult: (bool success) {
          if (success) {
            emit(CoursesSuccess(courses: _currentCourses));
          } else {
            emit(CoursesFailed());
          }
        },
      ),
      preventDuplicates: true,
    );
  }

  bool isEnrolled({int? courseId}) {
    if (courseId == null) return false;
    try {
      final enrolled = HiveHelper.getEnrolledCourses();
      return enrolled?.contains(courseId) ?? false;
    } catch (e) {
      return false;
    }
  }
}
