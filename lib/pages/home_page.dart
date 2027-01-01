import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../services/supabase_service.dart';
import '../widgets/app_shell.dart';
import '../widgets/service_status.dart';
import '../widgets/status_step.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final controller = TextEditingController();
  String? error;
  bool loading = false;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> search() async {
    final code = controller.text.trim().toUpperCase();

    if (code.isEmpty) {
      setState(() => error = 'Kode servis wajib diisi.');
      return;
    }
    if (!RegExp(r'^SV\d{3,}$').hasMatch(code)) {
      setState(() => error = 'Format kode tidak valid. Contoh: SV001.');
      return;
    }
    if (!isSupabaseConfigured) {
      setState(() =>
          error = 'Database belum dikonfigurasi. Ikuti petunjuk pada README.');
      return;
    }

    setState(() {
      loading = true;
      error = null;
    });

    try {
      final result = await serviceService.findByCode(code);
      if (!mounted) return;
      if (result == null) {
        setState(() =>
            error = 'Kode servis tidak ditemukan. Periksa kembali kode Anda.');
      } else {
        context.go('/servis/$code');
      }
    } catch (e, st) {
      debugPrint('ERROR SUPABASE: $e');
      debugPrintStack(stackTrace: st);
      if (mounted) {
        setState(() => error = 'Gagal mengambil data: $e');
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => AppShell(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 30),
            const Text(
              'Pantau servis perangkat Anda.',
              style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            const Text(
              'Masukkan kode servis untuk melihat perkembangan perbaikan komputer atau laptop.',
            ),
            const SizedBox(height: 30),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Cek status servis',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: controller,
                      textCapitalization: TextCapitalization.characters,
                      onSubmitted: (_) => search(),
                      decoration: const InputDecoration(
                        labelText: 'Kode servis',
                        hintText: 'Contoh: SV001',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                    if (error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(
                          error!,
                          style: const TextStyle(color: Colors.redAccent),
                        ),
                      ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: loading ? null : search,
                        icon: const Icon(Icons.search),
                        label: Text(loading ? 'Mencari...' : 'Cari status'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Alur servis',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                StatusStep('1', 'Diterima'),
                StatusStep('2', 'Dikerjakan'),
                StatusStep('3', 'Selesai'),
                StatusStep('4', 'Diambil'),
              ],
            ),
            const Spacer(),
            const Text(
              'ServisTrack • Kelompok 6 • Universitas Duta Bangsa Surakarta',
              style: TextStyle(color: Colors.white54),
            ),
          ],
        ),
      );
}
