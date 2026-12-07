import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:naseh_digital/core/services/voice_player_manager.dart';
import 'package:naseh_digital/core/services/voice_recorder_service.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';
import 'package:naseh_digital/core/utils/attachment_utils.dart';
import 'package:naseh_digital/features/consultations/presentation/widgets/voice_recording_bar.dart';

/// WhatsApp-style bottom input bar with attachment picker, inline attachment
/// preview strip, pill text field, quick camera button, and morphing mic/send
/// action button.
class ChatInputBar extends StatefulWidget {
  const ChatInputBar({
    super.key,
    required this.controller,
    required this.onSend,
    required this.onPickCamera,
    required this.onPickGallery,
    this.onPickFile,
    this.attachments = const [],
    this.onRemoveAttachment,
    this.onVoice,
    this.onSendVoice,
    this.voiceRecorder,
    this.voicePlayer,
    this.onRecordingStarted,
    this.isSending = false,
  });

  final TextEditingController controller;
  final VoidCallback onSend;
  final VoidCallback onPickCamera;
  final VoidCallback onPickGallery;
  final VoidCallback? onPickFile;
  final List<String> attachments;
  final ValueChanged<int>? onRemoveAttachment;
  final VoidCallback? onVoice;
  final ValueChanged<String>? onSendVoice;
  final VoiceRecorderService? voiceRecorder;
  final VoicePlayerManager? voicePlayer;
  final VoidCallback? onRecordingStarted;
  final bool isSending;

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar> {
  static const double _buttonSize = 44;
  static const double _cancelThreshold = 100;
  static const double _lockThreshold = 60;

  late bool _hasText;
  VoiceRecordPhase _recordPhase = VoiceRecordPhase.idle;
  Duration _elapsed = Duration.zero;
  double _cancelProgress = 0;
  double _lockProgress = 0;
  String? _previewPath;
  final List<double> _amplitudes = <double>[];
  Timer? _recordTimer;
  StreamSubscription<double>? _amplitudeSub;
  bool _busyRecordingAction = false;

  bool get _canSend => _hasText || widget.attachments.isNotEmpty;
  bool get _supportsVoice =>
      widget.onSendVoice != null && widget.voiceRecorder != null;

  @override
  void initState() {
    super.initState();
    _hasText = widget.controller.text.trim().isNotEmpty;
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(covariant ChatInputBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onTextChanged);
      _hasText = widget.controller.text.trim().isNotEmpty;
      widget.controller.addListener(_onTextChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    _stopTimers();
    if (_recordPhase == VoiceRecordPhase.holding ||
        _recordPhase == VoiceRecordPhase.locked) {
      unawaited(widget.voiceRecorder?.cancelRecording());
    }
    if (_previewPath != null) {
      _deleteFileQuietly(_previewPath!);
    }
    super.dispose();
  }

  void _onTextChanged() {
    final hasText = widget.controller.text.trim().isNotEmpty;
    if (hasText != _hasText) {
      setState(() => _hasText = hasText);
    }
  }

  void _stopTimers() {
    _recordTimer?.cancel();
    _recordTimer = null;
    unawaited(_amplitudeSub?.cancel());
    _amplitudeSub = null;
  }

  void _deleteFileQuietly(String path) {
    try {
      final file = File(path);
      if (file.existsSync()) {
        file.deleteSync();
      }
    } catch (_) {}
  }

  void _showSnack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(text), duration: const Duration(seconds: 2)),
      );
  }

  Future<void> _startRecording({required VoiceRecordPhase targetPhase}) async {
    if (!_supportsVoice || widget.isSending || _busyRecordingAction) return;
    _busyRecordingAction = true;
    try {
      final recorder = widget.voiceRecorder!;
      final permitted = await recorder.hasPermission();
      if (!permitted) {
        _showSnack('يرجى السماح بالوصول إلى الميكروفون لتسجيل الرسائل الصوتية');
        return;
      }
      widget.onRecordingStarted?.call();
      await recorder.startRecording();
      if (!mounted) {
        await recorder.cancelRecording();
        return;
      }
      unawaited(HapticFeedback.mediumImpact());
      _amplitudes.clear();
      setState(() {
        _recordPhase = targetPhase;
        _elapsed = Duration.zero;
        _cancelProgress = 0;
        _lockProgress = 0;
        _previewPath = null;
      });
      _recordTimer = Timer.periodic(const Duration(milliseconds: 200), (_) {
        if (!mounted) return;
        setState(() {
          _elapsed += const Duration(milliseconds: 200);
        });
      });
      _amplitudeSub = recorder.amplitudeStream.listen((amp) {
        if (!mounted) return;
        setState(() {
          _amplitudes.add(amp);
          if (_amplitudes.length > 60) {
            _amplitudes.removeAt(0);
          }
        });
      });
    } catch (_) {
      _showSnack('تعذر بدء التسجيل الصوتي');
    } finally {
      _busyRecordingAction = false;
    }
  }

  Future<void> _cancelActiveRecording({String? hint}) async {
    _stopTimers();
    final preview = _previewPath;
    final wasRecording =
        _recordPhase == VoiceRecordPhase.holding ||
        _recordPhase == VoiceRecordPhase.locked;
    if (mounted) {
      setState(() {
        _recordPhase = VoiceRecordPhase.idle;
        _elapsed = Duration.zero;
        _cancelProgress = 0;
        _lockProgress = 0;
        _previewPath = null;
        _amplitudes.clear();
      });
    }
    if (wasRecording) {
      await widget.voiceRecorder?.cancelRecording();
    }
    if (preview != null) {
      if (widget.voicePlayer?.isActiveSource(preview) == true) {
        await widget.voicePlayer?.stop();
      }
      _deleteFileQuietly(preview);
    }
    unawaited(HapticFeedback.lightImpact());
    if (hint != null) _showSnack(hint);
  }

  Future<void> _stopToPreview() async {
    if (_recordPhase != VoiceRecordPhase.locked || _busyRecordingAction) return;
    _busyRecordingAction = true;
    try {
      _stopTimers();
      final path = await widget.voiceRecorder?.stopRecording();
      if (!mounted) return;
      if (path == null || path.isEmpty) {
        setState(() => _recordPhase = VoiceRecordPhase.idle);
        return;
      }
      setState(() {
        _previewPath = path;
        _recordPhase = VoiceRecordPhase.preview;
      });
    } finally {
      _busyRecordingAction = false;
    }
  }

  Future<void> _finishAndSend() async {
    if (_busyRecordingAction) return;
    _busyRecordingAction = true;
    try {
      String? path;
      if (_recordPhase == VoiceRecordPhase.preview) {
        path = _previewPath;
        if (path != null && widget.voicePlayer?.isActiveSource(path) == true) {
          await widget.voicePlayer?.stop();
        }
      } else if (_recordPhase == VoiceRecordPhase.holding ||
          _recordPhase == VoiceRecordPhase.locked) {
        _stopTimers();
        path = await widget.voiceRecorder?.stopRecording();
      }

      if (mounted) {
        setState(() {
          _recordPhase = VoiceRecordPhase.idle;
          _elapsed = Duration.zero;
          _cancelProgress = 0;
          _lockProgress = 0;
          _previewPath = null;
          _amplitudes.clear();
        });
      }

      if (path != null && path.isNotEmpty) {
        widget.onSendVoice?.call(path);
      }
    } finally {
      _busyRecordingAction = false;
    }
  }

  void _onMicLongPressMove(LongPressMoveUpdateDetails details) {
    if (_recordPhase != VoiceRecordPhase.holding) return;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final rawCancelDx =
        isRtl
            ? details.localOffsetFromOrigin.dx
            : -details.localOffsetFromOrigin.dx;
    final cancelProgress = (rawCancelDx / _cancelThreshold).clamp(0.0, 1.0);
    final lockDy = -details.localOffsetFromOrigin.dy;
    final lockProgress = (lockDy / _lockThreshold).clamp(0.0, 1.0);

    if (cancelProgress >= 1.0) {
      unawaited(_cancelActiveRecording());
      return;
    }
    if (lockProgress >= 1.0) {
      unawaited(HapticFeedback.mediumImpact());
      setState(() {
        _recordPhase = VoiceRecordPhase.locked;
        _cancelProgress = 0;
        _lockProgress = 0;
      });
      return;
    }
    setState(() {
      _cancelProgress = cancelProgress;
      _lockProgress = lockProgress;
    });
  }

  void _onMicLongPressEnd(LongPressEndDetails details) {
    if (_recordPhase != VoiceRecordPhase.holding) return;
    if (_elapsed < const Duration(milliseconds: 700)) {
      unawaited(
        _cancelActiveRecording(hint: 'اضغط مطولاً للتسجيل أو انقر للوضع الحر'),
      );
      return;
    }
    unawaited(_finishAndSend());
  }

  @override
  Widget build(BuildContext context) {
    final isLockedOrPreview =
        _recordPhase == VoiceRecordPhase.locked ||
        _recordPhase == VoiceRecordPhase.preview;
    final isHolding = _recordPhase == VoiceRecordPhase.holding;

    return Container(
      color: chatColor,
      child: SafeArea(
        top: false,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSize(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  child:
                      widget.attachments.isEmpty || isLockedOrPreview
                          ? const SizedBox.shrink()
                          : _buildAttachmentsStrip(),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                  child:
                      isLockedOrPreview
                          ? VoiceRecordingBar(
                            phase: _recordPhase,
                            elapsed: _elapsed,
                            amplitudes: _amplitudes,
                            previewFilePath: _previewPath,
                            voicePlayer: widget.voicePlayer,
                            isSending: widget.isSending,
                            onDelete: () => unawaited(_cancelActiveRecording()),
                            onStopToPreview:
                                _recordPhase == VoiceRecordPhase.locked
                                    ? () => unawaited(_stopToPreview())
                                    : null,
                            onSend: () => unawaited(_finishAndSend()),
                          )
                          : Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              if (isHolding)
                                Expanded(
                                  child: VoiceHoldRecordingStrip(
                                    elapsed: _elapsed,
                                    cancelProgress: _cancelProgress,
                                  ),
                                )
                              else ...[
                                _CircleActionButton(
                                  size: _buttonSize,
                                  icon: Icons.add_rounded,
                                  iconSize: 24,
                                  tooltip: 'إرفاق',
                                  onTap: () => _showAttachmentSheet(context),
                                ),
                                const SizedBox(width: 8),
                                Expanded(child: _buildTextPill()),
                                AnimatedSize(
                                  duration: const Duration(milliseconds: 180),
                                  curve: Curves.easeOut,
                                  child:
                                      _hasText
                                          ? const SizedBox.shrink()
                                          : Padding(
                                            padding:
                                                const EdgeInsetsDirectional.only(
                                                  start: 8,
                                                ),
                                            child: _CircleActionButton(
                                              size: _buttonSize,
                                              icon: Icons.camera_alt_outlined,
                                              iconSize: 22,
                                              tooltip: 'التقاط صورة',
                                              onTap: widget.onPickCamera,
                                            ),
                                          ),
                                ),
                              ],
                              const SizedBox(width: 8),
                              _buildPrimaryButton(context),
                            ],
                          ),
                ),
              ],
            ),
            if (isHolding)
              PositionedDirectional(
                end: 14,
                bottom: 66,
                child: VoiceLockIndicator(lockProgress: _lockProgress),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttachmentsStrip() {
    return SizedBox(
      height: 76,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 2),
        itemCount: widget.attachments.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, index) {
          final path = widget.attachments[index];
          return _AttachmentPreviewTile(
            path: path,
            onRemove:
                widget.onRemoveAttachment == null
                    ? null
                    : () => widget.onRemoveAttachment!(index),
          );
        },
      ),
    );
  }

  Widget _buildTextPill() {
    return Container(
      constraints: const BoxConstraints(minHeight: _buttonSize),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
        boxShadow: [
          BoxShadow(
            color: shadowColor.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: widget.controller,
              minLines: 1,
              maxLines: 5,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              style: const TextStyle(
                fontSize: 14,
                color: textColor,
                height: 1.35,
              ),
              decoration: const InputDecoration(
                hintText: 'اكتب رسالتك هنا ..',
                hintStyle: TextStyle(color: grayDateColor, fontSize: 13),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsetsDirectional.only(
                  start: 16,
                  end: 6,
                  top: 11,
                  bottom: 11,
                ),
              ),
            ),
          ),
          SizedBox(
            width: 40,
            height: _buttonSize,
            child: IconButton(
              onPressed: widget.onPickGallery,
              padding: EdgeInsets.zero,
              tooltip: 'المعرض',
              icon: const Icon(
                Icons.photo_outlined,
                size: 22,
                color: darkColor,
              ),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }

  Widget _buildPrimaryButton(BuildContext context) {
    final isHolding = _recordPhase == VoiceRecordPhase.holding;
    final button = Material(
      color: isHolding ? textErrorColor : primaryColor,
      shape: const CircleBorder(),
      elevation: 0,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap:
            widget.isSending
                ? null
                : () {
                  if (_canSend) {
                    widget.onSend();
                  } else if (_supportsVoice) {
                    unawaited(
                      _startRecording(targetPhase: VoiceRecordPhase.locked),
                    );
                  } else if (widget.onVoice != null) {
                    widget.onVoice!();
                  } else {
                    _showSnack('الرسائل الصوتية غير متاحة حالياً');
                  }
                },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: isHolding ? _buttonSize + 8 : _buttonSize,
          height: isHolding ? _buttonSize + 8 : _buttonSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: (isHolding ? textErrorColor : primaryColor).withValues(
                  alpha: 0.25,
                ),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            transitionBuilder:
                (child, animation) => ScaleTransition(
                  scale: animation,
                  child: FadeTransition(opacity: animation, child: child),
                ),
            child:
                widget.isSending
                    ? const SizedBox(
                      key: ValueKey('sending'),
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                    : _canSend
                    ? const Icon(
                      Icons.send_rounded,
                      key: ValueKey('send'),
                      color: Colors.white,
                      size: 20,
                    )
                    : const Icon(
                      Icons.mic_rounded,
                      key: ValueKey('mic'),
                      color: Colors.white,
                      size: 22,
                    ),
          ),
        ),
      ),
    );

    if (_canSend || !_supportsVoice || widget.isSending) {
      return button;
    }

    return GestureDetector(
      onLongPressStart:
          (_) => unawaited(
            _startRecording(targetPhase: VoiceRecordPhase.holding),
          ),
      onLongPressMoveUpdate: _onMicLongPressMove,
      onLongPressEnd: _onMicLongPressEnd,
      onLongPressCancel: () {
        if (_recordPhase == VoiceRecordPhase.holding) {
          unawaited(_cancelActiveRecording());
        }
      },
      child: button,
    );
  }

  void _showAttachmentSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (sheetContext) => SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _AttachmentOption(
                    icon: Icons.camera_alt_rounded,
                    label: 'التقاط صورة',
                    color: primaryColor,
                    onTap: () {
                      Navigator.pop(sheetContext);
                      widget.onPickCamera();
                    },
                  ),
                  _AttachmentOption(
                    icon: Icons.photo_library_rounded,
                    label: 'المعرض',
                    color: secondColor,
                    onTap: () {
                      Navigator.pop(sheetContext);
                      widget.onPickGallery();
                    },
                  ),
                  if (widget.onPickFile != null)
                    _AttachmentOption(
                      icon: Icons.insert_drive_file_rounded,
                      label: 'ملف',
                      color: doneColor,
                      onTap: () {
                        Navigator.pop(sheetContext);
                        widget.onPickFile!();
                      },
                    ),
                ],
              ),
            ),
          ),
    );
  }
}

