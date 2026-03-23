import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../notifiers/trip_input_notifier.dart';
import '../notifiers/plan_notifier.dart';
import 'loading_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late TextEditingController _destinationController;

  @override
  void initState() {
    super.initState();
    _destinationController = TextEditingController();
  }

  @override
  void dispose() {
    _destinationController.dispose();
    super.dispose();
  }

  void _onGenerateTrip() {
    final input = ref.read(tripInputProvider);
    if (!input.isValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please enter a destination',
            style: GoogleFonts.inter(fontWeight: FontWeight.w500),
          ),
          backgroundColor: AppTheme.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
      return;
    }

    ref.read(planProvider.notifier).generatePlan();
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const LoadingScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final input = ref.watch(tripInputProvider);
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Stack(
        children: [
          // Background blur image
          Positioned.fill(
            child: Opacity(
              opacity: 0.08,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [
                      AppTheme.primary.withValues(alpha: 0.3),
                      AppTheme.secondary.withValues(alpha: 0.2),
                      AppTheme.tertiary.withValues(alpha: 0.1),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Main content
          CustomScrollView(
            slivers: [
              // App Bar
              SliverAppBar(
                floating: true,
                snap: true,
                elevation: 0,
                backgroundColor: Colors.white.withValues(alpha: 0.7),
                surfaceTintColor: Colors.transparent,
                title: const GradientLogo(),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined,
                        color: AppTheme.onSurfaceVariant),
                    onPressed: () {},
                  ),
                  const SizedBox(width: 8),
                ],
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    SizedBox(height: screenHeight * 0.03),
                    // Hero Text
                    Text(
                      'Where do you\nwant to go?',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.onSurface,
                        letterSpacing: -1,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Tell us your mood, we\'ll handle the map.',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        color: AppTheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Search Input
                    _buildSearchInput(),
                    const SizedBox(height: 36),

                    // Duration Selector
                    _buildDurationSection(input),
                    const SizedBox(height: 28),

                    // Budget Slider
                    _buildBudgetSection(input),
                    const SizedBox(height: 28),

                    // Travel Type
                    _buildTravelTypeSection(input),
                    const SizedBox(height: 40),

                    // Generate Button
                    GradientButton(
                      text: 'Generate Trip',
                      icon: Icons.auto_awesome,
                      onPressed: _onGenerateTrip,
                    ),
                    const SizedBox(height: 20),

                    // Footer
                    Center(
                      child: Text(
                        'Powered by Gemini AI',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.outline,
                        ),
                      ),
                    ),
                    const SizedBox(height: 100),
                  ]),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchInput() {
    return GlassCard(
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primaryContainer.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.travel_explore, color: AppTheme.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _destinationController,
              onChanged: (value) {
                ref.read(tripInputProvider.notifier).setDestination(value);
              },
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: AppTheme.onSurface,
              ),
              decoration: InputDecoration(
                hintText: 'Search destination...',
                hintStyle: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.outlineVariant,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDurationSection(tripInput) {
    final days = [1, 2, 3, 4, 5];
    final labels = ['1 Day', '2 Days', '3 Days', '4 Days', '5+ Days'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(text: 'Duration'),
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: List.generate(days.length, (index) {
            final isSelected = tripInput.days == days[index];
            return GestureDetector(
              onTap: () {
                ref.read(tripInputProvider.notifier).setDays(days[index]);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  color: isSelected ? AppTheme.primary : AppTheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(9999),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppTheme.primary.withValues(alpha: 0.2),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          )
                        ]
                      : [],
                ),
                child: Text(
                  labels[index],
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? Colors.white : AppTheme.onSurfaceVariant,
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildBudgetSection(tripInput) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const SectionLabel(text: 'Budget'),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(9999),
                border: Border.all(
                  color: AppTheme.primary.withValues(alpha: 0.1),
                ),
              ),
              child: Text(
                tripInput.budgetFormatted,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 6,
            activeTrackColor: AppTheme.primary,
            inactiveTrackColor: AppTheme.surfaceContainerHighest,
            thumbColor: Colors.white,
            thumbShape: _CustomThumbShape(),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
            overlayColor: AppTheme.primary.withValues(alpha: 0.1),
          ),
          child: Slider(
            value: tripInput.budget,
            min: 5000,
            max: 500000,
            divisions: 99,
            onChanged: (value) {
              ref.read(tripInputProvider.notifier).setBudget(value);
            },
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'ECONOMY',
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppTheme.outline,
                letterSpacing: 1.5,
              ),
            ),
            Text(
              'LUXURY',
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppTheme.outline,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTravelTypeSection(tripInput) {
    final types = [
      {'label': 'Solo', 'icon': Icons.person},
      {'label': 'Friends', 'icon': Icons.groups},
      {'label': 'Family', 'icon': Icons.family_restroom},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel(text: 'Travel Type'),
        const SizedBox(height: 14),
        Row(
          children: types.map((type) {
            final isSelected = tripInput.travelType == type['label'];
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: type != types.last ? 12 : 0,
                ),
                child: GestureDetector(
                  onTap: () {
                    ref
                        .read(tripInputProvider.notifier)
                        .setTravelType(type['label'] as String);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.surfaceContainerLow
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected
                            ? AppTheme.primary.withValues(alpha: 0.2)
                            : AppTheme.outlineVariant.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          type['icon'] as IconData,
                          color: AppTheme.primary,
                          size: 28,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          type['label'] as String,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _CustomThumbShape extends RoundSliderThumbShape {
  _CustomThumbShape() : super(enabledThumbRadius: 12);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final canvas = context.canvas;

    // Shadow
    canvas.drawCircle(
      center + const Offset(0, 2),
      12,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.1)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );

    // White circle
    canvas.drawCircle(
      center,
      12,
      Paint()..color = Colors.white,
    );

    // Primary border
    canvas.drawCircle(
      center,
      12,
      Paint()
        ..color = AppTheme.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
  }
}
