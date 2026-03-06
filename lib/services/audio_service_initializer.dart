import 'dart:io';
import 'package:Bloomee/services/bloomeePlayer.dart';
import 'package:Bloomee/theme_data/default.dart';
import 'package:audio_service/audio_service.dart';

class PlayerInitializer {
  static final PlayerInitializer _instance = PlayerInitializer._internal();
  factory PlayerInitializer() {
    return _instance;
  }

  PlayerInitializer._internal();

  static bool _isInitialized = false;
  static BloomeeMusicPlayer? bloomeeMusicPlayer;

  Future<void> _initialize() async {
    // Configure audio service based on platform
    AudioServiceConfig config;
    
    if (Platform.isAndroid) {
      config = const AudioServiceConfig(
        androidStopForegroundOnPause: false,
        androidNotificationChannelId: 'com.BloomeePlayer.notification.status',
        androidNotificationChannelName: 'BloomeTunes',
        androidResumeOnClick: true,
        androidShowNotificationBadge: true,
        notificationColor: Default_Theme.accentColor2,
      );
    } else if (Platform.isMacOS || Platform.isLinux || Platform.isWindows) {
      // Desktop platforms use native audio (CoreAudio on macOS)
      // No Android-specific notification config needed
      config = const AudioServiceConfig(
        androidStopForegroundOnPause: false,
        androidNotificationChannelId: 'com.BloomeePlayer.notification.status',
        androidNotificationChannelName: 'BloomeTunes',
        androidResumeOnClick: true,
        androidShowNotificationBadge: true,
        notificationColor: Default_Theme.accentColor2,
      );
    } else {
      // iOS and other platforms
      config = const AudioServiceConfig(
        androidStopForegroundOnPause: false,
        androidNotificationChannelId: 'com.BloomeePlayer.notification.status',
        androidNotificationChannelName: 'BloomeTunes',
        androidResumeOnClick: true,
        androidShowNotificationBadge: true,
        notificationColor: Default_Theme.accentColor2,
      );
    }
    
    bloomeeMusicPlayer = await AudioService.init(
      builder: () => BloomeeMusicPlayer(),
      config: config,
    );

    // Brief delay on Android/macOS for native side to stabilize
    if ((Platform.isAndroid || Platform.isMacOS) && bloomeeMusicPlayer != null) {
      await Future.delayed(const Duration(milliseconds: 200));
    }

    // Check for zombie state and revive if necessary
    if (bloomeeMusicPlayer != null && !bloomeeMusicPlayer!.isPlayerHealthy) {
      await bloomeeMusicPlayer!.revive();
    }
  }

  Future<BloomeeMusicPlayer> getBloomeeMusicPlayer() async {
    if (!_isInitialized || bloomeeMusicPlayer == null) {
      await _initialize();
      _isInitialized = true;
    }
    return bloomeeMusicPlayer!;
  }
}
