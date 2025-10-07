import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const HimsikaApp());
}

class HimsikaApp extends StatelessWidget {
  const HimsikaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HIMSIKA App',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const MainPage(),
    );
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;

  final List<String> _menuTitles = ['Home', 'Profil', 'Admin Panel'];

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  Widget getPage() {
    switch (_selectedIndex) {
      case 0:
        return const HomeMenuPage();
      case 1:
        return ProfilPage(onDataSaved: () {});
      case 2:
        return const AdminPanelPage();
      default:
        return const Center(child: Text('Halaman belum tersedia'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_menuTitles[_selectedIndex])),
      drawer: Drawer(
        child: ListView(
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Colors.blue),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/himsika_logo.png',
                    height: 80,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'HIMSIKA App',
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              onTap: () {
                setState(() => _selectedIndex = 0);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Profil'),
              onTap: () {
                setState(() => _selectedIndex = 1);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.admin_panel_settings),
              title: const Text('Admin Panel'),
              onTap: () {
                setState(() => _selectedIndex = 2);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.chat),
              title: const Text('Chat'),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Halaman Chat belum tersedia')),
                );
              },
            ),
          ],
        ),
      ),
      body: getPage(),
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profil"),
          BottomNavigationBarItem(
            icon: Icon(Icons.admin_panel_settings),
            label: "Admin",
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}