class _CircleActionButton extends StatelessWidget {
  const _CircleActionButton({
    required this.size,
    required this.icon,
    required this.iconSize,
    required this.onTap,
    this.tooltip,
  });

  final double size;
  final IconData icon;
  final double iconSize;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final button = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
        boxShadow: [
          BoxShadow(
            color: shadowColor.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Center(child: Icon(icon, size: iconSize, color: darkColor)),
        ),
      ),
    );

    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}

class _AttachmentPreviewTile extends StatelessWidget {
  const _AttachmentPreviewTile({
    required this.path,
    required this.onRemove,
  });

  final String path;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final isImage = isImageFilePath(path);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        isImage ? _buildImageCard() : _buildFileCard(),
        if (onRemove != null)
          PositionedDirectional(
            top: -4,
            end: -4,
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: darkColor.withValues(alpha: 0.85),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.close_rounded,
                  size: 13,
                  color: Colors.white,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildImageCard() {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.file(
        File(path),
        fit: BoxFit.cover,
        errorBuilder:
            (_, __, ___) => const Center(
              child: Icon(
                Icons.image_outlined,
                color: grayDateColor,
                size: 26,
              ),
            ),
      ),
    );
  }

  Widget _buildFileCard() {
    final name = attachmentFileName(path);
    final ext = attachmentExtension(path);
    final (icon, color) = _fileVisuals(ext);
    return Container(
      height: 64,
      constraints: const BoxConstraints(minWidth: 120, maxWidth: 190),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
                if (ext.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    ext,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      color: grayDateColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  (IconData, Color) _fileVisuals(String ext) {
    return switch (ext) {
      'PDF' => (Icons.picture_as_pdf_rounded, textErrorColor),
      'DOC' || 'DOCX' => (Icons.description_rounded, doneColor),
      'PPT' || 'PPTX' => (Icons.slideshow_rounded, secondColor),
      'TXT' => (Icons.article_rounded, primaryColor),
      _ => (Icons.insert_drive_file_rounded, primaryColor),
    };
  }
}

class _AttachmentOption extends StatelessWidget {
  const _AttachmentOption({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
