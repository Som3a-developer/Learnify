import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:learnify/admin/cubit/admin_cubit.dart';
import 'package:learnify/admin/model/user_model.dart';
import 'package:learnify/admin/user_enrolled_courses.dart';
import 'package:learnify/const.dart';
import 'package:learnify/home/models/courses_model.dart';
import 'package:learnify/widgets/texts.dart';
import '../l10n/app_localizations.dart';

class ShowAllUsers extends StatelessWidget {
  const ShowAllUsers({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AdminCubit>();
    return BlocProvider(
      create: (context) => AdminCubit()..getUsers(),
      child: Scaffold(
        appBar: AppBar(
          leading: GestureDetector(
              onTap: () => cubit.signout(context: context),
              child: Icon(Icons.logout)),
          title: boldtexts(
            AppLocalizations.of(context)!.show_all_users,
          ),
        ),
        body: Padding(
          padding: EdgeInsets.all(padding(context.width)),
          child: BlocConsumer<AdminCubit, AdminState>(
            listener: (context, state) {
              if (state is ProfileDeletingFailure) {
                Get.snackbar(
                  AppLocalizations.of(context)!.error,
                  AppLocalizations.of(context)!.error_message,
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                );
              } else if (state is ProfileDeletingSuccess) {
                Get.snackbar(
                  AppLocalizations.of(context)!.success,
                  AppLocalizations.of(context)!.success_message,
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                );
              }
            },
            builder: (context, state) {
              if (state is AdminLoading) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              } else if (state is AdminLoaded) {
                final List<UserModel> allStudents = state.users;

                if (allStudents.isEmpty) {
                  return Center(
                    child: Text(
                      AppLocalizations.of(context)!.no_users,
                    ),
                  );
                }

                return ListView.separated(
                  itemCount: allStudents.length,
                  itemBuilder: (c, i) {
                    final student = allStudents[i];
                    final id = student.userId;
                    final studentName = student.userName ?? "Unknown";
                    final firstLetter =
                        studentName.isNotEmpty ? studentName[0] : "?";

                    return GestureDetector(
                      child: ListTile(
                        trailing: GestureDetector(
                          onTap: () {
                            cubit.deleteAccount(
                                context: context, userId: student.userId);
                          },
                          child: Icon(
                            Icons.delete,
                            color: Colors.red,
                          ),
                        ),
                        leading: CircleAvatar(
                          radius: context.width * .08,
                          backgroundColor: Colors.black,
                          child: Text(
                            firstLetter,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        title: Text(
                          studentName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        onTap: () async {
                          await cubit.getStudentEnrolled(id: id ?? "");
                          Get.to(
                            () => UserEnrolledCourses(
                              student: studentName,
                              course: cubit.courses, // لو عنده كورسات
                            ),
                          );
                        },
                      ),
                    );
                  },
                  separatorBuilder: (c, i) => const Divider(
                    thickness: 1,
                    indent: 5,
                  ),
                );
              } else if (state is AdminError) {
                return Center(
                  child: Text(state.message),
                );
              }
              return const SizedBox();
            },
          ),
        ),
      ),
    );
  }
}
