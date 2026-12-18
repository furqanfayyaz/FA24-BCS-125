import 'package:flutter/material.dart';
import '../../core/services/game_storage_service.dart';
import 'game_canvas_painter.dart';
import 'game_controller.dart';
import '../settings/settings_dialog.dart';

class GameScreen extends StatefulWidget {
  final int level;
  final bool isEndless;

  const GameScreen({
    super.key,
    required this.level,
    required this.isEndless,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late GameController _controller;
  bool _isInit = false;

  @override
  void initState() {
    super.initState();
    _controller = GameController();
    _controller.addListener(_onControllerUpdate);
  }

  void _onControllerUpdate() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInit) {
      final size = MediaQuery.of(context).size;
      _controller.initCanvas(size);
      _controller.startNewGame(level: widget.level, endless: widget.isEndless);
      _isInit = true;
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerUpdate);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: SafeArea(
        child: Stack(
          children: [
            GestureDetector(
              onPanStart: (details) {
                _controller.updateAim(
                  details.localPosition,
                  details.localPosition,
                );
              },
              onPanUpdate: (details) {
                _controller.updateAim(
                  _controller.launchPosition,
                  details.localPosition,
                );
              },
              onPanEnd: (_) {
                _controller.shootBalls();
              },
              child: CustomPaint(
                size: Size.infinite,
                painter: GameCanvasPainter(
                  bricks: _controller.bricks,
                  balls: _controller.balls,
                  aimStart: _controller.aimStart,
                  aimTarget: _controller.aimTarget,
                  launchPosition: _controller.launchPosition,
                  brickWidth: _controller.brickWidth,
                  brickHeight: _controller.brickHeight,
                  topOffset: _controller.topOffset,
                  bottomBoundary: _controller.bottomBoundary,
                  particles: _controller.particles,
                ),
              ),
            ),
            Positioned(
              top: 10,
              left: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B).withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.isEndless
                              ? "ENDLESS MODE"
                              : "LEVEL ${widget.level}",
                          style: const TextStyle(
                            color: Color(0xFF00E676),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          "SCORE: ${_controller.score}",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        const Icon(Icons.emoji_events, color: Colors.amber, size: 18),
                        const SizedBox(width: 4),
                        Text(
                          "${_controller.highScore}",
                          style: const TextStyle(
                            color: Colors.amber,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(width: 12),
                        IconButton(
                          icon: const Icon(Icons.pause, color: Colors.white),
                          onPressed: () {
                            _controller.pauseGame();
                            _showPauseDialog();
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 12,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFF00E676)),
                  ),
                  child: Text(
                    "x${_controller.totalBalls} BALLS",
                    style: const TextStyle(
                      color: Color(0xFF00E676),
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
            if (_controller.state == GameState.gameOver) _buildGameOverDialog(),
            if (_controller.state == GameState.levelComplete) _buildLevelCompleteDialog(),
          ],
        ),
      ),
    );
  }

  void _showPauseDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text(
          "GAME PAUSED",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white70),
            onPressed: () => showDialog(
              context: context,
              builder: (_) => const SettingsDialog(),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00E676)),
            onPressed: () {
              Navigator.pop(context);
              _controller.resumeGame();
            },
            child: const Text("RESUME", style: TextStyle(color: Colors.black)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text("QUIT", style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  Widget _buildGameOverDialog() {
    return Container(
      color: Colors.black87,
      child: Center(
        child: Card(
          color: const Color(0xFF1E293B),
          margin: const EdgeInsets.all(32),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: Colors.redAccent, width: 2),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.sentiment_very_dissatisfied, color: Colors.redAccent, size: 54),
                const SizedBox(height: 12),
                const Text(
                  "GAME OVER",
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "FINAL SCORE: ${_controller.score}",
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00E676)),
                      icon: const Icon(Icons.replay, color: Colors.black),
                      label: const Text("RETRY", style: TextStyle(color: Colors.black)),
                      onPressed: () {
                        _controller.startNewGame(level: widget.level, endless: widget.isEndless);
                      },
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.white12),
                      icon: const Icon(Icons.home, color: Colors.white),
                      label: const Text("MENU", style: TextStyle(color: Colors.white)),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLevelCompleteDialog() {
    return Container(
      color: Colors.black87,
      child: Center(
        child: Card(
          color: const Color(0xFF1E293B),
          margin: const EdgeInsets.all(32),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: Color(0xFF00E676), width: 2),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.stars_rounded, color: Colors.amber, size: 54),
                const SizedBox(height: 12),
                const Text(
                  "LEVEL COMPLETE!",
                  style: TextStyle(
                    color: Color(0xFF00E676),
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "SCORE: ${_controller.score}",
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00E676)),
                      icon: const Icon(Icons.arrow_forward, color: Colors.black),
                      label: const Text("NEXT LEVEL", style: TextStyle(color: Colors.black)),
                      onPressed: () {
                        _controller.startNewGame(level: widget.level + 1, endless: false);
                      },
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.white12),
                      icon: const Icon(Icons.home, color: Colors.white),
                      label: const Text("MENU", style: TextStyle(color: Colors.white)),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
