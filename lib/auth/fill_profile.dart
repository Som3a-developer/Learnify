import 'package:learnify/auth/cubit/login_cubit.dart';
import 'package:learnify/const.dart';
import 'package:learnify/home/home_screen.dart';
import 'package:learnify/widgets/custom_textfield.dart';
import 'package:learnify/widgets/texts.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../l10n/app_localizations.dart';

class FillProfile extends StatelessWidget {
  FillProfile({super.key, required this.token});

  final String token;
  final _nameController = TextEditingController();

  final _phoneController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<LoginCubit>();

    return BlocConsumer<LoginCubit, LoginState>(
      listener: (context, state) async {
        if (state is LoginSuccess) {
          Get.offAll(() => HomeScreen());
          Get.snackbar(
            AppLocalizations.of(context)!.success,
            AppLocalizations.of(context)!.success_message,
            backgroundColor: Colors.green.withOpacity(0.8),
          );
          await Future.delayed(Duration(seconds: 1));
          cubit.dispose(_nameController, _phoneController);
        } else if (state is LoginFailure) {
          Get.snackbar(
            AppLocalizations.of(context)!.error,
            AppLocalizations.of(context)!.error_message,
          );
        }
      },
      builder: (context, state) {
        return state is LoginLoading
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
                          Center(
                            child: _addPhoto(context),
                          ),
                          CustomTextfield(
                            prefixIcon: Icon(CupertinoIcons.person),
                            text: "Full Name",
                            controller: _nameController,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return AppLocalizations.of(context)!.invalid;
                              }
                              return null;
                            },
                          ),
                          CustomTextfield(
                            text: FirebaseAuth.instance.currentUser?.email ??
                                AppLocalizations.of(context)!.email,

                            isEnabled:
                                false, // Email is pre-filled and not editable
                          ),
                          CustomTextfield(
                            prefixIcon: Icon(CupertinoIcons.phone),
                            text: AppLocalizations.of(context)!.phone,
                            controller: _phoneController,
                            validator: (value) {
                              if (value == null ||
                                  value.isEmpty ||
                                  value.length < 11) {
                                return AppLocalizations.of(context)!.invalid;
                              }
                              return null;
                            },
                          ),
                          GestureDetector(
                            onTap: () async {
                              if (_formKey.currentState!.validate()) {
                                await cubit.fillProfile(
                                  context,
                                  token: token,
                                  name: _nameController.text,
                                  phone: _phoneController.text,
                                );
                              }
                            },
                            child: signButton(
                                h: context.height,
                                text: AppLocalizations.of(context)!.ccontinue),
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

  Stack _addPhoto(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        Container(
          padding: EdgeInsets.only(top: context.width * 0.07),
          width: context.width * 0.25,
          height: context.width * 0.25,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.grey[200],
          ),
          child: Image.asset(
            "${img}profile.png",
            fit: BoxFit.contain,
          ),
        ),
        GestureDetector(
          onTap: () {
            // Handle image upload
            Get.snackbar('Profile Picture',
                'Change profile picture functionality not implemented yet.');
          },
          child: Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.green,
              shape: BoxShape.circle,
            ),
            child: Icon(
              CupertinoIcons.create,
              color: Colors.white,
              size: 15,
            ),
          ),
        )
      ],
    );
  }
}
