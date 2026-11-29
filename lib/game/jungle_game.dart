

import 'dart:math' as math;

import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import 'game_state.dart';

enum _ObjectType { coin, diamond, log, ditch, enemy }

class _WorldObject {
  _WorldObject({
    required this.x,
    required this.y,
    required this.type,
    this.width = 58,
  });

  double x;
  double y;
  final _ObjectType type;
  final double width;
  bool collected = false;
}

class JungleGame extends FlameGame {
  JungleGame({
    required this.onStateChanged,
    required this.onGameOver,
  });

  final ValueChanged<GameState> onStateChanged;
  final ValueChanged<int> onGameOver;

  final _random = math.Random();
  final List<_WorldObject> _objects = [];

  double _playerY = 0;
  double _verticalVelocity = 0;
  double _worldSpeed = 250;
  double _spawnTimer = 0;
  double _distanceTimer = 0;
  double _invulnerableTimer = 0;
  double _powerTimer = 0;
  double _stateTimer = 0;
  double _elapsed = 0;

  int _score = 0;
  int _lives = 3;
  int _diamonds = 0;

  bool _started = false;
  bool _gameOver = false;
  bool _jumpRequested = false;
  bool _reportedGameOver = false;

  static const double _groundFraction = 0.79;
  static const double _playerSize = 48;
  static const double _powerDuration = 4.0;
  static const double _speedMultiplier = 1.6;

  int get score => _score;
  int get lives => _lives;
  bool get isGameOver => _gameOver;

  void start() {
    _started = true;
    _gameOver = false;
    _reportedGameOver = false;

    _score = 0;
    _lives = 3;
    _diamonds = 0;

    _objects.clear();

    _playerY = 0;
    _verticalVelocity = 0;

    _worldSpeed = 250;
    _spawnTimer = 0.8;
    _distanceTimer = 0;
    _invulnerableTimer = 0;
    _powerTimer = 0;
    _stateTimer = 0;
    _elapsed = 0;

    _emit();
  }

  void jump() {
    if (!_started || _gameOver) return;

    _jumpRequested = true;
  }

  void _emit() {
    onStateChanged(
      GameState(
        score: _score,
        lives: _lives,
        isGameOver: _gameOver,
        diamonds: _diamonds,
        powerSeconds: _powerTimer,
      ),
    );
  }

  void _activatePower() {
    _powerTimer = _powerDuration;
    _diamonds++;
    _score += 25;
    _emit();
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (!_started || _gameOver || size.x <= 0 || size.y <= 0) {
      return;
    }

    final step = dt.clamp(0.0, 0.05).toDouble();

    _elapsed += step;

    _invulnerableTimer =
        math.max(0, _invulnerableTimer - step).toDouble();

    _powerTimer = math.max(0, _powerTimer - step).toDouble();

    final groundY = size.y * _groundFraction;

    // Jump physics.
    if (_jumpRequested && _playerY == 0) {
      _verticalVelocity = -590;
    }

    _jumpRequested = false;

    _verticalVelocity += 1500 * step;
    _playerY += _verticalVelocity * step;

    if (_playerY > 0) {
      _playerY = 0;
      _verticalVelocity = 0;
    }

    // Gradually increase difficulty.
    final normalSpeed =
        math.min(390, 250 + _elapsed * 2.2).toDouble();

    _worldSpeed = normalSpeed;

    // Magical speed boost.
    if (_powerTimer > 0) {
      _worldSpeed *= _speedMultiplier;
    }

    // Score from running distance.
    _distanceTimer += step;

    if (_distanceTimer >= 0.2) {
      _distanceTimer = 0;
      _score++;
      _emit();
    }

    // Keep HUD power timer reasonably fresh.
    _stateTimer += step;

    if (_stateTimer >= 0.1) {
      _stateTimer = 0;
      _emit();
    }

    // Spawn objects.
    _spawnTimer -= step;

    if (_spawnTimer <= 0) {
      _spawnPattern(groundY);
      _spawnTimer = 1.15 + _random.nextDouble() * 0.75;
    }

    final playerX = size.x * 0.22;
    final playerCenterY =
        groundY - _playerSize / 2 + _playerY;

    for (final object in _objects) {
      object.x -= _worldSpeed * step;

      if (object.collected) continue;

      // A ditch is a gap in the path, not a normal obstacle. Touching it
      // while grounded ends the run immediately, regardless of remaining lives.
      if (object.type == _ObjectType.ditch) {
        final overlapsGap =
            (playerX - object.x).abs() < object.width / 2 + 13;
        final isGrounded = _playerY > -30;
        if (overlapsGap && isGrounded) {
          _gameOver = true;
          if (!_reportedGameOver) {
            _reportedGameOver = true;
            onGameOver(_score);
          }
          _emit();
          return;
        }
        continue;
      }

      final hitX = (object.x - playerX).abs() < 39;
      if (!hitX) continue;

      final hitY =
          (object.y - playerCenterY).abs() < 55;

      if (!hitY) continue;

      // Coins.
      if (object.type == _ObjectType.coin) {
        object.collected = true;
        _score += 10;
        _emit();
        continue;
      }

      // Magic diamonds.
      if (object.type == _ObjectType.diamond) {
        object.collected = true;
        _activatePower();
        continue;
      }

      // Obstacles.
      // Power mode protects the fox from all obstacle collisions.
      if (_powerTimer > 0 || _invulnerableTimer > 0) {
        continue;
      }

      object.collected = true;
      _lives--;

      // Temporary protection after getting hit.
      _invulnerableTimer = 1.1;

      _emit();

      if (_lives <= 0) {
        _gameOver = true;

        if (!_reportedGameOver) {
          _reportedGameOver = true;
          onGameOver(_score);
        }

        break;
      }
    }

    _objects.removeWhere(
      (object) => object.x < -80 || object.collected,
    );
  }

