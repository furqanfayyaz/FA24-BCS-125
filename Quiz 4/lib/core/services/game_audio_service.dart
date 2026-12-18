import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'game_storage_service.dart';

class GameAudioService {
  static final GameAudioService _instance = GameAudioService._internal();
  factory GameAudioService() => _instance;
  GameAudioService._internal();

  final AudioPlayer _sfxPlayer = AudioPlayer();
  final AudioPlayer _bgmPlayer = AudioPlayer();
  final Map<String, String> _soundCache = {};

  bool sfxEnabled = true;
  bool bgmEnabled = true;

  Future<void> init() async {
    sfxEnabled = await GameStorageService().isSfxEnabled();
    bgmEnabled = await GameStorageService().isBgmEnabled();
  }

  Future<String> _getSoundFile(
    String name,
    double freqStart,
    double freqEnd,
    int durationMs, {
    bool isNoise = false,
  }) async {
    if (_soundCache.containsKey(name) && File(_soundCache[name]!).existsSync()) {
      return _soundCache[name]!;
    }

    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/sound_$name.wav');

    if (!await file.exists()) {
      const sampleRate = 22050;
      final totalSamples = (sampleRate * (durationMs / 1000)).toInt();
      final pcmData = Int16List(totalSamples);
      final random = Random();

      for (int i = 0; i < totalSamples; i++) {
        final t = i / sampleRate;
        final progress = i / totalSamples;
        final freq = freqStart + (freqEnd - freqStart) * progress;
        final envelope = (1.0 - progress);

        if (isNoise) {
          final noiseVal = (random.nextDouble() * 2 - 1);
          final toneVal = sin(2 * pi * freq * t);
          pcmData[i] = ((noiseVal * 0.7 + toneVal * 0.3) * 16000 * envelope).toInt();
        } else {
          final sample = sin(2 * pi * freq * t);
          pcmData[i] = (sample * 16000 * envelope).toInt();
        }
      }

      final wavBytes = _encodeWav(pcmData, sampleRate);
      await file.writeAsBytes(wavBytes);
    }

    _soundCache[name] = file.path;
    return file.path;
  }

  Uint8List _encodeWav(Int16List samples, int sampleRate) {
    final byteData = ByteData(44 + samples.length * 2);
    void writeStr(int offset, String s) {
      for (int i = 0; i < s.length; i++) {
        byteData.setUint8(offset + i, s.codeUnitAt(i));
      }
    }

    writeStr(0, 'RIFF');
    byteData.setUint32(4, 36 + samples.length * 2, Endian.little);
    writeStr(8, 'WAVE');
    writeStr(12, 'fmt ');
    byteData.setUint32(16, 16, Endian.little);
    byteData.setUint16(20, 1, Endian.little);
    byteData.setUint16(22, 1, Endian.little);
    byteData.setUint32(24, sampleRate, Endian.little);
    byteData.setUint32(28, sampleRate * 2, Endian.little);
    byteData.setUint16(32, 2, Endian.little);
    byteData.setUint16(34, 16, Endian.little);
    writeStr(36, 'data');
    byteData.setUint32(40, samples.length * 2, Endian.little);

    for (int i = 0; i < samples.length; i++) {
      byteData.setInt16(44 + i * 2, samples[i], Endian.little);
    }
    return byteData.buffer.asUint8List();
  }

  Future<void> _playSound(String name, double f1, double f2, int durationMs, {bool isNoise = false}) async {
    if (!sfxEnabled) return;
    try {
      final path = await _getSoundFile(name, f1, f2, durationMs, isNoise: isNoise);
      await _sfxPlayer.stop();
      await _sfxPlayer.setVolume(1.0);
      await _sfxPlayer.setFilePath(path);
      await _sfxPlayer.play();
    } catch (e) {
      debugPrint("Audio Play Error: $e");
    }
  }

  void playShoot() => _playSound('shoot', 800, 400, 60);
  void playBounce() => _playSound('bounce', 350, 500, 40);
  void playBrickHit() => _playSound('hit', 600, 300, 50);
  void playExplosion() => _playSound('explosion', 200, 50, 200, isNoise: true);
  void playPowerUp() => _playSound('powerup', 400, 1200, 120);
  void playGameOver() => _playSound('gameover', 300, 80, 400);

  void dispose() {
    _sfxPlayer.dispose();
    _bgmPlayer.dispose();
  }
}
