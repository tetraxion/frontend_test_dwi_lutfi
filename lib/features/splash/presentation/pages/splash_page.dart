import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../tasks/presentation/pages/task_list_page.dart';
import '../providers/splash_providers.dart';
import '../widgets/splash_background.dart';
import '../widgets/splash_branding.dart';
import '../widgets/splash_credits.dart';

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  late final Animation<double> _fade =
      CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _navigate() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, _) => const TaskListPage(),
        transitionsBuilder: (context, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Tunggu startup selesai, lalu navigasi ke halaman utama
    ref.listen<AsyncValue<void>>(appStartupProvider, (_, state) {
      if (state.hasValue) {
        _navigate();
      }
    });

    return Scaffold(
      backgroundColor: Colors.white,
      body: SplashBackground(
        child: FadeTransition(
          opacity: _fade,
          child: const SizedBox(
            width: double.infinity,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Spacer(),
                SplashBranding(),
                Spacer(),
                SplashCredits(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
