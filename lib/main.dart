import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase init error: $e');
  }
  runApp(const Drop10App());
}

class Drop10App extends StatelessWidget {
  const Drop10App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Eagle Power - Drop 10',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00695C)),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF4F7FA),
      ),
      home: const PinLockScreen(),
    );
  }
}

// ==========================================
// CUSTOM EP 10 LOGO WIDGET
// ==========================================
class EpLogoWidget extends StatelessWidget {
  final String plantNumber;
  final double size;

  const EpLogoWidget({super.key, required this.plantNumber, this.size = 80});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomPaint(
            size: Size(size * 0.65, size * 0.48),
            painter: _EpLogoPainter(),
          ),
          Text(
            plantNumber,
            style: TextStyle(
              fontSize: size * 0.24,
              fontWeight: FontWeight.w900,
              color: const Color(0xFF0D47A1),
              height: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}

class _EpLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final redPaint = Paint()
      ..color = const Color(0xFFE53935)
      ..strokeWidth = size.width * 0.055
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final wavePath = Path();
    wavePath.moveTo(w * 0.44, h * 0.35);
    wavePath.lineTo(w * 0.50, h * 0.35);
    wavePath.lineTo(w * 0.56, h * 0.20);
    wavePath.lineTo(w * 0.62, h * 0.40);
    wavePath.lineTo(w * 0.68, h * 0.08);
    wavePath.lineTo(w * 0.74, h * 0.42);
    wavePath.lineTo(w * 0.80, h * 0.15);
    wavePath.lineTo(w * 0.88, h * 0.35);
    canvas.drawPath(wavePath, redPaint);

    final bluePaint = Paint()
      ..color = const Color(0xFF29B6F6)
      ..strokeWidth = size.width * 0.11
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final eRect = Rect.fromLTWH(w * 0.14, h * 0.18, w * 0.44, h * 0.68);
    canvas.drawArc(eRect, 1.74, 2.8, false, bluePaint);
    canvas.drawLine(
      Offset(w * 0.16, h * 0.52),
      Offset(w * 0.46, h * 0.52),
      bluePaint,
    );

    final greenPaint = Paint()
      ..color = const Color(0xFF2E7D32)
      ..strokeWidth = size.width * 0.11
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final pRect = Rect.fromLTWH(w * 0.48, h * 0.36, w * 0.30, h * 0.36);
    canvas.drawArc(pRect, 0, 3.14159 * 2, false, greenPaint);
    canvas.drawLine(
      Offset(w * 0.48, h * 0.54),
      Offset(w * 0.48, h * 0.92),
      greenPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ==========================================
// PIN LOCK SCREEN
// ==========================================
class PinLockScreen extends StatefulWidget {
  const PinLockScreen({super.key});

  @override
  State<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<PinLockScreen> {
  final TextEditingController _pinController = TextEditingController();
  String _savedPin = '1234';
  String _error = '';

  @override
  void initState() {
    super.initState();
    _loadPin();
  }

  Future<void> _loadPin() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _savedPin = prefs.getString('app_pin_10') ?? '1234';
    });
  }

  void _verifyPin() {
    if (_pinController.text == _savedPin) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainHomeScreen()),
      );
    } else {
      setState(() {
        _error = 'Incorrect PIN! Please try again.';
        _pinController.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF00695C),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            elevation: 8,
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const EpLogoWidget(plantNumber: '10', size: 95),
                  const SizedBox(height: 16),
                  const Text(
                    'EAGLE POWER - DROP 10',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF00695C)),
                  ),
                  const SizedBox(height: 6),
                  const Text('Enter PIN to unlock', style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _pinController,
                    keyboardType: TextInputType.number,
                    obscureText: true,
                    maxLength: 4,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 24, letterSpacing: 8, fontWeight: FontWeight.bold),
                    decoration: InputDecoration(
                      hintText: '••••',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onSubmitted: (_) => _verifyPin(),
                  ),
                  if (_error.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(_error, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                    ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00695C),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _verifyPin,
                      child: const Text('LOGIN', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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

// ==========================================
// MAIN HOME SCREEN WITH 3 TABS
// ==========================================
class MainHomeScreen extends StatefulWidget {
  const MainHomeScreen({super.key});

  @override
  State<MainHomeScreen> createState() => _MainHomeScreenState();
}

class _MainHomeScreenState extends State<MainHomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    Reading900Tab(),
    Reading930Tab(),
    ShiftLogTab(),
  ];

  void _showChangePinDialog() async {
    final prefs = await SharedPreferences.getInstance();
    final currentPin = prefs.getString('app_pin_10') ?? '1234';
    final oldPinCtrl = TextEditingController();
    final newPinCtrl = TextEditingController();
    String errorText = '';

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.lock_reset, color: Color(0xFF00695C)),
              SizedBox(width: 8),
              Text('Change PIN', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: oldPinCtrl,
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: 4,
                decoration: const InputDecoration(
                  labelText: 'Current PIN',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: newPinCtrl,
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: 4,
                decoration: const InputDecoration(
                  labelText: 'New 4-Digit PIN',
                  border: OutlineInputBorder(),
                ),
              ),
              if (errorText.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(errorText, style: const TextStyle(color: Colors.red, fontSize: 13)),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00695C),
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                if (oldPinCtrl.text != currentPin) {
                  setDialogState(() => errorText = 'Current PIN is incorrect!');
                  return;
                }
                if (newPinCtrl.text.length != 4) {
                  setDialogState(() => errorText = 'New PIN must be 4 digits!');
                  return;
                }
                await prefs.setString('app_pin_10', newPinCtrl.text);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('PIN updated successfully!')),
                  );
                }
              },
              child: const Text('Save PIN'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            EpLogoWidget(plantNumber: '10', size: 44),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Eagle Power - Drop 10',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF00695C)),
              ),
            ),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Version: 1.0.0', style: TextStyle(fontWeight: FontWeight.w600)),
            SizedBox(height: 10),
            Text('Hydro Power Plant Operations, Daily Readings & Shift Log Management System.'),
            Divider(height: 24),
            Text('Developed by:', style: TextStyle(fontSize: 12, color: Colors.grey)),
            Text('Aruna Ruwandipa', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            SizedBox(height: 4),
            Text('arunaruwandeepamarambage@gmail.com', style: TextStyle(fontSize: 13, color: Color(0xFF00695C))),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF00695C),
        foregroundColor: Colors.white,
        title: const Row(
          children: [
            EpLogoWidget(plantNumber: '10', size: 38),
            SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Eagle Power - Drop 10', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                Text('Operations & Readings', style: TextStyle(fontSize: 11, color: Colors.white70)),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.key),
            tooltip: 'Change PIN',
            onPressed: _showChangePinDialog,
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'About',
            onPressed: _showAboutDialog,
          ),
        ],
      ),
      body: _pages[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.bolt), label: '9:00 Record'),
          NavigationDestination(icon: Icon(Icons.access_time_filled), label: '9:30 Reading'),
          NavigationDestination(icon: Icon(Icons.assignment), label: 'Shift Log'),
        ],
      ),
    );
  }
}

