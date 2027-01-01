import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/service_record.dart';
import '../providers/auth_provider.dart';
import '../services/supabase_service.dart';
import '../widgets/app_shell.dart';
import '../widgets/service_status.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  Future<List<ServiceRecord>> load() => serviceService.getAll();

  Future<void> changeStatus(ServiceRecord row, String next) async {
    if (!isNextStatus(row.status, next)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Status hanya boleh maju satu tahap.')),
      );
      return;
    }

    try {
      await serviceService.updateStatus(row.kode, next);
      if (mounted) setState(() {});
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal mengubah status. Periksa hak akses admin.'),
          ),
        );
      }
    }
  }

  Future<void> delete(String kode) async {
    try {
      await serviceService.delete(kode);
      if (mounted) setState(() {});
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menghapus data servis.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) =>
      Consumer<AuthProvider>(builder: (context, auth, _) {
        if (!auth.signedIn) {
          return const AppShell(
            child: Center(
              child: Text('Silakan login sebagai administrator.'),
            ),
          );
        }

        return AppShell(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Dashboard Admin',
                      style:
                          TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: () => context.go('/admin/tambah'),
                    icon: const Icon(Icons.add),
                    label: const Text('Tambah servis'),
                  ),
                  IconButton(
                    onPressed: () async {
                      await auth.logout();
                      if (context.mounted) context.go('/');
                    },
                    icon: const Icon(Icons.logout),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: FutureBuilder<List<ServiceRecord>>(
                  future: load(),
                  builder: (context, snap) {
                    if (snap.connectionState != ConnectionState.done) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snap.hasError) {
                      return const Text('Gagal memuat data.');
                    }

                    final rows = snap.data ?? [];

                    return ListView(
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: statuses
                              .map(
                                (s) => Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Text(
                                      '${statusLabel(s)}: ${rows.where((r) => r.status == s).length}',
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                        ...rows.map((r) {
                          final i = statuses.indexOf(r.status);
                          return Card(
                            child: ListTile(
                              title: Text('${r.kode} • ${r.perangkat}'),
                              subtitle: Text(r.keluhan),
                              leading: CircleAvatar(
                                backgroundColor: statusColor(r.status),
                                child: Text('${i + 1}'),
                              ),
                              trailing: Wrap(
                                spacing: 0,
                                children: [
                                  DropdownButton<String>(
                                    value: r.status,
                                    items: statuses
                                        .map(
                                          (s) => DropdownMenuItem(
                                            value: s,
                                            child: Text(statusLabel(s)),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: i == 3
                                        ? null
                                        : (v) {
                                            if (v != null) {
                                              changeStatus(r, v);
                                            }
                                          },
                                  ),
                                  IconButton(
                                    onPressed: () =>
                                        context.go('/admin/edit/${r.kode}'),
                                    icon: const Icon(Icons.edit),
                                  ),
                                  IconButton(
                                    onPressed: () => delete(r.kode),
                                    icon: const Icon(Icons.delete_outline),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
      });
}
