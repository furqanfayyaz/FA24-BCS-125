import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/models/ball_model.dart';
import '../../core/models/brick_model.dart';
import '../../core/services/game_audio_service.dart';
import '../../core/services/game_storage_service.dart';
import 'game_canvas_painter.dart';

enum GameState { menu, playing, paused, gameOver, levelComplete }

class GameController extends ChangeNotifier {
  static const int numCols = 6;
  static const double speed = 750.0; // Ball velocity speed

  int currentLevel = 1;
  bool isEndless = false;
  GameState state = GameState.menu;

  int score = 0;
  int highScore = 0;
  int totalBalls = 10;
  int currentTurn = 1;

  double canvasWidth = 360;
  double canvasHeight = 600;
  double brickWidth = 60;
  double brickHeight = 32;
  double topOffset = 80;
  double bottomBoundary = 520;

  Offset launchPosition = const Offset(180, 520);
  Offset? aimStart;
  Offset? aimTarget;

  List<BrickModel> bricks = [];
  List<BallModel> balls = [];
  List<ParticleEffect> particles = [];

  bool isShooting = false;
  Timer? _gameLoopTimer;
  Timer? _launchTimer;

  void initCanvas(Size size) {
    canvasWidth = size.width;
    canvasHeight = size.height;
    brickWidth = canvasWidth / numCols;
    brickHeight = 36;
    topOffset = 70;
    bottomBoundary = canvasHeight - 90;
    launchPosition = Offset(canvasWidth / 2, bottomBoundary);

    _loadHighScore();
  }

  Future<void> _loadHighScore() async {
    highScore = await GameStorageService().getHighScore();
    notifyListeners();
  }

  void startNewGame({int level = 1, bool endless = false}) {
    currentLevel = level;
    isEndless = endless;
    score = 0;
    currentTurn = 1;
    totalBalls = 10 + (level - 1) * 2;
    state = GameState.playing;
    isShooting = false;

    _generateBricksForTurn();
    _resetBallsAtBase();
    _startGameLoop();
    notifyListeners();
  }

  void _resetBallsAtBase() {
    balls = List.generate(
      totalBalls,
      (_) => BallModel(
        position: launchPosition,
        velocity: Offset.zero,
        isActive: false,
      ),
    );
  }

  void _generateBricksForTurn() {
    if (isEndless) {
      for (var b in bricks) {
        b = BrickModel(
          col: b.col,
          row: b.row + 1,
          hp: b.hp,
          maxHp: b.maxHp,
          type: b.type,
        );
      }

      final rand = Random();
      final rowHp = currentTurn * 3 + rand.nextInt(5);

      for (int c = 0; c < numCols; c++) {
        if (rand.nextDouble() < 0.65) {
          final typeRoll = rand.nextDouble();
          BrickType type = BrickType.normal;
          if (typeRoll < 0.08) type = BrickType.bomb;
          else if (typeRoll < 0.16) type = BrickType.laserRow;
          else if (typeRoll < 0.24) type = BrickType.laserCol;
          else if (typeRoll < 0.35) type = BrickType.extraBall;

          bricks.add(
            BrickModel(
              col: c,
              row: 0,
              hp: type == BrickType.extraBall ? 1 : rowHp,
              type: type,
            ),
          );
        }
      }
    } else {
      bricks.clear();
      final rand = Random(currentLevel * 100);
      int maxRows = min(4 + (currentLevel ~/ 3), 7);
      int baseHp = currentLevel * 5 + 5;

      for (int r = 0; r < maxRows; r++) {
        for (int c = 0; c < numCols; c++) {
          if (rand.nextDouble() < 0.7) {
            final typeRoll = rand.nextDouble();
            BrickType type = BrickType.normal;
            if (typeRoll < 0.10) type = BrickType.bomb;
            else if (typeRoll < 0.18) type = BrickType.laserRow;
            else if (typeRoll < 0.26) type = BrickType.laserCol;
            else if (typeRoll < 0.35) type = BrickType.extraBall;

            bricks.add(
              BrickModel(
                col: c,
                row: r,
                hp: type == BrickType.extraBall ? 1 : (baseHp + r * 2),
                type: type,
              ),
            );
          }
        }
      }
    }
  }

  void updateAim(Offset start, Offset target) {
    if (isShooting || state != GameState.playing) return;
    aimStart = start;
    aimTarget = target;
    notifyListeners();
  }

