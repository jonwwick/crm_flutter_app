import 'package:crm_flutter_app/auth/bloc/auth_bloc.dart';
import 'package:crm_flutter_app/auth/repository/auth_repository.dart';
import 'package:crm_flutter_app/dashboard/cubit/ui_mode_cubit.dart';
import 'package:crm_flutter_app/dashboard/view/mobile/shipper_order_detail_screen.dart';
import 'package:crm_flutter_app/features/activity/bloc/activity_bloc.dart';
import 'package:crm_flutter_app/features/activity/model/activity_model.dart';
import 'package:crm_flutter_app/features/activity/view/activity_detail_screen.dart';
import 'package:crm_flutter_app/features/contact/bloc/contact_bloc.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_bloc.dart';
import 'package:crm_flutter_app/features/lead/bloc/lead_bloc.dart';
import 'package:crm_flutter_app/features/opportunity/bloc/opportunity_bloc.dart';
import 'package:crm_flutter_app/features/order/bloc/order_bloc.dart';
import 'package:crm_flutter_app/features/order/model/order_model.dart';
import 'package:crm_flutter_app/features/order/view/order_detail_screen.dart';
import 'package:crm_flutter_app/location/bloc/location_bloc.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:crm_flutter_app/main.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FirebaseMessaging _firebaseMessaging =
      FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize(BuildContext context) async {
    // 1. Xin quyền
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('🔔 Đã cấp quyền thông báo');

      // 2. Cấu hình Local Notification
      const AndroidInitializationSettings androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const DarwinInitializationSettings iosSettings =
          DarwinInitializationSettings();

      const InitializationSettings initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      // ✅ THÊM: onDidReceiveNotificationResponse để xử lý khi tap notification
      await _localNotifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          print('👆 User tapped local notification');

          // Parse payload để lấy data
          if (response.payload != null) {
            try {
              final data = Map<String, dynamic>.from(
                Uri.splitQueryString(response.payload!),
              );
              _handleMessage(RemoteMessage(data: data));
            } catch (e) {
              print('❌ Error parsing notification payload: $e');
            }
          }
        },
      );

      // 3. Lấy FCM Token
      String? token = await _firebaseMessaging.getToken();
      print('🔑 FCM Token: $token');

      if (token != null) {
        try {
          await RepositoryProvider.of<AuthRepository>(
            context,
          ).updateFcmToken(token);
        } catch (e) {
          print("⚠️ Không thể cập nhật token: $e");
        }
      }

      _firebaseMessaging.onTokenRefresh.listen((newToken) {
        print('🔄 FCM Token thay đổi: $newToken');
        RepositoryProvider.of<AuthRepository>(context).updateFcmToken(newToken);
      });

      // ✅ A. Trường hợp App đang TẮT (Terminated)
      RemoteMessage? initialMessage =
          await _firebaseMessaging.getInitialMessage();
      if (initialMessage != null) {
        print('📱 App opened from terminated state');
        // Đợi UI render xong rồi mới navigate
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _handleMessage(initialMessage);
        });
      }

      // ✅ B. Trường hợp App đang chạy ngầm (Background)
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        print('👆 User tapped notification (Background)');
        _handleMessage(message); // ✅ GỌI _handleMessage
      });

      // ✅ C. Trường hợp App đang mở (Foreground)
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        print(
          '☀️ Nhận thông báo khi đang mở app: ${message.notification?.title}',
        );

        if (message.notification != null) {
          _showLocalNotification(message);
        }
      });
    } else {
      print('🔕 Người dùng từ chối quyền thông báo');
    }
  }

  static void _handleMessage(RemoteMessage message) {
    final data = message.data;
    print("📦 Notification Data: $data");
    final String? type = data['type'];
    final String? orderIdStr = data['orderId']?.toString();
    final String? activityIdStr = data['activityId']?.toString();

    print('🔍 Type: $type');
    print('🔍 OrderId: $orderIdStr');
    print('🔍 ActivityId: $activityIdStr');

    // ✅ XỬ LÝ THÔNG BÁO LIÊN QUAN ĐẾN ACTIVITY
    if (activityIdStr != null &&
        (type == 'activity_assigned' ||
            type == 'activity_reminder' ||
            type == 'task_deadline')) {
      final activityId = int.tryParse(activityIdStr);
      if (activityId == null) {
        print('❌ Invalid activityId: $activityIdStr');
        return;
      }

      final context = navigatorKey.currentContext;
      if (context == null || navigatorKey.currentState == null) {
        print('❌ Navigator context is null');
        return;
      }

      print('✅ Navigating to ActivityDetailScreen with ID: $activityId');

      final dummyActivity = Activity(
        id: activityId,
        type: ActivityType.task,
        title: 'Đang tải...',
        userId: 0,
      );

      navigatorKey.currentState!.push(
        MaterialPageRoute(
          builder:
              (_) => MultiBlocProvider(
                providers: [
                  BlocProvider.value(
                    value: BlocProvider.of<ActivityBloc>(context),
                  ),
                  BlocProvider.value(value: BlocProvider.of<AuthBloc>(context)),
                  BlocProvider.value(
                    value: BlocProvider.of<CustomerBloc>(context),
                  ),
                  BlocProvider.value(
                    value: BlocProvider.of<ContactBloc>(context),
                  ),
                  BlocProvider.value(
                    value: BlocProvider.of<OpportunityBloc>(context),
                  ),
                  BlocProvider.value(
                    value: BlocProvider.of<OrderBloc>(context),
                  ),
                  BlocProvider.value(value: BlocProvider.of<LeadBloc>(context)),
                ],
                child: ActivityDetailScreen(activity: dummyActivity),
              ),
        ),
      );
      return; // ✅ QUAN TRỌNG: Dừng xử lý sau khi navigate
    }

    // ✅ XỬ LÝ THÔNG BÁO LIÊN QUAN ĐẾN ORDER
    if (orderIdStr != null) {
      final orderId = int.tryParse(orderIdStr);
      if (orderId == null) {
        print('❌ Invalid orderId: $orderIdStr');
        return;
      }

      final context = navigatorKey.currentContext;
      if (context == null || navigatorKey.currentState == null) {
        print('❌ Navigator context is null');
        return;
      }

      final dummyOrder = Order(id: orderId);

      if (type == 'order_shipping_assigned') {
        print('🚚 Navigating to Shipper UI for Order: $orderId');
        context.read<UiModeCubit>().switchToShipper();

        navigatorKey.currentState!.push(
          MaterialPageRoute(
            builder:
                (_) => MultiBlocProvider(
                  providers: [
                    BlocProvider.value(
                      value: BlocProvider.of<OrderBloc>(context),
                    ),
                    BlocProvider.value(
                      value: BlocProvider.of<CustomerBloc>(context),
                    ),
                  ],
                  child: ShipperOrderDetailScreen(order: dummyOrder),
                ),
          ),
        );
      } else if (type == 'order_assigned' ||
          type == 'approval_request' ||
          type == 'order_approved') {
        print('✅ Navigating to OrderDetailScreen with orderId: $orderId');

        navigatorKey.currentState!.push(
          MaterialPageRoute(
            builder:
                (_) => MultiBlocProvider(
                  providers: [
                    BlocProvider.value(
                      value: BlocProvider.of<OrderBloc>(context),
                    ),
                    BlocProvider.value(
                      value: BlocProvider.of<CustomerBloc>(context),
                    ),
                    BlocProvider.value(
                      value: BlocProvider.of<LocationBloc>(context),
                    ),
                    BlocProvider.value(
                      value: BlocProvider.of<AuthBloc>(context),
                    ),
                  ],
                  child: OrderDetailScreen(order: dummyOrder),
                ),
          ),
        );
      }
    }
  }

  static Future<void> _showLocalNotification(RemoteMessage message) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'high_importance_channel',
          'High Importance Notifications',
          importance: Importance.max,
          priority: Priority.high,
        );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
    );

    // ✅ THÊM: payload chứa data để xử lý khi tap
    final payload =
        Uri(
          queryParameters: message.data.map(
            (key, value) => MapEntry(key, value.toString()),
          ),
        ).query;

    await _localNotifications.show(
      message.hashCode,
      message.notification?.title,
      message.notification?.body,
      platformDetails,
      payload: payload, // ✅ QUAN TRỌNG
    );
  }
}
