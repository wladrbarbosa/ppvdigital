import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ppvdigital/app/login/login_controller.dart';
import 'package:ppvdigital/core.dart';
import 'package:ppvdigital/routes.g.dart';
import 'package:routefly/routefly.dart';

class AuthBuilder extends StatefulWidget {
  const AuthBuilder({super.key, required this.child});

  final Widget child;

  @override
  _AuthBuilderState createState() => _AuthBuilderState();
}

class _AuthBuilderState extends State<AuthBuilder> {
  Listenable? _routeListenable;

  @override
  void initState() {
    super.initState();
    Core.maybeLoginController?.addStatusListener(checkAuth);
    _attachRouteListener();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_routeListenable == null) {
      _attachRouteListener();
    }
  }

  void _attachRouteListener() {
    try {
      final listenable = Routefly.listenable;
      if (_routeListenable != listenable) {
        _routeListenable?.removeListener(_onRouteChanged);
        _routeListenable = listenable;
        _routeListenable?.addListener(_onRouteChanged);
      }
    } catch (_) {}
  }

  void _onRouteChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _routeListenable?.removeListener(_onRouteChanged);
    Core.maybeLoginController?.removeStatusListener(checkAuth);
    super.dispose();
  }

  String? _safeCurrentUri() {
    try {
      return Routefly.currentUri.toString();
    } catch (_) {
      return null;
    }
  }

  void checkAuth(AuthStatus status) {
    final loginCtrl = Core.maybeLoginController;
    if (loginCtrl == null) return;

    final uri = _safeCurrentUri();
    if (uri == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          checkAuth(loginCtrl.status);
        }
      });
      return;
    }

    loginCtrl.checkAuthentication(uri);
  }

  @override
  Widget build(BuildContext context) {
    return Observer(
      builder: (context) {
        final loginCtrl = Core.maybeLoginController;
        final status = loginCtrl?.status;
        final currentUri = _safeCurrentUri();
        final currentPath =
            currentUri != null ? Uri.parse(currentUri).path : null;

        final showLoadingOverlay = loginCtrl != null &&
            (status == AuthStatus.uninitialized ||
                (status == AuthStatus.unauthenticated &&
                    currentPath != null &&
                    currentPath != routePaths.login));

        return Stack(
          children: [
            widget.child,
            if (showLoadingOverlay)
              const Positioned.fill(
                child: Scaffold(
                  body: Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
              ),
            Positioned(
              right: 8,
              bottom: 8,
              child: Material(
                color: Colors.transparent,
                child: IgnorePointer(
                  child: Text(
                    Core.appVersion,
                    style: TextStyle(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.white24
                          : Colors.black26,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
