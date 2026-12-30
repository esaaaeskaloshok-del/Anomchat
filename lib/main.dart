import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

void main() => runApp(const AnomChatApp());

class ChatStyle {
  static double fontSize = 15.0;
  static double radius = 14.0;
  static Color myBubble = const Color(0xFF2B5278);
  static Color chatBg = const Color(0xFF0E1621);
  static Color accent = const Color(0xFF6AB2F2);
  static bool sendByEnter = false;
  static bool animations = true;
}

class AnomChatApp extends StatelessWidget {
  const AnomChatApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF17212B),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF212D3B), elevation: 0.5),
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
  bool isPinned;
  int unread;
  ChatSession({required this.id, required this.name, required this.messages, this.isSaved = false, this.isPinned = false, this.unread = 0});
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});
  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _tabIndex = 1;
  String _userNick = 'Аноним';
  Color _avatarColor = const Color(0xFF5288C1);
  File? _avatarImage;
  String _gender = 'Любой';
  String _age = 'Любой';

  final List<ChatSession> savedChats = [
    ChatSession(
      id: 'welcome',
      name: 'AnomChat',
      isSaved: true,
      isPinned: true,
      unread: 1,
      messages: [
        {'text': 'Добро пожаловать в AnomChat! Откройте «Настройки», чтобы настроить вид чатов как в Telegram.', 'isMe': false, 'time': '20:05'},
      ],
    ),
  ];

  String _now() {
    final t = TimeOfDay.now();
    return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  }

  void _startSearch() {
    final s = ChatSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: 'Собеседник #${100 + savedChats.length}',
      messages: [{'text': 'Собеседник подключился к чату 👋', 'isMe': false, 'time': _now()}],
    );
    Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(
      session: s,
      now: _now,
      onSaveContact: (c) {
        if (!savedChats.any((x) => x.id == c.id)) {
          setState(() { c.isSaved = true; savedChats.add(c); });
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
      backgroundColor: const Color(0xFF212D3B),
      title: const Text('Имя пользователя'),
      content: TextField(controller: c, maxLength: 20, decoration: const InputDecoration(hintText: 'Введите ник')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Отмена', style: TextStyle(color: Color(0xFF6AB2F2)))),
        TextButton(onPressed: () {
          if (c.text.trim().isNotEmpty) setState(() => _userNick = c.text.trim());
          Navigator.pop(context);
        }, child: const Text('Сохранить', style: TextStyle(color: Color(0xFF6AB2F2)))),
      ],
    ));
  }

  @override
  Widget build(BuildContext context) {
    final titles = ['Поиск людей', 'AnomChat', 'Настройки чата', 'Мой аккаунт'];
    final tabs = [_buildSearch(), _buildChats(), _buildChatSettings(), _buildAccount()];
    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_tabIndex], style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
        actions: _tabIndex == 1 ? [IconButton(icon: const Icon(Icons.search), onPressed: _startSearch)] : null,
      ),
      body: tabs[_tabIndex],
      floatingActionButton: _tabIndex == 1 ? FloatingActionButton(
        backgroundColor: const Color(0xFF5288C1),
        onPressed: _startSearch,
        child: const Icon(Icons.person_search_rounded, color: Colors.white, size: 28),
      ) : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        onTap: (i) => setState(() => _tabIndex = i),
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF212D3B),
        selectedItemColor: ChatStyle.accent,
        unselectedItemColor: const Color(0xFF7D8B99),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.explore), label: 'Поиск'),
          BottomNavigationBarItem(icon: Icon(Icons.chat_bubble), label: 'Чаты'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Настройки'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Мой аккаунт'),
        ],
      ),
    );
  }
  Widget _buildSearch() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: const Color(0xFF212D3B), borderRadius: BorderRadius.circular(14)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('ПОЛ СОБЕСЕДНИКА', style: TextStyle(color: ChatStyle.accent, fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Wrap(spacing: 8, children: ['Любой', 'Мужской', 'Женский'].map((g) => ChoiceChip(
              label: Text(g), selected: _gender == g, selectedColor: const Color(0xFF5288C1), backgroundColor: const Color(0xFF17212B),
              onSelected: (_) => setState(() => _gender = g),
            )).toList()),
            const SizedBox(height: 16),
            Text('ВОЗРАСТ', style: TextStyle(color: ChatStyle.accent, fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Wrap(spacing: 8, children: ['Любой', 'До 18', '18–25', '25+'].map((a) => ChoiceChip(
              label: Text(a), selected: _age == a, selectedColor: const Color(0xFF5288C1), backgroundColor: const Color(0xFF17212B),
              onSelected: (_) => setState(() => _age = a),
            )).toList()),
          ]),
        ),
        const Spacer(),
        ElevatedButton.icon(
          onPressed: _startSearch,
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF5288C1), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          icon: const Icon(Icons.search),
          label: const Text('Начать поиск собеседника', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        ),
      ]),
    );
  }

  Widget _buildChats() {
    return ListView.separated(
      itemCount: savedChats.length,
      separatorBuilder: (_, __) => const Divider(color: Color(0xFF0E1621), height: 1, indent: 76),
      itemBuilder: (_, i) {
        final chat = savedChats[i];
        final last = chat.messages.isNotEmpty ? chat.messages.last : {'text': '', 'time': ''};
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
          leading: CircleAvatar(radius: 26, backgroundColor: const Color(0xFF5288C1), child: Text(chat.name[0], style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold))),
          title: Row(children: [
            Expanded(child: Text(chat.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16))),
            Text(last['time'], style: const TextStyle(color: Color(0xFF7D8B99), fontSize: 12)),
          ]),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(children: [
              Expanded(child: Text(last['text'], maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFF7D8B99)))),
              if (chat.unread > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(color: const Color(0xFF5288C1), borderRadius: BorderRadius.circular(12)),
                  child: Text('${chat.unread}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                )
              else if (chat.isPinned)
                const Icon(Icons.push_pin, size: 16, color: Color(0xFF7D8B99)),
            ]),
          ),
          onTap: () async {
            setState(() => chat.unread = 0);
            await Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(session: chat, now: _now, onSaveContact: (_) {})));
            setState(() {});
          },
        );
      },
    );
  }

  Widget _buildChatSettings() {
    final themes = [
      {'name': 'Классика', 'bubble': const Color(0xFF2B5278), 'bg': const Color(0xFF0E1621), 'accent': const Color(0xFF6AB2F2)},
      {'name': 'Графит', 'bubble': const Color(0xFF3A3F47), 'bg': const Color(0xFF121417), 'accent': const Color(0xFF90CAF9)},
      {'name': 'Изумруд', 'bubble': const Color(0xFF1E5641), 'bg': const Color(0xFF0B1914), 'accent': const Color(0xFF4ADE80)},
      {'name': 'Индиго', 'bubble': const Color(0xFF433878), 'bg': const Color(0xFF13111C), 'accent': const Color(0xFFA78BFA)},
    ];
    return ListView(children: [
      Container(
        color: const Color(0xFF212D3B),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Размер текста сообщений', style: TextStyle(color: ChatStyle.accent, fontWeight: FontWeight.w600)),
            Text('${ChatStyle.fontSize.toInt()}', style: TextStyle(color: ChatStyle.accent, fontWeight: FontWeight.bold)),
          ]),
          Slider(
            value: ChatStyle.fontSize,
            min: 13,
            max: 20,
            divisions: 7,
            activeColor: ChatStyle.accent,
            onChanged: (v) => setState(() => ChatStyle.fontSize = v),
          ),
        ]),
      ),
      Container(
        color: ChatStyle.chatBg,
        padding: const EdgeInsets.all(14),
        child: Column(children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 10, 6),
              decoration: BoxDecoration(color: const Color(0xFF182533), borderRadius: BorderRadius.circular(ChatStyle.radius)),
              child: Text('Привет! Как тебе размер шрифта?', style: TextStyle(fontSize: ChatStyle.fontSize)),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 10, 6),
              decoration: BoxDecoration(color: ChatStyle.myBubble, borderRadius: BorderRadius.circular(ChatStyle.radius)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text('Выглядит прямо как в ТГ!', style: TextStyle(fontSize: ChatStyle.fontSize)),
                const SizedBox(width: 6),
                Icon(Icons.done_all, size: 14, color: ChatStyle.accent),
              ]),
            ),
          ),
        ]),
      ),
      const SizedBox(height: 10),
      Container(
        color: const Color(0xFF212D3B),
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Цветовая тема чатов', style: TextStyle(color: ChatStyle.accent, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: themes.map((t) {
            final selected = ChatStyle.myBubble == t['bubble'];
            return GestureDetector(
              onTap: () => setState(() {
                ChatStyle.myBubble = t['bubble'] as Color;
                ChatStyle.chatBg = t['bg'] as Color;
                ChatStyle.accent = t['accent'] as Color;
              }),
              child: Column(children: [
                Container(
                  width: 54,
                  height: 38,
                  decoration: BoxDecoration(
                    color: t['bg'] as Color,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: selected ? ChatStyle.accent : Colors.white24, width: selected ? 2.5 : 1),
                  ),
                  child: Center(child: Container(width: 28, height: 14, decoration: BoxDecoration(color: t['bubble'] as Color, borderRadius: BorderRadius.circular(6)))),
                ),
                const SizedBox(height: 6),
                Text(t['name'] as String, style: TextStyle(fontSize: 12, color: selected ? ChatStyle.accent : Colors.white70)),
              ]),
            );
          }).toList()),
        ]),
      ),
      const SizedBox(height: 10),
      Container(
        color: const Color(0xFF212D3B),
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Закругление углов сообщений'),
              Text('${ChatStyle.radius.toInt()}', style: TextStyle(color: ChatStyle.accent)),
            ]),
          ),
          Slider(value: ChatStyle.radius, min: 4, max: 20, divisions: 8, activeColor: ChatStyle.accent, onChanged: (v) => setState(() => ChatStyle.radius = v)),
          const Divider(color: Color(0xFF17212B), height: 1),
          SwitchListTile(title: const Text('Отправка по клавише Enter'), value: ChatStyle.sendByEnter, activeColor: ChatStyle.accent, onChanged: (v) => setState(() => ChatStyle.sendByEnter = v)),
          const Divider(color: Color(0xFF17212B), height: 1),
          SwitchListTile(title: const Text('Анимации интерфейса'), value: ChatStyle.animations, activeColor: ChatStyle.accent, onChanged: (v) => setState(() => ChatStyle.animations = v)),
        ]),
      ),
    ]);
  }
  Widget _buildAccount() {
    final colors = [const Color(0xFF5288C1), const Color(0xFF46A758), const Color(0xFFE56B6F), const Color(0xFFD9822B), const Color(0xFF8E6CEF)];
    return SingleChildScrollView(
      child: Column(children: [
        Container(
          width: double.infinity,
          color: const Color(0xFF212D3B),
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(children: [
            GestureDetector(
              onTap: _pickAvatar,
              child: CircleAvatar(
                radius: 48,
                backgroundColor: _avatarColor,
                backgroundImage: _avatarImage != null ? FileImage(_avatarImage!) : null,
                child: _avatarImage == null ? Text(_userNick[0].toUpperCase(), style: const TextStyle(fontSize: 36, color: Colors.white, fontWeight: FontWeight.bold)) : null,
              ),
            ),
            const SizedBox(height: 12),
            Text(_userNick, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('в сети', style: TextStyle(color: ChatStyle.accent, fontSize: 13)),
            TextButton.icon(onPressed: _pickAvatar, icon: Icon(Icons.add_a_photo, color: ChatStyle.accent, size: 18), label: Text('Выбрать фотографию', style: TextStyle(color: ChatStyle.accent))),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: colors.map((c) => GestureDetector(
              onTap: () => setState(() { _avatarImage = null; _avatarColor = c; }),
              child: Container(margin: const EdgeInsets.symmetric(horizontal: 6), width: 28, height: 28, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
            )).toList()),
          ]),
        ),
        const SizedBox(height: 12),
        Container(
          color: const Color(0xFF212D3B),
          child: ListTile(
            title: Text(_userNick, style: const TextStyle(fontSize: 16)),
            subtitle: const Text('Нажмите, чтобы изменить ник', style: TextStyle(color: Color(0xFF7D8B99), fontSize: 13)),
            trailing: Icon(Icons.edit, color: ChatStyle.accent),
            onTap: _editNick,
          ),
        ),
      ]),
    );
  }
}

