import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'note_model.dart';

void main() {
  runApp(const NotebookApp());
}

class NotebookApp extends StatelessWidget {
  const NotebookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Simple Notebook",
      theme: ThemeData(primarySwatch: Colors.blue),
      home: NotesListPage(),
    );
  }
}

class NotesListPage extends StatefulWidget {
  @override
  State<NotesListPage> createState() => _NotesListPageState();
}

class _NotesListPageState extends State<NotesListPage> {
  List<Note> notes = [];

  Future<void> loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString("notes_data");
    if(raw != null){
      List decoded = json.decode(raw);
      setState(() {
        notes = decoded.map((item) => Note.fromJson(Map<String,String>.from(item))).toList();
      });
    }
  }

  Future<void> saveNotes() async {
    final prefs = await SharedPreferences.getInstance();
    List encoded = notes.map((n) => n.toJson()).toList();
    await prefs.setString("notes_data", json.encode(encoded));
  }

  @override
  void initState() {
    super.initState();
    loadNotes();
  }

  void openEditor({Note? note}) async {
    final result = await Navigator.push(context, MaterialPageRoute(builder: (ctx) => NoteEditorPage(note: note)));
    if(result != null){
      setState(() {
        if(note != null){
          int idx = notes.indexOf(note);
          notes[idx] = result;
        }else{
          notes.add(result);
        }
      });
      saveNotes();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Simple Notebook")),
      floatingActionButton: FloatingActionButton(onPressed: ()=> openEditor(), child: Icon(Icons.add)),
      body: notes.isEmpty
          ? Center(child: Text("No notes yet! Tap + to create your first note"))
          : ListView.builder(
              itemCount: notes.length,
              itemBuilder: (ctx, index){
                final n = notes[index];
                return ListTile(
                  title: Text(n.title),
                  subtitle: Text(n.content, maxLines:1),
                  onTap: ()=> openEditor(note:n),
                );
              }
            )
    );
  }
}

class NoteEditorPage extends StatefulWidget {
  final Note? note;
  const NoteEditorPage({super.key, this.note});

  @override
  State<NoteEditorPage> createState() => _NoteEditorPageState();
}

class _NoteEditorPageState extends State<NoteEditorPage> {
  late TextEditingController titleController;
  late TextEditingController contentController;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.note?.title ?? "");
    contentController = TextEditingController(text: widget.note?.content ?? "");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Edit Note")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: titleController, decoration: InputDecoration(labelText:"Title")),
            SizedBox(height:12),
            Expanded(child: TextField(controller: contentController, decoration: InputDecoration(labelText:"Content"), maxLines: null)),
            SizedBox(height:12),
            ElevatedButton(
              onPressed: (){
                Navigator.pop(context, Note(title: titleController.text, content: contentController.text));
              },
              child: Text("SAVE NOTE")
            )
          ],
        ),
      ),
    );
  }
}
