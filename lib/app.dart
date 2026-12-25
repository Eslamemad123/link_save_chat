import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/GetIt/gi.dart';
import 'package:link_savw_chat/core/routes/routes.dart';
import 'package:link_savw_chat/core/services/notifications/important_reminder_service.dart';
import 'package:link_savw_chat/core/services/share_intent/share_intent_service.dart';
import 'package:link_savw_chat/core/theme/theme_cubit.dart';
import 'package:link_savw_chat/core/theme/theme_state.dart';
import 'package:link_savw_chat/core/utils/responsive.dart';
import 'package:link_savw_chat/core/utils/theme.dart';
import 'package:link_savw_chat/features/setting/Presentation/cubit/profile_cubit.dart';

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    gi<ShareIntentService>().init();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      gi<ImportantReminderService>().refreshOverdueState();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    gi<ShareIntentService>().dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: gi<ThemeCubit>()),
        BlocProvider.value(value: gi<ProfileCubit>()),
      ],
      child: ScreenUtilInit(
        designSize: Responsive.mobileDesignSize,
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          final mediaQuery = MediaQuery.of(context);
          ScreenUtil.configure(
            data: mediaQuery,
            designSize: Responsive.designSizeFor(mediaQuery.size),
            minTextAdapt: true,
            splitScreenMode: true,
          );
          return BlocBuilder<ThemeCubit, ThemeState>(
            builder: (context, themeState) {
              return MaterialApp.router(
                key: ValueKey(context.locale.toString()),
                supportedLocales: context.supportedLocales,
                localizationsDelegates: context.localizationDelegates,
                locale: context.locale,
                debugShowCheckedModeBanner: false,
                theme: AppTheme.lightTheme(themeState.primaryColor),
                darkTheme: AppTheme.darkTheme(themeState.primaryColor),
                themeMode: themeState.themeMode,
                routerConfig: Routes.routes,
              );
            },
          );
        },
      ),
    );
  }
}
