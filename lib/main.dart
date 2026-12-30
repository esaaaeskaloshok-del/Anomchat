import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

void main() => runApp(const AnomChatApp());

class AnomChatApp extends StatelessWidget {
  const AnomChatApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF141414),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF1C1C1C), elevation: 0),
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
  ChatSession({required this.id, required this.name, required this.messages, this.isSaved = false});
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});
  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _tabIndex = 1;
  String _userNick = 'Аноним';
  Color _avatarColor = Colors.lightBlueAccent;
  File? _avatarImage;
  String _gender = 'Любой';
  String _age = 'Любой';

  final List<ChatSession> savedChats = [
    ChatSession(
      id: 'welcome',
      name: 'AnomChat Инфо',
      isSaved: true,
      messages: [{'text': 'Добро пожаловать! Откройте «Поиск», чтобы найти собеседника.', 'isMe': false}],
    ),
  ];

  void _startSearch() {
    final s = ChatSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: 'Собеседник #${100 + savedChats.length}',
      messages: [{'text': 'Собеседник найден! Поздоровайтесь.', 'isMe': false}],
    );
    Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(
      session: s,
      onSaveContact: (c) {
        if (!savedChats.any((x) => x.id == c.id)) {
          setState(() { c.isSaved = true; savedChats.insert(0, c); });
        }
      },
    )));
  }

  Future<void> _pickAvatar() async {
    final p = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (p != null) setState(() => _avatarImage = File(p.path));
  }

  void _editNick() {
    final c = TextEditingController(text: _userNick);
    showDialog(context: context, builder: (_) => AlertDialog(
      backgroundColor: const Color(0xFF1C1C1C),
      title: const Text('Изменить ник'),
      content: TextField(controller: c, maxLength: 20, decoration: const InputDecoration(hintText: 'Введите ник')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Отмена')),
        ElevatedButton(onPressed: () {
          if (c.text.trim().isNotEmpty) setState(() => _userNick = c.text.trim());
          Navigator.pop(context);
        }, child: const Text('Сохранить')),
      ],
    ));
  }

  @override
  Widget build(BuildContext context) {
    final titles = ['Поиск людей', 'Чаты', 'Настройки', 'Мой аккаунт'];
    final tabs = [_buildSearch(), _buildChats(), _buildSettings(), _buildAccount()];
    return Scaffold(
      appBar: AppBar(title: Text(titles[_tabIndex])),
      body: tabs[_tabIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        onTap: (i) => setState(() => _tabIndex = i),
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF1C1C1C),
        selectedItemColor: Colors.lightBlueAccent,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Поиск'),
          BottomNavigationBarItem(icon: Icon(Icons.chat_bubble), label: 'Чаты'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Настройки'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Мой аккаунт'),
        ],
      ),
    );
  }

  Widget _buildSearch() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text('Пол собеседника', style: TextStyle(color: Colors.grey)),
        const SizedBox(height: 8),
        Wrap(spacing: 10, children: ['Любой', 'Мужской', 'Женский'].map((g) => ChoiceChip(
          label: Text(g), selected: _gender == g, onSelected: (_) => setState(() => _gender = g),
        )).toList()),
        const SizedBox(height: 20),
        const Text('Возраст', style: TextStyle(color: Colors.grey)),
        const SizedBox(height: 8),
        Wrap(spacing: 10, children: ['Любой', 'До 18', '18–25', '25+'].map((a) => ChoiceChip(
          label: Text(a), selected: _age == a, onSelected: (_) => setState(() => _age = a),
        )).toList()),
        const Spacer(),
        ElevatedButton.icon(
          onPressed: _startSearch,
          style: ElevatedButton.styleFrom(backgroundColor: Colors.lightBlueAccent, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 16)),
          icon: const Icon(Icons.search),
          label: const Text('Начать поиск', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ),
      ]),
    );
  }

  Widget _buildChats() {
    return ListView.separated(
      itemCount: savedChats.length,
      separatorBuilder: (_, __) => const Divider(color: Colors.white10, height: 1),
      itemBuilder: (_, i) {
        final chat = savedChats[i];
        return ListTile(
          leading: CircleAvatar(backgroundColor: Colors.blueGrey.shade800, child: Text(chat.name[0], style: const TextStyle(color: Colors.white))),
          title: Text(chat.name, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(chat.messages.isNotEmpty ? chat.messages.last['text'] : '', maxLines: 1, overflow: TextOverflow.ellipsis),
          onTap: () async {
            await Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(session: chat, onSaveContact: (_) {})));
            setState(() {});
          },
        );
      },
    );
  }

  Widget _buildSettings() {
    return ListView(children: [
      SwitchListTile(title: const Text('Уведомления'), value: true, onChanged: (_) {}),
      const ListTile(title: Text('О приложении'), subtitle: Text('AnomChat v1.0'), leading: Icon(Icons.info_outline)),
    ]);
  }

  Widget _buildAccount() {
    final colors = [Colors.lightBlueAccent, Colors.teal, Colors.deepPurpleAccent, Colors.orangeAccent, Colors.pinkAccent];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(children: [
        GestureDetector(
          onTap: _pickAvatar,
          child: CircleAvatar(
            radius: 50,
            backgroundColor: _avatarColor,
            backgroundImage: _avatarImage != null ? FileImage(_avatarImage!) : null,
            child: _avatarImage == null ? Text(_userNick[0].toUpperCase(), style: const TextStyle(fontSize: 34, color: Colors.black, fontWeight: FontWeight.bold)) : null,
          ),
        ),
        TextButton.icon(onPressed: _pickAvatar, icon: const Icon(Icons.photo_library), label: const Text('Выбрать фото из галереи')),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: colors.map((c) => GestureDetector(
          onTap: () => setState(() { _avatarImage = null; _avatarColor = c; }),
          child: Container(margin: const EdgeInsets.all(6), width: 30, height: 30, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
        )).toList()),
        const SizedBox(height: 20),
        ListTile(
          tileColor: const Color(0xFF1C1C1C),
          title: const Text('Ваш ник', style: TextStyle(color: Colors.grey, fontSize: 13)),
          subtitle: Text(_userNick, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          trailing: const Icon(Icons.edit, color: Colors.lightBlueAccent),
          onTap: _editNick,
        ),
      ]),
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
  final _ctrl = TextEditingController();
  void _send() {
    if (_ctrl.text.trim().isEmpty) return;
    setState(() { widget.session.messages.add({'text': _ctrl.text.trim(), 'isMe': true}); _ctrl.clear(); });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.session.name), actions: [
        if (!widget.session.isSaved) IconButton(
          icon: const Icon(Icons.person_add_alt_1, color: Colors.lightBlueAccent),
          onPressed: () {
            widget.onSaveContact(widget.session);
            setState(() {});
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Собеседник сохранён в чаты!')));
          },
        ),
      ]),
      body: Column(children: [
        Expanded(child: ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: widget.session.messages.length,
          itemBuilder: (_, i) {
            final m = widget.session.messages[i];
            final isMe = m['isMe'] as bool;
            return Align(
              alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(color: isMe ? const Color(0xFF2B5278) : const Color(0xFF212121), borderRadius: BorderRadius.circular(14)),
                child: Text(m['text'], style: const TextStyle(fontSize: 15)),
              ),
            );
          },
        )),
        Container(
          color: const Color(0xFF1C1C1C),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(children: [
Expanded(child: TextField(controller: _ctrl, decoration: const InputDecoration(hintText: 'Сообщение...', border: InputBorder.none))),
IconButton(icon: const Icon(Icons.send, color: Colors.lightBlueAccent), onPressed: _send),
]),
),
]),
);
}
}
