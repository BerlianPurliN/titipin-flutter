import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CreateTitipanPage extends StatefulWidget {
  const CreateTitipanPage({super.key});

  @override
  State<CreateTitipanPage> createState() => _CreateTitipanPageState();
}

class _CreateTitipanPageState extends State<CreateTitipanPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Controllers
  final _namaBarangController = TextEditingController();
  final _detailController = TextEditingController();
  final _pickupController = TextEditingController();
  final _dropoffController = TextEditingController();
  final _tipController = TextEditingController();

  // Dropdown State
  String _selectedKategori = 'Makanan';
  final List<String> _kategoriOptions = ['Makanan', 'Dokumen'];

  final Color _primaryColor = const Color(0xFFE56A2F);
  final Color _backgroundColor = const Color(0xFFFDFBFA);

  void _handleSimpan() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        final user = FirebaseAuth.instance.currentUser;

        // 1. Ambil nama user pembuat dari collection 'users'
        // Ini berguna agar di Dashboard nanti kita bisa tampilkan siapa yang minta tolong
        final userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user?.uid)
            .get();
        final username = userDoc.data()?['username'] ?? 'Anonymous';

        // 2. Simpan ke Firestore
        await FirebaseFirestore.instance.collection('missions').add({
          'kategori': _selectedKategori,
          'namaBarang': _namaBarangController.text.trim(),
          'detail': _detailController.text.trim(),
          'pickup': _pickupController.text.trim(),
          'dropoff': _dropoffController.text.trim(),
          'tip': int.parse(_tipController.text.trim()),
          'status': 'Available',
          'uid_sender': user?.uid,
          'uid_runner': null,
          'senderName': username,
          'createdAt': FieldValue.serverTimestamp(),
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Misi berhasil dipublikasikan!")),
          );
          Navigator.pop(context); // Kembali ke Dashboard setelah sukses
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Gagal: ${e.toString()}"),
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _namaBarangController.dispose();
    _detailController.dispose();
    _pickupController.dispose();
    _dropoffController.dispose();
    _tipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: _primaryColor),
        title: Text(
          "Buat Titipan",
          style: TextStyle(color: _primaryColor, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Kategori (Dropdown)
              const Text(
                "Kategori",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedKategori,
                decoration: _buildInputDecoration(hint: "Pilih Kategori"),
                items: _kategoriOptions.map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (newValue) {
                  setState(() {
                    _selectedKategori = newValue!;
                  });
                },
              ),
              const SizedBox(height: 20),

              // Nama Barang
              const Text(
                "Nama Barang",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _namaBarangController,
                decoration: _buildInputDecoration(
                  hint: "Cth: Nasi Goreng Spesial",
                ),
                validator: (value) =>
                    value!.isEmpty ? 'Nama barang tidak boleh kosong' : null,
              ),
              const SizedBox(height: 20),

              // Detail / Catatan
              const Text(
                "Detail / Catatan",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _detailController,
                maxLines: 3,
                decoration: _buildInputDecoration(
                  hint: "Cth: Level 3, tambah telur ceplok ya",
                ),
                validator: (value) =>
                    value!.isEmpty ? 'Detail tidak boleh kosong' : null,
              ),
              const SizedBox(height: 20),

              // Alur Lokasi
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Lokasi Pickup📍",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _pickupController,
                          decoration: _buildInputDecoration(
                            hint: "Cth: Kantin Bu Ani",
                          ),
                          validator: (value) =>
                              value!.isEmpty ? 'Wajib diisi' : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Lokasi Drop-off📦",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _dropoffController,
                          decoration: _buildInputDecoration(
                            hint: "Cth: Gedung 3B",
                          ),
                          validator: (value) =>
                              value!.isEmpty ? 'Wajib diisi' : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Nominal Tip
              const Text(
                "Nominal Tip (Rp)",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _tipController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: _buildInputDecoration(
                  hint: "Cth: 5000",
                  prefixText: "Rp ",
                ),
                validator: (value) {
                  if (value == null || value.isEmpty)
                    return 'Tip tidak boleh kosong';
                  if (int.tryParse(value) == null)
                    return 'Masukkan angka yang valid';
                  return null;
                },
              ),
              const SizedBox(height: 40),

              // Tombol Simpan
              _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Colors.orange,))
                  : ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryColor,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      onPressed: _handleSimpan,
                      child: const Text(
                        "Tugaskan Runner",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper untuk desain input
  InputDecoration _buildInputDecoration({
    required String hint,
    String? prefixText,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixText: prefixText,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _primaryColor, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red),
      ),
    );
  }
}
