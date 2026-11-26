import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../../features/mascot/mascot_flame_game.dart';

/// Cute, friendly companion mascot powered by the Flame engine (`GameWidget`).
class FriendlyCompanionMascot extends StatefulWidget {
  final double size;
  final bool waving;

  const FriendlyCompanionMascot({
    super.key,
    this.size = 96,
    this.waving = true,
  });

  @override
  State<FriendlyCompanionMascot> createState() =>
      _FriendlyCompanionMascotState();
}

class _FriendlyCompanionMascotState extends State<FriendlyCompanionMascot> {
  late final CompanionMascotGame _game;

  @override
  void initState() {
    super.initState();
    _game = CompanionMascotGame(waving: widget.waving);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _game.paused = !TickerMode.of(context);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: GameWidget<CompanionMascotGame>(
        game: _game,
      ),
    );
  }
}
