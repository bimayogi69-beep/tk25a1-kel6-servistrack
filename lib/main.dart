import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

late final SupabaseClient db;
const statuses = ['diterima', 'dikerjakan', 'selesai', 'diambil'];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const url = String.fromEnvironment('SUPABASE_URL');
  const publishableKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  if (url.isNotEmpty && publishableKey.isNotEmpty) {
    await Supabase.initialize(url: url, publishableKey: publishableKey);
    db = Supabase.instance.client;
  }
  runApp(const ServisTrackApp());
}

bool get configured => const String.fromEnvironment('SUPABASE_URL').isNotEmpty &&
    const String.fromEnvironment('SUPABASE_ANON_KEY').isNotEmpty;

class AuthProvider extends ChangeNotifier {
  bool get signedIn => configured && db.auth.currentUser != null;
  Future<void> login(String email, String password) async {
    await db.auth.signInWithPassword(email: email, password: password);
    notifyListeners();
  }
  Future<void> logout() async {
    await db.auth.signOut();
    notifyListeners();
  }
}

final router = GoRouter(
  initialLocation: '/',
  errorBuilder: (context, state) => const NotFoundPage(),
  routes: [
    GoRoute(path: '/', builder: (_, __) => const HomePage()),
    GoRoute(path: '/servis/:kode', builder: (_, s) => DetailPage(kode: s.pathParameters['kode']!)),
    GoRoute(path: '/admin/login', builder: (_, __) => const LoginPage()),
    GoRoute(path: '/admin', builder: (_, __) => const AdminPage()),
    GoRoute(path: '/admin/tambah', builder: (_, __) => const ServiceFormPage()),
    GoRoute(path: '/admin/edit/:kode', builder: (_, s) => ServiceFormPage(kode: s.pathParameters['kode'])),
  ],
);

class ServisTrackApp extends StatelessWidget {
  const ServisTrackApp({super.key});
  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => AuthProvider(),
    child: MaterialApp.router(
      title: 'ServisTrack', debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff19c37d), brightness: Brightness.dark),
        scaffoldBackgroundColor: const Color(0xff0b1220), cardColor: const Color(0xff151f30),
        inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: const Color(0xff151f30),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14))),
      ),
      routerConfig: router,
    ),
  );
}

class Shell extends StatelessWidget {
  final Widget child;
  const Shell({super.key, required this.child});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: InkWell(onTap: () => context.go('/'), child: const Text('🖥 ServisTrack', style: TextStyle(fontWeight: FontWeight.bold))),
      actions: [TextButton(onPressed: () => context.go('/admin/login'), child: const Text('Admin')),
        const SizedBox(width: 12)]),
    body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1100), child: Padding(padding: const EdgeInsets.all(20), child: child))),
  );
}

