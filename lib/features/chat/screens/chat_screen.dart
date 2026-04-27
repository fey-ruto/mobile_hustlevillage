import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/message_model.dart';
import '../../../services/cloudinary_service.dart';
import '../../../services/firestore_service.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.conversationId,
    this.sellerId   = '',
    this.sellerName = '',
  });

  final String conversationId;
  final String sellerId;
  final String sellerName;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {

  final _messageController = TextEditingController();
  final _scrollController  = ScrollController();
  final _firestoreService  = FirestoreService();

  final String _uid      = FirebaseAuth.instance.currentUser?.uid ?? '';
  final String _userName =
      FirebaseAuth.instance.currentUser?.displayName ?? 'User';

  bool _isSending        = false;
  bool _isSendingImage   = false;
  bool _isRecording      = false;
  bool _isSendingAudio   = false;

  final AudioRecorder _recorder = AudioRecorder();

  // True when this chat was opened from a service detail page (we know the seller)
  bool get _hasSellerContext =>
      widget.sellerId.isNotEmpty && widget.sellerName.isNotEmpty;

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    final hasPermission = await _recorder.hasPermission();
    if (!hasPermission) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
            'Microphone permission is required to send voice messages.',
          ),
          backgroundColor: AppColors.error,
        ));
      }
      return;
    }
    final dir  = await getTemporaryDirectory();
    final path = '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
    await _recorder.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: path);
    if (mounted) setState(() => _isRecording = true);
  }

  Future<void> _stopAndSendVoice() async {
    final path = await _recorder.stop();
    if (mounted) setState(() => _isRecording = false);
    if (path == null || !mounted) return;
    setState(() => _isSendingAudio = true);
    try {
      final url = await CloudinaryService().uploadAudio(
        File(path),
        folder: 'conversations',
      );
      final message = MessageModel(
        id:             '',
        conversationId: widget.conversationId,
        senderId:       _uid,
        senderName:     _userName,
        text:           url,
        type:           'audio',
        read:           false,
      );
      await _firestoreService.sendMessage(message);
      await _ensureConversation('[Voice message]');
      _scrollToBottom();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content:         Text('Failed to send voice message: $e'),
          backgroundColor: AppColors.error,
        ));
      }
    } finally {
      if (mounted) setState(() => _isSendingAudio = false);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve:    Curves.easeOut,
        );
      }
    });
  }

  // Ensure the conversation document exists with a participants array so the
  // inbox query (.where('participants', arrayContains: uid)) can find it.
  Future<void> _ensureConversation(String lastMessage) async {
    if (_hasSellerContext) {
      await _firestoreService.createOrUpdateConversation(
        buyerId:     _uid,
        buyerName:   _userName,
        sellerId:    widget.sellerId,
        sellerName:  widget.sellerName,
        lastMessage: lastMessage,
      );
    } else {
      // Chat opened from inbox — conversation already exists, just update
      await FirebaseFirestore.instance
          .collection('conversations')
          .doc(widget.conversationId)
          .set({
        'lastMessage':   lastMessage,
        'lastMessageAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _isSending) return;

    setState(() => _isSending = true);
    _messageController.clear();

    try {
      final message = MessageModel(
        id:             '',
        conversationId: widget.conversationId,
        senderId:       _uid,
        senderName:     _userName,
        text:           text,
        type:           'text',
        read:           false,
      );

      await _firestoreService.sendMessage(message);
      await _ensureConversation(text);
      _scrollToBottom();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content:         Text('Failed to send: $e'),
          backgroundColor: AppColors.error,
        ));
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  Future<void> _pickAndSendImage() async {
    if (_isSendingImage) return;

    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source:       ImageSource.gallery,
      imageQuality: 70,
      maxWidth:     1200,
    );
    if (picked == null || !mounted) return;

    setState(() => _isSendingImage = true);
    try {
      final url = await CloudinaryService().uploadImage(
        File(picked.path),
        folder: 'conversations',
      );

      final message = MessageModel(
        id:             '',
        conversationId: widget.conversationId,
        senderId:       _uid,
        senderName:     _userName,
        text:           url,
        type:           'image',
        read:           false,
      );

      await _firestoreService.sendMessage(message);
      await _ensureConversation('[Image]');
      _scrollToBottom();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content:         Text('Failed to send image: $e'),
          backgroundColor: AppColors.error,
        ));
      }
    } finally {
      if (mounted) setState(() => _isSendingImage = false);
    }
  }

  String _formatTime(DateTime? dt) {
    final t = dt ?? DateTime.now();
    return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [

            // ── Header ───────────────────────────────────────────────────────
            Container(
              color:   AppColors.green,
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.screenPadding,
                  vertical:   AppSizes.md),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: const Icon(Icons.arrow_back_ios_new_rounded,
                        color: Colors.white70, size: AppSizes.iconMd),
                  ),
                  const SizedBox(width: AppSizes.md),
                  Container(
                    width: 38, height: 38,
                    decoration: const BoxDecoration(
                        color: AppColors.orange, shape: BoxShape.circle),
                    child: Center(
                      child: Text(
                        widget.sellerName.isNotEmpty
                            ? widget.sellerName[0].toUpperCase()
                            : 'U',
                        style: const TextStyle(
                            fontSize:   14,
                            fontWeight: FontWeight.w800,
                            color:      Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSizes.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.sellerName.isNotEmpty
                              ? widget.sellerName
                              : 'Conversation',
                          style: const TextStyle(
                              fontSize:   AppSizes.fontBase,
                              fontWeight: FontWeight.w800,
                              color:      Colors.white),
                        ),
                        const Text(AppStrings.online,
                            style: TextStyle(
                                fontSize: AppSizes.fontXs,
                                color:    Colors.white60)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Live messages ─────────────────────────────────────────────────
            Expanded(
              child: StreamBuilder<List<MessageModel>>(
                stream: _firestoreService
                    .streamMessages(widget.conversationId),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: AppColors.orange),
                    );
                  }

                  final messages = snapshot.data ?? [];
                  if (messages.isNotEmpty) _scrollToBottom();

                  if (messages.isEmpty) {
                    return const Center(
                      child: Text('No messages yet. Say hello! 👋',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color:    AppColors.textMuted,
                              fontSize: AppSizes.fontBase)),
                    );
                  }

                  return ListView.builder(
                    controller:  _scrollController,
                    physics:     const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.screenPadding,
                        vertical:   AppSizes.md),
                    itemCount:   messages.length,
                    itemBuilder: (context, i) {
                      final msg  = messages[i];
                      final isMe = msg.senderId == _uid;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSizes.sm),
                        child: _MessageBubble(
                          msg:  msg,
                          isMe: isMe,
                          time: _formatTime(msg.createdAt),
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            // ── Input bar ─────────────────────────────────────────────────────
            Container(
              color:   AppColors.backgroundCard,
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.screenPadding,
                  vertical:   AppSizes.sm),
              child: Row(
                children: [
                  // Attachment button
                  GestureDetector(
                    onTap: _pickAndSendImage,
                    child: Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        color:        AppColors.background,
                        shape:        BoxShape.circle,
                        border: Border.all(
                            color: AppColors.border, width: 1.5),
                      ),
                      child: _isSendingImage
                          ? const Padding(
                              padding: EdgeInsets.all(10),
                              child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color:       AppColors.orange),
                            )
                          : const Icon(Icons.attach_file_rounded,
                              color: AppColors.textMuted, size: 20),
                    ),
                  ),
                  const SizedBox(width: AppSizes.sm),
                  Expanded(
                    child: TextField(
                      controller:      _messageController,
                      maxLines:        null,
                      textInputAction: TextInputAction.send,
                      onSubmitted:     (_) => _sendMessage(),
                      style: const TextStyle(
                          fontSize: AppSizes.fontBase,
                          color:    AppColors.textBody),
                      decoration: InputDecoration(
                        hintText:  AppStrings.typeMessage,
                        filled:    true,
                        fillColor: AppColors.background,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.md,
                            vertical:   AppSizes.sm),
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppSizes.radiusFull),
                          borderSide: const BorderSide(
                              color: AppColors.border, width: 1.5),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppSizes.radiusFull),
                          borderSide: const BorderSide(
                              color: AppColors.border, width: 1.5),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppSizes.radiusFull),
                          borderSide: const BorderSide(
                              color: AppColors.orange, width: 1.5),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSizes.sm),
                  // Mic button — hold to record
                  GestureDetector(
                    behavior:         HitTestBehavior.opaque,
                    onLongPressStart: (_) => _startRecording(),
                    onLongPressEnd:   (_) => _stopAndSendVoice(),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('Hold to record a voice message'),
                        duration: Duration(seconds: 2),
                      ));
                    },
                    child: Container(
                      width: 42, height: 42,
                      decoration: BoxDecoration(
                        color: _isRecording ? AppColors.error : AppColors.green,
                        shape: BoxShape.circle,
                      ),
                      child: _isSendingAudio
                          ? const Padding(
                              padding: EdgeInsets.all(10),
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : Icon(
                              _isRecording
                                  ? Icons.stop_rounded
                                  : Icons.mic_rounded,
                              color: Colors.white,
                              size:  AppSizes.iconSm,
                            ),
                    ),
                  ),
                  const SizedBox(width: AppSizes.xs),
                  // Send button
                  GestureDetector(
                    onTap: _sendMessage,
                    child: Container(
                      width: 42, height: 42,
                      decoration: const BoxDecoration(
                          color: AppColors.orange, shape: BoxShape.circle),
                      child: _isSending
                          ? const Padding(
                              padding: EdgeInsets.all(10),
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.send_rounded,
                              color: Colors.white,
                              size:  AppSizes.iconSm),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Message Bubble ────────────────────────────────────────────────────────────

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.msg,
    required this.isMe,
    required this.time,
  });

  final MessageModel msg;
  final bool         isMe;
  final String       time;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75),
        padding: msg.isImage
            ? const EdgeInsets.all(4)
            : const EdgeInsets.symmetric(
                horizontal: AppSizes.md, vertical: AppSizes.sm + 2),
        decoration: BoxDecoration(
          color: isMe ? AppColors.orange : AppColors.backgroundCard,
          borderRadius: BorderRadius.only(
            topLeft:     const Radius.circular(AppSizes.radiusLg),
            topRight:    const Radius.circular(AppSizes.radiusLg),
            bottomLeft:  Radius.circular(isMe ? AppSizes.radiusLg : 3),
            bottomRight: Radius.circular(isMe ? 3 : AppSizes.radiusLg),
          ),
          border: isMe
              ? null
              : Border.all(color: AppColors.border, width: .5),
          boxShadow: [
            BoxShadow(
                color:      Colors.black.withValues(alpha: 0.04),
                blurRadius: 4,
                offset:     const Offset(0, 1)),
          ],
        ),
        child: msg.isImage
            ? _ImageContent(url: msg.text, isMe: isMe, time: time)
            : msg.type == 'audio'
                ? _AudioContent(url: msg.text, isMe: isMe, time: time)
                : _TextContent(text: msg.text, isMe: isMe, time: time),
      ),
    );
  }
}

