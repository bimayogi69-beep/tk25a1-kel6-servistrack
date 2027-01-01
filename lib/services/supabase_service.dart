import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/service_record.dart';

SupabaseClient? _supabaseClient;

void initializeSupabaseClient(SupabaseClient client) {
  _supabaseClient = client;
}

bool get isSupabaseConfigured => _supabaseClient != null;

SupabaseClient get db {
  final client = _supabaseClient;
  if (client == null) {
    throw StateError(
      'Supabase belum dikonfigurasi. Periksa SUPABASE_URL dan SUPABASE_ANON_KEY.',
    );
  }
  return client;
}

class ServiceService {
  Future<Map<String, dynamic>?> findByCode(String kode) async {
    return await db
        .from('servis')
        .select()
        .eq('kode', kode)
        .maybeSingle();
  }

  Future<List<ServiceRecord>> getAll() async {
    final rows = await db.from('servis').select().order('kode');
    return rows
        .map<ServiceRecord>(
          (row) => ServiceRecord.fromMap(row as Map<String, dynamic>),
        )
        .toList();
  }

  Future<void> updateStatus(String kode, String status) async {
    await db.from('servis').update({'status': status}).eq('kode', kode);
  }

  Future<void> delete(String kode) async {
    await db.from('servis').delete().eq('kode', kode);
  }

  Future<Map<String, dynamic>> getByCode(String kode) async {
    return await db.from('servis').select().eq('kode', kode).single();
  }

  Future<void> insert(Map<String, dynamic> data) async {
    await db.from('servis').insert(data);
  }

  Future<void> updateDetails(String kode, Map<String, dynamic> data) async {
    await db
        .from('servis')
        .update({
          'perangkat': data['perangkat'],
          'keluhan': data['keluhan'],
          'perkiraan_biaya': data['perkiraan_biaya'],
        })
        .eq('kode', kode);
  }
}

final ServiceService serviceService = ServiceService();
