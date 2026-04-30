import 'dart:convert';
import 'dart:math'; // <--- TAMBAHKAN BARIS INI DI SINI
import 'dart:typed_data'; 
import 'package:shared_preferences/shared_preferences.dart';
import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(
    DevicePreview(
      enabled: !kReleaseMode,
      builder: (context) => const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      useInheritedMediaQuery: true,
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,
      title: 'UPH HealthAI',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      // PERUBAHAN DISINI: Jangan langsung ke MainPage, tapi ke Satpam dulu
      home: const SplashPage(), 
    );
  }
}

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _cekLoginAwal();
  }

  void _cekLoginAwal() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool('is_logged_in') ?? false;

    if (isLoggedIn) {
      Navigator.pushReplacement(
        context, 
        MaterialPageRoute(builder: (context) => const MainPage())
      );
    } else {
      // Kalau belum, lempar ke Halaman Login Khusus
      Navigator.pushReplacement(
        context, 
        MaterialPageRoute(builder: (context) => const LoginPage())
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.health_and_safety, size: 80, color: Colors.white),
            const SizedBox(height: 20),
            const Text("MediLife AI", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 20),
            const CircularProgressIndicator(color: Colors.white), // Loading muter-muter
          ],
        ),
      ),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _userController = TextEditingController();
  final _passController = TextEditingController();
  bool _isRegisterMode = false;

  Future<void> _prosesLoginAtauRegister() async {
    final prefs = await SharedPreferences.getInstance();
    
    if (_isRegisterMode) {
      if (_userController.text.isEmpty || _passController.text.isEmpty) return;
      
      await prefs.setString('saved_username', _userController.text);
      await prefs.setString('saved_password', _passController.text);
      
      // Auto Login setelah daftar
      await prefs.setBool('is_logged_in', true);
      await prefs.setString('username', _userController.text);

      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const MainPage()));
      
    } else {
      final savedUser = prefs.getString('saved_username');
      final savedPass = prefs.getString('saved_password');

      if (_userController.text == savedUser && _passController.text == savedPass) {
        await prefs.setBool('is_logged_in', true);
        await prefs.setString('username', savedUser!);
        
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const MainPage()));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Username/Password Salah!"), backgroundColor: Colors.red));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal.shade50,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(_isRegisterMode ? Icons.person_add : Icons.lock_person, size: 80, color: Colors.teal),
              const SizedBox(height: 20),
              Text(_isRegisterMode ? "Buat Akun Baru" : "Silakan Login", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.teal)),
              const SizedBox(height: 30),
              TextField(controller: _userController, decoration: const InputDecoration(labelText: "Username", border: OutlineInputBorder(), prefixIcon: Icon(Icons.person))),
              const SizedBox(height: 15),
              TextField(controller: _passController, obscureText: true, decoration: const InputDecoration(labelText: "Password", border: OutlineInputBorder(), prefixIcon: Icon(Icons.lock))),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _prosesLoginAtauRegister,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 15)),
                  child: Text(_isRegisterMode ? "DAFTAR" : "MASUK"),
                ),
              ),
              TextButton(
                onPressed: () => setState(() => _isRegisterMode = !_isRegisterMode),
                child: Text(_isRegisterMode ? "Sudah punya akun? Login" : "Belum punya akun? Daftar"),
              )
            ],
          ),
        ),
      ),
    );
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const HomeFeaturePage(),      
    const NutritionFeaturePage(), 
    const JournalFeaturePage(),   
    const ProfileFeaturePage(),   
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu_outlined),
            selectedIcon: Icon(Icons.restaurant_menu),
            label: 'Diet',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_edu_outlined),
            selectedIcon: Icon(Icons.history_edu),
            label: 'Jurnal',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

// === HALAMAN 1: HOME (CEK KESEHATAN & INFO) ===
class HomeFeaturePage extends StatefulWidget {
  const HomeFeaturePage({super.key});

  @override
  State<HomeFeaturePage> createState() => _HomeFeaturePageState();
}

class _HomeFeaturePageState extends State<HomeFeaturePage> {
  String _namaUser = "User"; // Default sementara loading

  @override
  void initState() {
    super.initState();
    _ambilNamaUser();
  }

