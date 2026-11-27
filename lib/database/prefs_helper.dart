import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/profil_pkl.dart';

class PrefsHelper {
  PrefsHelper._();
  static final PrefsHelper instance = PrefsHelper._();

  static const _keyTemaGelap = 'tema_gelap';
  static const _keyDaftarAkun = 'daftar_akun';
  static const _keyUserAktif = 'user_aktif';

  Future<bool> getTemaGelap() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyTemaGelap) ?? false;
  }

  Future<void> setTemaGelap(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyTemaGelap, value);
  }

  // --- AUTENTIKASI AKUN LOKAL ---
  Future<Map<String, String>> _ambilSemuaAkun() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyDaftarAkun);
    if (raw == null || raw.isEmpty) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map((k, v) => MapEntry(k, v.toString()));
  }

  Future<bool> daftarAkun(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final akun = await _ambilSemuaAkun();
    final keyUser = username.trim().toLowerCase();
    if (akun.containsKey(keyUser)) {
      return false; // Username sudah digunakan
    }
    akun[keyUser] = password;
    await prefs.setString(_keyDaftarAkun, jsonEncode(akun));
    await prefs.setString(_keyUserAktif, keyUser);
    return true;
  }

  Future<bool> loginAkun(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final akun = await _ambilSemuaAkun();
    final keyUser = username.trim().toLowerCase();
    if (akun[keyUser] == password) {
      await prefs.setString(_keyUserAktif, keyUser);
      return true;
    }
    return false;
  }

  Future<String?> getUserAktif() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserAktif);
  }

  Future<void> logoutAkun() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUserAktif);
  }

  // --- PROFIL PKL PER AKUN ---
  Future<String> _keyProfilAktif() async {
    final user = await getUserAktif();
    return user != null ? 'profil_pkl_$user' : 'profil_pkl';
  }

  Future<void> simpanProfil(ProfilPkl profil) async {
    final prefs = await SharedPreferences.getInstance();
    final key = await _keyProfilAktif();
    final data = {
      'nama': profil.nama,
      'nis': profil.nis,
      'kelas': profil.kelas,
      'tempatPkl': profil.tempatPkl,
      'pembimbingIndustri': profil.pembimbingIndustri,
      'pembimbingSekolah': profil.pembimbingSekolah,
      'tanggalMulai': profil.tanggalMulai.toIso8601String(),
      'tanggalSelesai': profil.tanggalSelesai.toIso8601String(),
    };
    await prefs.setString(key, jsonEncode(data));
  }

  Future<ProfilPkl?> getProfil() async {
    final prefs = await SharedPreferences.getInstance();
    final key = await _keyProfilAktif();
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return null;
    final m = jsonDecode(raw) as Map<String, dynamic>;
    return ProfilPkl(
      nama: m['nama'] as String,
      nis: m['nis'] as String,
      kelas: m['kelas'] as String,
      tempatPkl: m['tempatPkl'] as String,
      pembimbingIndustri: m['pembimbingIndustri'] as String,
      pembimbingSekolah: m['pembimbingSekolah'] as String,
      tanggalMulai: DateTime.parse(m['tanggalMulai'] as String),
      tanggalSelesai: DateTime.parse(m['tanggalSelesai'] as String),
    );
  }

  Future<void> hapusProfil() async {
    final prefs = await SharedPreferences.getInstance();
    final key = await _keyProfilAktif();
    await prefs.remove(key);
  }
}