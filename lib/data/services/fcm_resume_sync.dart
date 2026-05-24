import 'package:async_redux/async_redux.dart' show Store;
import 'package:flutter/material.dart';
import 'package:volvo/business/base/app_state.dart';
import 'package:volvo/data/injector.dart';
import 'package:volvo/data/services/fcm_service.dart';

/// When the app returns to foreground, refresh FCM token on the user if logged in.
class FcmResumeSync extends StatefulWidget {
  const FcmResumeSync({super.key, required this.child});

  final Widget child;

  @override
  State<FcmResumeSync> createState() => _FcmResumeSyncState();
}

class _FcmResumeSyncState extends State<FcmResumeSync> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final s = locator<Store<AppState>>().state;
      if (s.auth.isLoggedIn) {
        FcmService.syncTokenToBackend();
      }
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