class HomePage extends StatefulWidget { const HomePage({super.key}); @override State<HomePage> createState() => _HomePageState(); }
class _HomePageState extends State<HomePage> {
  final controller = TextEditingController(); String? error; bool loading = false;
  @override void dispose() { controller.dispose(); super.dispose(); }
  Future<void> search() async {
    final code = controller.text.trim().toUpperCase();
    if (code.isEmpty) { setState(() => error = 'Kode servis wajib diisi.'); return; }
    if (!RegExp(r'^SV\d{3,}$').hasMatch(code)) { setState(() => error = 'Format kode tidak valid. Contoh: SV001.'); return; }
    if (!configured) { setState(() => error = 'Database belum dikonfigurasi. Ikuti petunjuk pada README.'); return; }
    setState(() { loading = true; error = null; });
    try {
      final result = await db.from('servis').select('kode').eq('kode', code).maybeSingle();
      if (!mounted) return;
      if (result == null) { setState(() => error = 'Kode servis tidak ditemukan. Periksa kembali kode Anda.'); }
      else { context.go('/servis/$code'); }
    } catch (e, st) {
      debugPrint('ERROR SUPABASE: $e');
      debugPrintStack(stackTrace: st);

      if (mounted) {
        setState(() {
          error = 'Gagal mengambil data: $e';
        });
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }
  @override Widget build(BuildContext context) => Shell(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const SizedBox(height: 30), const Text('Pantau servis perangkat Anda.', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800)),
    const SizedBox(height: 10), const Text('Masukkan kode servis untuk melihat perkembangan perbaikan komputer atau laptop.'),
    const SizedBox(height: 30), Card(child: Padding(padding: const EdgeInsets.all(24), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Cek status servis', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), const SizedBox(height: 16),
      TextField(controller: controller, textCapitalization: TextCapitalization.characters, onSubmitted: (_) => search(), decoration: const InputDecoration(labelText: 'Kode servis', hintText: 'Contoh: SV001', prefixIcon: Icon(Icons.search))),
      if (error != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(error!, style: const TextStyle(color: Colors.redAccent))),
      const SizedBox(height: 16), SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: loading ? null : search, icon: const Icon(Icons.search), label: Text(loading ? 'Mencari...' : 'Cari status'))),
    ]))),
    const SizedBox(height: 24), const Text('Alur servis', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), const SizedBox(height: 12),
    const Wrap(spacing: 10, runSpacing: 10, children: [StatusStep('1', 'Diterima'), StatusStep('2', 'Dikerjakan'), StatusStep('3', 'Selesai'), StatusStep('4', 'Diambil')]),
    const Spacer(), const Text('ServisTrack • Kelompok 6 • Universitas Duta Bangsa Surakarta', style: TextStyle(color: Colors.white54)),
  ]));
}

class StatusStep extends StatelessWidget { final String number, label; const StatusStep(this.number, this.label, {super.key});
 @override Widget build(BuildContext context) => Chip(avatar: CircleAvatar(child: Text(number)), label: Text(label)); }

Color statusColor(String status) => switch (status) { 'diterima' => Colors.blue, 'dikerjakan' => Colors.orange, 'selesai' => Colors.green, 'diambil' => Colors.grey, _ => Colors.white54 };
String statusLabel(String status) => status[0].toUpperCase() + status.substring(1);
bool isNextStatus(String current, String next) =>
    statuses.indexOf(next) == statuses.indexOf(current) + 1 &&
    statuses.indexOf(current) >= 0;

class DetailPage extends StatefulWidget { final String kode; const DetailPage({super.key, required this.kode}); @override State<DetailPage> createState() => _DetailPageState(); }
class _DetailPageState extends State<DetailPage> {
 late Future<Map<String, dynamic>?> future;
 @override void initState() { super.initState(); future = fetch(); }
 Future<Map<String, dynamic>?> fetch() async => await db.from('servis').select().eq('kode', widget.kode).maybeSingle();
 @override Widget build(BuildContext context) => Shell(child: FutureBuilder<Map<String, dynamic>?>(future: future, builder: (context, snap) {
  if (snap.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
  if (snap.hasError || snap.data == null) return const Center(child: Text('Data servis tidak ditemukan.'));
  final d = snap.data!; final status = d['status'] as String;
  return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Detail servis ${d['kode']}', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)), const SizedBox(height: 18),
    Card(child: Padding(padding: const EdgeInsets.all(22), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [const Text('Status pengerjaan', style: TextStyle(fontSize: 18)), const Spacer(), Chip(backgroundColor: statusColor(status).withValues(alpha: .2), label: Text(statusLabel(status), style: TextStyle(color: statusColor(status))))]),
      const Divider(height: 28), _field('Kode servis', d['kode']), _field('Perangkat', d['perangkat']), _field('Keluhan', d['keluhan']),
      _field('Perkiraan biaya', 'Rp ${d['perkiraan_biaya']}'), const SizedBox(height: 12),
      const Text('Tahapan servis', style: TextStyle(fontWeight: FontWeight.bold)), const SizedBox(height: 10),
      Wrap(spacing: 8, runSpacing: 8, children: statuses.map((s) => Chip(avatar: Icon(statuses.indexOf(s) <= statuses.indexOf(status) ? Icons.check_circle : Icons.circle_outlined, size: 17), label: Text(statusLabel(s)), backgroundColor: statusColor(s).withValues(alpha: .15))).toList()),
    ]))), OutlinedButton.icon(onPressed: () => context.go('/'), icon: const Icon(Icons.arrow_back), label: const Text('Kembali'))]);
 }));
}
Widget _field(String label, dynamic value) => Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [SizedBox(width: 160, child: Text(label, style: const TextStyle(color: Colors.white60))), Expanded(child: Text('$value'))]));

