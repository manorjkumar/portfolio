import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

// ════════════════════════════════════════════
//  CONSTANTS
// ════════════════════════════════════════════

const String kLinkedInUrl = 'https://www.linkedin.com/in/manojkumar39/';
const String kGitHubUrl   = 'https://github.com/manorjkumar?tab=repositories';
const String kEmail       = 'manojkumar39@gmail.com';
const String kPhone       = '+91 8610520937';

// ──── NEW color palette: Deep Space + Electric Cyan + Violet ────
const Color kBg       = Color(0xFF060B14);   // Deep space black-blue
const Color kSurface  = Color(0xFF0C1524);   // Dark navy surface
const Color kSurface2 = Color(0xFF132035);   // Elevated navy
const Color kCyan     = Color(0xFF00CFFF);   // Electric cyan
const Color kViolet   = Color(0xFF9461F7);   // Rich violet
const Color kMint     = Color(0xFF00E5A0);   // Neon mint
const Color kAmber    = Color(0xFFFFB347);   // Warm amber accent
const Color kText     = Color(0xFFF0F4FF);   // Cool white
const Color kMuted    = Color(0xFF6B7A99);   // Muted blue-gray
const Color kBorder   = Color(0xFF1A2A45);   // Subtle border

// ════════════════════════════════════════════
//  APP
// ════════════════════════════════════════════

void main() => runApp(const PortfolioApp());

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    final base = ThemeData.dark(useMaterial3: true);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Manojkumar R | Portfolio',
      theme: base.copyWith(
        scaffoldBackgroundColor: kBg,
        colorScheme: base.colorScheme.copyWith(
          primary: kCyan,
          secondary: kViolet,
          surface: kSurface,
        ),
        textTheme: GoogleFonts.poppinsTextTheme(base.textTheme).apply(
          bodyColor: kText,
          displayColor: kText,
        ),
      ),
      home: const PortfolioHome(),
    );
  }
}

// ════════════════════════════════════════════
//  HOME
// ════════════════════════════════════════════

class PortfolioHome extends StatefulWidget {
  const PortfolioHome({super.key});
  @override
  State<PortfolioHome> createState() => _PortfolioHomeState();
}

