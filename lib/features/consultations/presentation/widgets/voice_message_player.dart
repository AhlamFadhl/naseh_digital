import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:naseh_digital/core/services/voice_player_manager.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';
import 'package:naseh_digital/features/consultations/presentation/widgets/voice_recording_bar.dart';

/// WhatsApp-style inline voice message player rendered inside `MessageBubble`.
class VoiceMessagePlayer extends StatelessWidget {
  const VoiceMessagePlayer({
    super.key,
    required this.source,
    required this.isLocal,
    required this.fromConsultant,
    this.player,
  });

  final String source;
  final bool isLocal;
  final bool fromConsultant;
  final VoicePlayerManager? player;

  static const int _barCount = 26;

  @override
  Widget build(BuildContext context) {
    final manager = player;
    if (manager == null) {
      return _buildContent(
        context,
        isActive: false,
        isPlaying: false,
        isLoading: false,
        position: Duration.zero,
        duration: Duration.zero,
        speed: 1.0,
      );
    }

    return ListenableBuilder(
      listenable: manager,
      builder: (context, _) {
        final isActive = manager.isActiveSource(source);
        return _buildContent(
          context,
          isActive: isActive,
          isPlaying: isActive && manager.isPlaying,
          isLoading: isActive && manager.isLoading,
          position: isActive ? manager.position : Duration.zero,
          duration: isActive ? manager.duration : Duration.zero,
          speed: manager.speed,
        );
      },
    );
  }

  Widget _buildContent(
    BuildContext context, {
    required bool isActive,
    required bool isPlaying,
    required bool isLoading,
    required Duration position,
    required Duration duration,
    required double speed,
  }) {
    final buttonBg = fromConsultant ? Colors.white : primaryColor;
    final buttonFg = fromConsultant ? textColor : Colors.white;
    final activeBarColor = fromConsultant ? Colors.white : primaryColor;
    final inactiveBarColor =
        fromConsultant
            ? Colors.white.withValues(alpha: 0.35)
            : grayDateColor.withValues(alpha: 0.45);
    final labelColor =
        fromConsultant ? Colors.white.withValues(alpha: 0.85) : profileTextColor;

    final progress =
        duration.inMilliseconds > 0
            ? (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0)
            : 0.0;
    final bars = _deterministicBars(source);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          key: const ValueKey('voice_bubble_play_button'),
          customBorder: const CircleBorder(),
          onTap:
              player == null
                  ? null
                  : () => player!.togglePlay(source, isLocal: isLocal),
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(color: buttonBg, shape: BoxShape.circle),
            alignment: Alignment.center,
            child:
                isLoading
                    ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: buttonFg,
                      ),
                    )
                    : Icon(
                      isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      color: buttonFg,
                      size: 24,
                    ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  void handleSeek(Offset localPos) {
                    if (!isActive ||
                        player == null ||
                        duration.inMilliseconds <= 0 ||
                        constraints.maxWidth <= 0) {
                      return;
                    }
                    final isRtl =
                        Directionality.of(context) == TextDirection.rtl;
                    final raw = (localPos.dx / constraints.maxWidth).clamp(
                      0.0,
                      1.0,
                    );
                    final fraction = isRtl ? 1.0 - raw : raw;
                    player!.seek(
                      source,
                      Duration(
                        milliseconds:
                            (duration.inMilliseconds * fraction).round(),
                      ),
                    );
                  }

                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (d) => handleSeek(d.localPosition),
                    onHorizontalDragUpdate: (d) => handleSeek(d.localPosition),
                    child: SizedBox(
                      height: 26,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          for (var i = 0; i < bars.length; i++)
                            Container(
                              width: 2.8,
                              height: 4 + bars[i] * 20,
                              decoration: BoxDecoration(
                                color:
                                    (i / bars.length) <= progress && isActive
                                        ? activeBarColor
                                        : inactiveBarColor,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isActive && (isPlaying || position > Duration.zero)
                        ? formatVoiceDuration(position)
                        : (duration > Duration.zero
                            ? formatVoiceDuration(duration)
                            : 'رسالة صوتية'),
                    style: TextStyle(
                      fontSize: 11,
                      color: labelColor,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (isActive && player != null)
                    GestureDetector(
                      onTap: player!.cycleSpeed,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: activeBarColor.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${speed == speed.roundToDouble() ? speed.toInt() : speed}x',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: activeBarColor,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<double> _deterministicBars(String seed) {
    final rng = math.Random(seed.hashCode);
    return List<double>.generate(
      _barCount,
      (_) => 0.18 + rng.nextDouble() * 0.82,
    );
  }
}
