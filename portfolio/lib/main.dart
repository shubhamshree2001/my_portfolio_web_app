import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_storage/get_storage.dart';
import 'package:my_portfolio_web_app/data/routes.dart';
import 'package:my_portfolio_web_app/data/theme/app_colors.dart';
import 'package:my_portfolio_web_app/data/theme/app_theme.dart';
import 'package:my_portfolio_web_app/data/theme/theme_cubit.dart';
import 'package:my_portfolio_web_app/data/values/strings_constants.dart';
import 'package:my_portfolio_web_app/firebase_options.dart';
import 'package:my_portfolio_web_app/modules/home/bloc/home_cubit.dart';
import 'package:my_portfolio_web_app/utils/storage/storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(MyPortfolio(themeCubit: await _loadTheme()));
}

/// Remembers light or dark mode between visits. Browsers can block storage;
/// the site then still works and follows the device.
Future<ThemeCubit> _loadTheme() async {
  try {
    await GetStorage.init();
    final storage = Storage();
    return ThemeCubit(
        savedDark: storage.getTheme(), onPicked: storage.setTheme);
  } catch (_) {
    return ThemeCubit();
  }
}

class MyPortfolio extends StatelessWidget {
  final ThemeCubit themeCubit;

  const MyPortfolio({super.key, required this.themeCubit});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (BuildContext context) => HomeCubit(),
        ),
        BlocProvider.value(value: themeCubit),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, mode) {
          final dark = switch (mode) {
            ThemeMode.system =>
              MediaQuery.platformBrightnessOf(context) == Brightness.dark,
            _ => mode == ThemeMode.dark,
          };
          final background =
              (dark ? AppColors.dark : AppColors.light).background;
          return AnnotatedRegion<SystemUiOverlayStyle>(
            // On the web, the bar colour tints the browser's own toolbar.
            value:
                (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
                    .copyWith(statusBarColor: background),
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              title: Strings.name,
              color: background,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: mode,
              themeAnimationStyle: MediaQuery.disableAnimationsOf(context)
                  ? AnimationStyle.noAnimation
                  : null,
              initialRoute: Routes.home,
              routes: Routes.routes,
            ),
          );
        },
      ),
    );
  }
}