class _PortfolioHomeState extends State<PortfolioHome>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();

  final GlobalKey _homeKey       = GlobalKey();
  final GlobalKey _aboutKey      = GlobalKey();
  final GlobalKey _skillsKey     = GlobalKey();
  final GlobalKey _experienceKey = GlobalKey();
  final GlobalKey _projectsKey   = GlobalKey();
  final GlobalKey _contactKey    = GlobalKey();

  int    _activeIndex  = 0;
  double _scrollProgress = 0;

  List<GlobalKey> get _sectionKeys =>
      [_homeKey, _aboutKey, _skillsKey, _experienceKey, _projectsKey, _contactKey];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onScroll());
  }

  void _onScroll() {
    if (!mounted || !_scrollController.hasClients) return;
    final max     = _scrollController.position.maxScrollExtent;
    final current = _scrollController.offset;
    final progress = max <= 0 ? 0.0 : (current / max).clamp(0.0, 1.0);

    int active = _activeIndex;
    for (var i = 0; i < _sectionKeys.length; i++) {
      final ctx = _sectionKeys[i].currentContext;
      if (ctx == null) continue;
      final box = ctx.findRenderObject() as RenderBox?;
      if (box == null || !box.attached) continue;
      if (box.localToGlobal(Offset.zero).dy <= 200) active = i;
    }

    if (active != _activeIndex || (progress - _scrollProgress).abs() > 0.005) {
      setState(() {
        _activeIndex    = active;
        _scrollProgress = progress;
      });
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _scrollTo(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(ctx,
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeInOutCubic,
        alignment: 0.05);
  }

  @override
  Widget build(BuildContext context) {
    final width    = MediaQuery.of(context).size.width;
    final isMobile = width < 900;

    return Scaffold(
      body: Stack(
        children: [
          const _AnimatedBackground(),
          SafeArea(
            child: isMobile
                ? _MobileLayout(
                    scrollController: _scrollController,
                    homeKey: _homeKey,
                    aboutKey: _aboutKey,
                    skillsKey: _skillsKey,
                    experienceKey: _experienceKey,
                    projectsKey: _projectsKey,
                    contactKey: _contactKey,
                    onNavTap: _scrollTo,
                    activeIndex: _activeIndex,
                    scrollProgress: _scrollProgress,
                  )
                : _DesktopLayout(
                    scrollController: _scrollController,
                    homeKey: _homeKey,
                    aboutKey: _aboutKey,
                    skillsKey: _skillsKey,
                    experienceKey: _experienceKey,
                    projectsKey: _projectsKey,
                    contactKey: _contactKey,
                    onNavTap: _scrollTo,
                    activeIndex: _activeIndex,
                    scrollProgress: _scrollProgress,
                  ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════
//  ANIMATED BACKGROUND
// ════════════════════════════════════════════

class _AnimatedBackground extends StatefulWidget {
  const _AnimatedBackground();
  @override
  State<_AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<_AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        final t = _ctrl.value * 2 * math.pi;
        return Stack(
          children: [
            // Base background
            Container(color: kBg),
            // Orb 1 – cyan top-left
            Positioned(
              top:  -80 + 50 * math.sin(t * 0.6),
              left: -60 + 35 * math.cos(t * 0.4),
              child: _Orb(size: 420, color: kCyan.withOpacity(0.13)),
            ),
            // Orb 2 – violet right
            Positioned(
              top:  120 + 60 * math.cos(t * 0.5),
              right: -80 + 40 * math.sin(t * 0.7),
              child: _Orb(size: 380, color: kViolet.withOpacity(0.11)),
            ),
            // Orb 3 – mint bottom
            Positioned(
              bottom: -60 + 55 * math.sin(t * 0.3 + 1.2),
              left:   size.width * 0.25,
              child: _Orb(size: 300, color: kMint.withOpacity(0.08)),
            ),
            // Dot grid overlay
            Positioned.fill(child: CustomPaint(painter: _DotGridPainter())),
          ],
        );
      },
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({required this.size, required this.color});
  final double size;
  final Color  color;

  @override
  Widget build(BuildContext context) => Container(
        width: size, height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, Colors.transparent]),
        ),
      );
}

class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = kCyan.withOpacity(0.06)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.fill;
    const step = 52.0;
    for (double x = 0; x < size.width; x += step) {
      for (double y = 0; y < size.height; y += step) {
        canvas.drawCircle(Offset(x, y), 1.2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

// ════════════════════════════════════════════
//  LAYOUTS
// ════════════════════════════════════════════

class _DesktopLayout extends StatelessWidget {
  const _DesktopLayout({
    required this.scrollController,
    required this.homeKey,
    required this.aboutKey,
    required this.skillsKey,
    required this.experienceKey,
    required this.projectsKey,
    required this.contactKey,
    required this.onNavTap,
    required this.activeIndex,
    required this.scrollProgress,
  });

  final ScrollController              scrollController;
  final GlobalKey                     homeKey, aboutKey, skillsKey,
                                      experienceKey, projectsKey, contactKey;
  final void Function(GlobalKey)      onNavTap;
  final int                           activeIndex;
  final double                        scrollProgress;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          SizedBox(
            width: 290,
            child: _Sidebar(
              onNavTap:      onNavTap,
              homeKey:       homeKey,
              aboutKey:      aboutKey,
              skillsKey:     skillsKey,
              experienceKey: experienceKey,
              projectsKey:   projectsKey,
              contactKey:    contactKey,
              activeIndex:   activeIndex,
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: _GlassPane(
                child: Column(
                  children: [
                    // Progress bar
                    _NeonProgressBar(value: scrollProgress),
                    Expanded(
                      child: ListView(
                        controller: scrollController,
                        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 28),
                        children: _buildSections(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildSections() => [
        _SectionAnchor(key: homeKey,       child: const HeroSection()),
        const SizedBox(height: 24),
        _SectionAnchor(key: aboutKey,      child: const AboutSection()),
        const SizedBox(height: 24),
        _SectionAnchor(key: skillsKey,     child: const SkillsSection()),
        const SizedBox(height: 24),
        _SectionAnchor(key: experienceKey, child: const ExperienceSection()),
        const SizedBox(height: 24),
        _SectionAnchor(key: projectsKey,   child: const ProjectsSection()),
        const SizedBox(height: 24),
        _SectionAnchor(key: contactKey,    child: const ContactSection()),
      ];
}

class _MobileLayout extends StatelessWidget {
  const _MobileLayout({
    required this.scrollController,
    required this.homeKey,
    required this.aboutKey,
    required this.skillsKey,
    required this.experienceKey,
    required this.projectsKey,
    required this.contactKey,
    required this.onNavTap,
    required this.activeIndex,
    required this.scrollProgress,
  });

  final ScrollController         scrollController;
  final GlobalKey                homeKey, aboutKey, skillsKey,
                                 experienceKey, projectsKey, contactKey;
  final void Function(GlobalKey) onNavTap;
  final int                      activeIndex;
  final double                   scrollProgress;

  @override
  Widget build(BuildContext context) {
    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 28),
      children: [
        _MobileTopBar(
          onNavTap:      onNavTap,
          homeKey:       homeKey,
          aboutKey:      aboutKey,
          skillsKey:     skillsKey,
          experienceKey: experienceKey,
          projectsKey:   projectsKey,
          contactKey:    contactKey,
          activeIndex:   activeIndex,
        ),
        const SizedBox(height: 8),
        _NeonProgressBar(value: scrollProgress),
        const SizedBox(height: 18),
        _SectionAnchor(key: homeKey,       child: const HeroSection(isMobile: true)),
        const SizedBox(height: 20),
        _SectionAnchor(key: aboutKey,      child: const AboutSection()),
        const SizedBox(height: 20),
        _SectionAnchor(key: skillsKey,     child: const SkillsSection()),
        const SizedBox(height: 20),
        _SectionAnchor(key: experienceKey, child: const ExperienceSection()),
        const SizedBox(height: 20),
        _SectionAnchor(key: projectsKey,   child: const ProjectsSection()),
        const SizedBox(height: 20),
        _SectionAnchor(key: contactKey,    child: const ContactSection()),
      ],
    );
  }
}

// ════════════════════════════════════════════
//  GLASS PANE
// ════════════════════════════════════════════

class _GlassPane extends StatelessWidget {
  const _GlassPane({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
      child: Container(
        decoration: BoxDecoration(
          color: kSurface.withOpacity(0.88),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: kBorder.withOpacity(0.6)),
        ),
        child: child,
      ),
    );
  }
}

// ════════════════════════════════════════════
//  NEON PROGRESS BAR
// ════════════════════════════════════════════

class _NeonProgressBar extends StatelessWidget {
  const _NeonProgressBar({required this.value});
  final double value;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          height: 3,
          color: Colors.white.withOpacity(0.05),
        ),
        FractionallySizedBox(
          widthFactor: value,
          child: Container(
            height: 3,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [kCyan, kViolet, kMint]),
              boxShadow: [BoxShadow(color: kCyan.withOpacity(0.6), blurRadius: 8)],
            ),
          ),
        ),
      ],
    );
  }
}

// ════════════════════════════════════════════
//  SIDEBAR
// ════════════════════════════════════════════

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.onNavTap,
    required this.homeKey,
    required this.aboutKey,
    required this.skillsKey,
    required this.experienceKey,
    required this.projectsKey,
    required this.contactKey,
    required this.activeIndex,
  });

  final void Function(GlobalKey) onNavTap;
  final GlobalKey homeKey, aboutKey, skillsKey, experienceKey, projectsKey, contactKey;
  final int activeIndex;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          decoration: BoxDecoration(
            color: kSurface.withOpacity(0.90),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: kBorder),
          ),
          padding: const EdgeInsets.all(20),
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 6),
                    // Avatar glow
                    Center(
                      child: _AvatarGlow(),
                    ),
                    const SizedBox(height: 18),
                    // Name
                    ShaderMask(
                      shaderCallback: (b) => const LinearGradient(
                        colors: [kCyan, kViolet],
                      ).createShader(b),
                      child: Text(
                        'Manojkumar R',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Full Stack Developer',
                      style: TextStyle(color: kMuted, fontSize: 13),
                    ),
                    Text(
                      'Flutter · Node.js · MongoDB',
                      style: TextStyle(color: kMuted.withOpacity(0.7), fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    // Available badge
                    Container(
                      margin: const EdgeInsets.only(top: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: kMint.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: kMint.withOpacity(0.35)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7, height: 7,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: kMint,
                              boxShadow: [BoxShadow(color: kMint.withOpacity(0.7), blurRadius: 6)],
                            ),
                          ),
                          const SizedBox(width: 7),
                          Text('Open to Work',
                              style: TextStyle(
                                color: kMint,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              )),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Social buttons
                    _SocialRow(
                      icon: FontAwesomeIcons.linkedin,
                      label: 'LinkedIn',
                      color: const Color(0xFF0A66C2),
                      onTap: () => _openExternal(kLinkedInUrl),
                    ),
                    const SizedBox(height: 8),
                    _SocialRow(
                      icon: FontAwesomeIcons.github,
                      label: 'GitHub',
                      color: kMuted,
                      onTap: () => _openExternal(kGitHubUrl),
                    ),
                    const SizedBox(height: 22),
                    // Nav buttons
                    ..._navItems.map((item) => _NavButton(
                          label:    item.$1,
                          icon:     item.$2,
                          onTap:    () => onNavTap(item.$3),
                          selected: activeIndex == item.$4,
                          accent:   item.$5,
                        )),
                    const SizedBox(height: 18),
                    // Stats
                    const _SidebarStats(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<(String, IconData, GlobalKey, int, Color)> get _navItems => [
        ('Home',       Icons.home_rounded,         homeKey,       0, kCyan),
        ('About',      Icons.person_rounded,        aboutKey,      1, kViolet),
        ('Skills',     Icons.code_rounded,          skillsKey,     2, kMint),
        ('Experience', Icons.work_outline_rounded,  experienceKey, 3, kAmber),
        ('Projects',   Icons.folder_open_rounded,   projectsKey,   4, kCyan),
        ('Contact',    Icons.mail_outline_rounded,  contactKey,    5, kViolet),
      ];
}

class _AvatarGlow extends StatefulWidget {
  @override
  State<_AvatarGlow> createState() => _AvatarGlowState();
}

class _AvatarGlowState extends State<_AvatarGlow> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double>   _pulse;

  @override
  void initState() {
    super.initState();
    _ctrl  = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
    _pulse = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (_, __) => Container(
        width: 76, height: 76,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(colors: [kCyan, kViolet]),
          boxShadow: [
            BoxShadow(
              color: kCyan.withOpacity(0.25 + 0.2 * _pulse.value),
              blurRadius: 20 + 16 * _pulse.value,
              spreadRadius: 2,
            ),
          ],
        ),
        child: const Center(
          child: Text('MR',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 1,
              )),
        ),
      ),
    );
  }
}