  void shootBalls() {
    if (isShooting || aimStart == null || aimTarget == null || state != GameState.playing) return;

    final dir = aimTarget! - aimStart!;
    if (dir.dy >= -10) return;

    final norm = dir / dir.distance;
    final velocity = norm * speed;

    aimStart = null;
    aimTarget = null;
    isShooting = true;

    GameAudioService().playShoot();

    int ballIndex = 0;
    _launchTimer?.cancel();
    _launchTimer = Timer.periodic(const Duration(milliseconds: 55), (timer) {
      if (ballIndex < balls.length) {
        balls[ballIndex].position = launchPosition;
        balls[ballIndex].velocity = velocity;
        balls[ballIndex].isActive = true;
        balls[ballIndex].isReturning = false;
        ballIndex++;
        notifyListeners();
      } else {
        timer.cancel();
      }
    });
  }

  void _startGameLoop() {
    _gameLoopTimer?.cancel();
    _gameLoopTimer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      if (state == GameState.playing) {
        _updatePhysics(0.016);
        _updateParticles();
        notifyListeners();
      }
    });
  }

  void _updatePhysics(double dt) {
    bool anyBallActive = false;
    Offset? firstLandedPos;

    const int subSteps = 4;
    final subDt = dt / subSteps;

    for (int step = 0; step < subSteps; step++) {
      for (final ball in balls) {
        if (!ball.isActive) continue;
        anyBallActive = true;

        ball.updatePosition(subDt);

        if (ball.position.dx - ball.radius <= 0) {
          ball.position = Offset(ball.radius, ball.position.dy);
          ball.velocity = Offset(-ball.velocity.dx, ball.velocity.dy);
          GameAudioService().playBounce();
        } else if (ball.position.dx + ball.radius >= canvasWidth) {
          ball.position = Offset(canvasWidth - ball.radius, ball.position.dy);
          ball.velocity = Offset(-ball.velocity.dx, ball.velocity.dy);
          GameAudioService().playBounce();
        }

        if (ball.position.dy - ball.radius <= topOffset) {
          ball.position = Offset(ball.position.dx, topOffset + ball.radius);
          ball.velocity = Offset(ball.velocity.dx, -ball.velocity.dy);
          GameAudioService().playBounce();
        }

        for (final brick in bricks) {
          if (brick.isDestroyed || brick.hp <= 0) continue;

          final bLeft = brick.col * brickWidth + 4;
          final bTop = brick.row * brickHeight + topOffset + 4;
          final bRight = bLeft + brickWidth - 8;
          final bBottom = bTop + brickHeight - 8;

          final closestX = ball.position.dx.clamp(bLeft, bRight);
          final closestY = ball.position.dy.clamp(bTop, bBottom);

          final distanceX = ball.position.dx - closestX;
          final distanceY = ball.position.dy - closestY;
          final distanceSquared = (distanceX * distanceX) + (distanceY * distanceY);

          if (distanceSquared < (ball.radius * ball.radius)) {
            _resolveBrickHit(brick, ball, bLeft, bRight, bTop, bBottom);
            break;
          }
        }

        if (ball.position.dy >= bottomBoundary) {
          ball.position = Offset(ball.position.dx, bottomBoundary);
          ball.isActive = false;
          ball.velocity = Offset.zero;
          firstLandedPos ??= ball.position;
        }
      }
    }

    if (isShooting && !anyBallActive) {
      _endTurn(firstLandedPos ?? launchPosition);
    }
  }

  void _resolveBrickHit(
    BrickModel brick,
    BallModel ball,
    double bLeft,
    double bRight,
    double bTop,
    double bBottom,
  ) {
    final overlapLeft = (ball.position.dx - bLeft).abs();
    final overlapRight = (ball.position.dx - bRight).abs();
    final overlapTop = (ball.position.dy - bTop).abs();
    final overlapBottom = (ball.position.dy - bBottom).abs();

    final minOverlap = min(min(overlapLeft, overlapRight), min(overlapTop, overlapBottom));

    if (minOverlap == overlapLeft || minOverlap == overlapRight) {
      ball.velocity = Offset(-ball.velocity.dx, ball.velocity.dy);
    } else {
      ball.velocity = Offset(ball.velocity.dx, -ball.velocity.dy);
    }

    brick.hp--;
    score += 10;
    GameAudioService().playBrickHit();

    _spawnParticles(Offset(bLeft + brickWidth / 2, bTop + brickHeight / 2), brick.color);

    if (brick.hp <= 0) {
      brick.isDestroyed = true;
      _triggerSpecialBrickEffect(brick);
    }
  }

  void _triggerSpecialBrickEffect(BrickModel brick) {
    if (brick.type == BrickType.bomb) {
      GameAudioService().playExplosion();
      for (final neighbor in bricks) {
        if (!neighbor.isDestroyed &&
            (neighbor.col - brick.col).abs() <= 1 &&
            (neighbor.row - brick.row).abs() <= 1) {
          neighbor.hp = 0;
          neighbor.isDestroyed = true;
          score += 20;
        }
      }
    } else if (brick.type == BrickType.laserRow) {
      GameAudioService().playPowerUp();
      for (final neighbor in bricks) {
        if (!neighbor.isDestroyed && neighbor.row == brick.row) {
          neighbor.hp = 0;
          neighbor.isDestroyed = true;
          score += 15;
        }
      }
    } else if (brick.type == BrickType.laserCol) {
      GameAudioService().playPowerUp();
      for (final neighbor in bricks) {
        if (!neighbor.isDestroyed && neighbor.col == brick.col) {
          neighbor.hp = 0;
          neighbor.isDestroyed = true;
          score += 15;
        }
      }
    } else if (brick.type == BrickType.extraBall) {
      GameAudioService().playPowerUp();
      totalBalls++;
    }
  }

  void _spawnParticles(Offset pos, Color color) {
    final rand = Random();
    for (int i = 0; i < 8; i++) {
      final angle = rand.nextDouble() * 2 * pi;
      final speed = rand.nextDouble() * 4 + 1;
      particles.add(
        ParticleEffect(
          position: pos,
          velocity: Offset(cos(angle) * speed, sin(angle) * speed),
          color: color,
          radius: rand.nextDouble() * 3 + 2,
        ),
      );
    }
  }

  void _updateParticles() {
    for (final p in particles) {
      p.update();
    }
    particles.removeWhere((p) => p.opacity <= 0);
  }

  void _endTurn(Offset newLaunchPos) {
    isShooting = false;
    launchPosition = newLaunchPos;
    currentTurn++;

    _updateHighScore();
    _resetBallsAtBase();

    bricks.removeWhere((b) => b.isDestroyed || b.hp <= 0);

    final List<BrickModel> updatedBricks = [];
    bool reachedBottom = false;

    for (final b in bricks) {
      final nextRow = b.row + 1;
      final nextY = nextRow * brickHeight + topOffset + 4;
      if (nextY + brickHeight >= bottomBoundary - 10) {
        reachedBottom = true;
      }
      updatedBricks.add(
        BrickModel(
          col: b.col,
          row: nextRow,
          hp: b.hp,
          maxHp: b.maxHp,
          type: b.type,
        ),
      );
    }

    bricks = updatedBricks;

    if (reachedBottom) {
      state = GameState.gameOver;
      GameAudioService().playGameOver();
      notifyListeners();
      return;
    }

    if (!isEndless && bricks.isEmpty) {
      state = GameState.levelComplete;
      GameStorageService().unlockNextLevel(currentLevel);
      GameAudioService().playPowerUp();
      notifyListeners();
      return;
    }

    _spawnTopRow();
    notifyListeners();
  }

  void _spawnTopRow() {
    final rand = Random();
    final rowHp = currentTurn * 3 + rand.nextInt(4);

    for (int c = 0; c < numCols; c++) {
      if (rand.nextDouble() < 0.65) {
        final typeRoll = rand.nextDouble();
        BrickType type = BrickType.normal;
        if (typeRoll < 0.08) type = BrickType.bomb;
        else if (typeRoll < 0.16) type = BrickType.laserRow;
        else if (typeRoll < 0.24) type = BrickType.laserCol;
        else if (typeRoll < 0.35) type = BrickType.extraBall;

        bricks.add(
          BrickModel(
            col: c,
            row: 0,
            hp: type == BrickType.extraBall ? 1 : rowHp,
            type: type,
          ),
        );
      }
    }
  }

  void _updateHighScore() {
    if (score > highScore) {
      highScore = score;
      GameStorageService().saveHighScore(highScore);
    }
  }

  void pauseGame() {
    if (state == GameState.playing) {
      state = GameState.paused;
      notifyListeners();
    }
  }

  void resumeGame() {
    if (state == GameState.paused) {
      state = GameState.playing;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _gameLoopTimer?.cancel();
    _launchTimer?.cancel();
    super.dispose();
  }
}
