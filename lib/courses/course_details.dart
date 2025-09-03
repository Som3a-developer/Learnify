import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart' hide ContextExtensionss;
import 'package:learnify/Helpers/hive_helper.dart';
import 'package:learnify/const.dart';
import 'package:learnify/courses/cubit/courses_cubit.dart';
import 'package:learnify/courses/full_screen.dart';
import 'package:learnify/extentions.dart';
import 'package:learnify/firebase/firebase_auth.dart';
import 'package:learnify/home/models/courses_model.dart';
import 'package:learnify/widgets/texts.dart';
import '../l10n/app_localizations.dart';

class CourseDetails extends StatelessWidget {
  const CourseDetails({super.key, required this.course});

  final CoursesModel course;

  @override
  Widget build(BuildContext context) {
    final height = context.height;
    final width = context.width;
    final cubit = context.read<CoursesCubit>();
    return BlocListener<CoursesCubit, CoursesState>(
      listener: (context, state) {
        if (state is CoursesSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            snackBarAnimationStyle: AnimationStyle(
              curve: ElasticInCurve(),
              duration: Duration(seconds: 1),
              reverseDuration: Duration(milliseconds: 250),
            ),
            SnackBar(
              content: Text(
                AppLocalizations.of(context)!.enrolled,
              ),
              backgroundColor: Colors.green,
            ),
          );
        } else if (state is CoursesFailed) {
          ScaffoldMessenger.of(context).showSnackBar(
            snackBarAnimationStyle: AnimationStyle(
              curve: ElasticInCurve(),
              reverseDuration: Duration(milliseconds: 250),
              duration: const Duration(seconds: 1),
            ),
            SnackBar(
              content: Text(
                AppLocalizations.of(context)!.enroll_failed,
              ),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 1),
            ),
          );
        }
      },
      child: Scaffold(
        body: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: height * 0.28,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black,
                ),
              ),
            ),
            Positioned.fill(
              top: height * 0.28,
              child: Container(
                color: Colors.white,
              ),
            ),
            Positioned.fill(
              top: height * 0.2,
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: width * 0.04),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: height * 0.06),
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.only(
                            top: height * 0.06,
                            bottom: height * 0.03,
                            left: width * 0.04,
                            right: width * 0.04,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(width * 0.04),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 6,
                                spreadRadius: 1,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            spacing: height * 0.0005,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                course.category ?? "",
                                style: TextStyle(
                                  color: Colors.orange,
                                  fontSize: width * 0.03,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              SizedBox(height: height * 0.005),
                              Text(
                                course.title ?? "",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: width * 0.045,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              SizedBox(height: height * 0.015),
                              Text(
                                AppLocalizations.of(context)!.about,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: width * 0.03,
                                ),
                              ),
                              SizedBox(height: height * 0.01),
                              Padding(
                                padding: EdgeInsets.only(left: width * 0.02),
                                child: Text(
                                  course.description ?? "",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w400,
                                    fontSize: width * 0.04,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          top: -width * 0.11,
                          right: 0,
                          child: GestureDetector(
                            onTap: () {
                              if (HiveHelper.isEnrolled(course.courseId ?? 1)) {
                                Get.to(() => FullScreenYoutubePlayer(
                                      url: course.url ?? "",
                                    ));
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  snackBarAnimationStyle: AnimationStyle(
                                    curve: ElasticInCurve(),
                                    duration: Duration(seconds: 1),
                                    reverseDuration:
                                        Duration(milliseconds: 250),
                                  ),
                                  SnackBar(
                                    content: Text(
                                      AppLocalizations.of(context)!
                                          .not_enrolled,
                                    ),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            },
                            child: Image.asset(
                              "${img}Video.png",
                              width: width * 0.22,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: height * 0.03),
                    boldtexts(
                      AppLocalizations.of(context)!.publisher,
                    ),
                    SizedBox(height: height * 0.01),
                    Row(
                      spacing: width * 0.02,
                      children: [
                        CircleAvatar(
                          radius: width * 0.065,
                          backgroundImage: AssetImage(img + "profile.png"),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              course.publisher ?? "",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: width * 0.04,
                              ),
                            ),
                            Text(
                              course.category ?? "",
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: width * 0.03,
                              ),
                            ),
                          ],
                        ),
                        Spacer(),
                        Icon(
                          CupertinoIcons.chat_bubble_2,
                          color: Colors.black,
                        ),
                      ],
                    ),
                    SizedBox(height: height * 0.04),
                    BlocBuilder<CoursesCubit, CoursesState>(
                      builder: (context, state) {
                        return cubit.isEnrolled(
                          courseId: course.courseId ?? -1,
                        )
                            ? Container(
                                alignment: Alignment.center,
                                height: height * 0.07,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.green,
                                  borderRadius:
                                      BorderRadius.circular(width * 0.04),
                                ),
                                child: Text(
                                  AppLocalizations.of(context)!.enrolled,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: width * 0.04,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              )
                            : GestureDetector(
                                onTap: () {
                                  _showEnrollOptions(
                                    context,
                                    points: course.points!,
                                    userId: HiveHelper.getToken()!,
                                    courseId: course.courseId ?? 1,
                                    cubit: cubit,
                                  );
                                },
                                child: signButton(
                                    h: height,
                                    text:
                                        AppLocalizations.of(context)!.enroll));
                      },
                    )
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void _showEnrollOptions(
  BuildContext context, {
  required int points,
  required int courseId,
  required String userId,
  required CoursesCubit cubit,
}) {
  final width = MediaQuery.of(context).size.width;
  final height = MediaQuery.of(context).size.height;
  final TextEditingController codeController = TextEditingController();

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    // مهم عشان يطلع فوق الكيبورد
    backgroundColor: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(width * 0.05)),
    ),
    builder: (context) {
      return Padding(
        padding: EdgeInsets.only(
          left: width * 0.04,
          right: width * 0.04,
          top: width * 0.04,
          bottom: MediaQuery.of(context).viewInsets.bottom + width * 0.04,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppLocalizations.of(context)!.enroll_method,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: width * 0.045,
                ),
              ),
              SizedBox(height: height * 0.02),

              // زرار QR
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                  cubit.setEnrolled(
                      points: points,
                      userId: userId,
                      courseId: courseId,
                      isCode: false);
                },
                child: Container(
                  alignment: Alignment.center,
                  height: height * 0.07,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(width * 0.04),
                  ),
                  child: Text(
                    AppLocalizations.of(context)!.qr_enroll,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: width * 0.04,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              SizedBox(height: height * 0.02),

              // إدخال كود
              TextField(
                controller: codeController,
                decoration: InputDecoration(
                  hintText: AppLocalizations.of(context)!.enroll_code,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(width * 0.03),
                  ),
                ),
              ),
              SizedBox(height: height * 0.015),

              GestureDetector(
                onTap: () async {
                  FocusScope.of(context).unfocus();
                  Navigator.pop(context);
                  cubit.setEnrolled(
                    userId: userId,
                    courseId: courseId,
                    points: points,
                    isCode: true,
                    code: codeController.text,
                  );
                },
                child: Container(
                  alignment: Alignment.center,
                  height: height * 0.07,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(width * 0.04),
                  ),
                  child: Text(
                    AppLocalizations.of(context)!.enter_code,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: width * 0.04,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              SizedBox(height: height * 0.01),
            ],
          ),
        ),
      );
    },
  );
}