class LoginPage extends StatefulWidget { const LoginPage({super.key}); @override State<LoginPage> createState() => _LoginPageState(); }
class _LoginPageState extends State<LoginPage> {
 final email = TextEditingController(), password = TextEditingController(); String? error; bool busy = false;
 @override void dispose() { email.dispose(); password.dispose(); super.dispose(); }
 Future<void> submit() async { setState(() { busy = true; error = null; }); try { await context.read<AuthProvider>().login(email.text.trim(), password.text); if (mounted) context.go('/admin'); } catch (_) { if (mounted) setState(() => error = 'Login gagal. Periksa email dan password admin.'); } finally { if (mounted) setState(() => busy = false); } }
  @override
  Widget build(BuildContext context) {
    return Shell(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Login Administrator',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email admin',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: password,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                    ),
                    onSubmitted: (_) => busy ? null : submit(),
                  ),
                  if (error != null)
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        error!,
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                    ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: busy ? null : submit,
                      child: Text(busy ? 'Memproses...' : 'Masuk'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AdminPage extends StatefulWidget { const AdminPage({super.key}); @override State<AdminPage> createState() => _AdminPageState(); }
class _AdminPageState extends State<AdminPage> {
 Future<List<Map<String, dynamic>>> load() async => await db.from('servis').select().order('kode');
 Future<void> changeStatus(Map<String, dynamic> row, String next) async {
  if (!isNextStatus(row['status'], next)) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Status hanya boleh maju satu tahap.'))); return; }
  try { await db.from('servis').update({'status': next}).eq('kode', row['kode']); setState(() {}); }
  catch (_) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal mengubah status. Periksa hak akses admin.'))); }
 }
 Future<void> delete(String kode) async { await db.from('servis').delete().eq('kode', kode); setState(() {}); }
 @override Widget build(BuildContext context) => Consumer<AuthProvider>(builder: (context, auth, _) {
  if (!auth.signedIn) return Shell(child: const Center(child: Text('Silakan login sebagai administrator.')));
  return Shell(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [const Expanded(child: Text('Dashboard Admin', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold))), FilledButton.icon(onPressed: () => context.go('/admin/tambah'), icon: const Icon(Icons.add), label: const Text('Tambah servis')), IconButton(onPressed: () async { await auth.logout(); if (context.mounted) context.go('/'); }, icon: const Icon(Icons.logout))]), const SizedBox(height: 16), Expanded(child: FutureBuilder<List<Map<String, dynamic>>>(future: load(), builder: (context, snap) {
   if (snap.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator()); if (snap.hasError) return const Text('Gagal memuat data.'); final rows = snap.data ?? [];
   return ListView(children: [Wrap(spacing: 8, runSpacing: 8, children: statuses.map((s) => Card(child: Padding(padding: const EdgeInsets.all(12), child: Text('${statusLabel(s)}: ${rows.where((r) => r['status'] == s).length}')))).toList()), ...rows.map((r) { final i = statuses.indexOf(r['status']); return Card(child: ListTile(title: Text('${r['kode']} • ${r['perangkat']}'), subtitle: Text(r['keluhan']), leading: CircleAvatar(backgroundColor: statusColor(r['status']), child: Text('${i + 1}')), trailing: Wrap(spacing: 0, children: [DropdownButton<String>(value: r['status'], items: statuses.map((s) => DropdownMenuItem(value: s, child: Text(statusLabel(s)))).toList(), onChanged: i == 3 ? null : (v) { if (v != null) changeStatus(r, v); }), IconButton(onPressed: () => context.go('/admin/edit/${r['kode']}'), icon: const Icon(Icons.edit)), IconButton(onPressed: () => delete(r['kode']), icon: const Icon(Icons.delete_outline))]))); })]);
  }))]));
 });
}

