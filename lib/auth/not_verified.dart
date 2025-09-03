import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:learnify/firebase/firebase_auth.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:learnify/home/home_screen.dart';
import '../home/user_home.dart';
import '../l10n/app_localizations.dart';

class NotVerifiedScreen extends StatefulWidget {
  const NotVerifiedScreen({super.key});

  @override
  State<NotVerifiedScreen> createState() => _NotVerifiedScreenState();
}

class _NotVerifiedScreenState extends State<NotVerifiedScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    _timer = Timer.periodic(Duration(seconds: 3), (timer) async {
      await FirebaseAuth.instance.currentUser?.reload();
      if (FirebaseAuth.instance.currentUser!.emailVerified) {
        Get.snackbar(
          AppLocalizations.of(context)!.email_verified,
          AppLocalizations.of(context)!.success_message,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        timer.cancel();
        Get.offAll(() => Home(),
            transition: Transition.native,
            duration: const Duration(seconds: 1));
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.not_verified,
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              AppLocalizations.of(context)!.not_verified,
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                // Logic to resend verification email
                // This should call a method from FirebaseAuthHelper to resend the email
                FirebaseAuthHelper.resendVerificationEmail(context);
                //print user cardentials
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text(
                    AppLocalizations.of(context)!.verify_sent,
                  )),
                );
              },
              child: Text(AppLocalizations.of(context)!.resend_verify),
            ),
          ],
        ),
      ),
    );
  }
}
