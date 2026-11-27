import 'package:flutter/material.dart';
import '../database/prefs_helper.dart';
import '../models/profil_pkl.dart';
import '../widgets/kartu_ringkasan.dart';

class IsiProfilAwalScreen extends StatefulWidget {
  final String username;
  final VoidCallback onProfilSelesai;
  final VoidCallback onLogout;

  const IsiProfilAwalScreen({
    super.key,
    required this.username,
    required this.onProfilSelesai,
    required this.onLogout,
  });

  @override
  State<IsiProfilAwalScreen> createState() => _IsiProfilAwalScreenState();
}

class _IsiProfilAwalScreenState extends State<IsiProfilAwalScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _nis = TextEditingController();
  final _tempat = TextEditingController();
  final _pembimbingInd = TextEditingController();
  final _pembimbingSek = TextEditingController();

  String? _kelasTerpilih;
  DateTime _mulai = DateTime.now();
  DateTime _selesai = DateTime.now().add(const Duration(days: 90));

  static const _daftarKelas = ['XI RPL 1', 'XI RPL 2'];

  @override
  void dispose() {
    _nama.dispose();
    _nis.dispose();
    _tempat.dispose();
    _pembimbingInd.dispose();
    _pembimbingSek.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal(bool isMulai) async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: isMulai ? _mulai : _selesai,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (hasil != null) {
      setState(() {
        if (isMulai) {
          _mulai = hasil;
        } else {
          _selesai = hasil;
        }
      });
    }
  }

  Future<void> _simpanProfil() async {
    if (!_formKey.currentState!.validate()) return;

    final tglMulai = DateTime(_mulai.year, _mulai.month, _mulai.day);
    final tglSelesai = DateTime(_selesai.year, _selesai.month, _selesai.day);

    if (tglSelesai.isBefore(tglMulai)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tanggal selesai tidak boleh sebelum tanggal mulai'),
        ),
      );
      return;
    }

    final profil = ProfilPkl(
      nama: _nama.text.trim(),
      nis: _nis.text.trim(),
      kelas: _kelasTerpilih!,
      tempatPkl: _tempat.text.trim(),
      pembimbingIndustri: _pembimbingInd.text.trim(),
      pembimbingSekolah: _pembimbingSek.text.trim(),
      tanggalMulai: tglMulai,
      tanggalSelesai: tglSelesai,
    );

    await PrefsHelper.instance.simpanProfil(profil);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Data profil PKL berhasil disimpan')),
    );
    widget.onProfilSelesai();
  }

  String? _wajib(String? v, String label) =>
      (v == null || v.trim().isEmpty) ? '$label wajib diisi' : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lengkapi Data Profil PKL'),
        actions: [
          IconButton(
            tooltip: 'Keluar Akun',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await PrefsHelper.instance.logoutAkun();
              widget.onLogout();
            },
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: Theme.of(context).colorScheme.secondaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  'Selamat datang, ${widget.username}! Silakan lengkapi biodata dan tempat PKL kamu terlebih dahulu sebelum masuk ke beranda.',
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nama,
              decoration: const InputDecoration(
                labelText: 'Nama Lengkap Siswa',
                border: OutlineInputBorder(),
              ),
              validator: (v) => _wajib(v, 'Nama'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _nis,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'NIS',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => _wajib(v, 'NIS'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _kelasTerpilih,
                    decoration: const InputDecoration(
                      labelText: 'Kelas',
                      border: OutlineInputBorder(),
                    ),
                    items: _daftarKelas
                        .map(
                          (k) => DropdownMenuItem(value: k, child: Text(k)),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => _kelasTerpilih = v),
                    validator: (v) =>
                        (v == null || v.isEmpty) ? 'Kelas wajib dipilih' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _tempat,
              decoration: const InputDecoration(
                labelText: 'Tempat PKL (DU/DI)',
                border: OutlineInputBorder(),
              ),
              validator: (v) => _wajib(v, 'Tempat PKL'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _pembimbingInd,
              decoration: const InputDecoration(
                labelText: 'Pembimbing Industri',
                border: OutlineInputBorder(),
              ),
              validator: (v) => _wajib(v, 'Pembimbing industri'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _pembimbingSek,
              decoration: const InputDecoration(
                labelText: 'Pembimbing Sekolah',
                border: OutlineInputBorder(),
              ),
              validator: (v) => _wajib(v, 'Pembimbing sekolah'),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pilihTanggal(true),
                    icon: const Icon(Icons.event_available),
                    label: Text('Mulai:\n${formatTanggalIndo(_mulai)}'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pilihTanggal(false),
                    icon: const Icon(Icons.event_busy),
                    label: Text('Selesai:\n${formatTanggalIndo(_selesai)}'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _simpanProfil,
              icon: const Icon(Icons.arrow_forward),
              label: const Text('Simpan & Masuk ke Beranda'),
            ),
          ],
        ),
      ),
    );
  }
}