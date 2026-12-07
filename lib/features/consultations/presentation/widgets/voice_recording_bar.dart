import 'package:flutter/material.dart';
import 'package:naseh_digital/core/services/voice_player_manager.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

/// Current stage of WhatsApp-style voice recording inside `ChatInputBar`.
enum VoiceRecordPhase { idle, holding, locked, preview }

/// Formats a [Duration] as `m:ss` (e.g. `0:07`, `1:23`).
String formatVoiceDuration(Duration duration) {
  final totalSeconds = duration.inSeconds.clamp(0, 3599);
  final minutes = totalSeconds ~/ 60;
  final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}

/// WhatsApp-style recording bar for locked recording and pre-send preview.
class VoiceRecordingBar extends StatelessWidget {
  const VoiceRecordingBar({
    super.key,
    required this.phase,
    required this.elapsed,
    required this.amplitudes,
    required this.onDelete,
    required this.onSend,
    this.onStopToPreview,
    this.previewFilePath,
    this.voicePlayer,
    this.isSending = false,
  });

  final VoiceRecordPhase phase;
  final Duration elapsed;
  final List<double> amplitudes;
  final VoidCallback onDelete;
  final VoidCallback onSend;
  final VoidCallback? onStopToPreview;
  final String? previewFilePath;
  final VoicePlayerManager? voicePlayer;
  final bool isSending;

