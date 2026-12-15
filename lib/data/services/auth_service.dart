import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/user_model.dart';

class AuthService {
  FirebaseAuth? get _auth {
    try {
      return FirebaseAuth.instance;
    } catch (_) {
      return null;
    }
  }

  FirebaseFirestore? get _firestore {
    try {
      return FirebaseFirestore.instance;
    } catch (_) {
      return null;
    }
  }

  Stream<User?> get authStateChanges {
    try {
      if (_auth != null) {
        return _auth!.authStateChanges();
      }
    } catch (_) {}
    return const Stream.empty();
  }

  User? get currentUser {
    try {
      return _auth?.currentUser;
    } catch (_) {
      return null;
    }
  }

  Future<UserModel> register({
    required String email,
    required String password,
    required String fullName,
  }) async {
    if (_auth == null || _firestore == null) {
      throw Exception('Firebase chưa được khởi tạo. Vui lòng kiểm tra kết nối mạng và cấu hình.');
    }

    final credential = await _auth!.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = UserModel(
      uid: credential.user!.uid,
      fullName: fullName,
      email: email,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await _firestore!.collection('users').doc(user.uid).set(user.toMap());
    await _saveLocalUser(user);
    return user;
  }

  Future<UserModel> login({required String email, required String password}) async {
    if (_auth == null || _firestore == null) {
      throw Exception('Firebase chưa được khởi tạo. Vui lòng kiểm tra kết nối mạng và cấu hình.');
    }

    final normalized = email.trim().toLowerCase();
    final matchedDoc = await _findUserDocByEmail(normalized);
    if (matchedDoc != null) {
      final data = matchedDoc.data();
      final customPassword = data['customPassword']?.toString();
      if (customPassword != null && customPassword.isNotEmpty) {
        if (customPassword != password) {
          throw Exception('wrong-password');
        }
        try {
          await _auth!.signInWithEmailAndPassword(
            email: email.trim(),
            password: password,
          );
        } catch (_) {}
        final user = UserModel.fromMap(data);
        await _saveLocalUser(user);
        return user;
      }
    }

    final credential = await _auth!.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final doc = await _firestore!.collection('users').doc(credential.user!.uid).get();
    if (doc.exists) {
      final user = UserModel.fromMap(doc.data()!);
      await _saveLocalUser(user);
      return user;
    }

    final newUser = UserModel(
      uid: credential.user!.uid,
      fullName: credential.user!.displayName?.isNotEmpty == true
          ? credential.user!.displayName!
          : email.split('@').first,
      email: credential.user!.email ?? email,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await _firestore!.collection('users').doc(newUser.uid).set(newUser.toMap());
    await _saveLocalUser(newUser);
    return newUser;
  }

  Future<void> logout() async {
    try {
      await _auth?.signOut();
    } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('current_user_profile');
  }

  Future<QueryDocumentSnapshot<Map<String, dynamic>>?> _findUserDocByEmail(
    String email,
  ) async {
    if (_firestore == null) return null;
    final normalized = email.trim().toLowerCase();
    final exactSnap = await _firestore!
        .collection('users')
        .where('email', isEqualTo: normalized)
        .limit(1)
        .get()
        .timeout(const Duration(seconds: 5));
    if (exactSnap.docs.isNotEmpty) return exactSnap.docs.first;

    final allSnap = await _firestore!
        .collection('users')
        .get()
        .timeout(const Duration(seconds: 5));
    for (final d in allSnap.docs) {
      if ((d.data()['email']?.toString().trim().toLowerCase() ?? '') == normalized) {
        return d;
      }
    }
    return null;
  }

  Future<bool> isEmailRegistered(String email) async {
    if (_firestore == null) {
      throw Exception('Firebase chưa được khởi tạo.');
    }
    final doc = await _findUserDocByEmail(email);
    return doc != null;
  }

  Future<void> updatePasswordByEmail({
    required String email,
    required String newPassword,
  }) async {
    if (_firestore == null) {
      throw Exception('Firebase chưa được khởi tạo.');
    }
    final doc = await _findUserDocByEmail(email);
    if (doc == null) {
      throw Exception('user-not-found');
    }
    await doc.reference.update({
      'customPassword': newPassword,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  Future<void> resetPassword(String email) async {
    if (_auth == null) {
      throw Exception('Firebase chưa được khởi tạo.');
    }
    await _auth!.sendPasswordResetEmail(email: email.trim());
  }

  Future<UserModel?> getCurrentUserData() async {
    try {
      final user = currentUser;
      if (user != null && _firestore != null) {
        final doc = await _firestore!.collection('users').doc(user.uid).get();
        if (doc.exists) return UserModel.fromMap(doc.data()!);
      }
    } catch (_) {}
    return await getLocalUser();
  }

  Future<void> updateUserData(UserModel user) async {
    try {
      if (_firestore != null) {
        await _firestore!.collection('users').doc(user.uid).update(user.toMap());
      }
    } catch (_) {}
    await _saveLocalUser(user);
  }

  Future<void> _saveLocalUser(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('current_user_profile', jsonEncode(user.toMap()));
  }

  Future<UserModel?> getLocalUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final str = prefs.getString('current_user_profile');
      if (str != null) {
        return UserModel.fromMap(jsonDecode(str));
      }
    } catch (_) {}
    return null;
  }
}
