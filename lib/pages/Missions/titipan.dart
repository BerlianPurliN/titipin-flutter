import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:titipin/pages/Missions/create_titipan.dart';
import 'package:titipin/widgets/bottom_navbar.dart';

class MissionsPage extends StatelessWidget {
  const MissionsPage({super.key});

  // Tema Warna
  final Color _primaryColor = const Color(0xFFE56A2F);
  final Color _backgroundColor = const Color(0xFFFDFBFA);

  void _showEditPopup(
    BuildContext context,
    String docId,
    Map<String, dynamic> currentData,
  ) {
    TextEditingController namaController = TextEditingController(
      text: currentData['namaBarang'],
    );
    TextEditingController detailController = TextEditingController(
      text: currentData['detail'],
    );
    TextEditingController tipController = TextEditingController(
      text: currentData['tip'].toString(),
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Edit Titipan"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: namaController,
                  decoration: const InputDecoration(labelText: "Nama Barang"),
                ),
                TextField(
                  controller: detailController,
                  decoration: const InputDecoration(
                    labelText: "Detail/Catatan",
                  ),
                ),
                TextField(
                  controller: tipController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Tip (Rp)"),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: _primaryColor),
              onPressed: () async {
                try {
                  await FirebaseFirestore.instance
                      .collection('missions')
                      .doc(docId)
                      .update({
                        'namaBarang': namaController.text.trim(),
                        'detail': detailController.text.trim(),
                        'tip': int.tryParse(tipController.text.trim()) ?? 0,
                      });
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Titipan berhasil diupdate!"),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  print("Error update: $e");
                }
              },
              child: const Text(
                "Simpan",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteConfirmation(BuildContext context, String docId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Hapus Titipan?"),
        content: const Text(
          "Titipan ini akan dihapus permanen dan tidak akan terlihat lagi oleh para kurir.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              try {
                await FirebaseFirestore.instance
                    .collection('missions')
                    .doc(docId)
                    .delete();
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Titipan dihapus."),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              } catch (e) {
                print("Error delete: $e");
              }
            },
            child: const Text(
              "Ya, Hapus",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: 0, // Tab 0 adalah "Tugas yang Diambil"
      child: Scaffold(
        backgroundColor: _backgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          automaticallyImplyLeading: false,
          title: Text(
            "Aktivitas Saya",
            style: TextStyle(color: _primaryColor, fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          // --- DESAIN TAB BAR KAPSUL (PILL STYLE) ---
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(60),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey.shade100, // Background abu-abu muda
                borderRadius: BorderRadius.circular(30), // Bentuk melengkung
              ),
              child: TabBar(
                dividerColor:
                    Colors.transparent, // Menghilangkan garis bawah bawaan
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(30), // Kapsul indikator
                  color: _primaryColor, // Warna kapsul saat dipilih
                  boxShadow: [
                    BoxShadow(
                      color: _primaryColor.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                labelColor: Colors.white, // Teks putih saat dipilih
                unselectedLabelColor:
                    Colors.grey.shade500, // Teks abu-abu saat tidak dipilih
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
                tabs: const [
                  Tab(text: "Tugas Diambil"),
                  Tab(text: "Titipan Saya"),
                ],
              ),
            ),
          ),
        ),
        // --- ISI DARI MASING-MASING TAB ---
        body: TabBarView(
          children: [
            _buildRunnerTab(), // Tampilan Tab 1
            _buildSenderTab(), // Tampilan Tab 2
          ],
        ),
        floatingActionButton: _buildFAB(context),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        bottomNavigationBar: const BottomNavBar(currentIndex: 1),
      ),
    );
  }

  Widget _buildRunnerTab() {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('missions')
          .where('uid_runner', isEqualTo: currentUserId)
          .where('status', whereIn: ['Taken', 'Completed'])
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator(color: _primaryColor));
        }

        if (snapshot.hasError) {
          if (FirebaseAuth.instance.currentUser == null)
            return const SizedBox.shrink();
          return Center(
            child: Text(
              "Cek terminal untuk update Index Firestore:\n${snapshot.error}",
              textAlign: TextAlign.center,
            ),
          );
        }

        final myMissions = snapshot.data?.docs ?? [];

        if (myMissions.isEmpty) {
          return _buildEmptyState("Belum ada tugas yang Anda ambil.");
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(
            24,
            16,
            24,
            100,
          ), // Padding bawah 100 agar tidak tertutup FAB
          itemCount: myMissions.length,
          itemBuilder: (context, index) {
            var data = myMissions[index].data() as Map<String, dynamic>;
            var docId = myMissions[index].id;
            final bool isCompleted = data['status'] == 'Completed';
            final Color themeColor = isCompleted ? Colors.green : _primaryColor;

            return _buildRunnerCard(
              context,
              data,
              docId,
              isCompleted,
              themeColor,
            );
          },
        );
      },
    );
  }

  Widget _buildRunnerCard(
    BuildContext context,
    Map<String, dynamic> data,
    String docId,
    bool isCompleted,
    Color themeColor,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: themeColor.withOpacity(0.2), width: 1.5),
        boxShadow: isCompleted
            ? [
                BoxShadow(
                  color: Colors.green.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : [],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                data['namaBarang'] ?? "Tanpa Nama",
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                "Rp ${data['tip']}",
                style: TextStyle(
                  color: themeColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: themeColor,
                elevation: 0,
              ),
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  '/mission-detail',
                  arguments: {'id': docId, ...data},
                );
              },
              child: Text(
                isCompleted ? "Lihat Riwayat Selesai" : "Lihat Detail Tugas",
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSenderTab() {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('missions')
          .where('uid_sender', isEqualTo: currentUserId)
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator(color: _primaryColor));
        }

        if (snapshot.hasError) {
          if (FirebaseAuth.instance.currentUser == null)
            return const SizedBox.shrink();
          return Center(
            child: Text(
              "Error Titipan Saya:\n${snapshot.error}",
              textAlign: TextAlign.center,
            ),
          );
        }

        final myTitipan = snapshot.data?.docs ?? [];

        if (myTitipan.isEmpty) {
          return _buildEmptyState("Anda belum membuat titipan apapun.");
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(
            24,
            16,
            24,
            100,
          ), // Padding bawah 100 agar tidak tertutup FAB
          itemCount: myTitipan.length,
          itemBuilder: (context, index) {
            var data = myTitipan[index].data() as Map<String, dynamic>;
            var docId = myTitipan[index].id;
            return _buildSenderCard(context, data, docId);
          },
        );
      },
    );
  }

  Widget _buildSenderCard(
    BuildContext context,
    Map<String, dynamic> data,
    String docId,
  ) {
    String status = data['status'] ?? 'Unknown';
    bool canEdit = status == 'Available';

    Color statusColor;
    if (status == 'Available') {
      statusColor = Colors.orange;
    } else if (status == 'Taken') {
      statusColor = Colors.blue;
    } else {
      statusColor = Colors.green;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  data['namaBarang'] ?? "Tanpa Nama",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            "Tip: Rp ${data['tip']}",
            style: TextStyle(color: _primaryColor, fontWeight: FontWeight.bold),
          ),
          const Divider(height: 24),

          if (canEdit)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => _showEditPopup(context, docId, data),
                  icon: const Icon(Icons.edit, size: 18, color: Colors.blue),
                  label: const Text(
                    "Edit",
                    style: TextStyle(color: Colors.blue),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _showDeleteConfirmation(context, docId),
                  icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                  label: const Text(
                    "Hapus",
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ],
            )
          else
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                "Misi sedang/telah diproses. Tidak bisa diubah.",
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_outlined, size: 60, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
          ),
        ],
      ),
    );
  }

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
