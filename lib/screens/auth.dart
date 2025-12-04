import 'dart:io';
import 'package:chat_app/widgets/user_image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

final auth = FirebaseAuth.instance;

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() {
    return AuthScreenState();
  }
}

class AuthScreenState extends State<AuthScreen> {
  bool isLogin = true;
  final form = GlobalKey<FormState>();
  var isLogging = false;
  var username = "";
  var email = "";
  var password = "";
  File? selectedImagefile;
  void submit(context) async {
    final isValid = form.currentState!.validate();
    if (!isValid || !isLogin && selectedImagefile == null) {
      return;
    }
    form.currentState!.save();
    try {
      setState(() {
        isLogging = true;
      });
      if (isLogin) {
        await auth.signInWithEmailAndPassword(email: email, password: password);
      } else {
        final userCreds = await auth.createUserWithEmailAndPassword(
            email: email, password: password);
        final storageRef = FirebaseStorage.instance
            .ref()
            .child('user_images')
            .child('${userCreds.user!.uid}.jpg');
        print(storageRef);
        await storageRef.putFile(selectedImagefile!);
        final imageURL = await storageRef.getDownloadURL();
        FirebaseFirestore.instance
            .collection("users")
            .doc(userCreds.user!.uid)
            .set({"username": username, "email": email, "imageUrl": imageURL});
      }
    } on FirebaseAuthException catch (error) {
      print("error");
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message ?? "Auth error")));
      setState(() {
        isLogging = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primary,
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.only(
                  top: 30,
                  bottom: 20,
                  left: 20,
                  right: 20,
                ),
                width: 200,
                child: Image.asset("assets/images/chat.png"),
              ),
              Card(
                margin: EdgeInsets.all(20),
                child: SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Form(
                      key: form,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!isLogin)
                            UserImagePicker(
                              onSelectImage: (selectedImage) {
                                selectedImagefile = selectedImage;
                              },
                            ),
                          if (!isLogin)
                            TextFormField(
                              decoration:
                                  InputDecoration(label: Text("Username")),
                              enableSuggestions: false,
                              validator: (value) {
                                if (value == null || value.trim().length < 5) {
                                  return "Username must be more that 4 chars";
                                }
                                return null;
                              },
                              onSaved: (newValue) {
                                username = newValue!;
                              },
                            ),
                          TextFormField(
                            decoration:
                                InputDecoration(label: Text("Email Address")),
                            keyboardType: TextInputType.emailAddress,
                            textCapitalization: TextCapitalization.none,
                            autocorrect: false,
                            validator: (value) {
                              if (value == null ||
                                  value.trim().isEmpty ||
                                  !value.contains("@") ||
                                  !value.contains(".")) {
                                return "Please Enter Valid Email Address";
                              }

                              return null;
                            },
                            onSaved: (value) {
                              email = value!;
                            },
                          ),
                          TextFormField(
                              decoration:
                                  InputDecoration(label: Text("Password")),
                              obscureText: true,
                              validator: (value) {
                                if (value == null || value.trim().length < 6) {
                                  return "Enter Password more than 6 chars";
                                }
                                return null;
                              },
                              onSaved: (value) {
                                password = value!;
                              }),
                          SizedBox(
                            height: 12,
                          ),
                          if (isLogging) CircularProgressIndicator(),
                          if (!isLogging)
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      Theme.of(context).colorScheme.primary),
                              onPressed: () {
                                submit(context);
                              },
                              child: Text(
                                isLogin ? "Login" : "Signup",
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          if (!isLogging)
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  isLogin = !isLogin;
                                });
                              },
                              child: Text(isLogin
                                  ? "Create an account"
                                  : "Already have account"),
                            )
                        ],
                      ),
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
