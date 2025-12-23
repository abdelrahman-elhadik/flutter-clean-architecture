import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shop_app/providers/auth_provider.dart';
import 'package:shop_app/providers/chat_provider.dart';
import 'package:shop_app/models/ChatMessage.dart';
import '../../components/coustom_bottom_nav_bar.dart';
import '../../enums.dart';
import 'messages_screen.dart';
import '../../../constants.dart';
import '../../../size_config.dart';
import '../../../helper/date_helper.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ChatScreen extends StatefulWidget {
  static String routeName = "/chat";

  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (auth.token != null) {
        Provider.of<ChatProvider>(context, listen: false).fetchConversations(auth.token!);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text("Chats"),
        centerTitle: true,
      ),
      body: Consumer<ChatProvider>(
        builder: (context, chat, child) {
          if (chat.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (chat.error != null) {
            return Center(child: Text("Error: ${chat.error}"));
          }
          
          return Column(
            children: [
              _buildSearchField(),
              Expanded(
                child: chat.conversations.isEmpty
                    ? const Center(child: Text("No conversations yet."))
                    : ListView.builder(
                        itemCount: chat.conversations.length,
                        itemBuilder: (context, index) => ChatCard(
                          conversation: chat.conversations[index],
                          press: () {
                            Navigator.pushNamed(
                              context,
                              MessagesScreen.routeName,
                              arguments: {
                                'id': chat.conversations[index].id,
                                'name':
                                    "${chat.conversations[index].firstName} ${chat.conversations[index].lastName}",
                                'profilePicture':
                                    chat.conversations[index].profilePicture,
                              },
                            );
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: const CustomBottomNavBar(selectedMenu: MenuState.message),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: getProportionateScreenWidth(20),
        vertical: getProportionateScreenWidth(10),
      ),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: getProportionateScreenWidth(15),
        ),
        decoration: BoxDecoration(
          color: kSecondaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(15),
        ),
        child: TextField(
          onChanged: (value) {
            Provider.of<ChatProvider>(context, listen: false).setSearchQuery(value);
          },
          decoration: const InputDecoration(
            border: InputBorder.none,
            focusedBorder: InputBorder.none,
            enabledBorder: InputBorder.none,
            hintText: "Search messages...",
            prefixIcon: Icon(Icons.search),
          ),
        ),
      ),
    );
  }
}

class ChatCard extends StatelessWidget {
  const ChatCard({
    super.key,
    required this.conversation,
    required this.press,
  });

  final Conversation conversation;
  final VoidCallback press;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: press,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundImage: conversation.profilePicture != null 
                ? CachedNetworkImageProvider(conversation.profilePicture!)
                : const AssetImage("assets/images/google-icon.png") as ImageProvider,
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${conversation.firstName} ${conversation.lastName}",
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    conversation.lastMessage.startsWith("AUDIO_URL:") || conversation.lastMessage.startsWith("AUDIO_FILE:")
                        ? "Voice message 🎤"
                        : conversation.lastMessage,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: kTextColor.withOpacity(0.7),
                      fontWeight: conversation.unreadCount > 0
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  DateHelper.formatRelativeTime(conversation.time),
                  style: const TextStyle(fontSize: 12, color: kTextColor),
                ),
                const SizedBox(height: 5),
                if (conversation.unreadCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: kPrimaryColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      "${conversation.unreadCount}",
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  )
              ],
            )
          ],
        ),
      ),
    );
  }
}