class _SocialRow extends StatefulWidget {
  const _SocialRow({required this.icon, required this.label, required this.color, required this.onTap});
  final IconData icon;
  final String   label;
  final Color    color;
  final VoidCallback onTap;
  @override
  State<_SocialRow> createState() => _SocialRowState();
}

class _SocialRowState extends State<_SocialRow> {
  bool _hover = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit:  (_) => setState(() => _hover = false),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: _hover ? widget.color.withOpacity(0.12) : kSurface2,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _hover ? widget.color.withOpacity(0.45) : kBorder),
            boxShadow: _hover
                ? [BoxShadow(color: widget.color.withOpacity(0.18), blurRadius: 16)]
                : [],
          ),
          child: Row(
            children: [
              FaIcon(widget.icon, size: 15, color: widget.color),
              const SizedBox(width: 10),
              Text(widget.label,
                  style: TextStyle(
                    color: kText,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  )),
              const Spacer(),
              Icon(Icons.north_east_rounded, size: 14, color: kMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatefulWidget {
  const _NavButton({
    required this.label,
    required this.icon,
    required this.onTap,
    required this.selected,
    required this.accent,
  });
  final String       label;
  final IconData     icon;
  final VoidCallback onTap;
  final bool         selected;
  final Color        accent;
  @override
  State<_NavButton> createState() => _NavButtonState();
}

class _NavButtonState extends State<_NavButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.selected || _hover;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit:  (_) => setState(() => _hover = false),
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              color: active ? widget.accent.withOpacity(0.12) : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: active ? widget.accent.withOpacity(0.5) : kBorder.withOpacity(0.5),
              ),
              boxShadow: active
                  ? [BoxShadow(color: widget.accent.withOpacity(0.18), blurRadius: 14, offset: const Offset(0, 4))]
                  : [],
            ),
            child: Row(
              children: [
                Icon(widget.icon, size: 17,
                    color: active ? widget.accent : kMuted),
                const SizedBox(width: 10),
                Text(widget.label,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: active ? kText : kMuted,
                    )),
                if (widget.selected) ...[
                  const Spacer(),
                  Container(
                    width: 6, height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: widget.accent,
                      boxShadow: [BoxShadow(color: widget.accent, blurRadius: 6)],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SidebarStats extends StatelessWidget {
  const _SidebarStats();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _StatCard(endValue: 3,   suffix: '+', label: 'Projects',  color: kCyan)),
        const SizedBox(width: 8),
        Expanded(child: _StatCard(endValue: 1,   suffix: '+', label: 'Years Exp', color: kViolet)),
        const SizedBox(width: 8),
        Expanded(child: _StatCard(endValue: 100, suffix: '%', label: 'Passion',   color: kMint)),
      ],
    );
  }
}

