import 'package:flutter/material.dart';

/// Reports foreground/background transitions of the app without owning any
/// widget state. Used to pause the mock feed while the app is hidden.
class AppLifecycleGate extends StatefulWidget {
  const AppLifecycleGate({
    super.key,
    required this.child,
    required this.onPause,
    required this.onResume,
  });

  final Widget child;
  final VoidCallback onPause;
  final VoidCallback onResume;

  @override
  State<AppLifecycleGate> createState() => _AppLifecycleGateState();
}

class _AppLifecycleGateState extends State<AppLifecycleGate> {
  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(
      onHide: () => widget.onPause(),
      onShow: () => widget.onResume(),
    );
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
