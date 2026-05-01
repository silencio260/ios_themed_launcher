import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const IOSLauncherApp());
}

// ─── Data ──────────────────────────────────────────────────────────────────

class AppIcon {
  final String path;
  final String name;
  const AppIcon(this.path, this.name);
}

const _page1 = [
  AppIcon('assets/img/CalendarIcon.png', 'Calendar'),
  AppIcon('assets/img/PhotosIcon.png', 'Photos'),
  AppIcon('assets/img/MapsIcon.png', 'Maps'),
  AppIcon('assets/img/NewsIcon.png', 'News'),
  AppIcon('assets/img/RemindersIcon.png', 'Reminders'),
  AppIcon('assets/img/HealthIcon.png', 'Health'),
  AppIcon('assets/img/WalletIcon.png', 'Wallet'),
  AppIcon('assets/img/SettingsIcon.png', 'Settings'),
  AppIcon('assets/img/CameraIcon.png', 'Camera'),
  AppIcon('assets/img/ClockIcon.png', 'Clock'),
  AppIcon('assets/img/MailIcon.png', 'Mail'),
  AppIcon('assets/img/MusicIcon.png', 'Music'),
  AppIcon('assets/img/NotesIcon.png', 'Notes'),
  AppIcon('assets/img/BooksIcon.png', 'Books'),
  AppIcon('assets/img/WeatherIcon.png', 'Weather'),
  AppIcon('assets/img/StocksIcon.png', 'Stocks'),
];

const _page2 = [
  AppIcon('assets/img/AppStoreIcon.png', 'App Store'),
  AppIcon('assets/img/ItunesIcon.png', 'iTunes'),
  AppIcon('assets/img/FacetimeIcon.png', 'FaceTime'),
  AppIcon('assets/img/VideosIcon.png', 'Videos'),
  AppIcon('assets/img/MessagesIcon.png', 'Messages'),
  AppIcon('assets/img/SafariIcon.png', 'Safari'),
  AppIcon('assets/img/MapsIcon.png', 'Maps'),
  AppIcon('assets/img/NewsIcon.png', 'News'),
];

const _dock = [
  AppIcon('assets/img/SafariIcon.png', 'Safari'),
  AppIcon('assets/img/MessagesIcon.png', 'Messages'),
  AppIcon('assets/img/MailIcon.png', 'Mail'),
  AppIcon('assets/img/MusicIcon.png', 'Music'),
];

// ─── App root ──────────────────────────────────────────────────────────────

class IOSLauncherApp extends StatelessWidget {
  const IOSLauncherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'iOS Launcher',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.black,
        platform: TargetPlatform.iOS,
      ),
      home: const LauncherHome(),
    );
  }
}

// ─── Launcher home ─────────────────────────────────────────────────────────

class LauncherHome extends StatefulWidget {
  const LauncherHome({super.key});

  @override
  State<LauncherHome> createState() => _LauncherHomeState();
}

class _LauncherHomeState extends State<LauncherHome> {
  final PageController _pageController = PageController();
  final List<List<AppIcon>> _pages = [_page1, _page2];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Wallpaper
          Image.asset(
            'assets/img/ios-11-default-wallpaper.jpg',
            fit: BoxFit.cover,
          ),
          // Status bar
          const Positioned(top: 0, left: 0, right: 0, child: _StatusBar()),
          // Icon pages
          Column(
            children: [
              const SizedBox(height: 44),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _pages.length,
                  itemBuilder: (ctx, i) => _IconGrid(icons: _pages[i]),
                ),
              ),
              _DotsIndicator(
                controller: _pageController,
                count: _pages.length,
              ),
              const SizedBox(height: 8),
              _Dock(icons: _dock),
              const SizedBox(height: 8),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Icon grid ─────────────────────────────────────────────────────────────

class _IconGrid extends StatelessWidget {
  final List<AppIcon> icons;
  const _IconGrid({required this.icons});

