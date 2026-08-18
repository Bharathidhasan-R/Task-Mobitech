import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../data/models/product_list_model.dart';
import '../screens/Products/product_details_page.dart';
import '../screens/home/home_screen.dart';
import '../screens/splash_screen.dart';
import 'app_routes.dart';

class AppRouter {

  static final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.initialRoute,
    errorBuilder: (context, state) => const _ErrorPage(),
    routes: [
      GoRoute(
        path: AppRoutes.initialRoute,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        // builder: (context, state) => const Home(title: 'Home Page',),
        builder: (context, state) => const Home(),
      ),
      GoRoute(
        path: AppRoutes.categoryDetails,
        builder: (context, state) {
          final product = state.extra as ListModel;
          return ProductDetailsPage(
            categoryId: product.id.toString(),
            title: product.title,
            price: product.price,
            description: product.description,
            category: product.category,
            image: product.image,
            rating: product.rating,
          );
        },
      ),
    ],
  );

  // Drop-in replacement for Get.overlayContext
  static BuildContext? get overlayContext =>
      router.routerDelegate.navigatorKey.currentContext;
}

class _ErrorPage extends StatelessWidget {
  const _ErrorPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Error')),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red),
            SizedBox(height: 16),
            Text(
              'Page not found',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
