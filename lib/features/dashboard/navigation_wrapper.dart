import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultflow/core/theme/app_theme.dart';
import 'package:vaultflow/core/widgets/cinematic_motion.dart';
import 'package:vaultflow/features/dashboard/dashboard_screen.dart';
import 'package:vaultflow/features/analytics/analytics_screen.dart';
import 'package:vaultflow/features/budgets/budgets_screen.dart';
import 'package:vaultflow/features/savings/savings_screen.dart';
import 'package:vaultflow/features/ai_insights/ai_insights_screen.dart';
import 'package:vaultflow/features/transactions/add_transaction_bottom_sheet.dart';

class NavigationWrapper extends ConsumerStatefulWidget {
  const NavigationWrapper({super.key});

  @override
  ConsumerState<NavigationWrapper> createState() => _NavigationWrapperState();
}

class _NavigationWrapperState extends ConsumerState<NavigationWrapper>
    with TickerProviderStateMixin {
  int _currentTab = 0;
  late AnimationController _fabPulseController;
  late Animation<double> _fabPulseAnimation;
  late AnimationController _fabSpinController;

  final List<Widget> _pages = [
    const DashboardScreen(),
    const AnalyticsScreen(),
    const BudgetsScreen(),
    const SavingsScreen(),
    const AIInsightsScreen(),
  ];

  static const _navItems = [
    _NavItem(icon: Icons.grid_view_rounded,                   label: 'Vault',  outlineIcon: Icons.grid_view_outlined),
    _NavItem(icon: Icons.bar_chart_rounded,                   label: 'Trends', outlineIcon: Icons.bar_chart_outlined),
    _NavItem(icon: Icons.account_balance_wallet_rounded,      label: 'Limits', outlineIcon: Icons.account_balance_wallet_outlined),
    _NavItem(icon: Icons.savings_rounded,                     label: 'Goals',  outlineIcon: Icons.savings_outlined),
    _NavItem(icon: Icons.psychology_rounded,                  label: 'Brain',  outlineIcon: Icons.psychology_outlined),
  ];

  @override
  void initState() {
    super.initState();
    _fabPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    _fabPulseAnimation = Tween<double>(begin: 1.0, end: 1.06).animate(
      CurvedAnimation(parent: _fabPulseController, curve: Curves.easeInOut),
    );
    _fabSpinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _fabPulseController.dispose();
    _fabSpinController.dispose();
    super.dispose();
  }

  void _onTabSelect(int index) {
    HapticFeedback.mediumImpact();
    setState(() => _currentTab = index);
  }

  void _openAddTransaction() {
    HapticFeedback.lightImpact();
    _fabSpinController.forward().then((_) => _fabSpinController.reverse());
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.75),
      builder: (context) => const AddTransactionBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.of(context).padding.bottom;
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _currentTab,
        children: _pages,
      ),
      bottomNavigationBar: _FloatingNavBar(
        currentTab: _currentTab,
        navItems: _navItems,
        onTabSelect: _onTabSelect,
        onAddTap: _openAddTransaction,
        fabPulseAnimation: _fabPulseAnimation,
        fabSpinController: _fabSpinController,
        bottomPad: bottomPad,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Data model for nav items
// ─────────────────────────────────────────────────────────────────────────────

class _NavItem {
  final IconData icon;
  final IconData outlineIcon;
  final String label;
  const _NavItem({required this.icon, required this.outlineIcon, required this.label});
}

// ─────────────────────────────────────────────────────────────────────────────
// Floating Pill Navigation Bar
// ─────────────────────────────────────────────────────────────────────────────

class _FloatingNavBar extends StatelessWidget {
  final int currentTab;
  final List<_NavItem> navItems;
  final ValueChanged<int> onTabSelect;
  final VoidCallback onAddTap;
  final Animation<double> fabPulseAnimation;
  final AnimationController fabSpinController;
  final double bottomPad;

  const _FloatingNavBar({
    required this.currentTab,
    required this.navItems,
    required this.onTabSelect,
    required this.onAddTap,
    required this.fabPulseAnimation,
    required this.fabSpinController,
    required this.bottomPad,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80 + bottomPad,
      color: Colors.transparent,
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: bottomPad + 12,
        top: 0,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Left pill — first 2 tabs
          Expanded(
            child: _NavPill(
              tabs: navItems.sublist(0, 2),
              tabOffset: 0,
              currentTab: currentTab,
              onTabSelect: onTabSelect,
            ),
          ),
          const SizedBox(width: 8),
          // Centre FAB
          _CentreAddButton(
            onTap: onAddTap,
            pulseAnimation: fabPulseAnimation,
            spinController: fabSpinController,
          ),
          const SizedBox(width: 8),
          // Right pill — last 3 tabs
          Expanded(
            child: _NavPill(
              tabs: navItems.sublist(2),
              tabOffset: 2,
              currentTab: currentTab,
              onTabSelect: onTabSelect,
            ),
          ),
        ],
      ),
    );
  }
}

class _NavPill extends StatelessWidget {
  final List<_NavItem> tabs;
  final int tabOffset;
  final int currentTab;
  final ValueChanged<int> onTabSelect;

  const _NavPill({
    required this.tabs,
    required this.tabOffset,
    required this.currentTab,
    required this.onTabSelect,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(100),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          height: 58,
          decoration: BoxDecoration(
            color: AppTheme.cardBg.withOpacity(0.92),
            borderRadius: BorderRadius.circular(100),
            border: Border.all(
              color: Colors.white.withOpacity(0.08),
              width: 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 24,
                spreadRadius: -4,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (int i = 0; i < tabs.length; i++)
                _NavTabItem(
                  item: tabs[i],
                  isSelected: currentTab == tabOffset + i,
                  onTap: () => onTabSelect(tabOffset + i),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavTabItem extends StatelessWidget {
  final _NavItem item;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavTabItem({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(100),
            color: isSelected
                ? AppTheme.accent.withOpacity(0.18)
                : Colors.transparent,
            boxShadow: isSelected
                ? AppTheme.premiumGlow(AppTheme.accent, opacity: 0.2, radius: 10)
                : [],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 22, end: isSelected ? 24 : 22),
                duration: const Duration(milliseconds: 300),
                curve: SpringPresets.bouncy,
                builder: (context, size, _) => Icon(
                  isSelected ? item.icon : item.outlineIcon,
                  size: size,
                  color: isSelected ? AppTheme.accentLight : AppTheme.textTertiary,
                ),
              ),
              if (isSelected) ...[
                const SizedBox(height: 3),
                Text(
                  item.label,
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.accentLight,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CentreAddButton extends StatelessWidget {
  final VoidCallback onTap;
  final Animation<double> pulseAnimation;
  final AnimationController spinController;

  const _CentreAddButton({
    required this.onTap,
    required this.pulseAnimation,
    required this.spinController,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([pulseAnimation, spinController]),
      builder: (context, child) {
        return Transform.scale(
          scale: pulseAnimation.value,
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppTheme.accentGradient,
                boxShadow: AppTheme.premiumGlow(AppTheme.accent, opacity: 0.45, radius: 18),
              ),
              child: Transform.rotate(
                angle: spinController.value * 0.6,
                child: const Icon(
                  Icons.add_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