  @override
  Widget build(BuildContext context) {
    const cols = 4;
    final rows = (icons.length / cols).ceil();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: List.generate(rows, (r) {
          final start = r * cols;
          final end = min(start + cols, icons.length);
          final rowIcons = icons.sublist(start, end);
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: rowIcons
                  .map((icon) => _AppIcon(icon: icon))
                  .toList(),
            ),
          );
        }),
      ),
    );
  }
}

// ─── Single app icon ───────────────────────────────────────────────────────

class _AppIcon extends StatelessWidget {
  final AppIcon icon;
  final bool showLabel;
  const _AppIcon({required this.icon, this.showLabel = true});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 76,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipPath(
            clipper: _RoundedIconClipper(),
            child: Image.asset(
              icon.path,
              width: 60,
              height: 60,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 60,
                height: 60,
                color: Colors.grey.shade800,
                child: const Icon(Icons.apps, color: Colors.white, size: 32),
              ),
            ),
          ),
          if (showLabel) ...[
            const SizedBox(height: 4),
            Text(
              icon.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w400,
                shadows: [Shadow(color: Colors.black54, blurRadius: 4)],
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}

class _RoundedIconClipper extends CustomClipper<Path> {
  static const r = 13.5;

  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(r, 0)
      ..lineTo(size.width - r, 0)
      ..quadraticBezierTo(size.width, 0, size.width, r)
      ..lineTo(size.width, size.height - r)
      ..quadraticBezierTo(size.width, size.height, size.width - r, size.height)
      ..lineTo(r, size.height)
      ..quadraticBezierTo(0, size.height, 0, size.height - r)
      ..lineTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..close();
  }

  @override
  bool shouldReclip(CustomClipper<Path> old) => false;
}

// ─── Dock ──────────────────────────────────────────────────────────────────

class _Dock extends StatelessWidget {
  final List<AppIcon> icons;
  const _Dock({required this.icons});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: icons
            .map((icon) => _AppIcon(icon: icon, showLabel: false))
            .toList(),
      ),
    );
  }
}

// ─── Dots indicator ────────────────────────────────────────────────────────

class _DotsIndicator extends AnimatedWidget {
  final int count;
  const _DotsIndicator({required PageController controller, required this.count})
      : super(listenable: controller);

  PageController get _controller => listenable as PageController;

  @override
  Widget build(BuildContext context) {
    final current = (_controller.page ?? _controller.initialPage).round();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final selected = i == current;
        return Container(
          width: 16,
          height: 16,
          alignment: Alignment.center,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: selected ? 8 : 7,
            height: selected ? 8 : 7,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.45),
            ),
          ),
        );
      }),
    );
  }
}

// ─── Status bar ────────────────────────────────────────────────────────────

class _StatusBar extends StatefulWidget {
  const _StatusBar();

  @override
  State<_StatusBar> createState() => _StatusBarState();
}

class _StatusBarState extends State<_StatusBar> {
  late Timer _timer;
  late String _time;

  @override
  void initState() {
    super.initState();
    _time = _formatted();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      setState(() => _time = _formatted());
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _formatted() {
    final now = DateTime.now();
    final h = now.hour > 12 ? now.hour - 12 : (now.hour == 0 ? 12 : now.hour);
    final m = now.minute.toString().padLeft(2, '0');
    final ampm = now.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $ampm';
  }

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      color: Colors.white,
      fontSize: 13,
      fontWeight: FontWeight.w600,
      shadows: [Shadow(color: Colors.black45, blurRadius: 4)],
    );
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Text(_time, style: style),
          const Spacer(),
          // Signal dots
          Row(
            children: List.generate(
              4,
              (i) => Container(
                width: 4,
                height: 4 + i * 2.0,
                margin: const EdgeInsets.only(right: 2),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: i < 3 ? 1.0 : 0.4),
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          // WiFi icon
          const Icon(Icons.wifi, color: Colors.white, size: 16),
          const SizedBox(width: 6),
          // Battery
          Image.asset(
            'assets/img/psp-mini-hero-iphone-battery_2x.png',
            width: 22,
            height: 12,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.battery_full,
              color: Colors.white,
              size: 16,
            ),
          ),
        ],
      ),
    );
  }
}
