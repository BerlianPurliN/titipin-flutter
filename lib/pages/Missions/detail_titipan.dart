import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';

class MissionDetailPage extends StatefulWidget {
  const MissionDetailPage({super.key});

  @override
  State<MissionDetailPage> createState() => _MissionDetailPageState();
}

class _MissionDetailPageState extends State<MissionDetailPage> {
  final Color _primaryColor = const Color(0xFFE56A2F);
  bool _isLoading = false;

  // Fungsi untuk membuka WhatsApp
  Future<void> _openWhatsApp() async {
    // Karena nomor belum ada, kita arahkan ke URL WhatsApp kosong
    final Uri waUrl = Uri.parse("whatsapp://send");

    try {
      if (await canLaunchUrl(waUrl)) {
        await launchUrl(waUrl);
      } else {
        // Fallback jika aplikasi WA tidak terinstall
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                "Aplikasi WhatsApp tidak ditemukan di perangkat ini.",
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Gagal membuka WhatsApp: $e")));
      }
    }
  }

  // Fungsi menyelesaikan pesanan
  void _selesaikanPesanan(String docId, Map<String, dynamic> missionData) {
    // TAMPILKAN POP-UP KONFIRMASI TERLEBIH DAHULU
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Konfirmasi Pesanan"),
        content: const Text(
          "Apakah Anda yakin pesanan sudah diserahkan kepada pemesan? Saldo tip akan ditambahkan ke akun Anda.",
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext), // Batal, tutup pop-up saja
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () {
              Navigator.pop(dialogContext); // Tutup pop-up konfirmasinya
              _eksekusiPenyelesaian(
                docId,
                missionData,
              ); // Jalankan fungsi database-nya
            },
            child: const Text(
              "Ya, Selesai",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _eksekusiPenyelesaian(
    String docId,
    Map<String, dynamic> missionData,
  ) async {
    setState(() => _isLoading = true);
    try {
      final String runnerId = FirebaseAuth.instance.currentUser!.uid;

      final int tipAmount = missionData['tip'] is String
          ? int.tryParse(missionData['tip']) ?? 0
          : missionData['tip'] ?? 0;

      final batch = FirebaseFirestore.instance.batch();

      final missionRef = FirebaseFirestore.instance
          .collection('missions')
          .doc(docId);
      batch.update(missionRef, {'status': 'Completed'});

      final userRef = FirebaseFirestore.instance
          .collection('users')
          .doc(runnerId);
      batch.update(userRef, {'saldo': FieldValue.increment(tipAmount)});

      await batch.commit();

      if (mounted) {
        setState(() {
          missionData['status'] = 'Completed';
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Pesanan Selesai! Saldo tip telah ditambahkan."),
            backgroundColor: Colors.green,
          ),
        );

        // KEMBALI KE HALAMAN SEBELUMNYA (Daftar Misi)
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal: $e"), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;

    if (args == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text(
            "Detail Tugas",
            style: TextStyle(color: Colors.black),
          ),
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.black),
        ),
        body: const Center(
          child: Text(
            "Waduh, data misi gagal dimuat.\nSilakan kembali ke halaman sebelumnya.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ),
      );
    }
    final Map<String, dynamic> missionData = args as Map<String, dynamic>;
    final String docId = missionData['id'];
    final bool isCompleted = missionData['status'] == 'Completed';

    return Scaffold(
      backgroundColor: const Color(0xFFFDFBFA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: _primaryColor),
        title: Text(
          "Detail Tugas",
          style: TextStyle(color: _primaryColor, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. BAGIAN ATAS: ICON STATUS BESAR
            Center(
              child: Column(
                children: [
                  Icon(
                    isCompleted ? Icons.check_circle : Icons.access_time_filled,
                    size: 100,
                    color: isCompleted ? Colors.green : Colors.orange.shade300,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isCompleted ? "PESANAN SELESAI" : "SEDANG DIKERJAKAN",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isCompleted
                          ? Colors.green
                          : Colors.orange.shade700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // 2. BAGIAN TENGAH: DETAIL MISI
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Barang: ${missionData['namaBarang'] ?? '-'}",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Catatan: ${missionData['detail'] ?? '-'}",
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                  const Divider(height: 32),
                  Row(
                    children: [
                      const Icon(
                        Icons.store_mall_directory_outlined,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "Ambil: ${missionData['pickup']}",
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        color: Colors.redAccent,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "Antar: ${missionData['dropoff']}",
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 32),
                  Text(
                    "Tip: Rp ${missionData['tip']}",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _primaryColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 3. TOMBOL HUBUNGI WA
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: BorderSide(color: Colors.green.shade600),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _openWhatsApp,
              icon: Icon(
                Icons.chat_bubble_outline,
                color: Colors.green.shade600,
              ),
              label: Text(
                "Hubungi Pengirim (WhatsApp)",
                style: TextStyle(
                  color: Colors.green.shade600,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),

      // 4. BAGIAN BAWAH: TOMBOL SELESAIKAN PESANAN
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: _isLoading
              ? const SizedBox(
                  height: 50,
                  child: Center(child: CircularProgressIndicator()),
                )
              : ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isCompleted
                        ? Colors.grey.shade300
                        : _primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  // Jika sudah selesai, tombol dinonaktifkan (null)
                  onPressed: isCompleted
                      ? null
                      : () => _selesaikanPesanan(docId, missionData),
                  icon: Icon(
                    isCompleted ? Icons.check : Icons.done_all,
                    color: isCompleted ? Colors.grey.shade600 : Colors.white,
                  ),
                  label: Text(
                    isCompleted ? "Tugas Selesai" : "Selesaikan Pesanan",
                    style: TextStyle(
                      color: isCompleted ? Colors.grey.shade600 : Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
