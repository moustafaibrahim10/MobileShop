import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../features/accounts/presentation/screens/accounts_screen.dart';
import '../features/accounts/presentation/screens/add_edit_account_screen.dart';
import '../features/auth/domain/entities/authenticated_user.dart';
import '../features/auth/presentation/cubit/auth_cubit.dart';
import '../features/auth/presentation/cubit/auth_state.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/pending_approval_screen.dart';
import '../features/auth/presentation/screens/register_screen.dart';
import '../features/auth/presentation/screens/rejected_screen.dart';
import '../features/auth/presentation/screens/suspended_screen.dart';
import '../features/daily_closing/presentation/screens/daily_closing_screen.dart';
import '../features/main_layout/presentation/screens/main_layout_screen.dart';
import '../features/splash/presentation/screens/splash_screen.dart';
import '../features/transactions/presentation/screens/add_transaction_screen.dart';
import '../features/transactions/presentation/screens/transaction_details_screen.dart';
import '../features/transactions/domain/entities/shop_transaction.dart';
import '../features/reports/presentation/screens/reports_screen.dart';
import '../features/users/presentation/screens/users_screen.dart';
import 'routes.dart';

class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case Routes.login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case Routes.register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case Routes.pendingApproval:
        return MaterialPageRoute(builder: (_) => const PendingApprovalScreen());
      case Routes.rejected:
        return MaterialPageRoute(builder: (_) => const RejectedScreen());
      case Routes.suspended:
        return MaterialPageRoute(builder: (_) => const SuspendedScreen());
      case Routes.dashboard:
        return MaterialPageRoute(builder: (_) => const MainLayoutScreen(initialIndex: 0));
      case Routes.accounts:
        return MaterialPageRoute(builder: (_) => const AccountsScreen());
      case Routes.transactions:
        return MaterialPageRoute(builder: (_) => const MainLayoutScreen(initialIndex: 1));
      case Routes.reports:
        return _buildRoleGuardedRoute(
          builder: (_) => const ReportsScreen(),
          allowedRole: UserRole.manager,
        );
      case Routes.settings:
        return MaterialPageRoute(builder: (_) => const MainLayoutScreen(initialIndex: 3));
      case Routes.users:
        return _buildRoleGuardedRoute(
          builder: (_) => const UsersScreen(),
          allowedRole: UserRole.manager,
        );
      case Routes.addAccount:
        return _buildRoleGuardedRoute(
          builder: (_) => const AddEditAccountScreen(),
          allowedRole: UserRole.manager,
        );
      case Routes.addTransaction:
        return MaterialPageRoute(builder: (_) => const AddTransactionScreen());
      case Routes.transactionDetails:
        final transaction = settings.arguments;
        return MaterialPageRoute(
          builder: (_) => TransactionDetailsScreen(
            transaction: transaction is ShopTransaction ? transaction : null,
          ),
        );
      case Routes.dailyClosing:
        return _buildRoleGuardedRoute(
          builder: (_) => const DailyClosingScreen(),
          allowedRole: UserRole.manager,
        );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }

  static Route<dynamic> _buildRoleGuardedRoute({
    required WidgetBuilder builder,
    required UserRole allowedRole,
  }) {
    return MaterialPageRoute(
      builder: (context) {
        final authState = context.read<AuthCubit>().state;
        if (authState is Authenticated &&
            (authState.user.role == allowedRole || authState.user.role == UserRole.superAdmin)) {
          return builder(context);
        }
        return const MainLayoutScreen(initialIndex: 0);
      },
    );
  }
}
