import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flow/l10n/app_localizations.dart';
import '../core/localization/locale_cubit.dart';
import '../core/theme/app_theme.dart';
import '../features/accounts/presentation/cubit/accounts_cubit.dart';
import '../features/auth/presentation/cubit/auth_cubit.dart';
import '../features/daily_closing/presentation/cubit/daily_closing_cubit.dart';
import '../features/dashboard/presentation/cubit/dashboard_cubit.dart';
import '../features/reports/presentation/cubit/reports_cubit.dart';
import '../features/transactions/presentation/cubit/transactions_cubit.dart';
import '../features/users/presentation/cubit/users_cubit.dart';
import 'app_router.dart';
import 'di.dart';
import 'routes.dart';

class MobileShopManagerApp extends StatelessWidget {
  const MobileShopManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<LocaleCubit>(
          create: (_) => sl<LocaleCubit>(),
        ),
        BlocProvider<AuthCubit>(
          create: (_) => sl<AuthCubit>()..checkAuthStatus(),
        ),
        BlocProvider<UsersCubit>(
          create: (_) => sl<UsersCubit>(),
        ),
        BlocProvider<DashboardCubit>(
          create: (_) => sl<DashboardCubit>()..loadDashboardData(),
        ),
        BlocProvider<AccountsCubit>(
          create: (_) => sl<AccountsCubit>()..loadAccounts(),
        ),
        BlocProvider<TransactionsCubit>(
          create: (_) => sl<TransactionsCubit>()..loadTransactions(),
        ),
        BlocProvider<DailyClosingCubit>(
          create: (_) => sl<DailyClosingCubit>()..loadDailyClosingData(),
        ),
        BlocProvider<ReportsCubit>(
          create: (_) => sl<ReportsCubit>()..loadReports(),
        ),
      ],
      child: BlocBuilder<LocaleCubit, Locale>(
        builder: (context, locale) {
          return MaterialApp(
            title: 'Mobile Shop Manager',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            initialRoute: Routes.splash,
            onGenerateRoute: AppRouter.onGenerateRoute,
          );
        },
      ),
    );
  }
}
