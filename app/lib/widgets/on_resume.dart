import 'package:flutter/material.dart';

/// Calls [onResume] when the app comes back to the front, because live
/// messages are lost while it is in the background.
class OnResume extends StatefulWidget {
  const OnResume({required this.onResume, required this.child, super.key});

  final VoidCallback onResume;
  final Widget child;

  @override
  State<OnResume> createState() => _OnResumeState();
}

class _OnResumeState extends State<OnResume> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => widget.onResume());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
