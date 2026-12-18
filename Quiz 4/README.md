# 🎮 Brick Breaker 3D - Ball Shooting Game (Quiz 4)

A professional 2D Brick Breaker Ball Shooting game with 3D-styled visual effects developed in **Flutter & Dart** for Android.

---

## 🌟 Key Features

1. **Screen Design & UI**:
   - Tactical Home Screen with Play Endless Mode, Level Selector, How to Play guide, and Settings modal.
   - High Score tracking badge.

2. **Core Gameplay & Ball Shooting**:
   - Drag trajectory aiming line to shoot a continuous stream of balls.
   - Bricks display dynamic hit counters (`hp`) that decrease with each ball hit.

3. **Collision Physics Engine**:
   - Sub-stepped physics loop for smooth wall reflections and AABB brick collision resolution.

4. **Special Bricks & Power-Ups**:
   - 💣 **Bomb Brick**: Explodes surrounding 3x3 bricks.
   - ↔ / ↕ **Laser Bricks**: Destroys full row or column.
   - ➕ **Extra Ball**: Permanently adds +1 ball to your shooting pool.

5. **Game Modes & Progression**:
   - **Level Mode**: 30 handcrafted levels with increasing difficulty and star ratings.
   - **Endless Mode**: Bricks shift down each turn with dynamic top-row spawns.

6. **Local Persistence**:
   - `SharedPreferences` saves high scores, unlocked levels, and audio preferences.

7. **Synthesized Audio Effects (SFX)**:
   - Dynamic PCM audio synthesis for ball shooting, wall bounces, brick hits, explosions, power-ups, and game over sounds.
