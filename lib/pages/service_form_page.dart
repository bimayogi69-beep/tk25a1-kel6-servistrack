import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../services/supabase_service.dart';
import '../widgets/app_shell.dart';
import '../widgets/service_status.dart';

class ServiceFormPage extends StatefulWidget {
  final String? kode;

  const ServiceFormPage({super.key, this.kode});

  @override
  State<ServiceFormPage> createState() => _ServiceFormPageState();
}

class _ServiceFormPageState extends State<ServiceFormPage> {
  final code = TextEditingController();
  final device = TextEditingController();
  final complaint = TextEditingController();
  final cost = TextEditingController();

  String status = 'diterima';
  bool busy = false;

  @override
  void initState() {
    super.initState();
    if (widget.kode != null) loadExisting();
  }

  Future<void> loadExisting() async {
    try {
      final data = await serviceService.getByCode(widget.kode!);
      code.text = data['kode'];
      device.text = data['perangkat'];
      complaint.text = data['keluhan'];
      cost.text = '${data['perkiraan_biaya']}';
      status = data['status'];
      if (mounted) setState(() {});
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal memuat data servis.')),
        );
      }
    }
  }

  @override
  void dispose() {
    code.dispose();
    device.dispose();
    complaint.dispose();
    cost.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (code.text.trim().isEmpty ||
        device.text.trim().isEmpty ||
        complaint.text.trim().isEmpty ||
        (double.tryParse(cost.text) ?? -1) < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lengkapi semua data dengan benar.')),
      );
      return;
    }

    setState(() => busy = true);

    try {
      final data = {
        'kode': code.text.trim().toUpperCase(),
        'perangkat': device.text.trim(),
        'keluhan': complaint.text.trim(),
        'status': status,
        'perkiraan_biaya': double.parse(cost.text),
      };

      if (widget.kode == null) {
        await serviceService.insert(data);
      } else {
        await serviceService.updateDetails(widget.kode!, data);
      }

      if (mounted) context.go('/admin');
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Gagal menyimpan. Pastikan kode unik dan akses admin benar.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AppShell(
        child: ListView(
          shrinkWrap: true,
          children: [
            Text(
              widget.kode == null ? 'Tambah Servis' : 'Edit Servis',
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: code,
              enabled: widget.kode == null,
              decoration: const InputDecoration(
                labelText: 'Kode servis (contoh SV009)',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: device,
              decoration: const InputDecoration(labelText: 'Perangkat'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: complaint,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Keluhan'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: cost,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'Perkiraan biaya (Rp)'),
            ),
            if (widget.kode == null)
              DropdownButtonFormField<String>(
                initialValue: status,
                decoration: const InputDecoration(labelText: 'Status awal'),
                items: statuses
                    .map(
                      (s) => DropdownMenuItem(
                        value: s,
                        child: Text(statusLabel(s)),
                      ),
                    )
                    .toList(),
                onChanged: (v) =>
                    setState(() => status = v ?? 'diterima'),
              ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: busy ? null : save,
              child: Text(busy ? 'Menyimpan...' : 'Simpan'),
            ),
            TextButton(
              onPressed: () => context.go('/admin'),
              child: const Text('Batal'),
            ),
          ],
        ),
      );
}
