import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../notifiers/plan_notifier.dart';
import '../services/storage_service.dart';
import '../models/trip_plan.dart';
import 'loading_screen.dart';

/// Maps a material icon name string to an [IconData].
IconData _mapIcon(String iconName) {
  const icons = {
    'hotel': Icons.hotel,
    'restaurant': Icons.restaurant,
    'hiking': Icons.hiking,
    'sailing': Icons.sailing,
    'photo_camera': Icons.photo_camera,
    'museum': Icons.museum,
    'local_bar': Icons.local_bar,
    'local_cafe': Icons.local_cafe,
    'temple_buddhist': Icons.temple_buddhist,
    'mosque': Icons.mosque,
    'church': Icons.church,
    'shopping_bag': Icons.shopping_bag,
    'spa': Icons.spa,
    'pool': Icons.pool,
    'train': Icons.train,
    'flight': Icons.flight,
    'directions_car': Icons.directions_car,
    'directions_bus': Icons.directions_bus,
    'bakery_dining': Icons.bakery_dining,
    'local_pizza': Icons.local_pizza,
    'ramen_dining': Icons.ramen_dining,
    'lunch_dining': Icons.lunch_dining,
    'dinner_dining': Icons.dinner_dining,
    'icecream': Icons.icecream,
    'cake': Icons.cake,
    'local_dining': Icons.local_dining,
    'place': Icons.place,
    'beach_access': Icons.beach_access,
    'landscape': Icons.landscape,
    'park': Icons.park,
    'nightlife': Icons.nightlife,
    'attractions': Icons.attractions,
    'sports_esports': Icons.sports_esports,
    'golf_course': Icons.golf_course,
    'surfing': Icons.surfing,
    'kayaking': Icons.kayaking,
    'scuba_diving': Icons.scuba_diving,
    'forest': Icons.forest,
    'water': Icons.water,
    'apartment': Icons.apartment,
    'payments': Icons.payments,
    'calendar_today': Icons.calendar_today,
    'group': Icons.group,
    'verified': Icons.verified,
    'map': Icons.map,
  };
  return icons[iconName] ?? Icons.place;
}

