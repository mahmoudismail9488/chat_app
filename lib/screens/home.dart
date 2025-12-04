import 'package:chat_app/widgets/chat_messages.dart';
import 'package:chat_app/widgets/new_message.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class Home extends StatelessWidget {
  const Home({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
          )
        ],
        title: Text("Chats"),
        centerTitle: false,
      ),
      body: Column(
        children: [
          Expanded(
            child: ChatMessages(),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 32),
            child: NewMessage(),
          ),
        ],
      ),
    );
  }
}
