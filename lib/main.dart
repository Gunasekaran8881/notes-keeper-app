import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:html' as html;

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: NotesPage(),
    );
  }
}

class Note {
  String title;
  String content;
  String fileName;
  html.Blob fileBlob;

  Note({
    required this.title,
    required this.content,
    required this.fileName,
    required this.fileBlob,
  });
}

class NotesPage extends StatefulWidget {
  @override
  _NotesPageState createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  List<Note> notes = [];

  final titleController = TextEditingController();
  final contentController = TextEditingController();

  html.Blob? selectedBlob;
  String selectedFileName = "";
  int? editingIndex;

  // OPEN FILE
  void openFile(html.Blob blob) {
    final url = html.Url.createObjectUrlFromBlob(blob);
    html.window.open(url, "_blank");
    html.Url.revokeObjectUrl(url);
  }

  void clearForm() {
    titleController.clear();
    contentController.clear();
    selectedBlob = null;
    selectedFileName = "";
    editingIndex = null;
  }

  // SAVE NOTE (ADD / UPDATE)
  void saveNote() {
    if (titleController.text.isEmpty ||
        contentController.text.isEmpty ||
        selectedBlob == null) {
      return;
    }

    setState(() {
      if (editingIndex == null) {
        notes.add(Note(
          title: titleController.text,
          content: contentController.text,
          fileName: selectedFileName,
          fileBlob: selectedBlob!,
        ));
      } else {
        notes[editingIndex!] = Note(
          title: titleController.text,
          content: contentController.text,
          fileName: selectedFileName,
          fileBlob: selectedBlob!,
        );
      }
    });

    clearForm();
  }

  void deleteNote(int index) {
    setState(() {
      notes.removeAt(index);
    });
  }

  void editNote(int index) {
    setState(() {
      editingIndex = index;
      titleController.text = notes[index].title;
      contentController.text = notes[index].content;
      selectedFileName = notes[index].fileName;
      selectedBlob = notes[index].fileBlob;
    });

    showForm();
  }

  // FORM DIALOG
  void showForm() {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text(
                editingIndex == null ? "Add Note" : "Edit Note",
              ),
              content: SingleChildScrollView(
                child: Column(
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: InputDecoration(labelText: "Title"),
                    ),
                    TextField(
                      controller: contentController,
                      decoration: InputDecoration(labelText: "Description"),
                    ),
                    SizedBox(height: 10),

                    ElevatedButton(
                      onPressed: () async {
                        FilePickerResult? result =
                        await FilePicker.platform.pickFiles(withData: true);

                        if (result != null) {
                          var file = result.files.single;

                          String mimeType = "application/octet-stream";

                          if (file.name.endsWith(".pdf")) {
                            mimeType = "application/pdf";
                          } else if (file.name.endsWith(".png")) {
                            mimeType = "image/png";
                          } else if (file.name.endsWith(".jpg") ||
                              file.name.endsWith(".jpeg")) {
                            mimeType = "image/jpeg";
                          }

                          setState(() {
                            selectedFileName = file.name;
                            selectedBlob =
                                html.Blob([file.bytes!], mimeType);
                          });

                          setStateDialog(() {});
                        }
                      },
                      child: Text("Select File"),
                    ),

                    SizedBox(height: 10),

                    Text(
                      selectedFileName.isEmpty
                          ? "No file selected"
                          : selectedFileName,
                      style: TextStyle(color: Colors.blue),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: () {
                    saveNote();
                    Navigator.pop(context);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          editingIndex == null
                              ? "Note added successfully ✅"
                              : "Note updated successfully ✅",
                        ),
                      ),
                    );
                  },
                  child: Text("Save"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // BACKGROUND
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue.shade900, Colors.blue.shade200],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        child: Column(
          children: [

            // HEADER
            Container(
              padding: EdgeInsets.only(top: 60, bottom: 20),
              child: Column(
                children: [
                  Text(
                    "NOTES KEEPER APP",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1.5,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    "Prepared by GUNASEKARAN M",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white70,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),

            // CONTENT
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),

                child: notes.isEmpty
                    ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.note_alt,
                          size: 80, color: Colors.grey),
                      SizedBox(height: 10),
                      Text(
                        "No Notes Yet",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        "Tap + to create your first note",
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                )
                    : ListView.builder(
                  padding: EdgeInsets.all(12),
                  itemCount: notes.length,
                  itemBuilder: (context, index) {
                    final note = notes[index];

                    return Container(
                      margin: EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 6,
                            offset: Offset(2, 3),
                          )
                        ],
                      ),

                      child: ListTile(
                        contentPadding: EdgeInsets.all(15),

                        title: Text(
                          note.title,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade900,
                          ),
                        ),

                        subtitle: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: 5),
                            Text(note.content),
                            SizedBox(height: 8),

                            if (note.fileName.isNotEmpty)
                              Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  borderRadius:
                                  BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.attach_file,
                                        size: 16,
                                        color: Colors.blue),
                                    SizedBox(width: 4),
                                    Text(
                                      note.fileName,
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.blue),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),

                        onTap: () => openFile(note.fileBlob),

                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(Icons.edit,
                                  color: Colors.orange),
                              onPressed: () => editNote(index),
                            ),
                            IconButton(
                              icon: Icon(Icons.delete,
                                  color: Colors.red),
                              onPressed: () => deleteNote(index),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),

      // FLOATING BUTTON
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.white,
        child: Icon(Icons.add, color: Colors.blue),
        onPressed: showForm,
      ),
    );
  }
}