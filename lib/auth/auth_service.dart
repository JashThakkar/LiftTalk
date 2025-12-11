import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

class AuthService {
  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore db = FirebaseFirestore.instance;
  final FirebaseStorage storage = FirebaseStorage.instance;

  Future<User?> login(String email, String password) async {
    UserCredential result = await auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return result.user;
  }

  Future<User?> signup({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    File? profilePic,
  }) async {
    UserCredential result = await auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    User? user = result.user;
    if (user == null) return null;

    String? picUrl;
    if (profilePic != null) {
      final ref = storage.ref().child("profile_pics/${user.uid}.jpg");
      await ref.putFile(profilePic);
      picUrl = await ref.getDownloadURL();
    }

    await db.collection("users").doc(user.uid).set({
      "firstName": firstName,
      "lastName": lastName,
      "email": email,
      "profilePicUrl": picUrl,
      "createdAt": DateTime.now(),
    });

    return user;
  }

  Future<void> logout() async {
    await auth.signOut();
  }

  Stream<User?> get authStateChanges => auth.authStateChanges();
}
