import 'package:field_guide/app/router.dart';
import 'package:field_guide/features/guide/presentation/trail_guide_view.dart';
import 'package:flutter/widgets.dart';

void main() {
  final router = createAppRouter(home: (_, _) => const TrailGuideView());
  runApp(
    WidgetsApp.router(
      color: const Color(0xFFF8F7F3),
      textStyle: const TextStyle(fontSize: 18, color: Color(0xFF202824)),
      routerConfig: router,
    ),
  );
}
