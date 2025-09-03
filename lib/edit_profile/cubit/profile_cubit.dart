import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:learnify/Helpers/dio_helper.dart';
import 'package:meta/meta.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../Helpers/hive_helper.dart';
import '../../const.dart';
import '../../firebase/firebase_auth.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/texts.dart';

part 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit() : super(ProfileInitial());
  bool isEnabled = false;
  Timer? _timer;
  final _passwordController =
      TextEditingController(); // لادخال الباسورد عند الحذف
  void periodic() {
    _timer = Timer.periodic(Duration(minutes: 2), (timer) async {
      isEnabled = false;
      emit(ProfileInitial());
      _timer?.cancel();
    });
  }

  void startEditing(BuildContext context) {
    emit(ProfileEditing());

    Get.snackbar(AppLocalizations.of(context)!.go,
        AppLocalizations.of(context)!.start_edit,
        colorText: Colors.white, backgroundColor: Colors.blue);
    isEnabled = true;
    periodic();
  }

  Future<void> patchEdit({required String name, required String phone}) async {
    emit(ProfileEditingLoading());
    try {
      await DioHelper.postData(path: "rpc/update_user_profile", body: {
        "p_user_id": HiveHelper.getToken(),
        "p_user_name": name,
        "p_phone": phone,
      });
      await HiveHelper.setUser(
          name: name, phone: phone, email: HiveHelper.getUserEmail());
      isEnabled = false;
      emit(ProfileEditingSuccess());
    } catch (e) {
      emit(ProfileEditingFailure());
    }
  }

  Future<void> deleteAccount({required BuildContext context}) async {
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
                title: Text(
                  AppLocalizations.of(context)!.delete_account,
                ),
                content: Text(AppLocalizations.of(context)!.sure),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: Text(
                      AppLocalizations.of(context)!.cancel,
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                    onPressed: () => Navigator.pop(ctx, true),
                    child: Text(AppLocalizations.of(context)!.yes),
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
        emit(ProfileInitial());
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
              title: Text(
                AppLocalizations.of(context)!.confirm_pass,
              ),
              content: CustomTextfield(
                controller: passwordController,
                isPassword: true,
                prefixIcon: Icon(Icons.lock),
                text: AppLocalizations.of(context)!.enter_current_pass,
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text(AppLocalizations.of(context)!.cancel),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(AppLocalizations.of(context)!.yes),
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
          emit(ProfileInitial());
        }
      }

      await Future.delayed(const Duration(milliseconds: 500));
      emit(ProfileInitial());
    } catch (e) {
      emit(ProfileDeletingFailure(e.toString()));
      await Future.delayed(const Duration(milliseconds: 500));
      emit(ProfileInitial());
    }
  }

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
                  child: Text(
                    AppLocalizations.of(context)!.cancel,
                  ),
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
      emit(ProfileInitial());
    }
  }
}