class ChatScreen extends StatefulWidget {
  final ChatSession session;
  final String Function() now;
  final Function(ChatSession) onSaveContact;
  const ChatScreen({super.key, required this.session, required this.now, required this.onSaveContact});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _ctrl = TextEditingController();
  void _send() {
    if (_ctrl.text.trim().isEmpty) return;
    setState(() { widget.session.messages.add({'text': _ctrl.text.trim(), 'isMe': true, 'time': widget.now()}); _ctrl.clear(); });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ChatStyle.chatBg,
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(children: [
          CircleAvatar(radius: 19, backgroundColor: const Color(0xFF5288C1), child: Text(widget.session.name[0], style: const TextStyle(color: Colors.white))),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.session.name, style: const TextStyle(fontSize: 16)),
            Text('в сети', style: TextStyle(fontSize: 12, color: ChatStyle.accent)),
          ]),
        ]),
        actions: [
          if (!widget.session.isSaved) IconButton(
            icon: Icon(Icons.person_add_alt_1, color: ChatStyle.accent),
            onPressed: () {
              widget.onSaveContact(widget.session);
              setState(() {});
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Собеседник добавлен в список чатов')));
            },
          ),
        ],
      ),
      body: Column(children: [
        Expanded(child: ListView.builder(
          padding: const EdgeInsets.all(10),
          itemCount: widget.session.messages.length,
          itemBuilder: (_, i) {
            final m = widget.session.messages[i];
            final isMe = m['isMe'] as bool;
            return Align(
              alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 3),
                padding: const EdgeInsets.fromLTRB(12, 8, 10, 6),
                decoration: BoxDecoration(
                  color: isMe ? ChatStyle.myBubble : const Color(0xFF182533),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(ChatStyle.radius),
                    topRight: Radius.circular(ChatStyle.radius),
                    bottomLeft: Radius.circular(isMe ? ChatStyle.radius : 3),
                    bottomRight: Radius.circular(isMe ? 3 : ChatStyle.radius),
                  ),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text(m['text'], style: TextStyle(fontSize: ChatStyle.fontSize, color: Colors.white)),
                  const SizedBox(height: 2),
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(m['time'] ?? '', style: TextStyle(fontSize: 11, color: isMe ? const Color(0xFF7FA6C9) : const Color(0xFF6D7F8F))),
                    if (isMe) const SizedBox(width: 4),
                    if (isMe) Icon(Icons.done_all, size: 14, color: ChatStyle.accent),
                  ]),
                ]),
              ),
            );
          },
        )),
        Container(
          color: const Color(0xFF17212B),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(children: [
            Expanded(child: TextField(
              controller: _ctrl,
              textInputAction: ChatStyle.sendByEnter ? TextInputAction.send : TextInputAction.newline,
              onSubmitted: ChatStyle.sendByEnter ? (_) => _send() : null,
              decoration: const InputDecoration(hintText: 'Сообщение', hintStyle: TextStyle(color: Color(0xFF7D8B99)), border: InputBorder.none, contentPadding: EdgeInsets.symmetric(horizontal: 10)),
            )),
            IconButton(icon: Icon(Icons.send, color: ChatStyle.accent), onPressed: _send),
          ]),
        ),
      ]),
    );
  }
}
