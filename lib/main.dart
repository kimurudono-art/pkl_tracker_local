import 'package:flutter/material.dart';
import 'database/prefs_helper.dart';
import 'screens/beranda_screen.dart';
import 'screens/isi_profil_awal_screen.dart';
import 'screens/logbook_screen.dart';
import 'screens/login_screen.dart';
import 'screens/pengaturan_screen.dart';
import 'screens/presensi_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final temaAwal = await PrefsHelper.instance.getTemaGelap();
  final userAktif = await PrefsHelper.instance.getUserAktif();
  final profil = userAktif != null
      ? await PrefsHelper.instance.getProfil()
      : null;

  runApp(
    PklTrackerApp(
      temaGelapAwal: temaAwal,
      userAwal: userAktif,
      sudahIsiProfilAwal: profil != null,
    ),
  );
}

class PklTrackerApp extends StatefulWidget {
  final bool temaGelapAwal;
  final String? userAwal;
  final bool sudahIsiProfilAwal;

  const PklTrackerApp({
    super.key,
    required this.temaGelapAwal,
    required this.userAwal,
    required this.sudahIsiProfilAwal,
  });

  @override
  State<PklTrackerApp> createState() => _PklTrackerAppState();
}

class _PklTrackerAppState extends State<PklTrackerApp> {
  late bool _temaGelap = widget.temaGelapAwal;
  late String? _userAktif = widget.userAwal;
  late bool _sudahIsiProfil = widget.sudahIsiProfilAwal;

  Future<void> _ubahTema(bool gelap) async {
    await PrefsHelper.instance.setTemaGelap(gelap);
    setState(() => _temaGelap = gelap);
  }

  void _onLoginBerhasil(String username, bool sudahIsiProfil) {
    setState(() {
      _userAktif = username;
      _sudahIsiProfil = sudahIsiProfil;
    });
  }

  void _onProfilSelesai() {
    setState(() => _sudahIsiProfil = true);
  }

  void _onLogout() {
    setState(() {
      _userAktif = null;
      _sudahIsiProfil = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget halamanAktif;
    if (_userAktif == null) {
      halamanAktif = LoginScreen(onLoginBerhasil: _onLoginBerhasil);
    } else if (!_sudahIsiProfil) {
      halamanAktif = IsiProfilAwalScreen(
        username: _userAktif!,
        onProfilSelesai: _onProfilSelesai,
        onLogout: _onLogout,
      );
    } else {
      halamanAktif = HalamanUtama(
        temaGelap: _temaGelap,
        onUbahTema: _ubahTema,
        onLogout: _onLogout,
      );
    }

    return MaterialApp(
      title: 'PKL Tracker Local',
      debugShowCheckedModeBanner: false,
      themeMode: _temaGelap ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.light,
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      home: halamanAktif,
    );
  }
}

class HalamanUtama extends StatefulWidget {
  final bool temaGelap;
  final ValueChanged<bool> onUbahTema;
  final VoidCallback onLogout;

  const HalamanUtama({
    super.key,
    required this.temaGelap,
    required this.onUbahTema,
    required this.onLogout,
  });

  @override
  State<HalamanUtama> createState() => _HalamanUtamaState();
}

class _HalamanUtamaState extends State<HalamanUtama> {
  int _index = 0;
  final _berandaKey = GlobalKey<BerandaScreenState>();

  void _pindahTab(int index) {
    setState(() => _index = index);
    if (index == 0) {
      _berandaKey.currentState?.muatData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final halaman = [
      BerandaScreen(key: _berandaKey, onPindahTab: _pindahTab),
      const PresensiScreen(),
      const LogbookScreen(),
      PengaturanScreen(
        temaGelap: widget.temaGelap,
        onUbahTema: widget.onUbahTema,
        onDataBerubah: () => _berandaKey.currentState?.muatData(),
        onLogout: widget.onLogout,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: halaman,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _pindahTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.fingerprint_outlined),
            selectedIcon: Icon(Icons.fingerprint),
            label: 'Presensi',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Logbook',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Pengaturan',
          ),
        ],
      ),
    );
  }
}