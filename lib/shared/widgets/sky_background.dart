import 'dart:async';

import 'package:flutter/material.dart';
import 'package:worldtime/core/mixins/lifecycle_observer_mixin.dart';
import 'package:worldtime/core/theme/sky_colors.dart';

/// その場所の今の空の色を背景にするカード。上に載せる文字は白にする。
class SkyBackground extends StatefulWidget {
  final double latitude;
  final double longitude;
  final BorderRadius borderRadius;
  final VoidCallback? onTap;
  final Widget child;

  const SkyBackground({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(18)),
    this.onTap,
  });

  @override
  State<SkyBackground> createState() => _SkyBackgroundState();
}

class _SkyBackgroundState extends State<SkyBackground>
    with LifecycleObserverMixin {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // 空の色はゆっくり変わるので、数分おきで足りる
  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(minutes: 3), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void onAppResumed() {
    if (mounted) setState(() {});
    _startTimer();
  }

  @override
  void onAppPaused() => _timer?.cancel();

  @override
  void onAppInactive() {}

  @override
  Widget build(BuildContext context) {
    final sky = SkyColors.at(
      time: DateTime.now(),
      latitude: widget.latitude,
      longitude: widget.longitude,
    );
    final card = Semantics(
      container: true,
      label: sky.label,
      button: widget.onTap != null,
      child: Material(
        color: Colors.transparent,
        borderRadius: widget.borderRadius,
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(gradient: sky.gradient),
          child: widget.onTap == null
              ? widget.child
              : InkWell(onTap: widget.onTap, child: widget.child),
        ),
      ),
    );
    // 押せるカードは 1 つの項目としてまとめて読み上げる
    return widget.onTap == null ? card : MergeSemantics(child: card);
  }
}
