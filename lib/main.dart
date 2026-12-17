import 'package:flutter/material.dart';

void main() => runApp(
  MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: Colors.amber),
    home: const NotesScreen(),
  ),
);

class Note {
  Note(this.text);
  String text;
  bool isImportant = false;
}

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});
  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final List<Note> notes = [];
  final controller = TextEditingController();
  Note? editingNote;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void save() {
    final text = controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      if (editingNote == null) {
        notes.add(Note(text));
      } else {
        editingNote!.text = text;
      }
      editingNote = null;
      controller.clear();
    });
    FocusScope.of(context).unfocus();
  }

  void edit(Note note) {
    setState(() {
      editingNote = note;
      controller.text = note.text;
      controller.selection = TextSelection.collapsed(
        offset: controller.text.length,
      );
    });
  }

  void delete(Note note) {
    setState(() {
      notes.remove(note);
      if (identical(editingNote, note)) {
        editingNote = null;
        controller.clear();
      }
    });
  }

  void view(Note note) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(note.isImportant ? 'Важная заметка ⭐' : 'Заметка'),
        content: SingleChildScrollView(child: SelectableText(note.text)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Заметки'), backgroundColor: Colors.amber),
    body: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: controller,
            minLines: 1,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: editingNote == null
                  ? 'Новая заметка'
                  : 'Редактирование заметки',
              hintText: 'Введите заметку',
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          ElevatedButton(onPressed: save, child: const Text('Сохранить')),
          if (editingNote != null)
            TextButton(
              onPressed: () => setState(() {
                editingNote = null;
                controller.clear();
              }),
              child: const Text('Отменить редактирование'),
            ),
          const SizedBox(height: 10),
          const Text(
            'Нажатие — просмотр · Двойное — важная\nДолгое — изменить · ← удалить · → снять важность',
            style: TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: notes.isEmpty
                ? const Center(
                    child: Text('Пока нет заметок. Добавьте первую!'),
                  )
                : ListView.builder(
                    itemCount: notes.length,
                    itemBuilder: (context, index) {
                      final note = notes[index];
                      return Dismissible(
                        key: ObjectKey(note),
                        direction: DismissDirection.horizontal,
                        background: Container(
                          color: Colors.green.shade100,
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.all(16),
                          child: const Icon(Icons.star_border),
                        ),
                        secondaryBackground: Container(
                          color: Colors.red.shade100,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.all(16),
                          child: const Icon(Icons.delete, color: Colors.red),
                        ),
                        confirmDismiss: (direction) async {
                          if (direction == DismissDirection.startToEnd) {
                            setState(() => note.isImportant = false);
                            return false;
                          }
                          return true;
                        },
                        onDismissed: (_) => delete(note),
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => view(note),
                          onDoubleTap: () =>
                              setState(() => note.isImportant = true),
                          onLongPress: () => edit(note),
                          child: Card(
                            color: note.isImportant
                                ? Colors.amber.shade100
                                : null,
                            child: ListTile(
                              title: Text(
                                note.text,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              leading: note.isImportant
                                  ? const Icon(Icons.star, color: Colors.orange)
                                  : const Icon(Icons.notes),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: 'Изменить',
                                    icon: const Icon(Icons.edit),
                                    onPressed: () => edit(note),
                                  ),
                                  IconButton(
                                    tooltip: 'Удалить',
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                    onPressed: () => delete(note),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    ),
  );
}
