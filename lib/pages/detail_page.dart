import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../services/supabase_service.dart';
import '../widgets/app_shell.dart';
import '../widgets/service_field.dart';
import '../widgets/service_status.dart';

class DetailPage extends StatefulWidget {
  final String kode;

  const DetailPage({super.key, required this.kode});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  late Future<Map<String, dynamic>?> future;

  @override
  void initState() {
    super.initState();
    future = serviceService.findByCode(widget.kode);
  }

  @override
  Widget build(BuildContext context) => AppShell(
        child: FutureBuilder<Map<String, dynamic>?>(
          future: future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError || snap.data == null) {
              return const Center(
                child: Text('Data servis tidak ditemukan.'),
              );
            }

            final d = snap.data!;
            final status = d['status'] as String;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Detail servis ${d['kode']}',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 18),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'Status pengerjaan',
                              style: TextStyle(fontSize: 18),
                            ),
                            const Spacer(),
                            Chip(
                              backgroundColor:
                                  statusColor(status).withValues(alpha: .2),
                              label: Text(
                                statusLabel(status),
                                style: TextStyle(color: statusColor(status)),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 28),
                        serviceField('Kode servis', d['kode']),
                        serviceField('Perangkat', d['perangkat']),
                        serviceField('Keluhan', d['keluhan']),
                        serviceField(
                          'Perkiraan biaya',
                          'Rp ${d['perkiraan_biaya']}',
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Tahapan servis',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: statuses
                              .map(
                                (s) => Chip(
                                  avatar: Icon(
                                    statuses.indexOf(s) <=
                                            statuses.indexOf(status)
                                        ? Icons.check_circle
                                        : Icons.circle_outlined,
                                    size: 17,
                                  ),
                                  label: Text(statusLabel(s)),
                                  backgroundColor:
                                      statusColor(s).withValues(alpha: .15),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => context.go('/'),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Kembali'),
                ),
              ],
            );
          },
        ),
      );
}
