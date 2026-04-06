import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'theme.dart';
import 'nav.dart';
import 'services/storage_service.dart';
import 'services/subscription_service.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final storageService = StorageService();
  await storageService.init();

  // Dreamflow Preview runs on web. Reset local user data once so onboarding can
  // be tested end-to-end with a clean slate.
  await storageService.resetWebPreviewUserIfNeeded();

  // Dreamflow Preview runs on web; subscriptions aren't testable there.
  // Force a free user in web preview so the UI reflects the non-premium state.
  if (kIsWeb && storageService.isPremium) {
    await storageService.setPremium(false);
  }

  final subscriptionService = SubscriptionService(storageService);
  await subscriptionService.init();

  final notificationService = NotificationService();
  await notificationService.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: storageService),
        ChangeNotifierProvider.value(value: subscriptionService),
        Provider.value(value: notificationService),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Did I Feed My Pet Today?',
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.light, // Force light mode as per design 
      scrollBehavior: const AppScrollBehavior(),
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