  void _spawnPattern(double groundY) {
    final x = size.x + 45;
    final roll = _random.nextDouble();

    if (roll < 0.35) {
      // Normal coin pattern.
      final high = _random.nextBool();

      for (var i = 0; i < 4; i++) {
        _objects.add(
          _WorldObject(
            x: x + i * 38,
            y: groundY -
                (high ? 125 : 35) -
                math.sin(i / 3 * math.pi) * 20,
            type: _ObjectType.coin,
          ),
        );
      }
    } else if (roll < 0.57) {
      // Fallen jungle log.
      _objects.add(
        _WorldObject(
          x: x,
          y: groundY - 19,
          type: _ObjectType.log,
        ),
      );
    } else if (roll < 0.77) {
      // A wide break in the jungle trail. The fox must jump completely over it.
      _objects.add(
        _WorldObject(
          x: x,
          y: groundY,
          type: _ObjectType.ditch,
          width: 104,
        ),
      );
    } else if (roll < 0.94) {
      // Jungle enemy.
      _objects.add(
        _WorldObject(
          x: x,
          y: groundY - 24,
          type: _ObjectType.enemy,
        ),
      );
    } else {
      // Rare magic diamond.
      _objects.add(
        _WorldObject(
          x: x,
          y: groundY - 105,
          type: _ObjectType.diamond,
        ),
      );
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    if (size.x <= 0 || size.y <= 0) return;

    final w = size.x;
    final h = size.y;
    final groundY = h * _groundFraction;

    // Sky.
    canvas.drawRect(
      Offset.zero & Size(w, h),
      Paint()..color = const Color(0xFF8DE0F2),
    );

    canvas.drawCircle(
      Offset(w * 0.79, h * 0.16),
      34,
      Paint()..color = const Color(0xFFFFE27A),
    );

    // Jungle background.
    _drawHill(canvas, w, h * 0.52, const Color(0xFF75C982), 0);
    _drawHill(canvas, w, h * 0.62, const Color(0xFF329B69), 1.3);

    for (var i = 0; i < 7; i++) {
      final x = i * w / 5 - (_elapsed * 18 % (w / 5));
      _drawTree(canvas, x, groundY - 8, 0.72 + (i % 3) * 0.12);
    }

    // Ground.
    canvas.drawRect(
      Rect.fromLTWH(0, groundY, w, h - groundY),
      Paint()..color = const Color(0xFFB9783E),
    );

    canvas.drawRect(
      Rect.fromLTWH(0, groundY, w, 12),
      Paint()..color = const Color(0xFF4EAD55),
    );

    for (var i = 0; i < 12; i++) {
      final x = i * 58 - (_elapsed * _worldSpeed * 0.55 % 58);

      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, groundY + 35),
          width: 24,
          height: 5,
        ),
        Paint()..color = const Color(0xFF9A5D32),
      );
    }

    // Objects.
    for (final object in _objects) {
      if (object.collected) continue;

      switch (object.type) {
        case _ObjectType.coin:
          _drawCoin(canvas, object.x, object.y);
          break;

        case _ObjectType.diamond:
          _drawDiamond(canvas, object.x, object.y);
          break;

        case _ObjectType.log:
          _drawLog(canvas, object.x, object.y);
          break;

        case _ObjectType.ditch:
          _drawDitch(canvas, object.x, groundY, object.width);
          break;

        case _ObjectType.enemy:
          _drawEnemy(canvas, object.x, object.y);
          break;
      }
    }

    final playerX = w * 0.22;
    final playerY = groundY - _playerSize / 2 + _playerY;

    _drawPlayer(canvas, playerX, playerY);

    if (!_started) {
      _drawCenterMessage(canvas, 'TAP PLAY TO START', h * 0.43);
    }
  }

  void _drawHill(
    Canvas canvas,
    double w,
    double y,
    Color color,
    double phase,
  ) {
    final path = Path()..moveTo(0, y + 45);

    for (var x = 0.0; x <= w + 20; x += 20) {
      final yy = y + math.sin(x / 70 + phase) * 22;
      path.lineTo(x, yy);
    }

    path.lineTo(w, size.y);
    path.lineTo(0, size.y);
    path.close();

    canvas.drawPath(path, Paint()..color = color);
  }

  void _drawTree(
    Canvas canvas,
    double x,
    double groundY,
    double scale,
  ) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          x - 7 * scale,
          groundY - 86 * scale,
          14 * scale,
          88 * scale,
        ),
        Radius.circular(5 * scale),
      ),
      Paint()..color = const Color(0xFF80502F),
    );

    canvas.drawCircle(
      Offset(x, groundY - 95 * scale),
      30 * scale,
      Paint()..color = const Color(0xFF167A4C),
    );

    canvas.drawCircle(
      Offset(x - 19 * scale, groundY - 81 * scale),
      22 * scale,
      Paint()..color = const Color(0xFF23985B),
    );

    canvas.drawCircle(
      Offset(x + 19 * scale, groundY - 82 * scale),
      22 * scale,
      Paint()..color = const Color(0xFF2BAA63),
    );
  }

  void _drawPlayer(Canvas canvas, double x, double y) {
    final blink =
        _invulnerableTimer > 0 && (_elapsed * 12).floor().isEven;
    if (blink) return;

    if (_powerTimer > 0) {
      final pulse = 4 + math.sin(_elapsed * 12) * 3;
      canvas.drawCircle(
        Offset(x, y),
        43 + pulse,
        Paint()..color = const Color(0x5533D9FF),
      );
      canvas.drawCircle(
        Offset(x, y),
        43 + pulse,
        Paint()
          ..color = const Color(0xFF42DFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
      for (var i = 0; i < 3; i++) {
        canvas.drawLine(
          Offset(x - 35 - i * 10, y - 12 + i * 11),
          Offset(x - 52 - i * 10, y - 12 + i * 11),
          Paint()
            ..color = const Color(0xFF7CEBFF).withValues(alpha: 0.85)
            ..strokeWidth = 4
            ..strokeCap = StrokeCap.round,
        );
      }
    }

    final runPhase = math.sin(_elapsed * 15);
    final pawOffset = _playerY == 0 ? runPhase * 4 : 2.0;

    // Ground shadow.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x, y + 28 - _playerY.abs() * 0.025),
        width: 54,
        height: 11,
      ),
      Paint()..color = const Color(0x55333333),
    );

    // Big fluffy tail, behind the body.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x - 23, y + 5),
        width: 35,
        height: 25,
      ),
      Paint()..color = const Color(0xFFB94E1E),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x - 31, y + 1),
        width: 24,
        height: 20,
      ),
      Paint()..color = const Color(0xFFFFA34D),
    );
    canvas.drawCircle(
      Offset(x - 40, y - 1),
      8,
      Paint()..color = const Color(0xFFFFE9D2),
    );

    // Back legs and paws.
    final legPaint = Paint()..color = const Color(0xFFB94E1E);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(x - 11, y + 20 + pawOffset),
          width: 13,
          height: 19,
        ),
        const Radius.circular(7),
      ),
      legPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(x + 12, y + 20 - pawOffset),
          width: 13,
          height: 19,
        ),
        const Radius.circular(7),
      ),
      legPaint,
    );

    // Rounded body with warm orange shading.
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, y + 5), width: 39, height: 36),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFB45C), Color(0xFFEF762B), Color(0xFFC94D1D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Rect.fromCenter(
          center: Offset(x, y + 5), width: 39, height: 36)),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x + 5, y + 10), width: 19, height: 23),
      Paint()..color = const Color(0xFFFFE8CC),
    );

    // Front paws.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(x + 13, y + 20 + pawOffset),
          width: 12,
          height: 17,
        ),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFF9D3F1C),
    );

    // Ears with dark tips and warm inner fur.
    final ears = Path()
      ..moveTo(x - 13, y - 14)
      ..quadraticBezierTo(x - 22, y - 47, x - 3, y - 35)
      ..lineTo(x + 1, y - 13)
      ..close()
      ..moveTo(x + 5, y - 15)
      ..quadraticBezierTo(x + 16, y - 48, x + 26, y - 27)
      ..lineTo(x + 19, y - 8)
      ..close();
    canvas.drawPath(ears, Paint()..color = const Color(0xFFCF5A22));
    final innerEars = Path()
      ..moveTo(x - 10, y - 20)
      ..lineTo(x - 7, y - 38)
      ..lineTo(x - 2, y - 18)
      ..close()
      ..moveTo(x + 10, y - 18)
      ..lineTo(x + 17, y - 38)
      ..lineTo(x + 18, y - 15)
      ..close();
    canvas.drawPath(innerEars, Paint()..color = const Color(0xFFFFC1A0));

    // Head and cream muzzle.
    canvas.drawCircle(
      Offset(x + 8, y - 12),
      23,
      Paint()..color = const Color(0xFFFF963D),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x + 18, y - 2),
        width: 25,
        height: 17,
      ),
      Paint()..color = const Color(0xFFFFE9D2),
    );
    canvas.drawCircle(
      Offset(x + 1, y - 8),
      3.2,
      Paint()..color = const Color(0xFFFFD0A3),
    );

    // Large friendly eye, highlight, nose and smile.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x + 14, y - 17),
        width: 9,
        height: 12,
      ),
      Paint()..color = Colors.white,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x + 16, y - 16),
        width: 4.8,
        height: 8,
      ),
      Paint()..color = const Color(0xFF39251D),
    );
    canvas.drawCircle(
      Offset(x + 17, y - 19),
      1.6,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(x + 27, y - 2),
      3,
      Paint()..color = const Color(0xFF493027),
    );
    canvas.drawArc(
      Rect.fromCenter(center: Offset(x + 21, y + 2), width: 12, height: 8),
      0.15,
      math.pi * 0.78,
      false,
      Paint()
        ..color = const Color(0xFF9C3D35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    canvas.drawCircle(
      Offset(x + 3, y + 1),
      3.5,
      Paint()..color = const Color(0xFFFFB2A0).withValues(alpha: 0.8),
    );
  }

  void _drawCoin(Canvas canvas, double x, double y) {
    canvas.drawCircle(
      Offset(x, y),
      13,
      Paint()..color = const Color(0xFFFFB900),
    );

    canvas.drawCircle(
      Offset(x, y),
      9,
      Paint()..color = const Color(0xFFFFE66D),
    );

    canvas.drawCircle(
      Offset(x - 3, y - 4),
      2.5,
      Paint()..color = Colors.white,
    );
  }

  void _drawDiamond(Canvas canvas, double x, double y) {
    // Soft magical glow.
    canvas.drawCircle(
      Offset(x, y),
      23,
      Paint()..color = const Color(0x5533D9FF),
    );

    final path = Path()
      ..moveTo(x, y - 17)
      ..lineTo(x + 13, y - 3)
      ..lineTo(x, y + 18)
      ..lineTo(x - 13, y - 3)
      ..close();

    canvas.drawPath(
      path,
      Paint()..color = const Color(0xFF25C9E8),
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFB9F7FF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    canvas.drawLine(
      Offset(x, y - 14),
      Offset(x, y + 14),
      Paint()
        ..color = Colors.white
        ..strokeWidth = 2,
    );
  }

  void _drawLog(Canvas canvas, double x, double y) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(x, y),
          width: 54,
          height: 34,
        ),
        const Radius.circular(13),
      ),
      Paint()..color = const Color(0xFF8B512E),
    );

    canvas.drawCircle(
      Offset(x - 22, y),
      10,
      Paint()..color = const Color(0xFFC58A51),
    );

    canvas.drawLine(
      Offset(x - 5, y - 10),
      Offset(x + 15, y + 10),
      Paint()
        ..color = const Color(0xFF60391F)
        ..strokeWidth = 3,
    );
  }

  void _drawDitch(Canvas canvas, double x, double groundY, double width) {
    final left = x - width / 2;
    final right = x + width / 2;

    // Dark, deep opening cut into the running path.
    final opening = Path()
      ..moveTo(left + 7, groundY + 2)
      ..lineTo(left + 15, groundY + 29)
      ..quadraticBezierTo(x, groundY + 57, right - 15, groundY + 29)
      ..lineTo(right - 7, groundY + 2)
      ..close();
    canvas.drawPath(opening, Paint()..color = const Color(0xFF34271F));
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x, groundY + 38),
        width: width - 35,
        height: 23,
      ),
      Paint()..color = const Color(0xFF171B20),
    );

    // Exposed soil walls and rocky lips make the gap readable at a glance.
    final leftWall = Path()
      ..moveTo(left + 3, groundY)
      ..lineTo(left + 17, groundY + 25)
      ..lineTo(left + 27, groundY + 31)
      ..lineTo(left + 20, groundY + 8)
      ..close();
    final rightWall = Path()
      ..moveTo(right - 3, groundY)
      ..lineTo(right - 17, groundY + 25)
      ..lineTo(right - 27, groundY + 31)
      ..lineTo(right - 20, groundY + 8)
      ..close();
    final soilPaint = Paint()..color = const Color(0xFF754326);
    canvas.drawPath(leftWall, soilPaint);
    canvas.drawPath(rightWall, soilPaint);

    canvas.drawLine(
      Offset(left + 1, groundY + 2),
      Offset(left + 15, groundY + 20),
      Paint()
        ..color = const Color(0xFFB9783E)
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      Offset(right - 1, groundY + 2),
      Offset(right - 15, groundY + 20),
      Paint()
        ..color = const Color(0xFFB9783E)
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
    for (var i = 0; i < 4; i++) {
      final rockX = left + 10 + i * (width - 20) / 3;
      if (i == 1 || i == 2) continue;
      canvas.drawCircle(
        Offset(rockX, groundY + 5),
        4 + (i % 2) * 2,
        Paint()..color = const Color(0xFF9B8B78),
      );
    }
  }

  void _drawEnemy(Canvas canvas, double x, double y) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x, y + 7),
        width: 43,
        height: 34,
      ),
      Paint()..color = const Color(0xFF8E61C8),
    );

    canvas.drawCircle(
      Offset(x - 8, y - 5),
      7,
      Paint()..color = Colors.white,
    );

    canvas.drawCircle(
      Offset(x + 8, y - 5),
      7,
      Paint()..color = Colors.white,
    );

    canvas.drawCircle(
      Offset(x - 7, y - 4),
      2.5,
      Paint()..color = Colors.black,
    );

    canvas.drawCircle(
      Offset(x + 9, y - 4),
      2.5,
      Paint()..color = Colors.black,
    );

    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(x, y + 5),
        width: 14,
        height: 9,
      ),
      0,
      math.pi,
      false,
      Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  void _drawCenterMessage(
    Canvas canvas,
    String message,
    double y,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: message,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 19,
          fontWeight: FontWeight.w900,
          shadows: [
            Shadow(
              color: Colors.black54,
              blurRadius: 5,
            ),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    painter.paint(
      canvas,
      Offset((size.x - painter.width) / 2, y),
    );
  }
}

