import 'package:learnify/Helpers/hive_helper.dart';
import 'package:learnify/const.dart';
import 'package:learnify/edit_profile/cubit/profile_cubit.dart';
import 'package:learnify/firebase/firebase_auth.dart';
import 'package:learnify/widgets/custom_textfield.dart';
import 'package:learnify/widgets/texts.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../l10n/app_localizations.dart';

class ChangePassword extends StatelessWidget {
  ChangePassword({super.key});

  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _newAgainPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProfileCubit>();

    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        return state is ProfileEditingLoading
            ? Center(child: CircularProgressIndicator())
            : Scaffold(
                resizeToAvoidBottomInset: true,
                appBar: AppBar(
                  leading: IconButton(
                    icon: Icon(Icons.arrow_back),
                    onPressed: () {
                      Get.back();
                    },
                  ),
                  title: boldtexts(
                    AppLocalizations.of(context)!.fill_profile,
                  ),
                ),
                body: SafeArea(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(padding(context.width)),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        spacing: context.height * 0.02,
                        children: [
                          boldtexts(AppLocalizations.of(context)!.old_pass),
                          CustomTextfield(
                            isPassword: true,
                            prefixIcon: Icon(CupertinoIcons.lock),
                            text: AppLocalizations.of(context)!.old_pass,
                            controller: _oldPasswordController,
                            validator: (val) {
                              if (val!.length < 6) {
                                return AppLocalizations.of(context)!.invalid;
                              }
                              return null;
                            },
                          ),
                          boldtexts(AppLocalizations.of(context)!.new_pass),
                          CustomTextfield(
                            isPassword: true,
                            prefixIcon: Icon(CupertinoIcons.lock),
                            text: AppLocalizations.of(context)!.new_pass,
                            controller: _newPasswordController,
                            validator: (val) {
                              if (val!.length < 6) {
                                return AppLocalizations.of(context)!.invalid;
                              }
                              return null;
                            },
                          ),
                          boldtexts(
                            "${AppLocalizations.of(context)!.new_pass}${AppLocalizations.of(context)!.again}",
                          ),
                          CustomTextfield(
                            isPassword: true,
                            prefixIcon: Icon(CupertinoIcons.lock),
                            text: AppLocalizations.of(context)!.new_pass,
                            controller: _newAgainPasswordController,
                            validator: (val) {
                              if (val!.length < 6) {
                                return AppLocalizations.of(context)!.invalid;
                              }
                              return null;
                            },
                          ),
                          GestureDetector(
                            onTap: () {
                              if (_newPasswordController.text ==
                                  _newAgainPasswordController.text) {
                                FirebaseAuthHelper.changePassword(
                                  email: HiveHelper.getUserEmail()!,
                                  currentPassword: _oldPasswordController.text,
                                  newPassword: _newPasswordController.text,
                                );
                                Get.back();
                              } else {
                                Get.snackbar(
                                  AppLocalizations.of(context)!.error,
                                  AppLocalizations.of(context)!.wrong_pass,
                                  backgroundColor: Colors.red,
                                );
                              }
                            },
                            child: signButton(
                              h: context.height,
                              text: AppLocalizations.of(context)!.change_pass,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
      },
    );
  }
}
