import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:learnify/const.dart';
import 'package:learnify/home/models/courses_model.dart';
import 'package:learnify/widgets/texts.dart';
import '../courses/popular_courses.dart';
import '../home/cubit/home_cubit.dart';
import '../l10n/app_localizations.dart';

class Publishers extends StatelessWidget {
  const Publishers({
    super.key,
    required this.allPublishers,
    required this.width,
  });

  final List<String> allPublishers;
  final double width;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HomeCubit>();

    return Scaffold(
      appBar: AppBar(
        title: boldtexts(AppLocalizations.of(context)!.publisher),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(padding(context.width)),
        child: publishersScreen(
          width: width,
          cubit: cubit,
        ),
      ),
    );
  }

  Widget publishersScreen({required double width, required HomeCubit cubit}) {
    return Column(
      spacing: .1,
      children: [
        ListView.separated(
            physics: NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemBuilder: (c, i) {
              return GestureDetector(
                onTap: () {
                  Get.to(
                    () => PopularCourses(
                      categories: [allPublishers[i]],
                      courses: cubit.getCoursesByPublisher(
                        allPublishers[i],
                      ),
                      screenName: allPublishers[i],
                      isBack: true,
                    ),
                  );
                },
                child: Padding(
                  padding: EdgeInsets.only(right: width * 0.03),
                  child: mentorAvatar(allPublishers[i], width),
                ),
              );
            },
            separatorBuilder: (c, i) => SizedBox(
                  height: width * .08,
                ),
            itemCount: allPublishers.length)
      ],
    );
  }

  Widget mentorAvatar(String name, double width) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(50),
        color: blueColor(),
      ),
      child: Padding(
        padding: EdgeInsets.all(width * .02),
        child: Row(
          children: [
            CircleAvatar(radius: width * 0.08, backgroundColor: Colors.black),
            SizedBox(width: width * .03),
            Text(name,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
      ),
    );
  }
}