class ServiceFormPage extends StatefulWidget { final String? kode; const ServiceFormPage({super.key, this.kode}); @override State<ServiceFormPage> createState() => _ServiceFormPageState(); }
class _ServiceFormPageState extends State<ServiceFormPage> {
 final code = TextEditingController(), device = TextEditingController(), complaint = TextEditingController(), cost = TextEditingController(); String status = 'diterima'; bool busy = false;
 @override void initState() { super.initState(); if (widget.kode != null) loadExisting(); }
 Future<void> loadExisting() async { final d = await db.from('servis').select().eq('kode', widget.kode!).single(); code.text = d['kode']; device.text = d['perangkat']; complaint.text = d['keluhan']; cost.text = '${d['perkiraan_biaya']}'; status = d['status']; if (mounted) setState(() {}); }
 @override void dispose() { code.dispose(); device.dispose(); complaint.dispose(); cost.dispose(); super.dispose(); }
 Future<void> save() async { if (code.text.trim().isEmpty || device.text.trim().isEmpty || complaint.text.trim().isEmpty || (double.tryParse(cost.text) ?? -1) < 0) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lengkapi semua data dengan benar.'))); return; }
  setState(() => busy = true); try { final data = {'kode': code.text.trim().toUpperCase(), 'perangkat': device.text.trim(), 'keluhan': complaint.text.trim(), 'status': status, 'perkiraan_biaya': double.parse(cost.text)}; if (widget.kode == null) { await db.from('servis').insert(data); } else { await db.from('servis').update({'perangkat': data['perangkat'], 'keluhan': data['keluhan'], 'perkiraan_biaya': data['perkiraan_biaya']}).eq('kode', widget.kode!); } if (mounted) context.go('/admin'); }
  catch (_) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal menyimpan. Pastikan kode unik dan akses admin benar.'))); } finally { if (mounted) setState(() => busy = false); }
 }
 @override Widget build(BuildContext context) => Shell(child: ListView(shrinkWrap: true, children: [Text(widget.kode == null ? 'Tambah Servis' : 'Edit Servis', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)), const SizedBox(height: 16), TextField(controller: code, enabled: widget.kode == null, decoration: const InputDecoration(labelText: 'Kode servis (contoh SV009)')), const SizedBox(height: 12), TextField(controller: device, decoration: const InputDecoration(labelText: 'Perangkat')), const SizedBox(height: 12), TextField(controller: complaint, maxLines: 3, decoration: const InputDecoration(labelText: 'Keluhan')), const SizedBox(height: 12), TextField(controller: cost, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Perkiraan biaya (Rp)')), if (widget.kode == null) DropdownButtonFormField(initialValue: status, decoration: const InputDecoration(labelText: 'Status awal'), items: statuses.map((s) => DropdownMenuItem(value: s, child: Text(statusLabel(s)))).toList(), onChanged: (v) => setState(() => status = v ?? 'diterima')), const SizedBox(height: 18), FilledButton(onPressed: busy ? null : save, child: Text(busy ? 'Menyimpan...' : 'Simpan')), TextButton(onPressed: () => context.go('/admin'), child: const Text('Batal'))]));
}

class NotFoundPage extends StatelessWidget { const NotFoundPage({super.key}); @override Widget build(BuildContext context) => Scaffold(body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [const Text('404', style: TextStyle(fontSize: 64, fontWeight: FontWeight.bold)), const Text('Halaman tidak ditemukan'), const SizedBox(height: 16), FilledButton(onPressed: () => context.go('/'), child: const Text('Kembali ke beranda'))]))); }
