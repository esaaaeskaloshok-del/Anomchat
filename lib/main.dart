import 'package:flutter/material.dart';

void main() => runApp(const AnomChatApp());

class AnomChatApp extends StatelessWidget {
  const AnomChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF141414),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1C1C1C),
          elevation: 0,
        ),
      ),
      home: const MainNavigation(),
    );
  }
}

class ChatSession {
  final String id;
  String name;
  List<Map<String, dynamic>> messages;
  bool isSaved;

  ChatSession({
    required this.id,
    required this.name,
    required this.messages,
    this.isSaved = false,
  });
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _tabIndex = 1;

  final List<ChatSession> savedChats = [
    ChatSession(
      id: 'welcome',
      name: 'AnomChat Инфо',
      isSaved: true,
      messages: [
        {'text': 'Добро пожаловать в AnomChat! Нажми «Поиск людей», чтобы начать.', 'isMe': false, 'time': '10:00'},
      ],
    ),
  ];

  void _startRandomSearch() {
    final newSession = ChatSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: 'Аноним #${100 + savedChats.length}',
      isSaved: false,
      messages: [
        {'text': 'Собеседник найден! Поздоровайтесь 👋', 'isMe': false, 'time': 'Сейчас'},
      ],
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          session: newSession,
          onSaveContact: (chat) {
            if (!savedChats.any((c) => c.id == chat.id)) {
              setState(() {
                chat.isSaved = true;
                savedChats.insert(0, chat);
              });
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      const Center(child: Text('Новости и обновления AnomChat', style: TextStyle(color: Colors.grey))),
      _buildChatsList(),
      const Center(child: Text('Настроечки профиля и темы', style: TextStyle(color: Colors.grey))),
      const Center(child: Text('Мой анонимный аккаунт', style: TextStyle(color: Colors.grey))),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('чатики♡;', style: TextStyle(fontSize: 20)),
        actions: [
          TextButton.icon(
            onPressed: _startRandomSearch,
            icon: const Icon(Icons.search, color: Colors.lightBlueAccent),
            label: const Text('Поиск людей', style: TextStyle(color: Colors.lightBlueAccent)),
          ),
        ],
      ),
      body: screens[_tabIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        onTap: (i) => setState(() => _tabIndex = i),
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF1C1C1C),
        selectedItemColor: Colors.lightBlueAccent,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.article_outlined), label: 'новости'),
          BottomNavigationBarItem(icon: Icon(Icons.chat_bubble), label: 'чатики♡;'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'настроечки♡;'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'мой акк ♡;'),
        ],
      ),
    );
  }

  Widget _buildChatsList() {
    return ListView.separated(
      itemCount: savedChats.length,
      separatorBuilder: (_, __) => const Divider(color: Colors.white10, height: 1),
      itemBuilder: (context, index) {
        final chat = savedChats[index];
        final lastMsg = chat.messages.isNotEmpty ? chat.messages.last['text'] : '';
        return ListTile(
          leading: CircleAvatar(
            radius: 25,
            backgroundColor: Colors.blueGrey.shade800,
            child: Text(chat.name[0], style: const TextStyle(color: Colors.white, fontSize: 18)),
          ),
          title: Text(chat.name, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(lastMsg, maxLines: 1, overflow: TextOverflow.ellipsis),
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChatScreen(
                  session: chat,
                  onSaveContact: (_) {},
                ),
              ),
            );
            setState(() {});
          },
        );
      },
    );
  }
}

class ChatScreen extends StatefulWidget {
  final ChatSession session;
  final Function(ChatSession) onSaveContact;

  const ChatScreen({super.key, required this.session, required this.onSaveContact});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      widget.session.messages.add({'text': text, 'isMe': true, 'time': 'Сейчас'});
      _controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.session.name),
        actions: [
          if (!widget.session.isSaved)
            IconButton(
              tooltip: 'Сохранить в чатики',
              icon: const Icon(Icons.person_add_alt_1, color: Colors.lightBlueAccent),
              onPressed: () {
                widget.onSaveContact(widget.session);
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Собеседник сохранён в ваши чатики!')),
                );
              },
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: widget.session.messages.length,
              itemBuilder: (context, index) {
                final msg = widget.session.messages[index];
                final isMe = msg['isMe'] as bool;
                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: isMe ? const Color(0xFF2B5278) : const Color(0xFF212121),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(msg['text'], style: const TextStyle(fontSize: 15)),
                  ),
                );
              },
            ),
          ),
          Container(
            color: const Color(0xFF1C1C1C),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Сообщение...',
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 12),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: Colors.lightBlueAccent),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
