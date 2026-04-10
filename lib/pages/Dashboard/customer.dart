import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:titipin/pages/Auth/auth_service.dart';
import 'package:titipin/pages/Missions/create_titipan.dart';
import 'package:titipin/widgets/bottom_navbar.dart';

class CustomerDashboard extends StatefulWidget {
  const CustomerDashboard({super.key});

  @override
  State<CustomerDashboard> createState() => _CustomerDashboardState();
}

class _CustomerDashboardState extends State<CustomerDashboard> {
  // Variabel state untuk tab misi

  // Warna solid kustom sesuai desain
  final Color _primaryColor = const Color(0xFFE56A2F); // Oranye cokelat solid
  final Color _fadedOrangeColor = const Color(0xFFFBE8E0); // Oranye pudar solid
  final Color _fadedCyanColor = const Color(0xFFE1F7F4); // Cyan pudar solid
  final Color _backgroundColor = const Color(0xFFFDFBFA); // Putih gading
  final Color _textSecondaryColor = const Color(0xFF9E9E9E); // Abu-abu

  void _showOwnMissionWarning() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Peringatan"),
        content: const Text(
          "Anda tidak bisa mengambil misi yang Anda buat sendiri.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Oke"),
          ),
        ],
      ),
    );
  }

  void _handleTakeMission(String docId) async {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;

    try {
      await FirebaseFirestore.instance.collection('missions').doc(docId).update(
        {'uid_runner': currentUserId, 'status': 'Taken'},
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Misi berhasil diambil! Cek menu Missions."),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pushReplacementNamed(context, '/missions', arguments: docId);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Gagal mengambil misi: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Header: Profil, Logo, Lonceng
              _buildHeader(),
              const SizedBox(height: 30),

              // 2. Teks Selamat Datang
              _buildGreeting(),
              const SizedBox(height: 30),

              // 3. Dua Tombol Aksi Utama
              _buildMainActionButtons(),
              const SizedBox(height: 30),

              // 4. Daftar Kartu Misi (Data Dummy)
              _buildMissionList(),
              const SizedBox(height: 100), // Ruang untuk FAB dan Nav Bar
            ],
          ),
        ),
      ),

      floatingActionButton: _buildFAB(context),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      bottomNavigationBar: BottomNavBar(currentIndex: 0),
    );
  }

  // Widget Header
  Widget _buildHeader() {
    final user = FirebaseAuth.instance.currentUser;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: _primaryColor.withOpacity(0.3),
                  width: 1.5,
                ),
                image: const DecorationImage(
                  image: NetworkImage(
                    'https://images.unsplash.com/photo-1599566150163-29194dcaad36?q=80&w=400&auto=format&fit=crop',
                  ), // Profil Dummy
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 12),
            FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance
                  .collection('users')
                  .doc(user?.uid)
                  .get(),
              builder: (context, snapshot) {
                String displayName = "PENGGUNA";

                if (snapshot.hasData && snapshot.data!.exists) {
                  displayName = snapshot.data!
                      .get('username')
                      .toString()
                      .toUpperCase();
                }

                return Text(
                  "$displayName!",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _primaryColor,
                  ),
                );
              },
            ),
          ],
        ),
        IconButton(
          icon: Icon(Icons.logout_rounded, color: _primaryColor, size: 28),
          onPressed: () async {
            try {
              await AuthService().logout();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                  (route) => false,
                );
              }
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    "Terjadi kesalahan saat logout: ${e.toString()}",
                  ),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
        ),
      ],
    );
  }

  // Widget Teks Selamat Datang
  Widget _buildGreeting() {
    final user = FirebaseAuth.instance.currentUser;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance
              .collection('users')
              .doc(user?.uid)
              .get(),
          builder: (context, snapshot) {
            String displayName = "PENGGUNA"; // Default jika loading/error

            if (snapshot.hasData && snapshot.data!.exists) {
              displayName = snapshot.data!
                  .get('username')
                  .toString()
                  .toUpperCase();
            }

            return Text(
              "SELAMAT PAGI, $displayName!",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: _textSecondaryColor,
              ),
            );
          },
        ),
        const SizedBox(height: 4),
        Text(
          "Mau cari cuan atau mau titip?",
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: _primaryColor,
          ),
        ),
      ],
    );
  }

  // Widget Dua Tombol Aksi Utama (Warna Solid)
  Widget _buildMainActionButtons() {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    return Row(
      children: [
        Expanded(
          // 1. KITA BUNGKUS KARTU PERTAMA DENGAN STREAMBUILDER
          child: StreamBuilder<DocumentSnapshot>(
            stream: currentUserId != null
                ? FirebaseFirestore.instance
                      .collection('users')
                      .doc(currentUserId)
                      .snapshots()
                : null,
            builder: (context, snapshot) {
              String saldoText = 'Rp ...'; // Teks loading default

              // Jika data berhasil ditarik dari Firestore
              if (snapshot.hasData && snapshot.data!.exists) {
                var userData = snapshot.data!.data() as Map<String, dynamic>;
                var saldo = userData['saldo'] ?? 0;

                // --- LANGKAH 3 (INTL) DITARUH DI SINI ---
                final formatRupiah = NumberFormat.currency(
                  locale: 'id_ID',
                  symbol: 'Rp ',
                  decimalDigits: 0,
                );

                saldoText = formatRupiah.format(saldo);
              }

              return _buildActionButton(
                icon: Icons.wallet_outlined,
                title: saldoText,
                subtitle: 'Saldo Tip',
                backgroundColor: _fadedOrangeColor,
                textColor: _primaryColor,
              );
            },
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildActionButton(
            icon: Icons.shopping_basket_outlined,
            title: 'Buat Titipan',
            subtitle: 'Titip Sekarang',
            backgroundColor: _fadedCyanColor,
            textColor: Colors.cyan[800]!,
          ),
        ),
      ],
    );
  }

  // Helper Widget untuk Tombol Aksi
  Widget _buildActionButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color backgroundColor,
    required Color textColor,
  }) {
    return GestureDetector(
      onTap: () {
        if (title == 'Buat Titipan') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreateTitipanPage()),
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: textColor, size: 32),
            const SizedBox(height: 16),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12, color: textColor),
                ),
                Icon(Icons.arrow_forward, size: 14, color: textColor),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // widget list misi
  Widget _buildMissionList() {
    return StreamBuilder<QuerySnapshot>(
      // Mengambil data dari collection 'missions' urut berdasarkan waktu terbaru
      stream: FirebaseFirestore.instance
          .collection('missions')
          .where('status', isEqualTo: 'Available')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        // 1. Tampilan saat loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.orange),
          );
        }

        // 2. Tampilan jika ada error
        if (snapshot.hasError) {
          print("🚨 ERROR FIRESTORE INDEX: \n${snapshot.error}");
          return Center(child: Text("Terjadi kesalahan: ${snapshot.error}"));
        }

        // 3. Tampilan jika data kosong
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20.0),
              child: Text(
                "Belum ada titipan tersedia. Yuk buat titipan pertama!",
              ),
            ),
          );
        }

        // 4. Data berhasil diambil
        final missions = snapshot.data!.docs;

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: missions.length,
          itemBuilder: (context, index) {
            var missionData = missions[index].data() as Map<String, dynamic>;
            var docId =
                missions[index].id; // ID dokumen untuk proses update nanti

            return _buildMissionCard(missionData, docId);
          },
        );
      },
    );
  }

  // Widget Kartu Misi Kustom
  Widget _buildMissionCard(Map<String, dynamic> data, String docId) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    final bool isMyOwnMission = data['uid_sender'] == currentUserId;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  data['kategori']?.toUpperCase() ?? "UMUM",
                  style: TextStyle(
                    color: _primaryColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                "Rp ${data['tip']}",
                style: TextStyle(
                  color: _primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            data['namaBarang'] ?? "Tanpa Nama",
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            data['detail'] ?? "",
            style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
          ),
          const Divider(height: 24),
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 16,
                color: Colors.grey,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  "${data['pickup']} ➔ ${data['dropoff']}",
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isMyOwnMission
                    ? Colors.grey.shade300
                    : _primaryColor,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                if (isMyOwnMission) {
                  _showOwnMissionWarning(); // Popup yang kita buat sebelumnya
                } else {
                  _handleTakeMission(docId);
                }
              },
              child: Text(
                isMyOwnMission ? "Misi Anda" : "Ambil Misi",
                style: TextStyle(
                  color: isMyOwnMission ? Colors.grey : Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget FAB Kustom
  Widget _buildFAB(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _primaryColor,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          // Shadow utama — natural, tidak terlalu spread
          BoxShadow(
            color: _primaryColor.withOpacity(0.4),
            blurRadius: 8,
            spreadRadius: 0,
            offset: const Offset(0, 4),
          ),
          // Ambient shadow — sangat subtle
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 16,
            spreadRadius: 0,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: FloatingActionButton(
        heroTag: 'missions_fab',
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        backgroundColor: _primaryColor,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        disabledElevation: 0,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreateTitipanPage()),
          );
        },
        // Cukup gunakan child untuk menaruh Icon
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
