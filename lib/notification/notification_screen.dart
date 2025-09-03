import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'model/notification_model.dart';
import 'package:learnify/widgets/warp_indicator.dart';
import 'package:learnify/const.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  @override
  Widget build(BuildContext context) {
    final box = Hive.box<NotificationModel>('notifications');

    return Scaffold(
      appBar: AppBar(title: const Text("Notifications")),
      body: WarpIndicator(
        starsCount: 25,
        skyColor: Colors.transparent,
        starColorGetter: (index) => blueColor(),
        onRefresh: () async {},
        child: ValueListenableBuilder(
          valueListenable: box.listenable(),
          builder: (context, Box<NotificationModel> box, _) {
            if (box.isEmpty) {
              return const Center(child: Text("No notifications yet"));
            }

            final items = box.values.toList().reversed.toList();

            return ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                final notification = items[index];
                return ListTile(
                  title: Text(notification.title),
                  subtitle: Text(notification.body),
                  trailing: Text(
                    "${notification.date.hour.toString().padLeft(2, '0')}:${notification.date.minute.toString().padLeft(2, '0')}",
                    style: const TextStyle(fontSize: 12),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
