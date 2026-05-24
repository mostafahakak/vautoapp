import 'dart:async';

import 'package:async_redux/async_redux.dart' show Store, ReduxAction;
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:volvo/business/base/app_state.dart';
import 'package:volvo/business/volvo_data/volvo_data_actions.dart';
import 'package:volvo/data/injector.dart';
import 'package:volvo/ui/config/ui.dart';
import 'package:volvo/ui/screens/auth_screens/choose_your_car_screen/choose_your_car_screen.dart';
import 'package:volvo/ui/screens/auth_screens/login_screen/login_screen.dart';
import 'package:volvo/ui/screens/home_screen/home_screen.dart';

/// Full-screen intro video muted (first [kSplashVideoSeconds] only); no logo overlay.
const String kSplashVideoAsset = 'assets/videos/vsplash.mp4';
const int kSplashVideoSeconds = 6;

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  VideoPlayerController? _video;

  @override
  void initState() {
    super.initState();
    unawaited(_initVideoAndNavigate());
  }

  Future<void> _initVideoAndNavigate() async {
    final minSplash = Future.delayed(
      const Duration(seconds: kSplashVideoSeconds),
    );

    final controller = VideoPlayerController.asset(kSplashVideoAsset);
    try {
      await controller.initialize();
      await controller.setVolume(0);
      controller.setLooping(false);
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() => _video = controller);
      unawaited(controller.play());
      controller.addListener(_clipVideoAtSplashDuration);
    } catch (_) {
      await controller.dispose();
    }

    if (!mounted) return;

    final store = locator<Store<AppState>>();
    final loggedIn = store.state.auth.isLoggedIn;

    if (loggedIn) {
      await Future.wait([
        minSplash,
        _awaitDispatch(store, FetchUserCarsAction()),
      ]);
    } else {
      await minSplash;
    }

    if (!mounted) return;

    final auth = store.state.auth;
    if (!auth.isLoggedIn) {
      UI.pushReplaceAll(context, const LoginScreen());
      return;
    }

    final hasCars = store.state.volvoData.userCars.isNotEmpty;
    UI.pushReplaceAll(
      context,
      hasCars ? const HomeScreen() : const ChooseYourCarScreen(),
    );
  }

  void _clipVideoAtSplashDuration() {
    final c = _video;
    if (c == null || !c.value.isInitialized) return;
    if (c.value.position >= const Duration(seconds: kSplashVideoSeconds)) {
      c.pause();
      c.removeListener(_clipVideoAtSplashDuration);
    }
  }

  Future<void> _awaitDispatch(
    Store<AppState> store,
    ReduxAction<AppState> action,
  ) async {
    final result = store.dispatch(action);
    if (result is Future) await result;
  }

  @override
  void dispose() {
    _video?.removeListener(_clipVideoAtSplashDuration);
    _video?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final video = _video;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (video != null && video.value.isInitialized)
            FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: video.value.size.width,
                height: video.value.size.height,
                child: VideoPlayer(video),
              ),
            )
          else
            const ColoredBox(color: Colors.black),
        ],
      ),
    );
  }
}