class _StatCard extends StatefulWidget {
  const _StatCard({required this.endValue, required this.suffix, required this.label, required this.color});
  final double endValue;
  final String suffix;
  final String label;
  final Color  color;
  @override
  State<_StatCard> createState() => _StatCardState();
}

class _StatCardState extends State<_StatCard> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double>   _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
    Future.delayed(const Duration(milliseconds: 600), () { if (mounted) _ctrl.forward(); });
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) {
        final current = (_anim.value * widget.endValue).round();
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: widget.color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: widget.color.withOpacity(0.25)),
          ),
          child: Column(
            children: [
              Text('$current${widget.suffix}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: widget.color,
                  )),
              const SizedBox(height: 4),
              Text(widget.label,
                  style: const TextStyle(fontSize: 10, color: kMuted),
                  textAlign: TextAlign.center),
            ],
          ),
        );
      },
    );
  }
}

// ════════════════════════════════════════════
//  MOBILE TOP BAR
// ════════════════════════════════════════════

class _MobileTopBar extends StatelessWidget {
  const _MobileTopBar({
    required this.onNavTap,
    required this.homeKey,
    required this.aboutKey,
    required this.skillsKey,
    required this.experienceKey,
    required this.projectsKey,
    required this.contactKey,
    required this.activeIndex,
  });

  final void Function(GlobalKey) onNavTap;
  final GlobalKey homeKey, aboutKey, skillsKey, experienceKey, projectsKey, contactKey;
  final int activeIndex;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          decoration: BoxDecoration(
            color: kSurface.withOpacity(0.92),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: kBorder),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShaderMask(
                shaderCallback: (b) => const LinearGradient(colors: [kCyan, kViolet]).createShader(b),
                child: Text('Manojkumar R',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800, color: Colors.white)),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8, runSpacing: 8,
                children: [
                  _MiniNav(label: 'Home',     onTap: () => onNavTap(homeKey),       selected: activeIndex == 0, color: kCyan),
                  _MiniNav(label: 'About',    onTap: () => onNavTap(aboutKey),      selected: activeIndex == 1, color: kViolet),
                  _MiniNav(label: 'Skills',   onTap: () => onNavTap(skillsKey),     selected: activeIndex == 2, color: kMint),
                  _MiniNav(label: 'Exp',      onTap: () => onNavTap(experienceKey), selected: activeIndex == 3, color: kAmber),
                  _MiniNav(label: 'Projects', onTap: () => onNavTap(projectsKey),   selected: activeIndex == 4, color: kCyan),
                  _MiniNav(label: 'Contact',  onTap: () => onNavTap(contactKey),    selected: activeIndex == 5, color: kViolet),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniNav extends StatelessWidget {
  const _MiniNav({required this.label, required this.onTap, required this.selected, required this.color});
  final String       label;
  final VoidCallback onTap;
  final bool         selected;
  final Color        color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color:  selected ? color.withOpacity(0.18) : kSurface2,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? color.withOpacity(0.5) : kBorder),
          boxShadow: selected ? [BoxShadow(color: color.withOpacity(0.2), blurRadius: 10)] : [],
        ),
        child: Text(label,
            style: TextStyle(
              color: selected ? color : kMuted,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            )),
      ),
    );
  }
}