  @override
  Widget build(BuildContext context) {
    final isPreview = phase == VoiceRecordPhase.preview;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
        boxShadow: [
          BoxShadow(
            color: shadowColor.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isPreview) _buildPreviewRow() else _buildLiveWaveformRow(),
          const SizedBox(height: 10),
          _buildActionRow(isPreview: isPreview),
        ],
      ),
    );
  }

  Widget _buildLiveWaveformRow() {
    return Row(
      children: [
        const _PulsingRecordDot(),
        const SizedBox(width: 8),
        Text(
          formatVoiceDuration(elapsed),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: textColor,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: _LiveWaveform(amplitudes: amplitudes)),
      ],
    );
  }

  Widget _buildPreviewRow() {
    final path = previewFilePath ?? '';
    final player = voicePlayer;
    if (player == null || path.isEmpty) {
      return Row(
        children: [
          const Icon(Icons.mic_rounded, color: primaryColor, size: 20),
          const SizedBox(width: 8),
          Text(
            formatVoiceDuration(elapsed),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: _LiveWaveform(amplitudes: amplitudes)),
        ],
      );
    }

    return ListenableBuilder(
      listenable: player,
      builder: (_, __) {
        final isActive = player.isActiveSource(path);
        final isPlaying = isActive && player.isPlaying;
        final total =
            isActive && player.duration > Duration.zero ? player.duration : elapsed;
        final pos = isActive ? player.position : Duration.zero;
        final progress =
            total.inMilliseconds > 0
                ? (pos.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0)
                : 0.0;

        return Row(
          children: [
            InkWell(
              customBorder: const CircleBorder(),
              onTap: () => player.togglePlay(path, isLocal: true),
              child: Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: primaryColor,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StaticPreviewWaveform(
                amplitudes: amplitudes,
                progress: progress,
                onSeekFraction:
                    isActive && total.inMilliseconds > 0
                        ? (f) => player.seek(
                          path,
                          Duration(
                            milliseconds: (total.inMilliseconds * f).round(),
                          ),
                        )
                        : null,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              formatVoiceDuration(isActive && pos > Duration.zero ? pos : total),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: textColor,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildActionRow({required bool isPreview}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Tooltip(
          message: 'حذف التسجيل',
          child: InkWell(
            key: const ValueKey('voice_delete_button'),
            customBorder: const CircleBorder(),
            onTap: isSending ? null : onDelete,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: textErrorColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.delete_outline_rounded,
                color: textErrorColor,
                size: 22,
              ),
            ),
          ),
        ),
        if (!isPreview && onStopToPreview != null)
          Tooltip(
            message: 'إيقاف للمعاينة',
            child: InkWell(
              key: const ValueKey('voice_stop_preview_button'),
              customBorder: const CircleBorder(),
              onTap: isSending ? null : onStopToPreview,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: textErrorColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.stop_rounded,
                  color: textErrorColor,
                  size: 24,
                ),
              ),
            ),
          )
        else
          const Text(
            'معاينة الرسالة الصوتية',
            style: TextStyle(fontSize: 12, color: grayDateColor),
          ),
        Tooltip(
          message: 'إرسال الرسالة الصوتية',
          child: Material(
            color: primaryColor,
            shape: const CircleBorder(),
            child: InkWell(
              key: const ValueKey('voice_send_button'),
              customBorder: const CircleBorder(),
              onTap: isSending ? null : onSend,
              child: Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                child:
                    isSending
                        ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                        : const Icon(
                          Icons.send_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Compact inline bar displayed while the user holds down the mic button.
class VoiceHoldRecordingStrip extends StatelessWidget {
  const VoiceHoldRecordingStrip({
    super.key,
    required this.elapsed,
    required this.cancelProgress,
  });

  final Duration elapsed;
  final double cancelProgress;

  @override
  Widget build(BuildContext context) {
    final clamped = cancelProgress.clamp(0.0, 1.0);
    final isNearCancel = clamped > 0.7;
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color:
              isNearCancel
                  ? textErrorColor.withValues(alpha: 0.45)
                  : Colors.black.withValues(alpha: 0.05),
        ),
      ),
      child: Row(
        children: [
          const _PulsingRecordDot(),
          const SizedBox(width: 8),
          Text(
            formatVoiceDuration(elapsed),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: textColor,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const Spacer(),
          Opacity(
            opacity: (1.0 - clamped * 0.65).clamp(0.35, 1.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: isNearCancel ? textErrorColor : grayDateColor,
                ),
                Text(
                  'اسحب للإلغاء',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: isNearCancel ? textErrorColor : grayDateColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Floating lock hint shown above the mic button while holding.
class VoiceLockIndicator extends StatelessWidget {
  const VoiceLockIndicator({super.key, required this.lockProgress});

  final double lockProgress;

  @override
  Widget build(BuildContext context) {
    final clamped = lockProgress.clamp(0.0, 1.0);
    return Transform.translate(
      offset: Offset(0, -clamped * 14),
      child: Container(
        width: 40,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: shadowColor.withValues(alpha: 0.14),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              clamped > 0.7 ? Icons.lock_rounded : Icons.lock_open_rounded,
              size: 18,
              color: clamped > 0.7 ? primaryColor : darkColor,
            ),
            const SizedBox(height: 2),
            Icon(
              Icons.keyboard_arrow_up_rounded,
              size: 16,
              color: grayDateColor,
            ),
          ],
        ),
      ),
    );
  }
}

class _PulsingRecordDot extends StatefulWidget {
  const _PulsingRecordDot();

  @override
  State<_PulsingRecordDot> createState() => _PulsingRecordDotState();
}

class _PulsingRecordDotState extends State<_PulsingRecordDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.3, end: 1.0).animate(_controller),
      child: Container(
        width: 10,
        height: 10,
        decoration: const BoxDecoration(
          color: textErrorColor,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class _LiveWaveform extends StatelessWidget {
  const _LiveWaveform({required this.amplitudes});

  final List<double> amplitudes;

  static const int _barCount = 28;

  @override
  Widget build(BuildContext context) {
    final samples =
        amplitudes.length >= _barCount
            ? amplitudes.sublist(amplitudes.length - _barCount)
            : [
              ...List<double>.filled(_barCount - amplitudes.length, 0.12),
              ...amplitudes,
            ];

    return SizedBox(
      height: 28,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          for (final amp in samples)
            AnimatedContainer(
              duration: const Duration(milliseconds: 75),
              width: 3,
              height: (4 + amp.clamp(0.08, 1.0) * 22).toDouble(),
              decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: 0.75),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
        ],
      ),
    );
  }
}

class _StaticPreviewWaveform extends StatelessWidget {
  const _StaticPreviewWaveform({
    required this.amplitudes,
    required this.progress,
    this.onSeekFraction,
  });

  final List<double> amplitudes;
  final double progress;
  final ValueChanged<double>? onSeekFraction;

  static const int _barCount = 28;

  List<double> _normalizedBars() {
    if (amplitudes.isEmpty) {
      return List<double>.generate(_barCount, (i) => 0.25 + (i % 5) * 0.14);
    }
    return List<double>.generate(_barCount, (i) {
      final idx = ((i / _barCount) * amplitudes.length).floor().clamp(
        0,
        amplitudes.length - 1,
      );
      return amplitudes[idx].clamp(0.12, 1.0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final bars = _normalizedBars();
    return LayoutBuilder(
      builder: (context, constraints) {
        void handleSeek(Offset localPos) {
          if (onSeekFraction == null || constraints.maxWidth <= 0) return;
          final isRtl = Directionality.of(context) == TextDirection.rtl;
          final raw = (localPos.dx / constraints.maxWidth).clamp(0.0, 1.0);
          onSeekFraction!(isRtl ? 1.0 - raw : raw);
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) => handleSeek(d.localPosition),
          onHorizontalDragUpdate: (d) => handleSeek(d.localPosition),
          child: SizedBox(
            height: 28,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                for (var i = 0; i < bars.length; i++)
                  Container(
                    width: 3,
                    height: 4 + bars[i] * 22,
                    decoration: BoxDecoration(
                      color:
                          (i / bars.length) <= progress
                              ? primaryColor
                              : grayDateColor.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
