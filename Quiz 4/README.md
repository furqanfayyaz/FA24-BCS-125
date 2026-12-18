# 🎮 Brick Breaker 3D - Ball Shooting Game (Quiz 4)

A professional 2D Brick Breaker Ball Shooting game with 3D-styled visual effects developed in **Flutter & Dart** for Android.

---

## 📸 Screenshots & Feature Demonstration

| 1. Home Menu Screen | 2. Ball Shooting Gameplay |
| :---: | :---: |
| ![Home Screen](screenshots/01_home_screen.png) | ![Gameplay Shooting](screenshots/02_gameplay_shooting.png) |

| 3. Bomb & Laser Power-Ups | 4. Level Selection Grid |
| :---: | :---: |
| ![Explosion & Laser Powerups](screenshots/03_powerups_and_explosions.png) | ![Level Select](screenshots/04_level_select.png) |

| 5. How to Play Visual Guide |
| :---: |
| ![How to Play](screenshots/05_how_to_play.png) |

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

---

## 📋 Quiz 4 Compliance Check

- [x] **Submitting inside `Quiz 4` folder**: Project is isolated in `Quiz 4/` directory on GitHub.
- [x] **Essential source code included**: `lib/`, `android/`, `pubspec.yaml`, `README.md`.
- [x] **Excluded build artifacts & dot-files**: Excluded `build/`, `ios/`, `linux/`, `windows/`, `.dart_tool/`, `.git/`, `.idea/`.
- [x] **Screenshots & Demonstration**: Included 5 screenshots demonstrating Ball Shooting, Bouncing, Brick Destruction, Multi-Ball, Power-Ups, Level Selector, and Score System.
