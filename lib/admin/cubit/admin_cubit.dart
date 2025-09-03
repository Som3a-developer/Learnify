import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:learnify/Helpers/dio_helper.dart';
import 'package:learnify/Helpers/hive_helper.dart';
import 'package:learnify/admin/model/user_model.dart';
import 'package:learnify/courses/cubit/courses_cubit.dart';
import 'package:learnify/home/cubit/home_cubit.dart';
import 'package:meta/meta.dart';

import '../../firebase/firebase_auth.dart';
import '../../home/models/courses_model.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../l10n/app_localizations.dart';
import '../../widgets/custom_textfield.dart';

part 'admin_state.dart';

class AdminCubit extends Cubit<AdminState> {
  AdminCubit() : super(AdminInitial());

  List<UserModel> model = [];
  List<CoursesModel> courses = [];

  Future<void> signout({required BuildContext context}) async {
    final confirm = await showDialog<bool>(
          context: context,
          builder: (ctx) => ScaleTransition(
            scale: CurvedAnimation(
              parent: ModalRoute.of(ctx)!.animation!,
              curve: Curves.easeInOut,
            ),
            child: AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text(AppLocalizations.of(context)!.sign_out),
              content: Text(AppLocalizations.of(context)!.signout_makesure),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                  ),
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(AppLocalizations.of(context)!.sign_out),
                ),
              ],
            ),
          ),
        ) ??
        false;

    if (confirm) {
      await FirebaseAuthHelper.signOutUser(context);
      emit(AdminInitial());
    }
  }

  Future<void> getUsers() async {
    if (HiveHelper.checkIsAdmin() != true) {
      emit(AdminError("Not authorized as admin"));
      return;
    }

    emit(AdminLoading());
    print("objectobjectobject");
    try {
      final response = await DioHelper.getData(path: "users");
      final List<dynamic> rawData = response.data; // جاي من API
      final List<Map<String, dynamic>> users =
          rawData.cast<Map<String, dynamic>>();

      HiveHelper.setAllUsers(users: users);

      model = users.map((e) => UserModel.fromJson(e)).toList();

      emit(AdminLoaded(model));
    } catch (e) {
      emit(AdminError("$e Failed to load users. Check your connection."));
    }
  }

  Future<void> deleteAccount(
      {required BuildContext context, required userId}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final isGoogle =
        user.providerData.any((info) => info.providerId == "google.com");

    Future<bool> confirmDelete() async {
      return await showDialog<bool>(
            context: context,
            builder: (ctx) => ScaleTransition(
              scale: CurvedAnimation(
                parent: ModalRoute.of(ctx)!.animation!,
                curve: Curves.easeInOut,
              ),
              child: AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                title: const Text("Delete Account"),
                content:
                    const Text("Are you sure you want to delete your account?"),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text("Cancel"),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                    onPressed: () => Navigator.pop(ctx, true),
                    child: const Text("Yes, Delete"),
                  ),
                ],
              ),
            ),
          ) ??
          false;
    }

    try {
      emit(ProfileDeletingLoading());

      final confirm = await confirmDelete();
      if (!confirm) {
        emit(AdminInitial());
        return;
      }

      if (isGoogle) {
        await FirebaseAuthHelper.deleteAccount(context: context);
        emit(ProfileDeletingSuccess());
      } else {
        final passwordController = TextEditingController();

        final confirmed = await showDialog<bool>(
          context: context,
          builder: (ctx) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: const Text("Confirm Password"),
              content: CustomTextfield(
                controller: passwordController,
                isPassword: true,
                prefixIcon: const Icon(Icons.lock),
                text: "Enter your current password",
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text("Confirm"),
                ),
              ],
            );
          },
        );

        if (confirmed == true) {
          await FirebaseAuthHelper.deleteAccount(
            context: context,
            email: user.email!,
            password: passwordController.text,
          );
          emit(ProfileDeletingSuccess());
        } else {
          emit(AdminInitial());
        }
      }

      await Future.delayed(const Duration(milliseconds: 500));
      emit(AdminInitial());
    } catch (e) {
      emit(ProfileDeletingFailure(e.toString()));
      await Future.delayed(const Duration(milliseconds: 500));
      emit(AdminInitial());
    }
  }

  Future<void> getStudentEnrolled({required String id}) async {
    final response = await DioHelper.postData(
      path: "rpc/get_user_enrolled_courses",
      body: {
        "p_user_id": id,
      },
    );
    final List<dynamic> data = response.data;

    courses = data.map((e) => CoursesModel.fromJson(e)).toList();
  }
}
