import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shop_app/providers/auth_provider.dart';
import 'package:shop_app/providers/chat_provider.dart';
import 'package:shop_app/models/ChatMessage.dart';
import '../../../constants.dart';
import '../../../helper/date_helper.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shop_app/services/voice_recording_service.dart';
import 'components/audio_player_widget.dart';

class MessagesScreen extends StatefulWidget {
  static String routeName = "/messages";

  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final VoiceRecordingService _voiceService = VoiceRecordingService();
  bool _isRecording = false;

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (auth.token != null) {
        Provider.of<ChatProvider>(context, listen: false)
            .fetchMessages(auth.token!, args['id'])
            .then((_) => _scrollToBottom());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final int otherId = args['id'];
    final String name = args['name'];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundImage: args['profilePicture'] != null 
                ? CachedNetworkImageProvider(args['profilePicture'])
                : const AssetImage("assets/images/google-icon.png") as ImageProvider,
            ),
            const SizedBox(width: 10),
            Text(name, style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Consumer<ChatProvider>(
              builder: (context, chat, child) {
                if (chat.isLoading && chat.messages.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(20),
                  itemCount: chat.messages.length,
                  itemBuilder: (context, index) {
                    final auth = Provider.of<AuthProvider>(context, listen: false);
                    final message = chat.messages[index];
                    return MessageBubble(
                      message: message,
                      isSender: message.senderId == auth.user?.id,
                    );
                  },
                );
              },
            ),
          ),
          _buildMessageInput(otherId),
        ],
      ),
    );
  }

  Widget _buildMessageInput(int receiverId) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 4),
            blurRadius: 32,
            color: const Color(0xFF080E27).withOpacity(0.08),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            GestureDetector(
              onTap: () async {
                if (_isRecording) {
                  // Stop Recording
                  setState(() => _isRecording = false);
                  String? path = await _voiceService.stopRecording();
                  if (path != null && path.isNotEmpty) {
                    final auth = Provider.of<AuthProvider>(context, listen: false);
                    await Provider.of<ChatProvider>(context, listen: false)
                        .sendVoiceMessage(auth.token!, receiverId, path);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Voice message uploaded and sent!")),
                    );
                  }
                } else {
                  // Start Recording
                  try {
                    bool started = await _voiceService.startRecording();
                    if (started) {
                      setState(() => _isRecording = true);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Microphone permission required!")),
                      );
                    }
                  } catch (e) {
                    print("Mic Error: $e");
                  }
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.all(_isRecording ? 12 : 8),
                decoration: BoxDecoration(
                  color: _isRecording ? Colors.red.withOpacity(0.2) : Colors.transparent,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _isRecording ? Icons.stop : Icons.mic, 
                  color: _isRecording ? Colors.red : kPrimaryColor,
                  size: _isRecording ? 32 : 24,
                ),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                decoration: BoxDecoration(
                  color: kPrimaryColor.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(40),
                ),
                child: TextField(
                  controller: _messageController,
                  decoration: InputDecoration(
                    hintText: _isRecording ? "Recording..." : "Type message",
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 20),
            IconButton(
              icon: const Icon(Icons.send, color: kPrimaryColor),
              onPressed: () async {
                if (_messageController.text.isNotEmpty) {
                  final auth = Provider.of<AuthProvider>(context, listen: false);
                  final success = await Provider.of<ChatProvider>(context, listen: false)
                      .sendMessage(auth.token!, receiverId, _messageController.text);
                  if (success) {
                    _messageController.clear();
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isSender;

  const MessageBubble({
    super.key, 
    required this.message, 
    required this.isSender
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment:
          isSender ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: [
        if (!isSender) ...[
          CircleAvatar(
            radius: 12,
            backgroundImage: (Provider.of<ChatProvider>(context).conversations.firstWhere((c) => c.id == message.senderId, orElse: () => Conversation(id: 0, firstName: "", lastName: "", email: "", lastMessage: "", time: "", unreadCount: 0)).profilePicture != null)
              ? CachedNetworkImageProvider(Provider.of<ChatProvider>(context).conversations.firstWhere((c) => c.id == message.senderId).profilePicture!)
              : const AssetImage("assets/images/google-icon.png") as ImageProvider,
          ),
          const SizedBox(width: 10),
        ],
        Flexible(
          child: Column(
            crossAxisAlignment:
                isSender ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 10),
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                decoration: BoxDecoration(
                  color: kPrimaryColor.withOpacity(isSender ? 1 : 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: () {
                  final text = message.text.trim();
                  if (text.toUpperCase().startsWith("AUDIO_URL:") || 
                      text.toUpperCase().startsWith("AUDIO_FILE:")) {
                    final path = text.substring(text.indexOf(":") + 1).trim();
                    return AudioPlayerWidget(
                      filePath: path,
                      isSender: isSender,
                    );
                  }
                  return Text(
                    message.text,
                    style: TextStyle(
                      color: isSender ? Colors.white : Colors.black,
                    ),
                  );
                }(),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 4, left: 4, right: 4),
                child: Text(
                  DateHelper.formatRelativeTime(message.createdAt),
                  style: const TextStyle(fontSize: 10, color: kSecondaryColor),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