// ════════════════════════════════════════════
//  REUSABLE WIDGETS
// ════════════════════════════════════════════

/// Typewriter text effect
class _TypewriterText extends StatefulWidget {
  const _TypewriterText({required this.text, required this.style, this.speed = 55, this.startDelay = 300});
  final String      text;
  final TextStyle?  style;
  final int         speed;
  final int         startDelay;
  @override
  State<_TypewriterText> createState() => _TypewriterTextState();
}

class _TypewriterTextState extends State<_TypewriterText> {
  String _displayed = '';
  Timer? _timer;
  int    _index = 0;

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: widget.startDelay), _startTyping);
  }

  void _startTyping() {
    _timer = Timer.periodic(Duration(milliseconds: widget.speed), (t) {
      if (_index < widget.text.length) {
        setState(() => _displayed = widget.text.substring(0, ++_index));
      } else {
        t.cancel();
      }
    });
  }

  @override
  void dispose() { _timer?.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(text: _displayed, style: widget.style),
          TextSpan(
            text: '▌',
            style: widget.style?.copyWith(color: kCyan, fontWeight: FontWeight.w100),
          ),
        ],
      ),
    );
  }
}

/// Fade + slide-in on mount
class _FadeSlideIn extends StatefulWidget {
  const _FadeSlideIn({required this.child, this.delay = Duration.zero, this.fromY = 20.0});
  final Widget   child;
  final Duration delay;
  final double   fromY;
  @override
  State<_FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<_FadeSlideIn> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double>   _fade;
  late final Animation<Offset>   _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _fade  = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: Offset(0, widget.fromY / 100),
      end:   Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    Future.delayed(widget.delay, () { if (mounted) _ctrl.forward(); });
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(opacity: _fade, child: SlideTransition(position: _slide, child: widget.child));
  }
}

/// Section card with neon accent header
class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child, this.accent = kCyan, this.icon});
  final String  title;
  final Widget  child;
  final Color   accent;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: kSurface.withOpacity(0.7),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: kBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: accent.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: accent.withOpacity(0.3)),
                  ),
                  child: Icon(icon, size: 18, color: accent),
                ),
                const SizedBox(width: 12),
              ],
              Text(
                title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: kText,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            height: 2, width: 48,
            margin: EdgeInsets.only(left: icon != null ? 48 : 0),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [accent, accent.withOpacity(0)]),
              borderRadius: BorderRadius.circular(999),
              boxShadow: [BoxShadow(color: accent.withOpacity(0.5), blurRadius: 6)],
            ),
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}

/// Glow button
class _GlowButton extends StatefulWidget {
  const _GlowButton({required this.label, required this.onTap, this.icon, this.color = kCyan, this.outlined = false});
  final String       label;
  final VoidCallback onTap;
  final IconData?    icon;
  final Color        color;
  final bool         outlined;
  @override
  State<_GlowButton> createState() => _GlowButtonState();
}

class _GlowButtonState extends State<_GlowButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final isDark = widget.color.computeLuminance() > 0.4;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit:  (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          decoration: BoxDecoration(
            gradient: widget.outlined
                ? null
                : LinearGradient(colors: [widget.color, widget.color.withOpacity(0.75)]),
            color: widget.outlined ? Colors.transparent : null,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: widget.color.withOpacity(widget.outlined ? 0.55 : 0.0)),
            boxShadow: _hover
                ? [BoxShadow(color: widget.color.withOpacity(0.38), blurRadius: 22, spreadRadius: 1)]
                : [],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, size: 17,
                    color: widget.outlined ? widget.color : (isDark ? Colors.black87 : Colors.white)),
                const SizedBox(width: 8),
              ],
              Text(widget.label,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: widget.outlined ? widget.color : (isDark ? Colors.black87 : Colors.white),
                  )),
            ],
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════
//  HERO SECTION
// ════════════════════════════════════════════

class HeroSection extends StatelessWidget {
  const HeroSection({super.key, this.isMobile = false});
  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 20 : 28),
      decoration: BoxDecoration(
        color: kSurface.withOpacity(0.7),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: kBorder),
      ),
      child: isMobile
          ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _FadeSlideIn(child: _HeroText()),
              const SizedBox(height: 20),
              _FadeSlideIn(delay: const Duration(milliseconds: 200), child: _HeroCard()),
            ])
          : Row(children: [
              Expanded(flex: 6, child: _FadeSlideIn(child: _HeroText())),
              const SizedBox(width: 24),
              Expanded(flex: 4, child: _FadeSlideIn(delay: const Duration(milliseconds: 200), child: _HeroCard())),
            ]),
    );
  }
}

