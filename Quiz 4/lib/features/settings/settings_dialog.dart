import 'package:flutter/material.dart';
import '../../core/services/game_audio_service.dart';
import '../../core/services/game_storage_service.dart';

class SettingsDialog extends StatefulWidget {
  const SettingsDialog({super.key});

  @override
  State<SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<SettingsDialog> {
  bool _sfx = true;
  bool _bgm = true;

  @override
  void initState() {
    super.initState();
    _sfx = GameAudioService().sfxEnabled;
    _bgm = GameAudioService().bgmEnabled;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF1E293B),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFF00E676), width: 2),
      ),
      title: const Row(
        children: [
          Icon(Icons.settings, color: Color(0xFF00E676), size: 28),
          SizedBox(width: 10),
          Text(
            "SETTINGS",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SwitchListTile(
            activeColor: const Color(0xFF00E676),
            title: const Text(
              "Sound Effects (SFX)",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
            subtitle: const Text(
              "Shooting, bounces & brick explosions",
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
            value: _sfx,
            onChanged: (val) async {
              setState(() => _sfx = val);
              GameAudioService().sfxEnabled = val;
              await GameStorageService().setSfxEnabled(val);
            },
          ),
          const Divider(color: Colors.white12),
          SwitchListTile(
            activeColor: const Color(0xFF00E676),
            title: const Text(
              "Background Music",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
            subtitle: const Text(
              "Ambient game music",
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
            value: _bgm,
            onChanged: (val) async {
              setState(() => _bgm = val);
              GameAudioService().bgmEnabled = val;
              await GameStorageService().setBgmEnabled(val);
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            "CLOSE",
            style: TextStyle(
              color: Color(0xFF00E676),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