class _TextContent extends StatelessWidget {
  const _TextContent({
    required this.text,
    required this.isMe,
    required this.time,
  });

  final String text;
  final bool   isMe;
  final String time;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(text,
            style: TextStyle(
                fontSize: AppSizes.fontBase,
                color:    isMe ? Colors.white : AppColors.textBody,
                height:   1.5)),
        const SizedBox(height: 3),
        Text(time,
            style: TextStyle(
                fontSize: AppSizes.fontXs,
                color: isMe ? Colors.white60 : AppColors.textMuted)),
      ],
    );
  }
}

class _ImageContent extends StatelessWidget {
  const _ImageContent({
    required this.url,
    required this.isMe,
    required this.time,
  });

  final String url;
  final bool   isMe;
  final String time;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd - 2),
          child: CachedNetworkImage(
            imageUrl:   url,
            width:      220,
            height:     180,
            fit:        BoxFit.cover,
            placeholder: (_, __) => const SizedBox(
              width: 220, height: 180,
              child: Center(
                child: CircularProgressIndicator(
                    color: AppColors.orange, strokeWidth: 2),
              ),
            ),
            errorWidget: (_, __, ___) => const SizedBox(
              width: 220, height: 60,
              child: Center(
                child: Icon(Icons.broken_image_outlined,
                    color: AppColors.textMuted),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(time,
              style: TextStyle(
                  fontSize: AppSizes.fontXs,
                  color: isMe ? Colors.white60 : AppColors.textMuted)),
        ),
      ],
    );
  }
}

