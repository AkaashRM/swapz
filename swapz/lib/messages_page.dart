import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'chat_service.dart';

const _chatPurple = Color(0xFF5B0EA6);
const _chatDeepPurple = Color(0xFF4F0099);
const _chatOrange = Color(0xFFFF8A00);
const _chatLime = Color(0xFFB5E01F);
const _chatDark = Color(0xFF16121F);
const _chatGrey = Color(0xFF6B6B7B);
const _chatBackground = Color(0xFFF8F6FB);

class _SampleConversation {
  const _SampleConversation({
    required this.name,
    required this.initials,
    required this.listingTitle,
    required this.listingPrice,
    required this.preview,
    required this.firstMessage,
    required this.reply,
    required this.followUp,
    required this.time,
    required this.unreadCount,
    required this.avatarColor,
    this.isOnline = false,
  });

  final String name;
  final String initials;
  final String listingTitle;
  final String listingPrice;
  final String preview;
  final String firstMessage;
  final String reply;
  final String followUp;
  final String time;
  final int unreadCount;
  final Color avatarColor;
  final bool isOnline;
}

const _sampleConversations = [
  _SampleConversation(
    name: 'Aarav Sharma',
    initials: 'AS',
    listingTitle: 'Wireless headphones',
    listingPrice: '₹1,200',
    preview: 'Is this still available?',
    firstMessage: 'Hi! Is this still available?',
    reply: 'Yes, it is. I can share more details.',
    followUp: 'Great, can I pick it up this evening?',
    time: '10:42 AM',
    unreadCount: 2,
    avatarColor: _chatPurple,
    isOnline: true,
  ),
  _SampleConversation(
    name: 'Meera Iyer',
    initials: 'MI',
    listingTitle: 'Study table in good condition',
    listingPrice: '₹2,500',
    preview: 'I can pick it up tomorrow.',
    firstMessage: 'Could you share the table dimensions?',
    reply: 'It is 120 cm wide and has two drawers.',
    followUp: 'Perfect, I can pick it up tomorrow.',
    time: '9:18 AM',
    unreadCount: 1,
    avatarColor: _chatOrange,
    isOnline: true,
  ),
  _SampleConversation(
    name: 'Rohan Mehta',
    initials: 'RM',
    listingTitle: 'Mountain bike',
    listingPrice: '₹6,000',
    preview: 'Is the price negotiable?',
    firstMessage: 'I am interested in the mountain bike.',
    reply: 'It is in great condition and ready to ride.',
    followUp: 'Would you consider ₹5,500?',
    time: 'Yesterday',
    unreadCount: 0,
    avatarColor: _chatDeepPurple,
  ),
  _SampleConversation(
    name: 'Neha Kapoor',
    initials: 'NK',
    listingTitle: 'Ceramic table lamp',
    listingPrice: '₹850',
    preview: 'Thanks, I will check the details.',
    firstMessage: 'Does the lamp include the shade?',
    reply: 'Yes, the shade is included.',
    followUp: 'Thanks, I will check the details.',
    time: 'Yesterday',
    unreadCount: 0,
    avatarColor: Color(0xFF6D63B5),
  ),
  _SampleConversation(
    name: 'Kabir Shah',
    initials: 'KS',
    listingTitle: 'Classic novel collection',
    listingPrice: '₹500',
    preview: 'Can you share a few more photos?',
    firstMessage: 'Are all the books in good condition?',
    reply: 'Yes, they are all well kept.',
    followUp: 'Could you share a few more photos?',
    time: 'Mon',
    unreadCount: 0,
    avatarColor: Color(0xFF7A6B8C),
  ),
];

class MessagesPage extends StatelessWidget {
  const MessagesPage({super.key, this.onSignIn});

  final VoidCallback? onSignIn;

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      backgroundColor: user == null ? null : _chatBackground,
      appBar: user == null ? AppBar(title: const Text('Messages')) : null,
      body: user == null
          ? _SignInPrompt(onSignIn: onSignIn)
          : SafeArea(child: _ConversationList(user: user)),
    );
  }
}

class _SignInPrompt extends StatelessWidget {
  const _SignInPrompt({required this.onSignIn});