  // Fungsi untuk mengambil nama dari memori HP
  void _ambilNamaUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      // Ambil 'username', kalau null pakai 'Teman'
      _namaUser = prefs.getString('username') ?? "Teman";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("UPH HealthAI"), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Kartu Sambutan
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Colors.teal, Colors.teal.shade200]),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // BAGIAN INI YANG BERUBAH DINAMIS
                Text("Halo, $_namaUser! 👋", style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 5),
                const Text("Apa yang kamu rasakan hari ini?", style: TextStyle(color: Colors.white70)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          
          const Text("Fitur AI", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 10),
          
          Row(
            children: [
              // Tombol 1: Cek Gejala (Kirim mode 'diagnosa')
              _buildMenuCard(
                context, 
                Icons.medical_services, 
                "Cek Gejala", 
                Colors.orange, 
                const ChatDoctorPage(mode: 'diagnosa') // <--- Perhatikan ini
              ), 
              
              const SizedBox(width: 10),
              
              // Tombol 2: Info Penyakit (Kirim mode 'info')
              _buildMenuCard(
                context, 
                Icons.search, 
                "Info Penyakit", 
                Colors.blue, 
                const ChatDoctorPage(mode: 'info') // <--- Perhatikan ini
              ), 
            ],
          ),
          
          const SizedBox(height: 10),

          Row(
            children: [
              _buildMenuCard(context, Icons.camera_alt, "Scan Makanan", Colors.purple, const FoodLensPage()), 
              const SizedBox(width: 10),
              const Expanded(child: SizedBox()), 
            ],
          ),
        ], 
      ),
    );
  }

  // Fungsi helper untuk membuat kartu menu
  Widget _buildMenuCard(BuildContext context, IconData icon, String title, Color color, Widget destinationPage) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => destinationPage),
          );
        },
        child: Container(
          height: 100,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: color),
              const SizedBox(height: 5),
              Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}

// === HALAMAN 2: DIET ===
class NutritionFeaturePage extends StatefulWidget {
  const NutritionFeaturePage({super.key});

  @override
  State<NutritionFeaturePage> createState() => _NutritionFeaturePageState();
}

class _NutritionFeaturePageState extends State<NutritionFeaturePage> {
  final GeminiApiService apiService = GeminiApiService();

  // Variables (Nouns)
  final TextEditingController weightController = TextEditingController();
  final TextEditingController heightController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  
  String selectedDietTarget = 'Turun Berat Badan (Defisit Kalori)';
  String selectedGender = 'Laki-laki'; // Tambahan: Default jenis kelamin
  String dietPlanResult = "";
  bool loadingStatus = false;

  final List<String> targetList = [
    'Turun Berat Badan (Defisit Kalori)',
    'Menambah Otot (Bulking)',
    'Jaga Berat Badan (Maintain)',
    'Diet Rendah Gula (Diabetes Friendly)',
  ];

  final List<String> genderList = ['Laki-laki', 'Perempuan']; // Daftar jenis kelamin

  // Function (Verb)
  Future<void> generateDietPlan() async {
    if (weightController.text.isEmpty || heightController.text.isEmpty || ageController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Harap isi semua data profil tubuh!")),
      );
      return;
    }

    setState(() {
      loadingStatus = true;
      dietPlanResult = "";
    });