// ── Audio Bubble ──────────────────────────────────────────────────────────────

class _AudioContent extends StatefulWidget {
  const _AudioContent({
    required this.url,
    required this.isMe,
    required this.time,
  });
  final String url;
  final bool   isMe;
  final String time;

  @override
  State<_AudioContent> createState() => _AudioContentState();
}

class _AudioContentState extends State<_AudioContent> {
  final AudioPlayer _player = AudioPlayer();
  bool _playing = false;

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_playing) {
      await _player.stop();
      setState(() => _playing = false);
    } else {
      await _player.play(UrlSource(widget.url));
      setState(() => _playing = true);
      _player.onPlayerComplete.listen((_) {
        if (mounted) setState(() => _playing = false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: _toggle,
          child: Container(
            width:  36,
            height: 36,
            decoration: BoxDecoration(
              color:  widget.isMe ? Colors.white24 : AppColors.greenLight,
              shape:  BoxShape.circle,
            ),
            child: Icon(
              _playing ? Icons.stop_rounded : Icons.play_arrow_rounded,
              color: widget.isMe ? Colors.white : AppColors.green,
              size:  20,
            ),
          ),
        ),
        const SizedBox(width: AppSizes.sm),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.graphic_eq_rounded, size: 20,
                color: Colors.white54),
            Text(
              widget.time,
              style: TextStyle(
                fontSize: AppSizes.fontXs,
                color: widget.isMe ? Colors.white60 : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
