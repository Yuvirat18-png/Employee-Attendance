import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../screens/login_screen.dart';
import '../screens/register_screen.dart';
import '../screens/home_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/attendance_screen.dart';
import '../screens/salary_details_screen.dart';
import '../screens/mark_attendance_screen.dart';
import '../screens/apply_leave_screen.dart';
import '../screens/forgot_punch_screen.dart';
import '../screens/employees_screen.dart';
import '../screens/attendance_report_screen.dart';
import '../screens/salary_report_screen.dart';
import '../screens/approvals_screen.dart';

class AppRouter {
  static GoRouter create(AuthProvider auth) {
    return GoRouter(
      initialLocation: '/login',
      refreshListenable: auth,
      redirect: (context, state) {
        final isLoggedIn = auth.isAuthenticated;
        final isLogin = state.matchedLocation == '/login';
        final isRegister = state.matchedLocation == '/register';
        if (!isLoggedIn && !isLogin && !isRegister) {
          return '/login';
        }
        if (isLoggedIn && (isLogin || isRegister)) {
          return '/home';
        }
        return null;
      },
      routes: [
        GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
        GoRoute(path: '/register', builder: (context, state) => const RegisterScreen()),
        GoRoute(
          path: '/home',
          builder: (context, state) => const HomeScreen(),
          routes: [
            GoRoute(
              path: 'profile',
              builder: (context, state) => const ProfileScreen(),
            ),
            GoRoute(
              path: 'my-attendance',
              builder: (context, state) => const AttendanceScreen(),
            ),
            GoRoute(
              path: 'salary-details',
              builder: (context, state) => const SalaryDetailsScreen(),
            ),
            GoRoute(
              path: 'mark-attendance',
              builder: (context, state) => const MarkAttendanceScreen(),
            ),
            GoRoute(
              path: 'apply-leave',
              builder: (context, state) => const ApplyLeaveScreen(),
            ),
            GoRoute(
              path: 'forgot-punch',
              builder: (context, state) => const ForgotPunchScreen(),
            ),
            GoRoute(
              path: 'employees',
              builder: (context, state) => const EmployeesScreen(),
            ),
            GoRoute(
              path: 'attendance',
              builder: (context, state) => const AttendanceReportScreen(),
            ),
            GoRoute(
              path: 'salary',
              builder: (context, state) => const SalaryReportScreen(),
            ),
            GoRoute(
              path: 'approvals',
              builder: (context, state) => const ApprovalsScreen(),
            ),
          ],
        ),
      ],
    );
  }
}
