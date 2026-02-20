import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

const kRose = Color(0xFFE91E8C);
const kRoseClaire = Color(0xFFFCE4EC);
const kRoseMoyen = Color(0xFFF48FB1);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();
  await NotifService().init();
  runApp(const SantiaraApp());
}

// ═══════════════════════════════════════════════════════════
// SERVICE NOTIFIKASYON
// ═══════════════════════════════════════════════════════════
class NotifService {
  static final NotifService _i = NotifService._();
  factory NotifService() => _i;
  NotifService._();

  final FlutterLocalNotificationsPlugin flnp = FlutterLocalNotificationsPlugin();

  // Preferans — nan memwa (pa bezwen SharedPreferences)
  bool notifOk    = true;
  bool promoOk    = true;
  bool nouvelOk   = true;
  bool leDomiOk   = true;
  int  _kont      = 0;
  String _jodiDat = '';

  Future<void> init() async {
    await flnp.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
      onDidReceiveNotificationResponse: (r) async {
        if (r.actionId == 'snooze') await _rapel(30);
      },
    );

    final android = flnp.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final ok = await android?.requestNotificationsPermission();
    if (ok == false) notifOk = false;

    await android?.createNotificationChannel(const AndroidNotificationChannel(
      'santiara_ch', 'Santiara',
      description: 'Notifikasyon Santiara',
      importance: Importance.max,
    ));
  }

  void maj({bool? notif, bool? promo, bool? nouvel, bool? domi}) {
    if (notif  != null) notifOk  = notif;
    if (promo  != null) promoOk  = promo;
    if (nouvel != null) nouvelOk = nouvel;
    if (domi   != null) leDomiOk = domi;
  }

  bool _domi() {
    if (!leDomiOk) return false;
    final h = DateTime.now().hour;
    return h >= 22 || h < 7;
  }

  bool _peutEnvoyer() {
    final jodi = DateTime.now().toString().substring(0, 10);
    if (jodi != _jodiDat) { _jodiDat = jodi; _kont = 0; }
    if (_kont < 3) { _kont++; return true; }
    return false;
  }

  static const _det = NotificationDetails(
    android: AndroidNotificationDetails(
      'santiara_ch', 'Santiara',
      importance: Importance.max,
      priority: Priority.high,
      color: kRose,
    ),
    iOS: DarwinNotificationDetails(),
  );

  // ── 1. Imedya ────────────────────────────────────────────
  Future<String> imedya() async {
    if (!notifOk)       return 'desactive';
    if (_domi())        return 'domi';
    if (!_peutEnvoyer()) return 'limite';
    await flnp.show(1,
      '💕 Alo! Nou la pou ou',
      'Ou gen 3 nouvo mesaj k ap tann ou 💌',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'santiara_ch', 'Santiara',
          importance: Importance.max, priority: Priority.high, color: kRose,
          actions: [
            AndroidNotificationAction('snooze', '⏰ Rapel nan 30 min'),
            AndroidNotificationAction('ok', '✅ Ok mesi!', cancelNotification: true),
          ],
        ),
        iOS: DarwinNotificationDetails(),
      ),
      payload: 'imedya',
    );
    return 'ok';
  }

  // ── 2. Pwograme (10 sek) ─────────────────────────────────
  Future<String> pwograme() async {
    if (!notifOk || !nouvelOk) return 'desactive';
    await flnp.zonedSchedule(
      2,
      '📰 Nouvel jodi a pou ou',
      'Gen 3 atik nou panse w ap renmen 🌸',
      tz.TZDateTime.now(tz.local).add(const Duration(seconds: 10)),
      _det,
      androidScheduleMode: AndroidScheduleMode.inexact,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
    return 'ok';
  }

  // ── 3. Repete ────────────────────────────────────────────
  Future<String> repete() async {
    if (!notifOk || !promoOk) return 'desactive';
    await flnp.periodicallyShow(
      3,
      '🎀 Yon ti kado pou ou!',
      '20% rabe sou pwochen acha w 💝',
      RepeatInterval.everyMinute,
      _det,
      androidScheduleMode: AndroidScheduleMode.inexact,
    );
    return 'ok';
  }

  // ── 4. Teks Long ─────────────────────────────────────────
  Future<String> tekstLong() async {
    if (!notifOk || !nouvelOk) return 'desactive';
    await flnp.show(4,
      '📋 Rezime jounen w',
      'Klike pou we detay yo...',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'santiara_ch', 'Santiara',
          importance: Importance.max, priority: Priority.high, color: kRose,
          styleInformation: BigTextStyleInformation(
            '✅ Dosye w apwouve — felisitasyon!\n'
            '📅 Rankont demen a 10h\n'
            '💌 3 nouvo mesaj k ap tann ou\n'
            '🎉 Yon zanmi fete jodi a — sonje di l bon fet!',
            contentTitle: '📋 Rezime jounen w',
            summaryText: '4 bagay enpòtan jodi a',
          ),
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
    return 'ok';
  }

  // ── 5. Imaj ──────────────────────────────────────────────
  Future<String> imaj() async {
    if (!notifOk) return 'desactive';
    await flnp.show(5,
      '📸 Nouvo foto nan album ou',
      'Yon zanmi pataje 2 foto — gade yo 🌺',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'santiara_ch', 'Santiara',
          importance: Importance.max, priority: Priority.high, color: kRose,
          styleInformation: BigPictureStyleInformation(
            DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
            largeIcon: DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
            contentTitle: '📸 Nouvo foto',
            summaryText: 'Zanmi w te pataje foto',
          ),
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
    return 'ok';
  }

  Future<void> _rapel(int min) => flnp.zonedSchedule(
    99, '⏰ Rapel ou', 'Ou te mande pou w sonje — nou la toujou 💕',
    tz.TZDateTime.now(tz.local).add(Duration(minutes: min)),
    _det,
    androidScheduleMode: AndroidScheduleMode.inexact,
    uiLocalNotificationDateInterpretation:
        UILocalNotificationDateInterpretation.absoluteTime,
  );

  Future<void> anileTout() => flnp.cancelAll();
  Future<void> anile(int id) => flnp.cancel(id);
}

// ═══════════════════════════════════════════════════════════
// APP
// ═══════════════════════════════════════════════════════════
class SantiaraApp extends StatelessWidget {
  const SantiaraApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Santiara Notif',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: kRoseClaire,
      colorScheme: ColorScheme.fromSeed(seedColor: kRose),
    ),
    home: const SplashScreen(),
  );
}