class _HeroText extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: kCyan.withOpacity(0.10),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: kCyan.withOpacity(0.30)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.flash_on_rounded, size: 14, color: kCyan),
              SizedBox(width: 6),
              Text('Available for projects', style: TextStyle(color: kCyan, fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Gradient name
        ShaderMask(
          shaderCallback: (b) => const LinearGradient(
            colors: [kCyan, kViolet, Color(0xFFFF6BFF)],
          ).createShader(b),
          child: Text(
            'Hi, I\'m\nManojkumar R',
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  height: 1.05,
                  color: Colors.white,
                ),
          ),
        ),
        const SizedBox(height: 16),
        // Typewriter subtitle
        _TypewriterText(
          text: 'Full Stack Developer building modern Flutter apps, HRM systems, and automation-driven solutions.',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: kMuted,
                height: 1.6,
              ),
          speed: 28,
          startDelay: 500,
        ),
        const SizedBox(height: 24),
        // CTA buttons
        Wrap(
          spacing: 12, runSpacing: 12,
          children: [
            _GlowButton(label: 'View Projects', icon: Icons.arrow_forward_rounded, onTap: () {}),
            _GlowButton(label: 'GitHub',  icon: FontAwesomeIcons.github,   onTap: () => _openExternal(kGitHubUrl),   color: kViolet, outlined: true),
            _GlowButton(label: 'LinkedIn',icon: FontAwesomeIcons.linkedin,  onTap: () => _openExternal(kLinkedInUrl), color: kMuted,  outlined: true),
          ],
        ),
        const SizedBox(height: 20),
        // Tech chips
        Wrap(
          spacing: 8, runSpacing: 8,
          children: [
            _TechChip(text: 'Flutter',   color: kCyan),
            _TechChip(text: 'Node.js',   color: kMint),
            _TechChip(text: 'MongoDB',   color: kViolet),
            _TechChip(text: 'REST APIs', color: kAmber),
            _TechChip(text: 'Python',    color: kMuted),
          ],
        ),
      ],
    );
  }
}

class _TechChip extends StatelessWidget {
  const _TechChip({required this.text, required this.color});
  final String text;
  final Color  color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w600)),
    );
  }
}

class _HeroCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kSurface2,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kBorder),
        boxShadow: [BoxShadow(color: kCyan.withOpacity(0.05), blurRadius: 30)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _InfoRow(icon: Icons.work_outline_rounded,  label: 'Role',    value: 'Tech Trainee',     color: kCyan),
          const SizedBox(height: 16),
          _InfoRow(icon: Icons.code_rounded,          label: 'Focus',   value: 'Flutter + Backend', color: kViolet),
          const SizedBox(height: 16),
          _InfoRow(icon: Icons.star_border_rounded,   label: 'Passion', value: 'Smart Products',   color: kMint),
          const SizedBox(height: 16),
          _InfoRow(icon: Icons.rocket_launch_rounded, label: 'Goal',    value: 'Build impact',     color: kAmber),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, required this.value, required this.color});
  final IconData icon;
  final String   label, value;
  final Color    color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: kMuted, fontSize: 11)),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w700, color: kText)),
            ],
          ),
        ),
      ],
    );
  }
}

// ════════════════════════════════════════════
//  ABOUT SECTION
// ════════════════════════════════════════════

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'About Me',
      accent: kViolet,
      icon: Icons.person_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'I am a Full Stack Developer with hands-on experience building production HRM solutions. '
            'I enjoy creating clean interfaces, useful automation, and applications that make work faster and easier.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: kMuted, height: 1.8),
          ),
          const SizedBox(height: 14),
          Text(
            'My journey started with AI and grew into full-stack development, where I combine Flutter, Node.js, and MongoDB to build practical products that solve real problems.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: kMuted, height: 1.8),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10, runSpacing: 10,
            children: [
              _AboutBadge(icon: Icons.psychology_rounded,      text: 'Problem Solver',   color: kCyan),
              _AboutBadge(icon: Icons.design_services_rounded, text: 'UI Focused',        color: kViolet),
              _AboutBadge(icon: Icons.auto_awesome_rounded,    text: 'Detail Oriented',   color: kMint),
            ],
          ),
        ],
      ),
    );
  }
}

class _AboutBadge extends StatelessWidget {
  const _AboutBadge({required this.icon, required this.text, required this.color});
  final IconData icon;
  final String   text;
  final Color    color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Text(text, style: TextStyle(color: kText, fontWeight: FontWeight.w600, fontSize: 13)),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════
//  SKILLS SECTION
// ════════════════════════════════════════════

class SkillsSection extends StatelessWidget {
  const SkillsSection({super.key});

  @override
  Widget build(BuildContext context) {
    const skills = [
      ('Flutter / Dart',          0.92, kCyan),
      ('Node.js / Express',       0.86, kMint),
      ('MongoDB / REST APIs',     0.84, kViolet),
      ('Git / GitHub / Postman',  0.82, kAmber),
      ('Python / Selenium',       0.72, Color(0xFF60A5FA)),
    ];

    final skillWidgets = <Widget>[];
    for (int i = 0; i < skills.length; i++) {
      final s = skills[i];
      skillWidgets.add(Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: _AnimatedSkillBar(
          label: s.$1,
          value: s.$2,
          color: s.$3,
          delay: Duration(milliseconds: 150 * i),
        ),
      ));
    }

    return _SectionCard(
      title: 'Skills',
      accent: kMint,
      icon: Icons.code_rounded,
      child: Column(children: skillWidgets),
    );
  }
}

