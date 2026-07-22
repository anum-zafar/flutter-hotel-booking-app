import 'package:go_router/go_router.dart';
import 'models/room.dart';
import 'models/booking.dart';
import 'screens/shared/splash_screen.dart';
import 'screens/shared/about_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/user/user_shell.dart';
import 'screens/user/room_list_screen.dart';
import 'screens/user/room_detail_screen.dart';
import 'screens/user/booking_screen.dart';
import 'screens/manager/manager_home_screen.dart';
import 'screens/manager/manager_booking_detail_screen.dart';
import 'screens/admin/admin_home_screen.dart';

class BookingArgs {
  final Room room;
  final DateTime checkIn;
  final DateTime checkOut;
  const BookingArgs({
    required this.room,
    required this.checkIn,
    required this.checkOut,
  });
}

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(path: '/signup', builder: (context, state) => const SignupScreen()),
    GoRoute(
      path: '/home',
      builder: (context, state) {
        final tab = state.extra as int? ?? 0;
        return UserShell(initialTab: tab);
      },
    ),
    GoRoute(path: '/about', builder: (context, state) => const AboutScreen()),
    GoRoute(
      path: '/rooms/:location',
      builder: (context, state) => RoomListScreen(
        location: state.pathParameters['location']!,
      ),
    ),
    GoRoute(
      path: '/room/:roomId',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return RoomDetailScreen(
          roomId: state.pathParameters['roomId']!,
          initialCheckIn: extra?['checkIn'] as DateTime?,
          initialCheckOut: extra?['checkOut'] as DateTime?,
        );
      },
    ),
    GoRoute(
      path: '/booking',
      builder: (context, state) {
        final args = state.extra as BookingArgs;
        return BookingScreen(
          room: args.room,
          checkIn: args.checkIn,
          checkOut: args.checkOut,
        );
      },
    ),
    GoRoute(path: '/manager', builder: (context, state) => const ManagerHomeScreen()),
    GoRoute(
      path: '/manager/booking',
      builder: (context, state) => ManagerBookingDetailScreen(
        booking: state.extra as Booking,
      ),
    ),
    GoRoute(path: '/admin', builder: (context, state) => const AdminHomeScreen()),
    GoRoute(
      path: '/admin/booking',
      builder: (context, state) => ManagerBookingDetailScreen(
        booking: state.extra as Booking,
      ),
    ),
  ],
);
