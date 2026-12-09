import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/core/di/injection_container.dart';
import 'package:naseh_digital/core/services/media_picker_service.dart';
import 'package:naseh_digital/core/services/voice_player_manager.dart';
import 'package:naseh_digital/core/services/voice_recorder_service.dart';
import 'package:naseh_digital/core/utils/toast_service.dart';
import 'package:naseh_digital/features/consultations/domain/entities/consultation.dart';
import 'package:naseh_digital/features/consultations/presentation/cubits/chat_details_cubit.dart';
import 'package:naseh_digital/features/consultations/presentation/cubits/chat_details_state.dart';
import 'package:naseh_digital/features/consultations/presentation/widgets/chat_app_bar.dart';
import 'package:naseh_digital/features/consultations/presentation/widgets/chat_input_bar.dart';
import 'package:naseh_digital/features/consultations/presentation/widgets/message_bubble.dart';
import 'package:naseh_digital/features/consultations/presentation/widgets/rating_dialog.dart';

class ChatDetailsPage extends StatelessWidget {
  const ChatDetailsPage({super.key, required this.consultation});

  final Consultation consultation;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ChatDetailsCubit>(param1: consultation)..start(),
      child: const _ChatDetailsView(),
    );
  }
}

class _ChatDetailsView extends StatefulWidget {
  const _ChatDetailsView();

  @override
  State<_ChatDetailsView> createState() => _ChatDetailsViewState();
}

class _ChatDetailsViewState extends State<_ChatDetailsView> {
  final _scrollController = ScrollController();
  final _messageController = TextEditingController();
  late final VoiceRecorderService _voiceRecorder = sl<VoiceRecorderService>();
  final _voicePlayer = VoicePlayerManager();
  bool _ratingPostponed = false;
  bool _ratingDialogOpen = false;

  @override
  void dispose() {
    _scrollController.dispose();
    _messageController.dispose();
    unawaited(_voiceRecorder.dispose());
    _voicePlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ChatDetailsCubit, ChatDetailsState>(
      listenWhen: _shouldListen,
      listener: _onStateChanged,
      builder:
          (context, state) => Scaffold(
            appBar: buildChatAppBar(
              consultation: state.consultation,
              onFavorite: context.read<ChatDetailsCubit>().toggleFavorite,
              onRate: () => _showRatingDialog(context),
              onBack: context.pop,
            ),
            body: _buildBody(context, state),
          ),
    );
  }

  bool _shouldListen(ChatDetailsState previous, ChatDetailsState current) {
    final becameLoaded =
        previous.loadStatus != current.loadStatus &&
        current.loadStatus == ChatLoadStatus.loaded;
    final addedReply = current.replies.length > previous.replies.length;
    return becameLoaded || addedReply || previous.notice != current.notice;
  }

  void _onStateChanged(BuildContext context, ChatDetailsState state) {
    final notice = state.notice;
    if (notice != null) return _handleNotice(notice);
    _scrollToBottomAfterBuild();
    if (_shouldAskForRating(state)) _showRatingDialog(context);
  }

  void _handleNotice(ChatNotice notice) {
    final toast = sl<ToastService>();
    if (notice.kind == ChatNoticeKind.error) {
      toast.showMessage(notice.message);
      return;
    }
    toast.showMessage('شكراً لتقييمك ');
    if (_ratingDialogOpen) Navigator.of(context).pop();
  }

  bool _shouldAskForRating(ChatDetailsState state) {
    return state.hasConversation &&
        !state.consultation.isReviewed &&
        !_ratingPostponed &&
        !_ratingDialogOpen;
  }

  void _scrollToBottomAfterBuild() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _showRatingDialog(BuildContext context) async {
    final cubit = context.read<ChatDetailsCubit>();
    _ratingDialogOpen = true;
    final postponed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder:
          (_) => BlocProvider.value(
            value: cubit,
            child: RatingDialog(
              initialRating: cubit.state.consultation.rating ?? 0,
            ),
          ),
    );
    _ratingDialogOpen = false;
    if (postponed == true) _ratingPostponed = true;
  }

  Widget _buildBody(BuildContext context, ChatDetailsState state) {
    final cubit = context.read<ChatDetailsCubit>();
    return Column(
      children: [
        Expanded(child: _messages(state)),
        /* if (state.loadStatus == ChatLoadStatus.loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Center(child: CircularProgressIndicator()),
          ),*/
        if (state.canReply)
          _inputBar(cubit, state)
        else
          const SizedBox(height: 20),
      ],
    );
  }

  Widget _messages(ChatDetailsState state) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ListView.separated(
        controller: _scrollController,
        itemBuilder:
            (_, index) => MessageBubble(
              reply: state.replies[index],
              voicePlayer: _voicePlayer,
            ),
        separatorBuilder: (_, __) => const SizedBox(height: 20),
        itemCount: state.replies.length,
      ),
    );
  }

  Widget _inputBar(ChatDetailsCubit cubit, ChatDetailsState state) {
    return ChatInputBar(
      controller: _messageController,
      isSending: state.isSending,
      attachments: state.attachments,
      onSend: () => _send(cubit),
      onSendVoice: cubit.sendVoiceReply,
      voiceRecorder: _voiceRecorder,
      voicePlayer: _voicePlayer,
      onRecordingStarted: () => unawaited(_voicePlayer.stop()),
      onPickCamera: () => cubit.addAttachment(MediaSource.camera),
      onPickGallery: () => cubit.addAttachment(MediaSource.gallery),
      onPickFile: cubit.addFileAttachment,
      onRemoveAttachment: cubit.removeAttachment,
    );
  }

  Future<void> _send(ChatDetailsCubit cubit) async {
    final sent = await cubit.sendReply(_messageController.text);
    if (sent) _messageController.clear();
  }
}