class _AnimatedSkillBar extends StatefulWidget {
  const _AnimatedSkillBar({required this.label, required this.value, required this.color, this.delay = Duration.zero});
  final String   label;
  final double   value;
  final Color    color;
  final Duration delay;
  @override
  State<_AnimatedSkillBar> createState() => _AnimatedSkillBarState();
}

class _AnimatedSkillBarState extends State<_AnimatedSkillBar> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double>   _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
    Future.delayed(widget.delay, () { if (mounted) _ctrl.forward(); });
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) {
        final current = _anim.value * widget.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(widget.label,
                    style: const TextStyle(fontWeight: FontWeight.w600, color: kText, fontSize: 14)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: widget.color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: widget.color.withOpacity(0.3)),
                  ),
                  child: Text(
                    '${(current * 100).round()}%',
                    style: TextStyle(color: widget.color, fontWeight: FontWeight.w700, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Stack(
              children: [
                Container(
                  height: 7, width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: current.clamp(0.0, 1.0),
                  child: Container(
                    height: 7,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [widget.color, widget.color.withOpacity(0.55)]),
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: [BoxShadow(color: widget.color.withOpacity(0.55), blurRadius: 8)],
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

// ════════════════════════════════════════════
//  EXPERIENCE SECTION
// ════════════════════════════════════════════

class ExperienceSection extends StatelessWidget {
  const ExperienceSection({super.key});

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'Experience',
      accent: kAmber,
      icon: Icons.work_outline_rounded,
      child: Column(
        children: [
          _TimelineItem(
            title:       'ZeAI Soft — Tech Trainee',
            period:      'Dec 2024 – Present',
            description: 'Built production HRM features including attendance, break tracking, leave management, and automation modules using Flutter, Node.js, Express, and MongoDB.',
            color:       kCyan,
            icon:        Icons.computer_rounded,
          ),
          const _TimelineConnector(),
          _TimelineItem(
            title:       'ZeAI Soft — AI Intern',
            period:      'Dec 2024 – Jun 2025',
            description: 'Completed AI internship covering HTML, CSS, Python, machine learning basics, and deep learning fundamentals.',
            color:       kViolet,
            icon:        Icons.psychology_rounded,
          ),
          const _TimelineConnector(),
          _TimelineItem(
            title:       'Digital Marketing Executive',
            period:      'Jul 2021 – Feb 2022',
            description: 'Handled product photography, creative editing, ad shooting, and poster design for digital campaigns.',
            color:       kAmber,
            icon:        Icons.camera_alt_rounded,
            isLast:      true,
          ),
        ],
      ),
    );
  }
}

class _TimelineConnector extends StatelessWidget {
  const _TimelineConnector();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 19),
      child: Container(
        width: 2, height: 24,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [kCyan.withOpacity(0.3), kViolet.withOpacity(0.3)],
            begin: Alignment.topCenter,
            end:   Alignment.bottomCenter,
          ),
        ),
      ),
    );
  }
}

class _TimelineItem extends StatefulWidget {
  const _TimelineItem({
    required this.title,
    required this.period,
    required this.description,
    required this.color,
    required this.icon,
    this.isLast = false,
  });
  final String   title, period, description;
  final Color    color;
  final IconData icon;
  final bool     isLast;
  @override
  State<_TimelineItem> createState() => _TimelineItemState();
}

