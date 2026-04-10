import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:titipin/pages/Auth/login.dart';
import 'package:titipin/pages/Dashboard/customer.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    // Mengambil user yang saat ini sedang login dari Firebase Auth
    final user = FirebaseAuth.instance.currentUser;

    // Proteksi tambahan: jika user null, kembalikan ke Login
    if (user == null) {
      return const LoginPage();
    }

    // Mengambil dokumen user dari Firestore berdasarkan UID
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get(),
      builder: (context, snapshot) {
        // Tampilan loading saat mengambil data dari Firestore
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Colors.white,
            body: Center(child: CircularProgressIndicator(color: Colors.orange,)),
          );
        }

        // Menangani error jika gagal mengambil data
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(child: Text("Terjadi kesalahan: ${snapshot.error}")),
          );
        }

        // Jika data berhasil diambil dan dokumennya ada
        if (snapshot.hasData && snapshot.data!.exists) {
          final userData = snapshot.data!.data() as Map<String, dynamic>;
          final role = userData['role'];

          // TODO: Sesuaikan logika Role ini dengan kebutuhan aplikasi TITIPIN
          if (role == 'Customer') {
            return const CustomerDashboard();
          } else if (role == 'Admin') {
            return const Scaffold(body: Center(child: Text("Halaman Utama Admin (WIP)")));
          } else {
             return const Scaffold(body: Center(child: Text("Role pengguna tidak valid.")));
          }
        }

        // Fallback jika user ada di Firebase Auth tapi tidak punya dokumen di Firestore (Users Collection)
        return const Scaffold(
          body: Center(
            child: Text("Data pengguna tidak ditemukan di database."),
          ),
        );
      },
    );
  }
}