// ═══════════════════════════════════════════════════════════
// SPLASH SCREEN
// ═══════════════════════════════════════════════════════════
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override State<SplashScreen> createState() => _SplashState();
}

class _SplashState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1400))..forward();
  late final Animation<double> _f =
      CurvedAnimation(parent: _c, curve: Curves.easeIn);
  late final Animation<double> _s = Tween(begin: 0.7, end: 1.0)
      .animate(CurvedAnimation(parent: _c, curve: Curves.elasticOut));

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) Navigator.pushReplacement(context, PageRouteBuilder(
        pageBuilder: (_, __, ___) => const EkranPrensipal(),
        transitionsBuilder: (_, a, __, child) =>
            FadeTransition(opacity: a, child: child),
        transitionDuration: const Duration(milliseconds: 500),
      ));
    });
  }

  @override void dispose() { _c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [Colors.white, kRoseClaire, kRoseMoyen],
        ),
      ),
      child: Center(child: FadeTransition(opacity: _f,
        child: ScaleTransition(scale: _s,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 120, height: 120,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(
                    color: kRose.withOpacity(0.35),
                    blurRadius: 30, spreadRadius: 5)],
              ),
              child: const Icon(Icons.favorite, size: 60, color: kRose),
            ),
            const SizedBox(height: 28),
            const Text('Santiara', style: TextStyle(
                fontSize: 42, fontWeight: FontWeight.bold,
                color: kRose, letterSpacing: 2)),
            const SizedBox(height: 8),
            Text('Notifikasyon ak ke 💕',
                style: TextStyle(fontSize: 16, color: kRose.withOpacity(0.7))),
            const SizedBox(height: 50),
            SizedBox(width: 160, child: LinearProgressIndicator(
              backgroundColor: kRose.withOpacity(0.2),
              valueColor: const AlwaysStoppedAnimation<Color>(kRose),
              borderRadius: BorderRadius.circular(10),
            )),
          ]),
        ),
      )),
    ),
  );
}