class _TimelineItemState extends State<_TimelineItem> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit:  (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        transform: Matrix4.identity()..translate(0.0, _hover ? -2.0 : 0.0),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: _hover ? widget.color.withOpacity(0.06) : kSurface2,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: _hover ? widget.color.withOpacity(0.45) : kBorder,
            width: _hover ? 1.5 : 1,
          ),
          boxShadow: _hover
              ? [BoxShadow(color: widget.color.withOpacity(0.12), blurRadius: 20)]
              : [],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: widget.color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: widget.color.withOpacity(0.35)),
                boxShadow: _hover
                    ? [BoxShadow(color: widget.color.withOpacity(0.3), blurRadius: 12)]
                    : [],
              ),
              child: Icon(widget.icon, size: 18, color: widget.color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(widget.title,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: kText)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: widget.color.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(widget.period,
                        style: TextStyle(color: widget.color, fontSize: 11, fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(height: 10),
                  Text(widget.description,
                      style: const TextStyle(color: kMuted, height: 1.65, fontSize: 13)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════
//  PROJECTS SECTION
// ════════════════════════════════════════════

class ProjectsSection extends StatelessWidget {
  const ProjectsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'Projects',
      accent: kCyan,
      icon: Icons.folder_open_rounded,
      child: Wrap(
        spacing: 16, runSpacing: 16,
        children: [
          _ProjectCard(
            title:       'ZeAI HRM System',
            subtitle:    'Flutter · Node.js · MongoDB',
            description: 'A full-stack HRM platform for attendance, breaks, leave management, employee tools, mail, offer letters, and certificates.',
            accent:      kCyan,
            icon:        FontAwesomeIcons.buildingUser,
            tags:        const ['Flutter', 'Node.js', 'MongoDB', 'REST API'],
          ),
          _ProjectCard(
            title:       'Smart Waste Mgmt',
            subtitle:    'IoT · Automation',
            description: 'An IoT-based smart waste system with sensor-enabled dustbins for automated segregation and real-time monitoring.',
            accent:      kMint,
            icon:        FontAwesomeIcons.recycle,
            tags:        const ['IoT', 'Python', 'Sensors', 'Arduino'],
          ),
          _ProjectCard(
            title:       'Portfolio Website',
            subtitle:    'Flutter Web',
            description: 'A modern personal portfolio with smooth scrolling, responsive sections, and animated UI components.',
            accent:      kViolet,
            icon:        FontAwesomeIcons.globe,
            tags:        const ['Flutter Web', 'Dart', 'Animation'],
          ),
        ],
      ),
    );
  }
}

class _ProjectCard extends StatefulWidget {
  const _ProjectCard({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.accent,
    required this.icon,
    required this.tags,
  });

  final String title, subtitle, description;
  final Color accent;
  final IconData icon;
  final List<String> tags;

  @override
  State<_ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<_ProjectCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        transform: Matrix4.identity()..translate(0.0, _hover ? -5.0 : 0.0),
        width: 300,
        decoration: BoxDecoration(
          color: _hover ? kSurface2 : kSurface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: kBorder,
            width: 1,
          ),
          boxShadow: _hover
              ? [
                  BoxShadow(
                    color: widget.accent.withOpacity(0.18),
                    blurRadius: 30,
                    offset: const Offset(0, 10),
                  )
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 12,
                  )
                ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: _hover ? 2 : 1.5,
                  color: widget.accent.withOpacity(_hover ? 0.9 : 0.45),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: widget.accent.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(
                              color: widget.accent.withOpacity(0.35),
                            ),
                            boxShadow: _hover
                                ? [
                                    BoxShadow(
                                      color: widget.accent.withOpacity(0.3),
                                      blurRadius: 14,
                                    )
                                  ]
                                : [],
                          ),
                          child: Center(
                            child: FaIcon(
                              widget.icon,
                              size: 20,
                              color: widget.accent,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Icon(
                          Icons.north_east_rounded,
                          size: 18,
                          color: _hover ? widget.accent : kMuted,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: kText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.subtitle,
                      style: TextStyle(
                        color: widget.accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      widget.description,
                      style: const TextStyle(
                        color: kMuted,
                        height: 1.6,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: widget.tags
                          .map(
                            (t) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: widget.accent.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: widget.accent.withOpacity(0.2),
                                ),
                              ),
                              child: Text(
                                t,
                                style: TextStyle(
                                  color: widget.accent,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════
//  CONTACT SECTION
// ════════════════════════════════════════════

class ContactSection extends StatelessWidget {
  const ContactSection({super.key});

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'Get In Touch',
      accent: kViolet,
      icon: Icons.mail_outline_rounded,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [kCyan.withOpacity(0.06), kViolet.withOpacity(0.06)],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: kBorder),
            ),
            child: Text(
              "I'm currently open to new opportunities and collaborations. Whether you have a project idea, a question, or just want to say hi — my inbox is always open!",
              style: const TextStyle(color: kMuted, height: 1.7),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12, runSpacing: 12,
            children: [
              _ContactChip(icon: Icons.email_outlined,      label: kEmail,    hint: 'Send Email', color: kCyan,                    onTap: () => _openExternal('mailto:$kEmail')),
              _ContactChip(icon: Icons.phone_outlined,      label: kPhone,    hint: 'Call',       color: kMint,                    onTap: () => _openExternal('tel:$kPhone')),
              _ContactChip(icon: FontAwesomeIcons.linkedin, label: 'LinkedIn',hint: 'Connect',    color: const Color(0xFF0A66C2),  onTap: () => _openExternal(kLinkedInUrl)),
              _ContactChip(icon: FontAwesomeIcons.github,   label: 'GitHub',  hint: 'Follow',     color: kViolet,                  onTap: () => _openExternal(kGitHubUrl)),
            ],
          ),
        ],
      ),
    );
  }
}

class _ContactChip extends StatefulWidget {
  const _ContactChip({required this.icon, required this.label, required this.hint, required this.color, required this.onTap});
  final IconData     icon;
  final String       label, hint;
  final Color        color;
  final VoidCallback onTap;
  @override
  State<_ContactChip> createState() => _ContactChipState();
}

class _ContactChipState extends State<_ContactChip> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit:  (_) => setState(() => _hover = false),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: _hover ? widget.color.withOpacity(0.12) : kSurface2,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _hover ? widget.color.withOpacity(0.5) : kBorder,
              width: _hover ? 1.5 : 1,
            ),
            boxShadow: _hover
                ? [BoxShadow(color: widget.color.withOpacity(0.2), blurRadius: 18)]
                : [],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: widget.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(widget.icon, size: 16, color: widget.color),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.hint,
                      style: TextStyle(color: widget.color, fontSize: 11, fontWeight: FontWeight.w600)),
                  Text(widget.label,
                      style: const TextStyle(color: kText, fontWeight: FontWeight.w600, fontSize: 13)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════
//  UTILITIES
// ════════════════════════════════════════════

class _SectionAnchor extends StatelessWidget {
  const _SectionAnchor({required this.child, required Key key}) : super(key: key);
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

Future<void> _openExternal(String url) async {
  final uri = Uri.parse(url);
  final ok  = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!ok) debugPrint('Could not launch $url');
}