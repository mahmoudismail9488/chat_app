import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class NewMessage extends StatefulWidget {
  const NewMessage({super.key});
  @override
  State<NewMessage> createState() {
    return NewMessageState();
  }
}

class NewMessageState extends State<NewMessage> {
  var newMessageController = TextEditingController();
  @override
  void dispose() {
    newMessageController.dispose();
    super.dispose();
  }

  void submitMessage() async {
    final enteredMessage = newMessageController.text;
    if (enteredMessage.trim().isEmpty) {
      return;
    }
    FocusScope.of(context).unfocus();
    newMessageController.clear();

//firebase logic
    final user = FirebaseAuth.instance.currentUser;
    final userData = await FirebaseFirestore.instance
        .collection("users")
        .doc(user!.uid)
        .get();

    FirebaseFirestore.instance.collection("chats").add({
      'text': enteredMessage,
      'uid': user.uid,
      'createdAt': Timestamp.now(),
      'username': userData.data()!['username'],
      'image': userData.data()!['imageUrl']
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.only(left: 15, right: 1, bottom: 14),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: newMessageController,
                textCapitalization: TextCapitalization.sentences,
                autocorrect: true,
                enableSuggestions: true,
                decoration: InputDecoration(label: Text("Send a message")),
              ),
            ),
            IconButton(
              onPressed: submitMessage,
              icon: Icon(Icons.send),
              color: Theme.of(context).colorScheme.primary,
            )
          ],
        ),
      ),
    );
  }
}