// ═══════════════════════════════════════════════════════════
// EKRAN PRENSIPAL
// ═══════════════════════════════════════════════════════════
class EkranPrensipal extends StatefulWidget {
  const EkranPrensipal({super.key});
  @override State<EkranPrensipal> createState() => _EkranState();
}

class _EkranState extends State<EkranPrensipal> {
  final _svc = NotifService();

  Future<void> _voye(Future<String> Function() fn, String nom) async {
    final r = await fn();
    String txt; Color bg;
    switch (r) {
      case 'ok':
        txt = '✅ $nom — check bann notifikasyon ou!'; bg = kRose; break;
      case 'domi':
        txt = '🌙 Le domi (22h-7h) — nou pap deranje ou 💤';
        bg = Colors.deepPurple; break;
      case 'limite':
        txt = '💝 3 notifikasyon jodi a — sifi pou jodi!';
        bg = Colors.orange; break;
      default:
        txt = '🔕 Dezaktive nan paramet ou'; bg = Colors.grey.shade700;
    }
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(txt, style: const TextStyle(color: Colors.white)),
      backgroundColor: bg, behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: kRoseClaire,
    appBar: AppBar(
      backgroundColor: kRose, foregroundColor: Colors.white, centerTitle: true,
      title: const Text('💕 Santiara Notif',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
      actions: [IconButton(
          icon: const Icon(Icons.settings), onPressed: _paramet)],
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

        // Akeyi
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(16),
            border: Border.all(color: kRoseMoyen),
            boxShadow: [BoxShadow(color: kRose.withOpacity(0.1), blurRadius: 8)],
          ),
          child: Row(children: [
            const Text('🌸', style: TextStyle(fontSize: 28)),
            const SizedBox(width: 12),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Byenveni nan Santiara!', style: TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 16, color: kRose)),
                const SizedBox(height: 4),
                Text('Nou voye selman notifikasyon ki itil pou ou.\n'
                    'Kontwole yo nan ⚙️ paramet.',
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade700)),
              ],
            )),
          ]),
        ),

        const SizedBox(height: 14),

        // Estati
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: _svc.notifOk ? const Color(0xFFE8F5E9) : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _svc.notifOk
                ? Colors.green.shade300 : Colors.grey.shade300),
          ),
          child: Row(children: [
            Icon(_svc.notifOk
                ? Icons.notifications_active : Icons.notifications_off,
                color: _svc.notifOk ? Colors.green : Colors.grey),
            const SizedBox(width: 10),
            Expanded(child: Text(
              _svc.notifOk
                  ? '✅ Aktive — Nou respekte preferans ou 💕'
                  : '🔕 Dezaktive — Ou pap resevwa anyen',
              style: TextStyle(
                  color: _svc.notifOk
                      ? Colors.green.shade800 : Colors.grey.shade600,
                  fontSize: 13),
            )),
          ]),
        ),

        const SizedBox(height: 18),
        const Text('Chwazi yon notifikasyon:', style: TextStyle(
            fontSize: 17, fontWeight: FontWeight.bold, color: kRose)),
        const SizedBox(height: 12),

        _kat(Icons.notifications_active, 'Notifikasyon Imedya',
            'Parèt tousuit nan bann notifikasyon telefòn nan',
            kRose, _svc.notifOk,
            () => _voye(_svc.imedya, 'Imedya')),

        _kat(Icons.schedule, 'Pwograme — 10 sek',
            'Parèt nan bann nan apre 10 segonn',
            const Color(0xFFE040FB), _svc.notifOk && _svc.nouvelOk,
            () => _voye(_svc.pwograme, 'Pwograme')),

        _kat(Icons.repeat, 'Repete — chak minit',
            'Retounen chak minit nan bann notifikasyon',
            const Color(0xFFF06292), _svc.notifOk && _svc.promoOk,
            () => _voye(_svc.repete, 'Repete')),

        _kat(Icons.text_snippet, 'Teks Long',
            'Ekspanse pou li tout rezime jounen w',
            const Color(0xFFEC407A), _svc.notifOk && _svc.nouvelOk,
            () => _voye(_svc.tekstLong, 'Teks Long')),

        _kat(Icons.photo_library, 'Ak Imaj',
            'Notifikasyon ak imaj ladan l',
            const Color(0xFFAD1457), _svc.notifOk,
            () => _voye(_svc.imaj, 'Imaj')),

        const SizedBox(height: 6),

        Row(children: [
          Expanded(child: OutlinedButton.icon(
            onPressed: () async {
              await _svc.anile(3);
              if (mounted) ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('⏹️ Repete kanpe'),
                      behavior: SnackBarBehavior.floating));
            },
            icon: const Icon(Icons.stop_circle_outlined, color: kRose),
            label: const Text('Kanpe repete', style: TextStyle(color: kRose)),
            style: OutlinedButton.styleFrom(
                side: const BorderSide(color: kRose),
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12))),
          )),
          const SizedBox(width: 10),
          Expanded(child: OutlinedButton.icon(
            onPressed: () async {
              await _svc.anileTout();
              if (mounted) ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('🗑️ Tout anile'),
                      behavior: SnackBarBehavior.floating));
            },
            icon: const Icon(Icons.delete_sweep, color: Colors.red),
            label: const Text('Anile tout', style: TextStyle(color: Colors.red)),
            style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.red),
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12))),
          )),
        ]),
        const SizedBox(height: 20),
      ]),
    ),
  );

  Widget _kat(IconData ic, String tit, String desc, Color kol,
      bool ok, VoidCallback fn) =>
      Opacity(
        opacity: ok ? 1.0 : 0.45,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(
                color: kol.withOpacity(0.15),
                blurRadius: 10, offset: const Offset(0, 4))],
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      color: kol.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10)),
                  child: Icon(ic, color: kol, size: 26),
                ),
                const SizedBox(width: 14),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tit, style: TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15,
                        color: ok ? Colors.black87 : Colors.grey)),
                    const SizedBox(height: 3),
                    Text(desc, style: TextStyle(fontSize: 12,
                        color: ok ? Colors.grey.shade600 : Colors.grey.shade400)),
                  ],
                )),
              ]),
              const SizedBox(height: 12),
              SizedBox(width: double.infinity, child: ElevatedButton(
                onPressed: ok ? fn : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: ok ? kol : Colors.grey.shade300,
                  foregroundColor: Colors.white, elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: Text(tit,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              )),
            ]),
          ),
        ),
      );

  void _paramet() {
    showDialog(context: context, builder: (_) =>
      StatefulBuilder(builder: (ctx, ss) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('⚙️ Paramet', style: TextStyle(color: kRose)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          SwitchListTile(
              title: const Text('Aktive notifikasyon'),
              subtitle: const Text('W ap resevwa notifikasyon enpòtan'),
              value: _svc.notifOk, activeColor: kRose,
              onChanged: (v) {
                _svc.maj(notif: v); ss(() {}); setState(() {}); }),
          const Divider(),
          SwitchListTile(
              title: const Text('Nouvel & Mizajou'),
              subtitle: const Text('Resevwa rezime nouvel'),
              value: _svc.nouvelOk, activeColor: kRose, dense: true,
              onChanged: _svc.notifOk
                  ? (v) { _svc.maj(nouvel: v); ss(() {}); setState(() {}); }
                  : null),
          SwitchListTile(
              title: const Text('Pwomosyon & Ofri'),
              subtitle: const Text('Resevwa ofri espesyal'),
              value: _svc.promoOk, activeColor: kRose, dense: true,
              onChanged: _svc.notifOk
                  ? (v) { _svc.maj(promo: v); ss(() {}); setState(() {}); }
                  : null),
          SwitchListTile(
              title: const Text('Le domi (22h-7h)'),
              subtitle: const Text('Pa deranje pandan nwit'),
              value: _svc.leDomiOk, activeColor: kRose, dense: true,
              onChanged: _svc.notifOk
                  ? (v) { _svc.maj(domi: v); ss(() {}); setState(() {}); }
                  : null),
        ]),
        actions: [TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Femen', style: TextStyle(color: kRose)),
        )],
      )),
    );
  }
}