  final VoidCallback? onSignIn;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: Image.asset(
                'assets/messages_prompt_plane.png',
                width: 112,
                height: 112,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Sign in to view your messages',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: _chatDark,
              ),
            ),
            if (onSignIn != null) ...[
              const SizedBox(height: 16),
              FilledButton(onPressed: onSignIn, child: const Text('Sign in')),
            ],
          ],
        ),
      ),
    );
  }
}

class _ConversationList extends StatelessWidget {
  const _ConversationList({required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _InboxHeader(
          onBack: () {
            Navigator.of(context).maybePop();
          },
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search conversations',
              prefixIcon: const Icon(Icons.search, color: _chatPurple),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(color: Color(0xFFE6E0ED)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(color: _chatPurple, width: 1.5),
              ),
            ),
          ),
        ),
        const _ActiveNowStrip(),
        const Padding(
          padding: EdgeInsets.fromLTRB(18, 8, 18, 10),
          child: Row(
            children: [
              Text(
                'Recent conversations',
                style: TextStyle(
                  color: _chatDark,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Spacer(),
              Text(
                'All',
                style: TextStyle(
                  color: _chatPurple,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: ChatService.conversationsFor(user.uid),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Column(
                  children: [
                    Container(
                      margin: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF3E4),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.cloud_off_outlined,
                            color: _chatOrange,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Live messages are unavailable. Showing preview conversations.',
                              style: TextStyle(color: _chatDark, fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(child: _placeholderList(context)),
                  ],
                );
              }

              final conversations = snapshot.data?.docs.toList() ?? [];
              conversations.sort((a, b) {
                final aTime = a.data()['lastMessageAt'];
                final bTime = b.data()['lastMessageAt'];
                final aMillis = aTime is Timestamp
                    ? aTime.millisecondsSinceEpoch
                    : 0;
                final bMillis = bTime is Timestamp
                    ? bTime.millisecondsSinceEpoch
                    : 0;
                return bMillis.compareTo(aMillis);
              });

              if (conversations.isEmpty) {
                return _placeholderList(context);
              }

              return _realConversationList(context, conversations);
            },
          ),
        ),
      ],
    );
  }

  Widget _placeholderList(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 18),
      itemCount: _sampleConversations.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final chat = _sampleConversations[index];
        return _InboxRow(
          name: chat.name,
          initials: chat.initials,
          avatarColor: chat.avatarColor,
          isOnline: chat.isOnline,
          preview: chat.preview,
          time: chat.time,
          unreadCount: chat.unreadCount,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => _PlaceholderChatPage(conversation: chat),
            ),
          ),
        );
      },
    );
  }

  Widget _realConversationList(
    BuildContext context,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> conversations,
  ) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 18),
      itemCount: conversations.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final document = conversations[index];
        final data = document.data();
        final conversation = ChatConversation(
          reference: document.reference,
          data: data,
        );
        final peerName = _peerName(data, user.uid);
        final listingTitle = (data['listingTitle'] ?? 'Listing').toString();
        final lastMessage = (data['lastMessage'] ?? '').toString();

        return _InboxRow(
          name: peerName,
          initials: _initials(peerName),
          avatarColor: _avatarColorFor(peerName),
          preview: lastMessage.isEmpty ? listingTitle : lastMessage,
          time: _timeLabel(data['lastMessageAt']),
          unreadCount: 0,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ChatPage(conversation: conversation),
            ),
          ),
        );
      },
    );
  }
}

