import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:learnify/const.dart';
import 'package:learnify/home/models/courses_model.dart';
import 'package:learnify/widgets/texts.dart';
import '../l10n/app_localizations.dart';

class UserEnrolledCourses extends StatelessWidget {
  const UserEnrolledCourses({
    super.key,
    required this.course,
    required this.student,
  });

  final List<CoursesModel> course;
  final String student;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: GestureDetector(
          onTap: () {
            Get.back();
          },
          child: Icon(
            Icons.arrow_back,
          ),
        ),
        title:
            boldtexts("${AppLocalizations.of(context)!.enrolled_by} $student"),
      ),
      body: ListView.builder(
        itemBuilder: (c, i) => _buildCourseCard(context, course[i]),
        itemCount: course.length,
      ),
    );
  }

  Widget _buildCourseCard(BuildContext context, CoursesModel course) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(padding(context.width)),
          child: Row(
            children: [
              // صورة الكورس أو Placeholder
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  "${img}Video.png",
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              // بيانات الكورس
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.title ?? "",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