    try {
      final promptText = """
      Bertindaklah sebagai Ahli Gizi Profesional. Buatkan rencana diet personal yang mendetail.
      
      Data Pasien:
      - Jenis Kelamin: $selectedGender
      - Berat: ${weightController.text} kg
      - Tinggi: ${heightController.text} cm
      - Umur: ${ageController.text} tahun
      - Target: $selectedDietTarget

      Instruksi Format:
      1. JANGAN gunakan tabel.
      2. Gunakan urutan nomor (1, 2, 3, dst) dan poin-poin Markdown yang rapi.
      3. Gunakan Bold (**) untuk judul bagian.
      4. Gunakan bahasa Indonesia yang ramah dan mudah dipahami.

      Tugas:
      1. **Analisis Kebutuhan Energi:** Hitung perkiraan BMR dan TDEE berdasarkan jenis kelamin dan data tubuh. Jelaskan secara singkat.
      2. **Rencana Makan (3 Hari):** Berikan contoh menu Sarapan, Makan Siang, dan Makan Malam yang bervariasi menggunakan bahan lokal Indonesia.
      3. **Tips Khusus:** Berikan saran tambahan terkait hidrasi atau pola hidup sesuai target $selectedDietTarget.
      4. **Estimasi Kalori:** Berikan total rata-rata kalori harian yang disarankan.
      """;

      final generatedResponse = await apiService.generateTextResponse(promptText);
      
      if (!mounted) return;
      setState(() {
        dietPlanResult = generatedResponse;
      });

    } catch (exception) {
      setState(() {
        dietPlanResult = "Gagal membuat rencana: $exception";
      });
    } finally {
      setState(() {
        loadingStatus = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Rencana Makan Pintar 🥗"),
        backgroundColor: Colors.green.shade100,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                dietPlanResult = "";
                weightController.clear();
                heightController.clear();
                ageController.clear();
              });
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Padding(
                padding: const EdgeInsets.all(15.0),
                child: Column(
                  children: [
                    const Text("Profil Tubuh Kamu", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: weightController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: "BB (kg)", border: OutlineInputBorder()),
                          ),
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: TextField(
                            controller: heightController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: "TB (cm)", border: OutlineInputBorder()),
                          ),
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: TextField(
                            controller: ageController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: "Umur", border: OutlineInputBorder()),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Dropdown Jenis Kelamin
                    DropdownButtonFormField<String>(
                      value: selectedGender,
                      decoration: const InputDecoration(labelText: "Jenis Kelamin", border: OutlineInputBorder()),
                      items: genderList.map((String gender) {
                        return DropdownMenuItem(value: gender, child: Text(gender));
                      }).toList(),
                      onChanged: (val) => setState(() => selectedGender = val!),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: selectedDietTarget,
                      decoration: const InputDecoration(labelText: "Target Kesehatan", border: OutlineInputBorder()),
                      items: targetList.map((String value) {
                        return DropdownMenuItem(value: value, child: Text(value, style: const TextStyle(fontSize: 14)));
                      }).toList(),
                      onChanged: (newValue) => setState(() => selectedDietTarget = newValue!),
                    ),
                    const SizedBox(height: 15),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: loadingStatus ? null : generateDietPlan,
                        icon: loadingStatus 
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) 
                          : const Icon(Icons.auto_awesome),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green, 
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12)
                        ),
                        label: Text(loadingStatus ? "Sedang Meracik Menu..." : "Buatkan Rencana Makan!"),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: dietPlanResult.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.restaurant_menu, size: 80, color: Colors.grey.shade300),
                          const SizedBox(height: 10),
                          const Text("Dapatkan menu diet personalmu di sini!", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    )
                  : Container(
                      padding: const EdgeInsets.all(15),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: Colors.green.shade200),
                      ),
                      child: SingleChildScrollView(
                        child: MarkdownBody(data: dietPlanResult),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// === HALAMAN 3: JURNAL ===
class JournalFeaturePage extends StatefulWidget {
  const JournalFeaturePage({super.key});

  @override
  State<JournalFeaturePage> createState() => _JournalFeaturePageState();
}

class _JournalFeaturePageState extends State<JournalFeaturePage> {
  // List untuk menampung data jurnal
  List<Map<String, dynamic>> _journalList = [];

  @override
  void initState() {
    super.initState();
    _loadJurnal(); // Load data saat halaman dibuka
  }

  // 1. Fungsi Membaca Data dari HP
  Future<void> _loadJurnal() async {
    final prefs = await SharedPreferences.getInstance();
    final String? dataString = prefs.getString('health_journal');
    
    if (dataString != null) {
      // Ubah string JSON kembali menjadi List
      setState(() {
        _journalList = List<Map<String, dynamic>>.from(jsonDecode(dataString));
      });
    }
  }

  // 2. Fungsi Menambah Catatan Baru
  Future<void> _tambahJurnal(Map<String, dynamic> dataBaru) async {
    setState(() {
      // Masukkan ke urutan paling atas (index 0) biar yang terbaru muncul duluan
      _journalList.insert(0, dataBaru);
    });
    
    // Simpan ke HP
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('health_journal', jsonEncode(_journalList));
  }

  // 3. Fungsi Menghapus Catatan
  Future<void> _hapusJurnal(int index) async {
    setState(() {
      _journalList.removeAt(index);
    });
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('health_journal', jsonEncode(_journalList));
  }

  // 4. Form Dialog untuk Input Data
  void _showAddDialog() {
    final noteController = TextEditingController();
    final bbController = TextEditingController();
    String selectedMood = 'Sehat 💪'; // Default

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Catat Kondisi Hari Ini"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Pilihan Mood/Kondisi
                DropdownButtonFormField<String>(
                  value: selectedMood,
                  items: ['Sehat 💪', 'Sakit 😷', 'Lelah 😴', 'Stress 🤯', 'Pusing 🤕']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (val) => selectedMood = val!,
                  decoration: const InputDecoration(labelText: "Kondisi Tubuh"),
                ),
                const SizedBox(height: 10),
                // Input Berat Badan
                TextField(
                  controller: bbController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Berat Badan (kg)", hintText: "Contoh: 60"),
                ),
                const SizedBox(height: 10),
                // Input Catatan
                TextField(
                  controller: noteController,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: "Keluhan / Catatan", border: OutlineInputBorder()),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal"),
            ),
            ElevatedButton(
              onPressed: () {
                // Buat Data Map
                final now = DateTime.now();
                // Format tanggal sederhana: 16 Jan 2026
                final dateString = "${now.day}/${now.month}/${now.year} - ${now.hour}:${now.minute}";
                
                final newData = {
                  'date': dateString,
                  'mood': selectedMood,
                  'bb': bbController.text.isEmpty ? '-' : '${bbController.text} kg',
                  'note': noteController.text.isEmpty ? 'Tidak ada catatan' : noteController.text,
                };

                _tambahJurnal(newData);
                Navigator.pop(context);
              },
              child: const Text("Simpan"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Rekam Medis Harian 📔"),
        backgroundColor: Colors.blue.shade100,
      ),
      // Tampilkan List
      body: _journalList.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history_edu, size: 80, color: Colors.grey.shade300),
                  const SizedBox(height: 10),
                  const Text("Belum ada riwayat kesehatan.\nTekan + untuk mencatat.", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: _journalList.length,
              itemBuilder: (context, index) {
                final data = _journalList[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  elevation: 2,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.blue.shade50,
                      child: Text(data['mood'].split(' ').last, style: const TextStyle(fontSize: 20)), // Ambil Emojinya saja
                    ),
                    title: Text(data['mood'], style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("📅 ${data['date']}"),
                        Text("📝 ${data['note']}"),
                        if (data['bb'] != '-') Text("⚖️ Berat: ${data['bb']}", style: TextStyle(color: Colors.green.shade700, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _hapusJurnal(index),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

// === HALAMAN 4: PROFIL ===
class ProfileFeaturePage extends StatefulWidget {
  const ProfileFeaturePage({super.key});

  @override
  State<ProfileFeaturePage> createState() => _ProfileFeaturePageState();
}

class _ProfileFeaturePageState extends State<ProfileFeaturePage> {
  String _userName = "";

  @override
  void initState() {
    super.initState();
    _loadNama();
  }

  void _loadNama() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userName = prefs.getString('username') ?? "User";
    });
  }

  void _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', false); // Hapus sesi login

    // Tendang balik ke Halaman Login Awal
    // pushReplacement menghapus tombol 'Back' biar user gak bisa balik tanpa login
    Navigator.of(context, rootNavigator: true).pushReplacement(
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Profil Saya")),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircleAvatar(radius: 60, backgroundColor: Colors.teal, child: Icon(Icons.person, size: 60, color: Colors.white)),
              const SizedBox(height: 20),
              Text("Halo, $_userName!", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const Text("Member MediLife Premium", style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 30),
              
              // Kartu Info Status
              Card(
                color: Colors.teal.shade50,
                child: const ListTile(
                  leading: Icon(Icons.verified_user, color: Colors.teal),
                  title: Text("Akun Terverifikasi"),
                  subtitle: Text("Data kesehatan tersimpan aman di perangkat ini."),
                ),
              ),
              
              const Spacer(),
              
              // Tombol Logout
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _logout,
                  icon: const Icon(Icons.logout),
                  label: const Text("KELUAR / LOGOUT"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade100, 
                    foregroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(vertical: 15)
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// === HALAMAN KHUSUS CHAT DOKTER ===
class ChatDoctorPage extends StatefulWidget {
  // Tambahkan variabel ini untuk menerima 'Misi'
  final String mode; // Isinya nanti 'diagnosa' atau 'info'

  const ChatDoctorPage({super.key, required this.mode});

  @override
  State<ChatDoctorPage> createState() => _ChatDoctorPageState();
}

class _ChatDoctorPageState extends State<ChatDoctorPage> {
  final GeminiApiService apiService = GeminiApiService();

  // Variables (Nouns) - Sudah konsisten
  final TextEditingController messageInputController = TextEditingController();
  final ScrollController chatScrollController = ScrollController();
  final List<Map<String, String>> chatMessageHistory = [];
  bool loadingStatus = false;
  String userName = "Teman";

  @override
  void initState() {
    super.initState();
    fetchUserDetails();
  }

  // Function (Verb)
  Future<void> fetchUserDetails() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      userName = prefs.getString('username') ?? "Teman";
    });
  }

  // Function (Verb)
  Future<void> submitMessage() async {
    if (messageInputController.text.isEmpty) return;

    setState(() {
      chatMessageHistory.add({"role": "user", "text": messageInputController.text});
      loadingStatus = true;
    });

    scrollChatToBottom();
    final userQuestion = messageInputController.text;
    messageInputController.clear();

    try {
      String historyContext = "";
      for (var chat in chatMessageHistory) {
        historyContext += "${chat['role'] == 'user' ? 'User' : 'AI'}: ${chat['text']}\n";
      }

      String systemInstruction = "";

      if (widget.mode == 'diagnosa') {
        systemInstruction = """
        Peran: Kamu adalah 'Dr. AI', dokter virtual profesional.
        Tugas: Mendiagnosa keluhan pasien bernama $userName.
        
        Aturan:
        1. Analisis keluhan pasien (Penyebab, Perawatan, Tanda Bahaya).
        2. Gunakan bahasa yang empatik dan menenangkan.
        3. Ingat konteks percakapan sebelumnya:
        $historyContext
        """;
      } else {
        systemInstruction = """
        Peran: Kamu adalah 'Ensiklopedia Medis Pintar'.
        Tugas: Menjelaskan informasi penyakit kepada $userName secara lengkap.
        
        Aturan:
        1. JANGAN mendiagnosa user. Fokus pada definisi, gejala umum, penyebab, dan pencegahan penyakit yang ditanyakan.
        2. Gunakan gaya bahasa edukatif, jelas, dan terstruktur (seperti dosen/wiki).
        3. Jika user bertanya "Saya sakit apa?", jawab: "Silakan gunakan fitur Cek Gejala untuk diagnosa."
        4. Ingat konteks:
        $historyContext
        """;
      }

      final promptText = "$systemInstruction\n\nPertanyaan Baru: $userQuestion";
      
      // Pemanggilan menggunakan API Service (Support Load Balancing)
      final aiResponse = await apiService.generateTextResponse(promptText);
      
      if (!mounted) return;

      setState(() {
        chatMessageHistory.add({"role": "model", "text": aiResponse});
      });
    } catch (exception) {
      if (!mounted) return;
      setState(() {
        chatMessageHistory.add({"role": "model", "text": "Error: $exception"});
      });
    } finally {
      if (!mounted) return;
      setState(() {
        loadingStatus = false;
      });
      scrollChatToBottom();
    }
  }

  // Function (Verb)
  void scrollChatToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (chatScrollController.hasClients) {
        chatScrollController.animateTo(
          chatScrollController.position.maxScrollExtent, 
          duration: const Duration(milliseconds: 300), 
          curve: Curves.easeOut
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isDiagnosa = widget.mode == 'diagnosa';
    final String judul = isDiagnosa ? "Konsultasi Dokter 🩺" : "Ensiklopedia Penyakit 📚";
    final String sapaan = isDiagnosa 
        ? "Halo $userName! Keluhan apa yang kamu rasakan?" 
        : "Halo $userName! Mau cari info penyakit apa?";
    final String hint = isDiagnosa ? "Contoh: Kepala pusing..." : "Contoh: Diabetes, Tifus...";

    return Scaffold(
      appBar: AppBar(
        title: Text(judul),
        backgroundColor: isDiagnosa ? Colors.teal.shade100 : Colors.blue.shade100,
      ),
      body: Column(
        children: [
          Expanded(
            child: chatMessageHistory.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(30.0),
                      child: Text(sapaan, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey, fontSize: 16)),
                    ),
                  )
                : ListView.builder(
                    controller: chatScrollController,
                    padding: const EdgeInsets.all(15),
                    itemCount: chatMessageHistory.length,
                    itemBuilder: (context, index) {
                      final chat = chatMessageHistory[index];
                      final isUser = chat['role'] == 'user';
                      return Align(
                        alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 5),
                          padding: const EdgeInsets.all(15),
                          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
                          decoration: BoxDecoration(
                            color: isUser ? (isDiagnosa ? Colors.teal : Colors.blue) : Colors.white,
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 5)],
                          ),
                          child: isUser
                              ? Text(chat['text']!, style: const TextStyle(color: Colors.white))
                              : MarkdownBody(data: chat['text']!),
                        ),
                      );
                    },
                  ),
          ),
          if (loadingStatus) const LinearProgressIndicator(), 
          Container(
            padding: const EdgeInsets.all(10),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: messageInputController,
                    decoration: InputDecoration(
                      hintText: hint,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(25)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    ),
                    onSubmitted: (_) => submitMessage(),
                  ),
                ),
                const SizedBox(width: 10),
                FloatingActionButton(
                  mini: true,
                  onPressed: loadingStatus ? null : submitMessage,
                  backgroundColor: isDiagnosa ? Colors.teal : Colors.blue,
                  child: const Icon(Icons.send, color: Colors.white),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class FoodLensPage extends StatefulWidget {
  const FoodLensPage({super.key});

  @override
  State<FoodLensPage> createState() => _FoodLensPageState();
}

class _FoodLensPageState extends State<FoodLensPage> {
  // Panggil service API yang sudah dibuat di bawah
  final GeminiApiService apiService = GeminiApiService();
  
  // Variables (Nouns)
  Uint8List? imageByteData; 
  String analysisResult = "";
  bool loadingStatus = false;

  // Function (Verb)
  Future<void> selectImageFromGallery() async {
    final picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      
      setState(() {
        imageByteData = bytes;
        analysisResult = ""; 
      });
    }
  }

  // Function (Verb)
  Future<void> analyzeFoodImage() async {
    if (imageByteData == null) return;

    setState(() {
      loadingStatus = true;
      analysisResult = "";
    });

    try {
      // PROMPT BARU: Meminta format urutan nomor, JANGAN tabel.
      final promptText = """
      Bertindaklah sebagai Ahli Gizi AI Profesional. Analisis gambar makanan ini dengan teliti.
      
      JANGAN gunakan format tabel. JANGAN berikan jawaban yang terlalu singkat.
      
      Berikan output dalam bentuk URUTAN NOMOR (1, 2, 3, dst) yang rapi menggunakan Markdown.
      Gunakan Bold (**) untuk judul poin agar mudah dibaca.
      
      Uraikan poin-poin berikut secara detail dan informatif:
      
      1.  **Nama Makanan:** Tebak nama makanan dalam gambar dengan akurat (gunakan bahasa Indonesia yang umum).
      2.  **Estimasi Kalori:** Berikan estimasi total kalori yang terkandung dalam porsi di gambar tersebut beserta penjelasannya.
      3.  **Kandungan Gizi Utama:** Jelaskan secara mendetail rincian perkiraan kandungan Karbohidrat, Protein, dan Lemak. Uraikan juga jika ada vitamin atau mineral penting yang menonjol.
      4.  **Analisis Kesehatan:** Berikan ulasan nutrisi apakah makanan ini sehat/seimbang. Jelaskan dampak positif atau negatifnya bagi tubuh berdasarkan komposisinya.
      5.  **Kesimpulan & Rating:** Berikan rating kesehatan antara 1-10 beserta alasan kuat mengapa makanan ini mendapatkan rating tersebut.
      
      Jika gambar yang dikirimkan jelas-jelas bukan makanan, cukup katakan: "Maaf, ini bukan gambar makanan."
      """;

      // Gunakan fungsi khusus gambar dari API Service (logika retry tetap jalan)
      final aiResponse = await apiService.generateImageAndTextResponse(promptText, imageByteData!);

      if (!mounted) return;

      setState(() {
        // AI sekarang akan memberikan hasil berurutan yang lebih enak dibaca
        analysisResult = aiResponse;
      });

      // Scroll otomatis ke bawah agar hasil terlihat (opsional, tapi bagus untuk UX)
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Pastikan SingleChildScrollView kamu punya ScrollController jika ingin ini
        // Jika tidak, abaikan bagian scroll ini.
      });

    } catch (exception) {
      if (!mounted) return;
      setState(() {
        analysisResult = "Maaf, gagal menganalisis gambar. $exception";
      });
    } finally {
      if (!mounted) return;
      setState(() {
        loadingStatus = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Food Lens 📸"), 
        backgroundColor: Colors.orange.shade100
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Area Preview Gambar
            Container(
              height: 250,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.grey),
              ),
              child: imageByteData == null
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.fastfood, size: 50, color: Colors.grey),
                        const SizedBox(height: 10),
                        const Text("Belum ada foto makanan"),
                        const SizedBox(height: 10),
                        ElevatedButton.icon(
                          onPressed: selectImageFromGallery,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.photo_library),
                          label: const Text("Pilih Foto (Galeri)"),
                        ),
                      ],
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Image.memory(imageByteData!, fit: BoxFit.cover),
                    ),
            ),
            
            const SizedBox(height: 20),

            // Tombol Analisis
            if (imageByteData != null)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: loadingStatus ? null : analyzeFoodImage,
                  icon: loadingStatus 
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) 
                    : const Icon(Icons.auto_awesome),
                  label: Text(loadingStatus ? "Sedang Menganalisis..." : "Cek Kalori Sekarang!"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            
            const SizedBox(height: 20),

            // Hasil Analisis
            if (analysisResult.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(15),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.orange.shade200),
                  boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 5)],
                ),
                child: MarkdownBody(data: analysisResult),
              ),
          ],
        ),
      ),
    );
  }
}

