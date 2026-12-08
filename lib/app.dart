// MaterialApp.router (blueprint app.dart): theme, router with the unauthorized redirect, localization.
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import 'material_app_child.dart';
import 'router/go_router.dart';
import 'styles/app_theme.dart';
import 'utils/locator.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Zeeba Health',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      // One theme, built from the palette showing now (styles/tokens.dart ZTheme); app_appearance.dart rebuilds
      // this when the palette changes.
      routerConfig: locator<GoRouterProvider>().router,
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      builder: (context, child) => MaterialAppChild(child: child!),
    );
  }
}
