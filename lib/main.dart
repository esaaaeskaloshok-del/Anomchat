onTap: () => setState(() { _avatarImage = null; _avatarColor = c; }),
child: Container(
margin: const EdgeInsets.symmetric(horizontal: 6),
width: 32,
height: 32,
decoration: BoxDecoration(
color: c,
shape: BoxShape.circle,
border: _avatarImage == null && _avatarColor == c ? Border.all(color: Colors.white, width: 2.5) : null,
),
),
)).toList(),
),
const SizedBox(height: 24),
Container(
decoration: BoxDecoration(color: const Color(0xFF1C1C1C), borderRadius: BorderRadius.circular(12)),
child: ListTile(
title: const Text('Ваш ник', style: TextStyle(color: Colors.grey, fontSize: 13)),
subtitle: Text(_userNick, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
trailing: const Icon(Icons.edit, color: Colors.lightBlueAccent),
onTap: _showEditNickDialog,
),
),
],
),
);
}
}
class ChatScreen extends StatefulWidget {
final ChatSession session;
final Function(ChatSession) onSaveContact;
const ChatScreen({super.key, required this.session, required this.onSaveContact});
@override
State createState() => _ChatScreenState();
}
class _ChatScreenState extends State {
final TextEditingController _controller = TextEditingController();
void _sendMessage() {
final text = _controller.text.trim();
if (text.isEmpty) return;
setState(() {
widget.session.messages.add({'text': text, 'isMe': true});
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
icon: const Icon(Icons.person_add_alt_1, color: Colors.lightBlueAccent),
onPressed: () {
widget.onSaveContact(widget.session);
setState(() {});
ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Собеседник сохранён в ваши чаты!')));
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
decoration: const InputDecoration(hintText: 'Сообщение...', border: InputBorder.none, contentPadding: EdgeInsets.symmetric(horizontal: 12)),
),
),
IconButton(icon: const Icon(Icons.send, color: Colors.lightBlueAccent), onPressed: _sendMessage),
],
),
),
],
),
);
}
}
