import 'dart:async';
import 'dart:convert';
import 'dart:ui';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Home(),
    );
  }
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> with TickerProviderStateMixin {
  DateTime _now = DateTime.now();
  Timer? _timer;

  DateTime? _dateTime;
  TimeOfDay? _timeOfDay;

  late final AnimationController glowController;

  /// 🌍 Weather
  String weather = "Loading...";
  String city = "Dhaka";

  @override
  void initState() {
    super.initState();

    /// ⏰ Clock
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _now = DateTime.now());
      }
    });

    /// 🌈 Glow Animation
    glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    fetchWeather(); // 🌍 API CALL
  }

  @override
  void dispose() {
    _timer?.cancel();
    glowController.dispose();
    super.dispose();
  }

  /// 🌍 WEATHER API
  Future<void> fetchWeather() async {
    const apiKey = "01a6981d57cbccdb303bf55974c543ff"; // 🔑 PUT YOUR KEY HERE

    final url =
        "https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric";

    try {
      final res = await http.get(Uri.parse(url));
      final data = jsonDecode(res.body);

      if (mounted) {
        setState(() {
          weather =
              "${data['main']['temp']}°C • ${data['weather'][0]['main']}";
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          weather = "Weather load failed";
        });
      }
    }
  }

  /// ⏰ Time Picker
  Future<void> pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (t != null && mounted) {
      setState(() => _timeOfDay = t);
    }
  }

  /// 📅 Date Picker
  Future<void> pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (d != null && mounted) {
      setState(() => _dateTime = d);
    }
  }

  /// 🌌 Background
  Widget animatedBackground() {
    return AnimatedBuilder(
      animation: glowController,
      builder: (_, __) {
        return Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              radius: 1.2,
              center: Alignment.topLeft,
              colors: [
                Colors.deepPurple.withOpacity(
                  0.4 + glowController.value * 0.2,
                ),
                Colors.black,
              ],
            ),
          ),
        );
      },
    );
  }

  /// 🧊 Glass UI
  Widget glass({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.all(25),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white12),
          ),
          child: child,
        ),
      ),
    );
  }

  /// 🔵 Ring
  Widget secondsRing() {
    return SizedBox(
      height: 200,
      width: 200,
      child: CustomPaint(
        painter: RingPainter(_now.second.toDouble()),
      ),
    );
  }

  /// 🕒 CLOCK
  Widget clock() {
    String two(int n) => n.toString().padLeft(2, '0');

    return glass(
      child: Column(
        children: [
          const Text("SMART CLOCK",
              style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 20),
          Stack(
            alignment: Alignment.center,
            children: [
              secondsRing(),
              Column(
                children: [
                  Text(
                    "${two(_now.hour)}:${two(_now.minute)}",
                    style: const TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                  Text(
                    two(_now.second),
                    style: const TextStyle(color: Colors.white54),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            _timeOfDay == null
                ? "No Time Selected"
                : "Picked: ${_timeOfDay!.format(context)}",
            style: const TextStyle(color: Colors.white54),
          ),
        ],
      ),
    );
  }

  /// 🌍 WEATHER UI
  Widget weatherUI() {
    return glass(
      child: Column(
        children: [
          const Text("WEATHER",
              style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 10),
          Text(city,
              style: const TextStyle(color: Colors.white)),
          const SizedBox(height: 5),
          Text(
            weather,
            style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white),
          ),
        ],
      ),
    );
  }

  /// 📅 CALENDAR
  Widget calendar() {
    return glass(
      child: Column(
        children: [
          const Text("DATE",
              style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 10),
          Text(
            _dateTime == null
                ? "No Date Selected"
                : "${_dateTime!.day}/${_dateTime!.month}/${_dateTime!.year}",
            style: const TextStyle(
                fontSize: 20, color: Colors.white),
          ),
        ],
      ),
    );
  }

  /// 🔘 Buttons
  Widget floatingButtons() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        floatingBtn(Icons.access_time, pickTime),
        const SizedBox(height: 15),
        floatingBtn(Icons.calendar_month, pickDate),
      ],
    );
  }

  Widget floatingBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 55,
        width: 55,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [Colors.purple, Colors.blue],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withOpacity(0.6),
              blurRadius: 15,
            )
          ],
        ),
        child: Icon(icon, color: Colors.white),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          animatedBackground(),

          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                clock(),
                const SizedBox(height: 20),
                weatherUI(),
                const SizedBox(height: 20),
                calendar(),
              ],
            ),
          ),

          Positioned(
            right: 20,
            bottom: 30,
            child: floatingButtons(),
          ),
        ],
      ),
    );
  }
}

/// 🎨 Ring Painter
class RingPainter extends CustomPainter {
  final double seconds;
  RingPainter(this.seconds);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2;

    final bg = Paint()
      ..color = Colors.white10
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6;

    final fg = Paint()
      ..shader = const LinearGradient(
        colors: [Colors.purple, Colors.blue],
      ).createShader(
        Rect.fromCircle(center: center, radius: radius),
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bg);

    final sweep = 2 * pi * (seconds / 60);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      sweep,
      false,
      fg,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}