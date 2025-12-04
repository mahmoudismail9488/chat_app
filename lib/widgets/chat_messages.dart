import 'package:chat_app/widgets/message_bubble.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

class ChatMessages extends StatefulWidget {
  const ChatMessages({super.key});

  @override
  State<ChatMessages> createState() => _ChatMessagesState();
}

class _ChatMessagesState extends State<ChatMessages> {
  void setNotifications() async {
    final fcm = FirebaseMessaging.instance;
    await fcm.requestPermission();
  fcm.subscribeToTopic("chat");
  }

  @override
  void initState() {
    super.initState();
    setNotifications();
  }

  @override
  Widget build(BuildContext context) {
    final authenticatedUser = FirebaseAuth.instance.currentUser;
    return StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection("chats")
            .orderBy("createdAt", descending: true)
            .snapshots(),
        builder: (ctx, chatSnapshots) {
          if (chatSnapshots.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(),
            );
          }
          if (!chatSnapshots.hasData || chatSnapshots.data!.docs.isEmpty) {
            return Center(
              child: Text("No Messages"),
            );
          }
          if (chatSnapshots.hasError) {
            return Center(
              child: Text("Something went wrong!"),
            );
          }
          final messages = chatSnapshots.data!.docs;
          return ListView.builder(
              padding: EdgeInsets.only(bottom: 40, left: 13, right: 13),
              reverse: true,
              itemCount: messages.length,
              itemBuilder: (ctx, index) {
                final chatMes = messages[index].data();
                final nextMessage = index + 1 < messages.length
                    ? messages[index + 1].data()
                    : null;
                final currentUserId = chatMes['uid'];
                final nextUserId =
                    nextMessage != null ? nextMessage["uid"] : null;
                final nextUserIsSame = currentUserId == nextUserId;
                if (nextUserIsSame) {
                  return MessageBubble.next(
                      message: chatMes['text'],
                      isMe: authenticatedUser!.uid == currentUserId);
                } else {
                  return MessageBubble.first(
                    userImage: chatMes["image"],
                    username: chatMes["username"],
                    message: chatMes['text'],
                    isMe: authenticatedUser!.uid == currentUserId,
                  );
                }
              });
        });
  }
}
