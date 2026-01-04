import 'package:crm_flutter_app/auth/bloc/auth_bloc.dart';
import 'package:crm_flutter_app/auth/bloc/auth_event.dart';
import 'package:crm_flutter_app/auth/bloc/auth_state.dart';
import 'package:crm_flutter_app/auth/repository/auth_repository.dart';
import 'package:crm_flutter_app/auth/view/login_screen.dart';
import 'package:crm_flutter_app/dashboard/bloc/dashboard_bloc.dart';
import 'package:crm_flutter_app/dashboard/bloc/web/dashboard_overview_bloc.dart';
import 'package:crm_flutter_app/dashboard/bloc/web/dashboard_overviwe_event.dart';
import 'package:crm_flutter_app/dashboard/cubit/ui_mode_cubit.dart';
import 'package:crm_flutter_app/dashboard/repository/dashboard_repository.dart';
import 'package:crm_flutter_app/dashboard/view/mobile/dashboard_screen.dart';
import 'package:crm_flutter_app/dashboard/view/mobile/shipper_dashboard.dart';
import 'package:crm_flutter_app/dashboard/view/web/admin_dashboard_screen.dart';
import 'package:crm_flutter_app/features/activity/bloc/activity_bloc.dart';
import 'package:crm_flutter_app/features/activity/repository/activity_repository.dart';
import 'package:crm_flutter_app/features/admin_management/bloc/user_management_bloc.dart';
import 'package:crm_flutter_app/features/admin_management/repository/user_management_repository.dart';
import 'package:crm_flutter_app/features/contact/bloc/contact_bloc.dart';
import 'package:crm_flutter_app/features/contact/repository/contact_repository.dart';
import 'package:crm_flutter_app/features/customer/bloc/customer_bloc.dart';
import 'package:crm_flutter_app/features/customer/repositories/customer_repository.dart';
import 'package:crm_flutter_app/features/lead/bloc/lead_bloc.dart';
import 'package:crm_flutter_app/features/lead/repository/lead_repository.dart';
import 'package:crm_flutter_app/features/opportunity/bloc/opportunity_bloc.dart';
import 'package:crm_flutter_app/features/opportunity/repositories/opportunity_repository.dart';
import 'package:crm_flutter_app/features/order/bloc/order_bloc.dart';
import 'package:crm_flutter_app/features/order/repository/order_repository.dart';
import 'package:crm_flutter_app/features/product/bloc/product_bloc.dart';
import 'package:crm_flutter_app/features/product/repository/product_repository.dart';
import 'package:crm_flutter_app/features/route/bloc/route_stats_bloc.dart';
import 'package:crm_flutter_app/features/route/bloc/visit_bloc.dart';
import 'package:crm_flutter_app/features/route/repository/route_repository.dart';
import 'package:crm_flutter_app/features/route/repository/visit_repository.dart';
import 'package:crm_flutter_app/firebase_options.dart';
import 'package:crm_flutter_app/location/bloc/location_bloc.dart';
import 'package:crm_flutter_app/location/repositories/location_repository.dart';
import 'package:crm_flutter_app/services/notification_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  print("🌙 Nhận thông báo ngầm: ${message.notification?.title}");
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // ✅ Đảm bảo Flutter đã khởi tạo
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  await initializeDateFormatting('vi_VN', null); // ✅ Khởi tạo locale vi_VN
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (context) => AuthRepository()),
        RepositoryProvider(create: (context) => LocationRepository()),
        RepositoryProvider(
          create:
              (context) => CustomerRepository(
                authRepository: RepositoryProvider.of<AuthRepository>(context),
              ),
        ),
        RepositoryProvider(
          create:
              (context) => LeadRepository(
                authRepository: RepositoryProvider.of<AuthRepository>(context),
              ),
        ),
        RepositoryProvider(
          create:
              (context) => DashboardRepository(
                authRepository: RepositoryProvider.of<AuthRepository>(context),
              ),
        ),
        RepositoryProvider(
          create:
              (context) => OpportunityRepository(
                authRepository: RepositoryProvider.of<AuthRepository>(context),
              ),
        ),
        RepositoryProvider(
          create:
              (context) => ContactRepository(
                authRepository: RepositoryProvider.of<AuthRepository>(context),
              ),
        ),
        RepositoryProvider(
          create:
              (context) => ActivityRepository(
                authRepository: RepositoryProvider.of<AuthRepository>(context),
              ),
        ),
        RepositoryProvider(
          create:
              (context) => ProductRepository(
                authRepository: RepositoryProvider.of<AuthRepository>(context),
              ),
        ),
        RepositoryProvider(
          create:
              (context) => OrderRepository(
                authRepository: RepositoryProvider.of<AuthRepository>(context),
              ),
        ),
        RepositoryProvider<UserManagementRepository>(
          create: (context) {
            final authRepo = RepositoryProvider.of<AuthRepository>(context);
            return UserManagementRepository(authRepository: authRepo);
          },
        ),
        RepositoryProvider(
          create:
              (context) => VisitRepository(
                authRepository: RepositoryProvider.of<AuthRepository>(context),
              ),
        ),
        RepositoryProvider(
          create:
              (context) => RouteRepository(
                authRepository: RepositoryProvider.of<AuthRepository>(context),
              ),
        ),
        BlocProvider(
          create:
              (context) => DashboardOverviewBloc(
                dashboardRepository: RepositoryProvider.of<DashboardRepository>(
                  context,
                ),
              )..add(
                FetchDashboardOverview(),
              ), // Tự động load dữ liệu ngay khi khởi tạo
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create:
                (context) => AuthBloc(
                  authRepository: RepositoryProvider.of<AuthRepository>(
                    context,
                  ),
                )..add(CheckAuthStatus()),
          ),
          BlocProvider(
            create:
                (context) => LocationBloc(
                  locationRepository: RepositoryProvider.of<LocationRepository>(
                    context,
                  ),
                ),
          ),
          BlocProvider(
            create:
                (context) => CustomerBloc(
                  customerRepository: RepositoryProvider.of<CustomerRepository>(
                    context,
                  ),
                ),
          ),
          BlocProvider(
            create:
                (context) => LeadBloc(
                  leadRepository: RepositoryProvider.of<LeadRepository>(
                    context,
                  ),
                ),
          ),
          BlocProvider(
            create:
                (context) => DashboardBloc(
                  dashboardRepository:
                      RepositoryProvider.of<DashboardRepository>(context),
                ),
          ),
          BlocProvider(
            create:
                (context) => OpportunityBloc(
                  opportunityRepository:
                      RepositoryProvider.of<OpportunityRepository>(context),
                ),
          ),
          BlocProvider(
            create:
                (context) => ContactBloc(
                  contactRepository: RepositoryProvider.of<ContactRepository>(
                    context,
                  ),
                ),
          ),
          BlocProvider(
            create:
                (context) => ActivityBloc(
                  activityRepository: RepositoryProvider.of<ActivityRepository>(
                    context,
                  ),
                ),
          ),
          BlocProvider(
            create:
                (context) => ProductBloc(
                  productRepository: RepositoryProvider.of<ProductRepository>(
                    context,
                  ),
                ),
          ),
          BlocProvider(
            create:
                (context) => OrderBloc(
                  orderRepository: RepositoryProvider.of<OrderRepository>(
                    context,
                  ),
                ),
          ),
          BlocProvider<UiModeCubit>(create: (context) => UiModeCubit()),
          BlocProvider<UserManagementBloc>(
            create:
                (context) => UserManagementBloc(
                  // Lấy UserManagementRepository từ context
                  repository: RepositoryProvider.of<UserManagementRepository>(
                    context,
                  ),
                ),
          ),
          BlocProvider(
            create:
                (context) => VisitBloc(
                  visitRepository: RepositoryProvider.of<VisitRepository>(
                    context,
                  ),
                ),
          ),
          BlocProvider(
            create:
                (context) => RouteStatsBloc(
                  routeRepository: RepositoryProvider.of<RouteRepository>(
                    context,
                  ),
                ),
          ),
        ],

        child: MaterialApp(
          navigatorKey: navigatorKey,
          debugShowCheckedModeBanner: false,
          title: "CRM App",
          theme: ThemeData(
            primarySwatch: Colors.blue,
            scaffoldBackgroundColor: Colors.white,
          ),
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('vi', 'VN'), // Tiếng Việt
            Locale('en', 'US'), // Tiếng Anh
          ],
          locale: const Locale('vi', 'VN'), // ✅ Mặc định Tiếng Việt
          home: BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              if (state is AuthSuccess) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  NotificationService.initialize(context);
                });

                final role = state.user?.role.toLowerCase();

                if (role == 'shipper') {
                  return const ShipperDashboard();
                }

                if (kIsWeb && state.user?.role == 'admin') {
                  return const AdminDashboardScreen();
                }
                return const MainScreen();
              } else if (state is AuthLoading) {
                // ⏳ Đang kiểm tra token
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              } else {
                return const LoginScreen();
              }
            },
          ),
        ),
      ),
    );
  }
}