// ==========================================
// TAB 1: 9:00 AM POWER GENERATION RECORD
// ==========================================
class Reading900Tab extends StatefulWidget {
  const Reading900Tab({super.key});

  @override
  State<Reading900Tab> createState() => _Reading900TabState();
}

class _Reading900TabState extends State<Reading900Tab> {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref('drop_10/readings_900');

  final _powerCtrl = TextEditingController();
  final _meterCtrl = TextEditingController();
  final _totalGenCtrl = TextEditingController();
  final _cebPfCtrl = TextEditingController();
  final _genStopCtrl = TextEditingController();
  final _powerDropCtrl = TextEditingController();
  final _powerDropTimeCtrl = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  double? _yesterdayMeter;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _fetchYesterdayReading();
  }

  Future<void> _fetchYesterdayReading() async {
    try {
      final snapshot = await _dbRef.orderByKey().limitToLast(1).get();
      if (snapshot.exists && snapshot.value != null) {
        final map = Map<String, dynamic>.from(snapshot.value as Map);
        final lastEntry = Map<String, dynamic>.from(map.values.first);
        final prevMeter = double.tryParse(lastEntry['meter_reading']?.toString() ?? '');
        if (prevMeter != null && mounted) {
          setState(() {
            _yesterdayMeter = prevMeter;
          });
        }
      }
    } catch (e) {
      debugPrint('Fetch error: $e');
    }
  }

  void _calculateTotalGen(String val) {
    final todayMeter = double.tryParse(val);
    if (todayMeter != null && _yesterdayMeter != null) {
      final diff = todayMeter - _yesterdayMeter!;
      if (diff >= 0) {
        _totalGenCtrl.text = diff.toStringAsFixed(2);
      }
    }
    setState(() {});
  }

  String _withUnit(String text, String unit) {
    final t = text.trim();
    if (t.isEmpty) return '';
    return '$t $unit';
  }

  String _buildWhatsAppMessage() {
    final dateStr = DateFormat('yyyy/MM/dd').format(_selectedDate);
    return '''Drop 10 Power Generation Record.

Date : $dateStr

Power ( kW ) : ${_withUnit(_powerCtrl.text, 'kW')}
Meter Reading : ${_meterCtrl.text.trim()}
Total Generation : ${_withUnit(_totalGenCtrl.text, 'MWh')}
CEB P. F : ${_withUnit(_cebPfCtrl.text, 'Minutes')}
Generator Stop : ${_withUnit(_genStopCtrl.text, 'Minutes')}

Power Drop ( kW) : ${_withUnit(_powerDropCtrl.text, 'kW')}
Power Drop time : ${_withUnit(_powerDropTimeCtrl.text, 'Minutes')}

@Drop10#''';
  }

  Future<void> _copyMessage() async {
    final msg = _buildWhatsAppMessage();
    await Clipboard.setData(ClipboardData(text: msg));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Message copied to clipboard!'),
          backgroundColor: Color(0xFF00695C),
        ),
      );
    }
  }

  Future<void> _saveAndSendWhatsApp() async {
    setState(() => _isSaving = true);
    final dateKey = DateFormat('yyyy-MM-dd').format(_selectedDate);
    final msg = _buildWhatsAppMessage();
    await Clipboard.setData(ClipboardData(text: msg));

    try {
      await _dbRef.child(dateKey).set({
        'date': DateFormat('yyyy/MM/dd').format(_selectedDate),
        'power_kw': _powerCtrl.text.trim(),
        'meter_reading': _meterCtrl.text.trim(),
        'total_generation': _totalGenCtrl.text.trim(),
        'ceb_pf': _cebPfCtrl.text.trim(),
        'generator_stop': _genStopCtrl.text.trim(),
        'power_drop_kw': _powerDropCtrl.text.trim(),
        'power_drop_time': _powerDropTimeCtrl.text.trim(),
        'timestamp': ServerValue.timestamp,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Saved to Firebase & Copied!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Firebase Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }

    setState(() => _isSaving = false);

    final url = Uri.parse('https://wa.me/?text=${Uri.encodeComponent(msg)}');
    try {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('WhatsApp launch error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('yyyy/MM/dd').format(_selectedDate);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.calendar_today, color: Color(0xFF00695C)),
              title: Text('Date : $dateStr', style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: _yesterdayMeter != null
                  ? Text('Prev. Reading: $_yesterdayMeter', style: const TextStyle(color: Colors.green))
                  : const Text('No previous reading (First entry)'),
              trailing: TextButton(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime(2024),
                    lastDate: DateTime(2030),
                  );
                  if (picked != null) setState(() => _selectedDate = picked);
                },
                child: const Text('Change'),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _buildInput(_powerCtrl, 'Power ( kW )', suffix: 'kW', isNumber: true),
          _buildInput(_meterCtrl, 'Meter Reading', isNumber: true, onChanged: _calculateTotalGen),
          _buildInput(_totalGenCtrl, 'Total Generation', suffix: 'MWh', isNumber: true),
          _buildInput(_cebPfCtrl, 'CEB P. F', suffix: 'Minutes', isNumber: true),
          _buildInput(_genStopCtrl, 'Generator Stop', suffix: 'Minutes', isNumber: true),
          _buildInput(_powerDropCtrl, 'Power Drop ( kW)', suffix: 'kW', isNumber: true),
          _buildInput(_powerDropTimeCtrl, 'Power Drop time', suffix: 'Minutes', isNumber: true),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade400),
            ),
            child: SelectableText(
              _buildWhatsAppMessage(),
              style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 52,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF00695C),
                      side: const BorderSide(color: Color(0xFF00695C), width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.copy),
                    label: const Text('Copy', style: TextStyle(fontWeight: FontWeight.bold)),
                    onPressed: _copyMessage,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 3,
                child: SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF25D366),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.send),
                    label: Text(
                      _isSaving ? 'Saving...' : 'Save & WhatsApp',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    onPressed: _isSaving ? null : _saveAndSendWhatsApp,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInput(TextEditingController ctrl, String label,
      {String? suffix, bool isNumber = false, Function(String)? onChanged}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        keyboardType: isNumber ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
        onChanged: onChanged ?? (_) => setState(() {}),
        decoration: InputDecoration(
          labelText: label,
          suffixText: suffix,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }
}

// ==========================================
// TAB 2: 9:30 AM READING (DROP 10 SPECIFIC)
// ==========================================
class Reading930Tab extends StatefulWidget {
  const Reading930Tab({super.key});

  @override
  State<Reading930Tab> createState() => _Reading930TabState();
}

class _Reading930TabState extends State<Reading930Tab> {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref('drop_10/readings_930');
  final _controlRoomCtrl = TextEditingController();
  final _cebCtrl = TextEditingController();
  final _field1060Ctrl = TextEditingController();
  final _timeCtrl = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  bool _isSaving = false;

  String _buildWhatsAppMessage() {
    final dateStr = DateFormat('yyyy/MM/dd').format(_selectedDate);
    return '''$dateStr
Drop 10
9.30
Control room=${_controlRoomCtrl.text.trim()}
C.e.b=${_cebCtrl.text.trim()}
10.6.0=${_field1060Ctrl.text.trim()}
Time=${_timeCtrl.text.trim()}''';
  }

  Future<void> _copyMessage() async {
    await Clipboard.setData(ClipboardData(text: _buildWhatsAppMessage()));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Message copied to clipboard!'),
          backgroundColor: Color(0xFF00695C),
        ),
      );
    }
  }

  Future<void> _saveAndSend() async {
    setState(() => _isSaving = true);
    final dateKey = DateFormat('yyyy-MM-dd').format(_selectedDate);
    final msg = _buildWhatsAppMessage();
    await Clipboard.setData(ClipboardData(text: msg));

    try {
      await _dbRef.child(dateKey).set({
        'date': DateFormat('yyyy/MM/dd').format(_selectedDate),
        'control_room': _controlRoomCtrl.text.trim(),
        'ceb': _cebCtrl.text.trim(),
        'reading_10_6_0': _field1060Ctrl.text.trim(),
        'time_value': _timeCtrl.text.trim(),
        'timestamp': ServerValue.timestamp,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Saved to Firebase & Copied!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Firebase Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }

    setState(() => _isSaving = false);

    final url = Uri.parse('https://wa.me/?text=${Uri.encodeComponent(msg)}');
    try {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('WhatsApp launch error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('yyyy/MM/dd').format(_selectedDate);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.access_time, color: Color(0xFF00695C)),
              title: Text('Date: $dateStr  |  Time: 9.30', style: const TextStyle(fontWeight: FontWeight.bold)),
              trailing: TextButton(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime(2024),
                    lastDate: DateTime(2030),
                  );
                  if (picked != null) setState(() => _selectedDate = picked);
                },
                child: const Text('Change'),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controlRoomCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'Control room',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _cebCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'C.e.b',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _field1060Ctrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: '10.6.0',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _timeCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'Time (Ex: 20.15)',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade400),
            ),
            child: SelectableText(
              _buildWhatsAppMessage(),
              style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 52,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF00695C),
                      side: const BorderSide(color: Color(0xFF00695C), width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.copy),
                    label: const Text('Copy', style: TextStyle(fontWeight: FontWeight.bold)),
                    onPressed: _copyMessage,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 3,
                child: SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF25D366),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.send),
                    label: Text(
                      _isSaving ? 'Saving...' : 'Save & WhatsApp',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    onPressed: _isSaving ? null : _saveAndSend,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ==========================================
// TAB 3: SHIFT LOG & FAULT ALERTS (DROP 10)
// ==========================================
class ShiftLogTab extends StatefulWidget {
  const ShiftLogTab({super.key});

  @override
  State<ShiftLogTab> createState() => _ShiftLogTabState();
}

class _ShiftLogTabState extends State<ShiftLogTab> {
  final DatabaseReference _logRef = FirebaseDatabase.instance.ref('drop_10/shift_logs');
  final _operatorCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  String _selectedType = 'Normal Shift Note';

  Future<void> _addLog() async {
    if (_operatorCtrl.text.trim().isEmpty || _noteCtrl.text.trim().isEmpty) return;

    final nowStr = DateFormat('yyyy/MM/dd HH:mm').format(DateTime.now());
    try {
      await _logRef.push().set({
        'operator': _operatorCtrl.text.trim(),
        'type': _selectedType,
        'note': _noteCtrl.text.trim(),
        'time': nowStr,
        'timestamp': ServerValue.timestamp,
      });

      _noteCtrl.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Shift Log added successfully!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Firebase Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(14),
          child: Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _operatorCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Operator Name',
                            hintText: 'Ex: Sanka',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      DropdownButton<String>(
                        value: _selectedType,
                        items: const [
                          DropdownMenuItem(value: 'Normal Shift Note', child: Text('Shift Note')),
                          DropdownMenuItem(value: 'Fault Alert', child: Text('⚠️ Fault Alert')),
                        ],
                        onChanged: (val) => setState(() => _selectedType = val!),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _noteCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Details (Log / Fault Description)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00695C),
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.add_comment),
                      label: const Text('Add Shift Log'),
                      onPressed: _addLog,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder(
            stream: _logRef.orderByChild('timestamp').limitToLast(30).onValue,
            builder: (context, snapshot) {
              if (!snapshot.hasData || snapshot.data?.snapshot.value == null) {
                return const Center(child: Text('No Shift Logs recorded yet.'));
              }
              final rawMap = Map<String, dynamic>.from(snapshot.data!.snapshot.value as Map);
              final items = rawMap.entries.map((e) {
                final v = Map<String, dynamic>.from(e.value);
                v['key'] = e.key;
                return v;
              }).toList();
              items.sort((a, b) => (b['timestamp'] ?? 0).compareTo(a['timestamp'] ?? 0));

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                itemCount: items.length,
                itemBuilder: (context, idx) {
                  final item = items[idx];
                  final isFault = item['type'] == 'Fault Alert';
                  return Card(
                    color: isFault ? Colors.red.shade50 : Colors.white,
                    child: ListTile(
                      leading: Icon(
                        isFault ? Icons.warning_amber_rounded : Icons.check_circle_outline,
                        color: isFault ? Colors.red : const Color(0xFF00695C),
                      ),
                      title: Text(
                        '${item['operator']} (${item['time']})',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      subtitle: Text(item['note'] ?? '', style: const TextStyle(fontSize: 14)),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
