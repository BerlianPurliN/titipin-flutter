import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<String?> loginUser(String email, String password) async {
    try {
      // 1. Autentikasi user menggunakan Firebase Auth
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // 2. Ambil dokumen user dari Firestore berdasarkan UID
      DocumentSnapshot userDoc = await _firestore
          .collection('users')
          .doc(userCredential.user!.uid)
          .get();

      // 3. Cek apakah dokumen ada dan kembalikan role-nya
      if (userDoc.exists) {
        // Mengembalikan nilai role (misal: 'Customer' atau 'Admin')
        return userDoc.get('role') as String?;
      } else {
        throw Exception("Data pengguna tidak ditemukan di Firestore.");
      }
    } on FirebaseAuthException catch (e) {
      // Menangkap error spesifik dari Firebase Auth
      if (e.code == 'user-not-found') {
        throw Exception("Email tidak terdaftar.");
      } else if (e.code == 'wrong-password') {
        throw Exception("Password salah.");
      } else {
        throw Exception(e.message ?? "Terjadi kesalahan saat login.");
      }
    } catch (e) {
      // Melempar error umum ke UI (login.dart) agar bisa ditampilkan di SnackBar
      rethrow;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<void> registerUser(
    String email,
    String password,
    String username,
  ) async {
    try {
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);

      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'username': username,
        'email': email,
        'role': 'Customer',
        'saldo': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        throw Exception("Password terlalu lemah (minimal 6 karakter).");
      } else if (e.code == 'email-already-in-use') {
        throw Exception("Email sudah terdaftar, gunakan email lain.");
      } else {
        throw Exception(e.message ?? "Terjadi kesalahan saat registrasi.");
      }
    } catch (e) {
      rethrow;
    }
  }
}
