import 'package:learnify/Helpers/hive_helper.dart';
import 'package:learnify/const.dart';
import 'package:learnify/edit_profile/change_password.dart';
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
import '../language_cubit/language_cubit.dart';

class EditProfile extends StatelessWidget {
  EditProfile({super.key});

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProfileCubit>();

    return BlocConsumer<ProfileCubit, ProfileState>(
      listener: (context, state) {
        if (state is ProfileDeletingFailure || state is ProfileEditingFailure) {
          Get.snackbar(
            AppLocalizations.of(context)!.error,
            AppLocalizations.of(context)!.error_message,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        } else if (state is ProfileEditingSuccess ||
            state is ProfileDeletingSuccess) {
          Get.snackbar(
            AppLocalizations.of(context)!.success,
            AppLocalizations.of(context)!.success_message,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          resizeToAvoidBottomInset: true,
          appBar: AppBar(
            leading: GestureDetector(
                onTap: () {
                  if (LanguageCubit.isArabic) {
                    context.read<LanguageCubit>().toEnglish();
                  } else {
                    context.read<LanguageCubit>().toArabic();
                  }
                },
                child: Icon(Icons.translate)),
            title: boldtexts(
              AppLocalizations.of(context)!.edit_profile,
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
                    boldtexts(AppLocalizations.of(context)!.name),
                    CustomTextfield(
                      isEnabled: cubit.isEnabled,
                      prefixIcon: const Icon(CupertinoIcons.person),
                      text: HiveHelper.getUserName() ?? "",
                      controller: _nameController,
                      validator: (value) {
                        if (value == null ||
                            value.isEmpty ||
                            value == HiveHelper.getUserName()) {
                          return AppLocalizations.of(context)!.required;
                        }
                        return null;
                      },
                    ),
                    boldtexts(AppLocalizations.of(context)!.email),
                    CustomTextfield(
                      text: FirebaseAuth.instance.currentUser?.email ??
                          AppLocalizations.of(context)!.email,
                      isEnabled: false,
                    ),
                    boldtexts(AppLocalizations.of(context)!.phone),
                    CustomTextfield(
                      isEnabled: cubit.isEnabled,
                      prefixIcon: const Icon(CupertinoIcons.phone),
                      text: HiveHelper.getUserPhone() ?? "",
                      controller: _phoneController,
                      validator: (value) {
                        if (value == null ||
                            value.isEmpty ||
                            value.length < 11 ||
                            value == HiveHelper.getUserPhone()) {
                          return AppLocalizations.of(context)!.invalid;
                        }
                        return null;
                      },
                    ),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      transitionBuilder: (child, animation) {
                        return FadeTransition(
                          opacity: animation,
                          child:
                              ScaleTransition(scale: animation, child: child),
                        );
                      },
                      child: cubit.isEnabled
                          ? GestureDetector(
                              key: const ValueKey("doneButton"),
                              onTap: () {
                                if (_formKey.currentState!.validate()) {
                                  cubit.patchEdit(
                                    phone: _phoneController.text,
                                    name: _nameController.text,
                                  );
                                } else {
                                  Get.snackbar(
                                      AppLocalizations.of(context)!.error,
                                      AppLocalizations.of(context)!
                                          .error_message,
                                      backgroundColor: Colors.red,
                                      colorText: Colors.white);
                                }
                              },
                              child: state is ProfileEditingLoading
                                  ? const CircularProgressIndicator()
                                  : signButton(
                                      h: context.height,
                                      text: AppLocalizations.of(context)!
                                          .success_message,
                                      withArrow: false,
                                    ),
                            )
                          : GestureDetector(
                              key: const ValueKey("continueButton"),
                              onTap: () {
                                cubit.startEditing(context);
                              },
                              child: signButton(
                                h: context.height,
                                text: AppLocalizations.of(context)!.ccontinue,
                                withArrow: false,
                              ),
                            ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Get.to(() => ChangePassword());
                      },
                      child: signButton(
                        h: context.height,
                        text: AppLocalizations.of(context)!.change_pass,
                        withArrow: true,
                      ),
                    ),
                    GestureDetector(
                      onTap: () async {
                        await cubit.deleteAccount(context: context);
                      },
                      child: state is ProfileDeletingLoading
                          ? const CircularProgressIndicator()
                          : signButton(
                              withArrow: false,
                              color: Colors.red,
                              h: context.height,
                              text:
                                  AppLocalizations.of(context)!.delete_account,
                            ),
                    ),
                    GestureDetector(
                      onTap: () async {
                        await cubit.signout(context: context);
                      },
                      child: signButton(
                        withArrow: false,
                        color: Colors.red,
                        h: context.height,
                        text: AppLocalizations.of(context)!.sign_out,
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