class _InboxHeader extends StatelessWidget {
  const _InboxHeader({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 4, 18, 18),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_chatPurple, _chatDeepPurple],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back, color: Colors.white),
              ),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Messages',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Your conversations',
                      style: TextStyle(color: Color(0xFFDCD0EE)),
                    ),
                  ],
                ),
              ),
              Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  color: _chatOrange,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.edit_outlined, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Row(
            children: [
              SizedBox(
                width: 8,
                height: 8,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: _chatLime,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              SizedBox(width: 8),
              Text(
                'Buy  •  Sell  •  Connect',
                style: TextStyle(color: Color(0xFFE9E2F2), fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActiveNowStrip extends StatelessWidget {
  const _ActiveNowStrip();

  @override
  Widget build(BuildContext context) {
    final activeChats = _sampleConversations
        .where((conversation) => conversation.isOnline)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(18, 8, 18, 10),
          child: Text(
            'Active now',
            style: TextStyle(
              color: _chatDark,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        SizedBox(
          height: 78,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            scrollDirection: Axis.horizontal,
            itemCount: activeChats.length,
            separatorBuilder: (context, index) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              final chat = activeChats[index];
              return SizedBox(
                width: 52,
                child: Column(
                  children: [
                    _ChatAvatar(
                      initials: chat.initials,
                      color: chat.avatarColor,
                      online: true,
                      radius: 22,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      chat.name.split(' ').first,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11, color: _chatDark),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ChatAvatar extends StatelessWidget {
  const _ChatAvatar({
    required this.initials,
    required this.color,
    required this.radius,
    this.online = false,
  });

  final String initials;
  final Color color;
  final double radius;
  final bool online;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: radius * 2,
      height: radius * 2,
      child: Stack(
        children: [
          CircleAvatar(
            radius: radius,
            backgroundColor: color,
            child: Text(
              initials,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (online)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 13,
                height: 13,
                decoration: BoxDecoration(
                  color: _chatLime,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _InboxRow extends StatelessWidget {
  const _InboxRow({
    required this.name,
    required this.initials,
    required this.avatarColor,
    required this.preview,
    required this.time,
    required this.unreadCount,
    required this.onTap,
    this.isOnline = false,
  });

  final String name;
  final String initials;
  final Color avatarColor;
  final String preview;
  final String time;
  final int unreadCount;
  final VoidCallback onTap;
  final bool isOnline;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFEDE9F2)),
          ),
          child: Row(
            children: [
              _ChatAvatar(
                initials: initials,
                color: avatarColor,
                online: isOnline,
                radius: 25,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _chatDark,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        Text(
                          time,
                          style: const TextStyle(
                            fontSize: 11,
                            color: _chatGrey,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      preview,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: _chatGrey),
                    ),
                  ],
                ),
              ),
              if (unreadCount > 0) ...[
                const SizedBox(width: 8),
                Container(
                  constraints: const BoxConstraints(minWidth: 22),
                  height: 22,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: const BoxDecoration(
                    color: _chatOrange,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$unreadCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PlaceholderChatPage extends StatelessWidget {
  const _PlaceholderChatPage({required this.conversation});

  final _SampleConversation conversation;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _chatBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _chatDark,
        titleSpacing: 0,
        title: Row(
          children: [
            _ChatAvatar(
              initials: conversation.initials,
              color: conversation.avatarColor,
              online: conversation.isOnline,
              radius: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    conversation.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Text(
                    'Preview conversation',
                    style: TextStyle(fontSize: 11, color: _chatGrey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(14, 10, 14, 4),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFEDE9F2)),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2EAFB),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.shopping_bag_outlined,
                    color: _chatPurple,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        conversation.listingTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _chatDark,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        conversation.listingPrice,
                        style: const TextStyle(
                          color: _chatOrange,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: _chatGrey),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'SAMPLE CHAT',
              style: TextStyle(
                color: _chatPurple,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.1,
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              children: [
                _PlaceholderMessageBubble(
                  text: conversation.firstMessage,
                  time: '10:40 AM',
                ),
                _PlaceholderMessageBubble(
                  text: conversation.reply,
                  time: '10:41 AM',
                  sent: true,
                ),
                _PlaceholderMessageBubble(
                  text: conversation.followUp,
                  time: conversation.time,
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              color: Colors.white,
              child: Row(
                children: [
                  const Icon(Icons.add_circle_outline, color: _chatPurple),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      enabled: false,
                      decoration: InputDecoration(
                        hintText: 'Preview only',
                        filled: true,
                        fillColor: _chatBackground,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const CircleAvatar(
                    backgroundColor: _chatOrange,
                    child: Icon(Icons.send_rounded, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlaceholderMessageBubble extends StatelessWidget {
  const _PlaceholderMessageBubble({
    required this.text,
    required this.time,
    this.sent = false,
  });

  final String text;
  final String time;
  final bool sent;

  @override
  Widget build(BuildContext context) {
    final bubbleColor = sent ? _chatPurple : Colors.white;
    final foregroundColor = sent ? Colors.white : _chatDark;

    return Align(
      alignment: sent ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.76,
        ),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.fromLTRB(14, 11, 14, 8),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.circular(18),
          border: sent ? null : Border.all(color: const Color(0xFFDDE8B9)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                text,
                style: TextStyle(color: foregroundColor, fontSize: 14),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              time,
              style: TextStyle(
                color: sent ? Colors.white70 : _chatGrey,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ChatPage extends StatefulWidget {
  const ChatPage({super.key, required this.conversation});

  final ChatConversation conversation;

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _messageController = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _sending) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showMessage('Sign in again to send messages.');
      return;
    }

    setState(() => _sending = true);
    final messages = widget.conversation.reference.collection('messages');
    final batch = FirebaseFirestore.instance.batch();
    batch.set(messages.doc(), {
      'senderId': user.uid,
      'text': text,
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.update(widget.conversation.reference, {
      'lastMessage': text,
      'lastMessageAt': FieldValue.serverTimestamp(),
    });

    try {
      await batch.commit();
      _messageController.clear();
    } on FirebaseException catch (error) {
      _showMessage(
        'Message could not be sent (${error.code}). Check your connection and Firestore chat rules.',
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final data = widget.conversation.data;
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Conversation')),
        body: const _SignInPrompt(onSignIn: null),
      );
    }

    final peerName = _peerName(data, user.uid);
    final listingTitle = (data['listingTitle'] ?? 'Listing').toString();

    return Scaffold(
      backgroundColor: _chatBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _chatDark,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              peerName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 16),
            ),
            Text(
              listingTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: _chatGrey),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(child: _messageList(user.uid)),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      minLines: 1,
                      maxLines: 4,
                      maxLength: 4000,
                      onSubmitted: (_) => _sendMessage(),
                      textInputAction: TextInputAction.send,
                      decoration: InputDecoration(
                        hintText: 'Write a message',
                        counterText: '',
                        filled: true,
                        fillColor: const Color(0xFFF4F1F7),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    tooltip: 'Send message',
                    onPressed: _sending ? null : _sendMessage,
                    icon: _sending
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send, color: _chatOrange),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _messageList(String userId) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: ChatService.messagesFor(widget.conversation.reference),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const _MessageNotice(
            icon: Icons.cloud_off_outlined,
            text: 'Could not load messages. Check your connection and Firestore chat rules.',
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final messages = snapshot.data?.docs ?? [];
        if (messages.isEmpty) {
          return const Center(
            child: Text(
              'Start the conversation',
              style: TextStyle(color: _chatGrey),
            ),
          );
        }

        return ListView.builder(
          reverse: true,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          itemCount: messages.length,
          itemBuilder: (context, index) {
            final message = messages[index].data();
            final mine = message['senderId'] == userId;
            final sentAt = message['createdAt'];
            return Align(
              alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * 0.78,
                ),
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 7),
                decoration: BoxDecoration(
                  color: mine ? _chatPurple : const Color(0xFFF2F7DB),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        (message['text'] ?? '').toString(),
                        style: TextStyle(
                          color: mine ? Colors.white : _chatDark,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    if (sentAt is Timestamp) ...[
                      const SizedBox(height: 3),
                      Text(
                        _timeLabel(sentAt),
                        style: TextStyle(
                          color: mine ? Colors.white70 : _chatGrey,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _MessageNotice extends StatelessWidget {
  const _MessageNotice({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 42, color: _chatGrey),
            const SizedBox(height: 12),
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: _chatGrey),
            ),
          ],
        ),
      ),
    );
  }
}

String _initials(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty);
  return parts.take(2).map((part) => part[0].toUpperCase()).join();
}

Color _avatarColorFor(String name) {
  const colors = [_chatPurple, _chatOrange, _chatDeepPurple, Color(0xFF7662A6)];
  return colors[name.codeUnitAt(0) % colors.length];
}

String _peerName(Map<String, dynamic> data, String userId) {
  final isBuyer = data['buyerId'] == userId;
  final name = (data[isBuyer ? 'sellerName' : 'buyerName'] ?? '')
      .toString()
      .trim();
  if (name.isNotEmpty) return name;
  return isBuyer ? 'Seller' : 'Buyer';
}

String _timeLabel(Object? value) {
  if (value is! Timestamp) return '';
  final date = value.toDate().toLocal();
  final now = DateTime.now();
  if (date.year == now.year && date.month == now.month && date.day == now.day) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
  return '${date.day}/${date.month}';
}