class ResultScreen extends ConsumerWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final planState = ref.watch(planProvider);
    final plan = planState.plan;

    if (plan == null) {
      return const Scaffold(
        body: Center(child: Text('No plan data available')),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // Hero header with image
              _buildHeroHeader(context, plan),

              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    const SizedBox(height: 32),

                    // Itinerary section
                    _buildItinerarySection(context, plan),

                    const SizedBox(height: 48),

                    // Budget section
                    _buildBudgetSection(context, plan),

                    const SizedBox(height: 48),

                    // Food section
                    _buildFoodSection(context, plan),

                    // Bottom space for action buttons
                    const SizedBox(height: 140),
                  ]),
                ),
              ),
            ],
          ),

          // Action buttons
          _buildActionButtons(context, ref, plan),

          // App bar overlay
          _buildAppBar(context, ref),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, WidgetRef ref) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + 8,
          left: 16,
          right: 16,
          bottom: 12,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.7),
          boxShadow: [AppTheme.ambientShadow],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: () {
                ref.read(planProvider.notifier).reset();
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              child: const GradientLogo(),
            ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.share, color: Color(0xFF64748B)),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Share feature coming soon!',
                            style: GoogleFonts.inter()),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    );
                  },
                ),
                IconButton(
                  icon:
                      const Icon(Icons.more_vert, color: Color(0xFF64748B)),
                  onPressed: () {},
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroHeader(BuildContext context, TripPlan plan) {
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 420,
        child: Stack(
          children: [
            // Gradient background (replaces image since we can't load from web in all cases)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppTheme.primary.withValues(alpha: 0.15),
                      AppTheme.secondary.withValues(alpha: 0.08),
                      AppTheme.surface,
                    ],
                  ),
                ),
              ),
            ),
            // Decorative elements
            Positioned(
              top: 60,
              right: -30,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.primary.withValues(alpha: 0.06),
                ),
              ),
            ),
            Positioned(
              top: 120,
              left: -40,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.secondary.withValues(alpha: 0.05),
                ),
              ),
            ),

            // Content
            Positioned(
              bottom: 20,
              left: 24,
              right: 24,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // AI badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(9999),
                      border: Border.all(
                        color: AppTheme.primary.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.verified,
                            size: 14, color: AppTheme.primary),
                        const SizedBox(width: 6),
                        Text(
                          'AI OPTIMIZED PATH',
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2,
                            color: AppTheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Destination name
                  Text(
                    plan.destination,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 42,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.onSurface,
                      letterSpacing: -2,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Meta info
                  Wrap(
                    spacing: 20,
                    runSpacing: 8,
                    children: [
                      _buildMetaChip(Icons.calendar_today,
                          '${plan.days} ${plan.days == 1 ? 'Day' : 'Days'}'),
                      _buildMetaChip(Icons.payments,
                          '${plan.budget.formatAmount(plan.budget.total)} Total'),
                      _buildMetaChip(Icons.group, plan.travelType),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetaChip(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: AppTheme.primary),
        const SizedBox(width: 6),
        Text(
          text,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppTheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildItinerarySection(BuildContext context, TripPlan plan) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionLabel(text: 'The Journey', color: AppTheme.primary),
                const SizedBox(height: 6),
                Text(
                  'Daily Itinerary',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.onSurface,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Timeline
        Stack(
          children: [
            // Vertical trail line
            if (plan.itinerary.length > 1)
              Positioned(
                left: 22,
                top: 30,
                bottom: 30,
                child: Container(
                  width: 2,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppTheme.primary.withValues(alpha: 0.2),
                        AppTheme.secondary.withValues(alpha: 0.2),
                        AppTheme.tertiary.withValues(alpha: 0.2),
                      ],
                    ),
                  ),
                ),
              ),

            Column(
              children: plan.itinerary.asMap().entries.map((entry) {
                final index = entry.key;
                final day = entry.value;
                final dotColor = index == 0
                    ? AppTheme.primary
                    : index == 1
                        ? AppTheme.secondary
                        : AppTheme.tertiary;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Timeline dot
                      Column(
                        children: [
                          const SizedBox(height: 4),
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: dotColor,
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.surface,
                                  spreadRadius: 6,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 20),

                      // Day card
                      Expanded(
                        child: GlassCard(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      day.title,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.onSurface,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: AppTheme.surfaceContainerHigh,
                                      borderRadius:
                                          BorderRadius.circular(9999),
                                    ),
                                    child: Text(
                                      'DAY ${day.dayNumber.toString().padLeft(2, '0')}',
                                      style: GoogleFonts.inter(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1.5,
                                        color: AppTheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                day.description,
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: AppTheme.onSurfaceVariant,
                                  height: 1.6,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: day.activities.map((activity) {
                                  return ChipTag(
                                    icon: _mapIcon(activity.icon),
                                    label: activity.label,
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBudgetSection(BuildContext context, TripPlan plan) {
    final budget = plan.budget;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel(text: 'Financials', color: AppTheme.secondary),
        const SizedBox(height: 6),
        Text(
          'Budget Breakdown',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: AppTheme.onSurface,
          ),
        ),
        const SizedBox(height: 24),

        // Accommodation (wide)
        _buildBudgetCard(
          icon: Icons.apartment,
          iconColor: AppTheme.primary,
          iconBg: const Color(0xFFD8E2FF),
          label: 'Accommodation',
          amount: budget.formatAmount(budget.accommodation),
          percentage: budget.accommodationPercent,
          barColor: AppTheme.primary,
          subtitle: '${budget.accommodationPercent.toInt()}% of total',
          isLarge: true,
        ),
        const SizedBox(height: 16),

        // Travel and Food
        Row(
          children: [
            Expanded(
              child: _buildBudgetCard(
                icon: Icons.flight,
                iconColor: AppTheme.secondary,
                iconBg: AppTheme.secondaryContainer,
                label: 'Travel',
                amount: budget.formatAmount(budget.travel),
                percentage: budget.travelPercent,
                barColor: AppTheme.secondary,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildBudgetCard(
                icon: Icons.restaurant,
                iconColor: AppTheme.tertiary,
                iconBg: const Color(0xFFFFD6FE),
                label: 'Food',
                amount: budget.formatAmount(budget.food),
                percentage: budget.foodPercent,
                barColor: AppTheme.tertiary,
              ),
            ),
          ],
        ),

        if (budget.activities > 0) ...[
          const SizedBox(height: 16),
          _buildBudgetCard(
            icon: Icons.attractions,
            iconColor: AppTheme.primary,
            iconBg: const Color(0xFFD8E2FF),
            label: 'Activities',
            amount: budget.formatAmount(budget.activities),
            percentage: budget.activitiesPercent,
            barColor: AppTheme.primaryContainer,
          ),
        ],
      ],
    );
  }

  Widget _buildBudgetCard({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String label,
    required String amount,
    required double percentage,
    required Color barColor,
    String? subtitle,
    bool isLarge = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.outlineVariant.withValues(alpha: 0.1),
        ),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 24),
            blurRadius: 48,
            color: AppTheme.primary.withValues(alpha: 0.03),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              if (subtitle != null)
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppTheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            amount,
            style: GoogleFonts.plusJakartaSans(
              fontSize: isLarge ? 28 : 22,
              fontWeight: FontWeight.w700,
              color: AppTheme.onSurface,
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(9999),
            child: SizedBox(
              height: isLarge ? 6 : 4,
              child: LinearProgressIndicator(
                value: percentage / 100,
                backgroundColor: AppTheme.surfaceContainer,
                valueColor: AlwaysStoppedAnimation<Color>(barColor),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFoodSection(BuildContext context, TripPlan plan) {
    if (plan.foodRecommendations.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel(text: 'Culinary Guide', color: AppTheme.tertiary),
        const SizedBox(height: 6),
        Text(
          'Must-Try Dishes',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: AppTheme.onSurface,
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          height: 200,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: plan.foodRecommendations.length,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              final food = plan.foodRecommendations[index];
              return _buildFoodCard(food);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFoodCard(FoodRecommendation food) {
    return Container(
      width: 240,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.outlineVariant.withValues(alpha: 0.05),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Food icon
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.tertiary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _mapIcon(food.icon),
              color: AppTheme.tertiary,
              size: 28,
            ),
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: Text(
                  food.name,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            food.description,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: AppTheme.onSurfaceVariant,
              height: 1.4,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, WidgetRef ref, TripPlan plan) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 36),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.surface.withValues(alpha: 0),
              AppTheme.surface,
              AppTheme.surface,
            ],
          ),
        ),
        child: Row(
          children: [
            // Regenerate button
            Expanded(
              flex: 4,
              child: Container(
                height: 56,
                decoration: BoxDecoration(
                  color: AppTheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(9999),
                  boxShadow: [AppTheme.ambientShadow],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(9999),
                    onTap: () {
                      ref.read(planProvider.notifier).generatePlan();
                      Navigator.of(context).pushReplacement(
                        PageRouteBuilder(
                          pageBuilder:
                              (context, animation, secondaryAnimation) =>
                                  const LoadingScreen(),
                          transitionsBuilder: (context, animation,
                              secondaryAnimation, child) {
                            return FadeTransition(
                                opacity: animation, child: child);
                          },
                        ),
                      );
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.refresh,
                            color: AppTheme.primary, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Regenerate',
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Save Trip button
            Expanded(
              flex: 5,
              child: Container(
                height: 56,
                decoration: BoxDecoration(
                  gradient: AppTheme.signatureGradient,
                  borderRadius: BorderRadius.circular(9999),
                  boxShadow: [
                    BoxShadow(
                      offset: const Offset(0, 24),
                      blurRadius: 48,
                      color: AppTheme.secondary.withValues(alpha: 0.2),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(9999),
                    onTap: () async {
                      final storageService = StorageService();
                      await storageService.saveTrip({
                        'destination': plan.destination,
                        'days': plan.days,
                        'travel_type': plan.travelType,
                        'budget_total':
                            plan.budget.formatAmount(plan.budget.total),
                      });
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Row(
                              children: [
                                const Icon(Icons.bookmark,
                                    color: Colors.white, size: 20),
                                const SizedBox(width: 10),
                                Text(
                                  'Trip saved!',
                                  style: GoogleFonts.inter(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            backgroundColor: AppTheme.secondary,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            margin: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                          ),
                        );
                      }
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.bookmark,
                            color: Colors.white, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Save Trip',
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