class HomeMenuPage extends StatelessWidget {
  const HomeMenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> tasks = [
      {"judul": "Kumpulkan laporan divisi", "deadline": "10 Oktober 2025"},
      {"judul": "Rapat koordinasi HIMSIKA", "deadline": "12 Oktober 2025"},
      {"judul": "Upload dokumentasi acara", "deadline": "15 Oktober 2025"},
    ];

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Card(
            color: Colors.blueAccent,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                '"Kembangkan Potensi, Ciptakan Prestasi!"\nTerus berkembang, jangan pernah berhenti belajar.',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            "Tugas yang harus dikerjakan:",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final item = tasks[index];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.assignment),
                    title: Text(item["judul"]!),
                    subtitle: Text("Deadline: ${item["deadline"]}"),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class ProfilPage extends StatefulWidget {
  final VoidCallback onDataSaved;
  const ProfilPage({super.key, required this.onDataSaved});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _numberCtrl = TextEditingController();
  String? selectedGender;
  String? division;
  DateTime birthDate = DateTime.now();
  bool isEditing = true; // awalnya form terbuka

  Future<void> _saveData() async {
    if (_formKey.currentState!.validate()) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('name', _nameCtrl.text);
      await prefs.setString('email', _emailCtrl.text);
      await prefs.setString('number', _numberCtrl.text);
      await prefs.setString('gender', selectedGender ?? '');
      await prefs.setString('division', division ?? '');
      await prefs.setString('tanggal', birthDate.toString());
      if (!mounted) return;
      widget.onDataSaved();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Data berhasil disimpan!')));
      setState(() => isEditing = false); // ubah ke tampilan profil
    }
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _nameCtrl.text = prefs.getString('name') ?? '';
      _emailCtrl.text = prefs.getString('email') ?? '';
      _numberCtrl.text = prefs.getString('number') ?? '';
      selectedGender = prefs.getString('gender');
      division = prefs.getString('division');
      final tgl = prefs.getString('tanggal');
      if (tgl != null) birthDate = DateTime.parse(tgl);
    });
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: isEditing
          ? SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nama Lengkap',
                      ),
                      validator: (val) => val == null || val.isEmpty
                          ? 'Nama wajib diisi'
                          : null,
                    ),
                    TextFormField(
                      controller: _emailCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Email (unsika.ac.id)',
                      ),
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return 'Email wajib diisi';
                        }
                        if (!val.endsWith('@unsika.ac.id')) {
                          return 'Gunakan email dengan domain unsika.ac.id';
                        }
                        return null;
                      },
                    ),
                    TextFormField(
                      controller: _numberCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nomor Anggota (10 digit)',
                      ),
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return 'Nomor wajib diisi';
                        }
                        if (val.length != 10) {
                          return 'Nomor harus 10 digit';
                        }
                        return null;
                      },
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'Jenis Kelamin',
                        prefixIcon: Icon(Icons.wc),
                      ),
                      initialValue: selectedGender,
                      items: const [
                        DropdownMenuItem(
                          value: 'Laki-laki',
                          child: Text('Laki-laki'),
                        ),
                        DropdownMenuItem(
                          value: 'Perempuan',
                          child: Text('Perempuan'),
                        ),
                      ],
                      onChanged: (value) =>
                          setState(() => selectedGender = value),
                      validator: (value) =>
                          value == null ? 'Jenis kelamin harus dipilih' : null,
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'Divisi',
                        prefixIcon: Icon(Icons.group_work),
                      ),
                      initialValue: division,
                      items: const [
                        DropdownMenuItem(
                          value: 'Internal',
                          child: Text('Internal'),
                        ),
                        DropdownMenuItem(
                          value: 'Relasi',
                          child: Text('Relasi'),
                        ),
                        DropdownMenuItem(
                          value: 'Kominfo',
                          child: Text('Kominfo'),
                        ),
                        DropdownMenuItem(
                          value: 'Edukasi',
                          child: Text('Edukasi'),
                        ),
                      ],
                      onChanged: (val) => setState(() => division = val),
                      validator: (val) =>
                          val == null ? 'Divisi harus dipilih' : null,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Tanggal Lahir: ${birthDate.toLocal().toString().split(' ')[0]}',
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.date_range),
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: birthDate,
                              firstDate: DateTime(1980),
                              lastDate: DateTime.now(),
                            );
                            if (picked != null) {
                              setState(() => birthDate = picked);
                            }
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _saveData,
                      child: const Text('Simpan'),
                    ),
                  ],
                ),
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Center(
                        child: Text(
                          "Profil Anggota",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.blueAccent,
                          ),
                        ),
                      ),
                      const Divider(height: 30, thickness: 1),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.person, color: Colors.blueGrey),
                          const SizedBox(width: 10),
                          Text(
                            "Nama: ${_nameCtrl.text}",
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(Icons.email, color: Colors.blueGrey),
                          const SizedBox(width: 10),
                          Text(
                            "Email: ${_emailCtrl.text}",
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(Icons.badge, color: Colors.blueGrey),
                          const SizedBox(width: 10),
                          Text(
                            "Nomor Anggota: ${_numberCtrl.text}",
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(Icons.wc, color: Colors.blueGrey),
                          const SizedBox(width: 10),
                          Text(
                            "Jenis Kelamin: ${selectedGender ?? '-'}",
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(Icons.group_work, color: Colors.blueGrey),
                          const SizedBox(width: 10),
                          Text(
                            "Divisi: ${division ?? '-'}",
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today,
                            color: Colors.blueGrey,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            "Tanggal Lahir: ${birthDate.toLocal().toString().split(' ')[0]}",
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Center(
                        child: Text(
                          "Data berhasil disimpan ✔",
                          style: TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.w500,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
      floatingActionButton: !isEditing
          ? FloatingActionButton(
              onPressed: () {
                setState(() => isEditing = true);
              },
              backgroundColor: Colors.blueAccent,
              child: const Icon(Icons.edit),
            )
          : null,
    );
  }
}

class AdminPanelPage extends StatelessWidget {
  const AdminPanelPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> dummyData = [
      {'label': 'Daftar Pengurus'},
      {'label': 'Agenda Kegiatan'},
      {'label': 'Arsip'},
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: dummyData
          .map(
            (item) => Card(
              child: ListTile(
                leading: const Icon(Icons.folder_shared),
                title: Text(item['label']!),
                subtitle: const Text('Menu belum dikembangkan'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              ),
            ),
          )
          .toList(),
    );
  }
}
