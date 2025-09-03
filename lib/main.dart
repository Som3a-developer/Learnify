import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:learnify/Helpers/hive_helper.dart';
import 'package:learnify/admin/all_users.dart';
import 'package:learnify/admin/cubit/admin_cubit.dart';
import 'package:learnify/auth/cubit/login_cubit.dart';
import 'package:learnify/Helpers/dio_helper.dart';
import 'package:learnify/courses/cubit/courses_cubit.dart';
import 'package:learnify/edit_profile/cubit/profile_cubit.dart';
import 'package:learnify/edit_profile/edit_profile.dart';
import 'package:learnify/home/admin_home.dart';
import 'package:learnify/home/user_home.dart';
import 'package:learnify/home/cubit/home_cubit.dart';
import 'package:learnify/home/home_screen.dart';
import 'package:learnify/qr_code/qr_exporter.dart';
import 'package:learnify/splash/splash.dart';
import 'package:learnify/onCrash.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'firebase/firebase_notification.dart';
import 'notification/model/notification_model.dart';
import 'courses/popular_courses.dart';
import 'firebase/firebase_notification.dart';
import 'l10n/app_localizations.dart';
import 'language_cubit/language_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  await dotenv.load(fileName: "assets/env/.env");

  DioHelper.init();

  await Firebase.initializeApp();
  await FirebaseAppCheck.instance.activate(
    androidProvider: AndroidProvider.debug,
  );

  // هنا الأول
  await Hive.initFlutter();

  // بعد كده سجل الـ adapter
  Hive.registerAdapter(NotificationModelAdapter());

  // افتح كل الـ boxes
  await Hive.openBox<NotificationModel>('notifications');
  await Hive.openBox(HiveHelper.onboardingBox);
  await Hive.openBox(HiveHelper.userBox);
  await Hive.openBox(HiveHelper.coursesBox);
  await Hive.openBox(HiveHelper.enrolledCoursesBox);
  await Hive.openBox(HiveHelper.savedCoursesBox);
  await Hive.openBox(HiveHelper.qrCounterBox);
  await Hive.openBox(HiveHelper.allUSersBox);
  await Hive.openBox(HiveHelper.KEY_BOX_APP_LANGUAGE);

  // Firebase notifications
  await NotificationService.instance.initialize();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => LoginCubit()),
        BlocProvider(create: (_) => HomeCubit()..getData()),
        BlocProvider(
          create: (context) =>
              CoursesCubit(homeCubit: context.read<HomeCubit>()),
          child: PopularCourses(
            categories: [],
            courses: [],
            screenName: '',
            isBack: false,
          ),
        ),
        BlocProvider(create: (_) => ProfileCubit()),
        BlocProvider(create: (_) => AdminCubit()..getUsers()),
        BlocProvider(
          create: (context) => LanguageCubit(),
        ),
      ],
      child: BlocBuilder<LanguageCubit, LanguageState>(
        builder: (context, state) {
          return GetMaterialApp(
            locale: state.locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            debugShowCheckedModeBanner: false,
            home: Splash(),
          );
        },
      ),
    );
  }
}

class CrashApp extends StatelessWidget {
  const CrashApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      color: Colors.white,
      debugShowCheckedModeBanner: false,
      home: OnCrash(),
    );
  }
}
