import 'package:learnify/auth/cubit/login_cubit.dart';
import 'package:learnify/auth/signup_screen.dart';
import 'package:learnify/const.dart';
import 'package:learnify/firebase/firebase_auth.dart';
import 'package:learnify/widgets/custom_textfield.dart';
import 'package:learnify/widgets/texts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import '../l10n/app_localizations.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});

  final _emailController = TextEditingController();

  final _passwordController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final w = context.width;
    final h = context.height;
    final cubit = context.read<LoginCubit>();

    return Scaffold(
      body: BlocListener<LoginCubit, LoginState>(
        listener: (context, state) async {
          if (state is LoginSuccess) {
            cubit.dispose(_emailController, _passwordController);
          }
        },
        child: BlocBuilder<LoginCubit, LoginState>(
          builder: (context, state) {
            return state is LoginLoading
                ? Center(child: CircularProgressIndicator())
                : _loginScreen(w, h, cubit, context);
          },
        ),
      ),
    );
  }

  SingleChildScrollView _loginScreen(
      double w, double h, LoginCubit cubit, BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(padding(w)),
        child: Form(
          key: _formKey,
          child: Column(
            spacing: h * 0.02,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: h * 0.12,
              ),
              GestureDetector(
                onTap: () {
                  cubit.googleSignIn(context);
                },
                child: Center(
                  child: Image.asset(
                    "${img}LOGO.png",
                  ),
                ),
              ),
              boldtexts(AppLocalizations.of(context)!.sign_in),
              normaltexts(AppLocalizations.of(context)!.login_message),
              CustomTextfield(
                text: AppLocalizations.of(context)!.email,
                controller: _emailController,
                validator: (val) {
                  final bool emailValid = RegExp(
                          r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
                      .hasMatch(val!);
                  if (!emailValid) {
                    return AppLocalizations.of(context)!.invalid;
                  }
                  return null;
                },
              ),
              CustomTextfield(
                text: AppLocalizations.of(context)!.password,
                isPassword: true,
                controller: _passwordController,
                validator: (val) {
                  if (val!.length < 6) {
                    return AppLocalizations.of(context)!.invalid;
                  }
                  return null;
                },
              ),
              Row(
                children: [
                  Spacer(),
                  InkWell(
                    onTap: () {
                      FirebaseAuthHelper()
                          .forgetPassword(_emailController.text);
                    },
                    child: boldtexts(
                      AppLocalizations.of(context)!.forget_password,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () async {
                  if (_formKey.currentState!.validate()) {
                    await cubit.login(
                      context: context,
                      email: _emailController.text,
                      password: _passwordController.text,
                    );
                  }
                },
                child: signButton(
                  h: h,
                  text: AppLocalizations.of(context)!.login,
                ),
              ),
              Center(
                child: normaltexts(
                  AppLocalizations.of(context)!.or_continue_with,
                ),
              ),
              GestureDetector(
                onTap: () {
                  cubit.googleSignIn(context);
                },
                child: Center(
                  child: googleIcon(context),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  normaltexts(AppLocalizations.of(context)!.no_account),
                  GestureDetector(
                    onTap: () {
                      //remove the previous screen from the stack except the first one

                      Get.off(() => SignUpScreen());
                    },
                    child: Text(
                      AppLocalizations.of(context)!.sign_up,
                      style: TextStyle(
                        decoration: TextDecoration.underline,
                        decorationColor: blueColor(),
                        color: blueColor(),
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  )
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget googleIcon(BuildContext context) {
    final w = context.width;
    final h = context.height;

    return Container(
      margin: EdgeInsets.only(right: w * 0.05),
      width: w < h ? w * 0.15 : h * 0.15,
      height: w < h ? w * 0.15 : h * 0.15,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(100),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            spreadRadius: 2,
            blurRadius: 7,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Center(
        child: Image.asset(
          "${img}Google.png",
          width: w * 0.1,
          height: w * 0.1,
        ),
      ),
    );
  }
}