class GeminiApiService {
  final List<String> apiKeyCollection = [
    'API GEMINI KALIAN', // Key 1
    'API GEMINI KALIAN', // Key 2
    'API GEMINI KALIAN', // Key 3
  ];
  final int maximumRetryCount = 3;

  String selectRandomApiKey() {
    final randomGenerator = Random();
    final randomIndex = randomGenerator.nextInt(apiKeyCollection.length);
    return apiKeyCollection[randomIndex];
  }

  Future<String> generateTextResponse(String promptText) async {
    for (int currentAttempt = 0; currentAttempt < maximumRetryCount; currentAttempt++) {
      try {
        final selectedKey = selectRandomApiKey();
        final aiModel = GenerativeModel(model: 'gemini-2.5-flash-lite', apiKey: selectedKey);
        final promptContent = [Content.text(promptText)];
        final responseResult = await aiModel.generateContent(promptContent);
        return responseResult.text ?? "No response generated.";
      } catch (error) {
        final errorMessage = error.toString();
        if ((errorMessage.contains('503') || errorMessage.contains('429')) && currentAttempt < maximumRetryCount - 1) {
          final delayDuration = Duration(milliseconds: (currentAttempt + 1) * 1500);
          print("⚠️ Retrying in ${delayDuration.inSeconds} seconds... (Attempt ${currentAttempt + 1})");
          await Future.delayed(delayDuration);
          continue; 
        }
        throw Exception("Error: $errorMessage");
      }
    }
    throw Exception("Service is temporarily unavailable.");
  }

  Future<String> generateImageAndTextResponse(String promptText, Uint8List imageBytes) async {
    for (int currentAttempt = 0; currentAttempt < maximumRetryCount; currentAttempt++) {
      try {
        final selectedKey = selectRandomApiKey();
        final aiModel = GenerativeModel(model: 'gemini-2.5-flash-lite', apiKey: selectedKey);
        final textPart = TextPart(promptText);
        final imagePart = DataPart('image/jpeg', imageBytes);
        final promptContent = [Content.multi([textPart, imagePart])];
        final responseResult = await aiModel.generateContent(promptContent);
        return responseResult.text ?? "No response generated.";
      } catch (error) {
        final errorMessage = error.toString();
        if ((errorMessage.contains('503') || errorMessage.contains('429')) && currentAttempt < maximumRetryCount - 1) {
          final delayDuration = Duration(milliseconds: (currentAttempt + 1) * 1500);
          await Future.delayed(delayDuration);
          continue; 
        }
        throw Exception("Error: $errorMessage");
      }
    }
    throw Exception("Service is temporarily unavailable.");
  }
}