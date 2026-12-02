import 'package:go_router/go_router.dart';

GoRouter createAppRouter({
  required GoRouterWidgetBuilder home,
  String? restorationScopeId,
}) {
  return GoRouter(
    restorationScopeId: restorationScopeId,
    routes: [GoRoute(path: '/', name: 'home', builder: home)],
  );
}
