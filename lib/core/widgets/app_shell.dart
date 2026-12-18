import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../app/responsive/responsive_layout.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../data/models/user.dart';
import '../../data/repositories/app_state_providers.dart';
import '../../features/authentication/auth_provider.dart';
import '../constants/app_constants.dart';

class NavDestinationItem {
  final String label;
  final IconData icon;
  final String route;

  const NavDestinationItem({
    required this.label,
    required this.icon,
    required this.route,
  });
}

List<NavDestinationItem> getNavItemsForRole(UserRole role) {
  switch (role) {
    case UserRole.superAdmin:
      return const [
        NavDestinationItem(label: 'Dashboard', icon: Icons.dashboard_outlined, route: '/super-admin'),
        NavDestinationItem(label: 'Centres', icon: Icons.location_city_outlined, route: '/branches'),
        NavDestinationItem(label: 'Children', icon: Icons.child_care_outlined, route: '/children'),
        NavDestinationItem(label: 'Staff', icon: Icons.badge_outlined, route: '/staff'),
        NavDestinationItem(label: 'Appointments', icon: Icons.calendar_month_outlined, route: '/appointments'),
        NavDestinationItem(label: 'Therapy', icon: Icons.psychology_outlined, route: '/therapy'),
        NavDestinationItem(label: 'Assessments', icon: Icons.assignment_outlined, route: '/assessments'),
        NavDestinationItem(label: 'Billing', icon: Icons.account_balance_wallet_outlined, route: '/billing'),
        NavDestinationItem(label: 'Reports', icon: Icons.bar_chart_outlined, route: '/reports'),
        NavDestinationItem(label: 'Media & Videos', icon: Icons.photo_library_outlined, route: '/gallery'),
        NavDestinationItem(label: 'Notifications', icon: Icons.notifications_outlined, route: '/notifications'),
        NavDestinationItem(label: 'Settings', icon: Icons.settings_outlined, route: '/settings'),
      ];
    case UserRole.clinicManager:
      return const [
        NavDestinationItem(label: 'Dashboard', icon: Icons.dashboard_outlined, route: '/clinic-manager'),
        NavDestinationItem(label: 'Children', icon: Icons.child_care_outlined, route: '/children'),
        NavDestinationItem(label: 'Staff', icon: Icons.badge_outlined, route: '/staff'),
        NavDestinationItem(label: 'Appointments', icon: Icons.calendar_month_outlined, route: '/appointments'),
        NavDestinationItem(label: 'Therapy', icon: Icons.psychology_outlined, route: '/therapy'),
        NavDestinationItem(label: 'Assessments', icon: Icons.assignment_outlined, route: '/assessments'),
        NavDestinationItem(label: 'Billing', icon: Icons.account_balance_wallet_outlined, route: '/billing'),
        NavDestinationItem(label: 'Reports', icon: Icons.bar_chart_outlined, route: '/reports'),
        NavDestinationItem(label: 'Media & Videos', icon: Icons.photo_library_outlined, route: '/gallery'),
        NavDestinationItem(label: 'Notifications', icon: Icons.notifications_outlined, route: '/notifications'),
        NavDestinationItem(label: 'Settings', icon: Icons.settings_outlined, route: '/settings'),
      ];
    case UserRole.receptionist:
      return const [
        NavDestinationItem(label: 'Dashboard', icon: Icons.dashboard_outlined, route: '/reception'),
        NavDestinationItem(label: 'Children', icon: Icons.child_care_outlined, route: '/children'),
        NavDestinationItem(label: 'Appointments', icon: Icons.calendar_month_outlined, route: '/appointments'),
        NavDestinationItem(label: 'Payments', icon: Icons.receipt_long_outlined, route: '/billing'),
        NavDestinationItem(label: 'Media & Videos', icon: Icons.photo_library_outlined, route: '/gallery'),
        NavDestinationItem(label: 'Notifications', icon: Icons.notifications_outlined, route: '/notifications'),
      ];
    case UserRole.therapist:
      return const [
        NavDestinationItem(label: 'Dashboard', icon: Icons.dashboard_outlined, route: '/therapist'),
        NavDestinationItem(label: 'My Children', icon: Icons.child_care_outlined, route: '/children'),
        NavDestinationItem(label: 'My Schedule', icon: Icons.calendar_today_outlined, route: '/appointments'),
        NavDestinationItem(label: 'Assessments', icon: Icons.assignment_outlined, route: '/assessments'),
        NavDestinationItem(label: 'Therapy & Goals', icon: Icons.psychology_outlined, route: '/therapy'),
        NavDestinationItem(label: 'Reports', icon: Icons.insights_outlined, route: '/reports'),
        NavDestinationItem(label: 'Media & Videos', icon: Icons.photo_library_outlined, route: '/gallery'),
        NavDestinationItem(label: 'Notifications', icon: Icons.notifications_outlined, route: '/notifications'),
      ];
    case UserRole.parent:
      return const [
        NavDestinationItem(label: 'Home', icon: Icons.home_outlined, route: '/parent'),
        NavDestinationItem(label: 'Gallery & Videos', icon: Icons.photo_library_outlined, route: '/gallery'),
        NavDestinationItem(label: 'Notifications', icon: Icons.notifications_outlined, route: '/notifications'),
        NavDestinationItem(label: 'Profile', icon: Icons.person_outline, route: '/profile'),
      ];
  }
}

class AppShell extends ConsumerStatefulWidget {
  final String title;
  final Widget child;
  final List<Widget>? actions;

  const AppShell({
    super.key,
    required this.title,
    required this.child,
    this.actions,
  });

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  bool _sidebarCollapsed = false;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);
    if (user == null) return widget.child;

    final navItems = getNavItemsForRole(user.role);
    final currentLocation = GoRouterState.of(context).matchedLocation;
    final isDesktop = ResponsiveLayout.isDesktop(context);
    final isMobile = ResponsiveLayout.isMobile(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final unreadCount = ref
        .watch(notificationsProvider)
        .where((n) => !n.isRead)
        .length;

    int selectedIndex = navItems.indexWhere(
      (item) => currentLocation == item.route || currentLocation.startsWith('${item.route}/'),
    );
    if (selectedIndex < 0) selectedIndex = 0;

    final drawerContent = _SidebarContent(
      user: user,
      items: navItems,
      selectedIndex: selectedIndex,
      collapsed: false,
      onSelect: (route) {
        Navigator.of(context).maybePop();
        context.go(route);
      },
      onToggleCollapse: null,
    );

    final topBar = _buildTopBar(
      context,
      user: user,
      isDesktop: isDesktop,
      isMobile: isMobile,
      isDark: isDark,
      unreadCount: unreadCount,
    );

    // Mobile bottom bar uses up to 4 primary destinations
    final mobileNavItems = navItems.take(4).toList();
    final mobileSelectedIdx = mobileNavItems.indexWhere(
      (item) => currentLocation == item.route || currentLocation.startsWith('${item.route}/'),
    );

    if (isDesktop) {
      return Scaffold(
        body: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: _sidebarCollapsed ? 76 : 254,
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.surface,
                border: Border(
                  right: BorderSide(
                    color: isDark ? AppColors.darkBorder : AppColors.border,
                  ),
                ),
              ),
              child: _SidebarContent(
                user: user,
                items: navItems,
                selectedIndex: selectedIndex,
                collapsed: _sidebarCollapsed,
                onSelect: (route) => context.go(route),
                onToggleCollapse: () =>
                    setState(() => _sidebarCollapsed = !_sidebarCollapsed),
              ),
            ),
            Expanded(
              child: Column(
                children: [
                  topBar,
                  Expanded(child: widget.child),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        actions: [
          if (user.role == UserRole.superAdmin && !isMobile)
            _BranchSelectorDropdown(),
          IconButton(
            tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
            icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            onPressed: () {
              ref.read(themeModeProvider.notifier).state =
                  isDark ? ThemeMode.light : ThemeMode.dark;
            },
          ),
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => context.go('/notifications'),
            icon: Badge(
              backgroundColor: AppColors.accent,
              isLabelVisible: unreadCount > 0,
              label: Text('$unreadCount'),
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
          ...?widget.actions,
        ],
      ),
      drawer: Drawer(child: SafeArea(child: drawerContent)),
      body: Column(
        children: [
          if (user.role == UserRole.superAdmin && isMobile)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.surface,
                border: Border(
                  bottom: BorderSide(
                    color: isDark ? AppColors.darkBorder : AppColors.border,
                  ),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.location_city_outlined, size: 18, color: AppColors.primary),
                  const SizedBox(width: 8),
                  const Text('Centre:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(width: 8),
                  Expanded(child: _BranchSelectorDropdown()),
                ],
              ),
            ),
          Expanded(child: widget.child),
        ],
      ),
      bottomNavigationBar: isMobile && mobileNavItems.length >= 2
          ? NavigationBar(
              selectedIndex: mobileSelectedIdx < 0 ? 0 : mobileSelectedIdx,
              onDestinationSelected: (idx) => context.go(mobileNavItems[idx].route),
              destinations: [
                for (final item in mobileNavItems)
                  NavigationDestination(
                    icon: Icon(item.icon),
                    label: item.label,
                  ),
              ],
            )
          : null,
    );
  }

  Widget _buildTopBar(
    BuildContext context, {
    required User user,
    required bool isDesktop,
    required bool isMobile,
    required bool isDark,
    required int unreadCount,
  }) {
    return Container(
      height: 66,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.border,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.title,
                  style: Theme.of(context).textTheme.titleLarge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  user.role == UserRole.superAdmin
                      ? 'Bright Steps Developmental Care OS'
                      : '${user.branchName ?? 'Bright Steps'} • ${user.role.label}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (user.role == UserRole.superAdmin) ...[
            _BranchSelectorDropdown(),
            const SizedBox(width: 12),
          ],
          ...?widget.actions,
          IconButton(
            tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
            icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            onPressed: () {
              ref.read(themeModeProvider.notifier).state =
                  isDark ? ThemeMode.light : ThemeMode.dark;
            },
          ),
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => context.go('/notifications'),
            icon: Badge(
              backgroundColor: AppColors.accent,
              isLabelVisible: unreadCount > 0,
              label: Text('$unreadCount'),
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
          const SizedBox(width: 8),
          PopupMenuButton<String>(
            tooltip: 'Account Menu',
            onSelected: (value) {
              if (value == 'profile') {
                context.go('/profile');
              } else if (value == 'switch-role') {
                context.go('/role-select');
              } else if (value == 'logout') {
                ref.read(authProvider.notifier).logout();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'profile',
                child: Row(
                  children: [
                    const Icon(Icons.person_outline, size: 18),
                    const SizedBox(width: 10),
                    Text(user.name),
                  ],
                ),
              ),
              if (user.effectiveRoles.length > 1)
                const PopupMenuItem(
                  value: 'switch-role',
                  child: Row(
                    children: [
                      Icon(Icons.swap_horiz, size: 18),
                      SizedBox(width: 10),
                      Text('Switch Role'),
                    ],
                  ),
                ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, size: 18, color: AppColors.error),
                    SizedBox(width: 10),
                    Text('Sign Out', style: TextStyle(color: AppColors.error)),
                  ],
                ),
              ),
            ],
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: AppColors.secondary,
                    child: Text(
                      user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    user.role.shortLabel,
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(width: 2),
                  const Icon(Icons.keyboard_arrow_down, size: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BranchSelectorDropdown extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final branches = ref.watch(branchesProvider);
    final selectedId = ref.watch(selectedBranchIdProvider);
    final validSelection = selectedId == AppConstants.allBranchesId ||
        branches.any((b) => b.id == selectedId);
    final activeValue = validSelection ? selectedId : AppConstants.allBranchesId;

    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.primaryLight.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: activeValue,
          isDense: true,
          icon: const Icon(Icons.keyboard_arrow_down, size: 18, color: AppColors.primary),
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
          items: [
            const DropdownMenuItem(
              value: AppConstants.allBranchesId,
              child: Text(AppConstants.allBranchesLabel),
            ),
            ...branches.map(
              (b) => DropdownMenuItem(
                value: b.id,
                child: Text(b.name),
              ),
            ),
          ],
          onChanged: (val) {
            if (val != null) {
              ref.read(selectedBranchIdProvider.notifier).state = val;
            }
          },
        ),
      ),
    );
  }
}

class _SidebarContent extends ConsumerWidget {
  final User user;
  final List<NavDestinationItem> items;
  final int selectedIndex;
  final bool collapsed;
  final ValueChanged<String> onSelect;
  final VoidCallback? onToggleCollapse;

  const _SidebarContent({
    required this.user,
    required this.items,
    required this.selectedIndex,
    required this.collapsed,
    required this.onSelect,
    required this.onToggleCollapse,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        Container(
          height: 66,
          padding: EdgeInsets.symmetric(horizontal: collapsed ? 12 : 16),
          decoration: const BoxDecoration(
            color: AppColors.secondary,
            border: Border(
              bottom: BorderSide(color: AppColors.accent, width: 2.5),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.25),
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  AppConstants.appIconAsset,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const ColoredBox(
                    color: Colors.white,
                    child: Icon(Icons.child_care, color: AppColors.primary, size: 22),
                  ),
                ),
              ),
              if (!collapsed) ...[
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bright Steps',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          color: Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Developmental Care',
                        style: TextStyle(fontSize: 11, color: AppColors.secondaryLight),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
              if (onToggleCollapse != null && !collapsed)
                IconButton(
                  tooltip: 'Collapse Sidebar',
                  icon: const Icon(Icons.menu_open, size: 20, color: Colors.white),
                  onPressed: onToggleCollapse,
                ),
            ],
          ),
        ),
        if (collapsed && onToggleCollapse != null)
          IconButton(
            tooltip: 'Expand Sidebar',
            icon: const Icon(Icons.menu, size: 20),
            onPressed: onToggleCollapse,
          ),
        const Divider(),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final selected = index == selectedIndex;
              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Tooltip(
                  message: collapsed ? item.label : '',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => onSelect(item.route),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: collapsed ? 0 : 12,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.primary.withValues(alpha: isDark ? 0.24 : 0.11)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: selected
                            ? Border.all(color: AppColors.primary.withValues(alpha: 0.28))
                            : null,
                      ),
                      child: Row(
                        mainAxisAlignment: collapsed
                            ? MainAxisAlignment.center
                            : MainAxisAlignment.start,
                        children: [
                          Icon(
                            item.icon,
                            size: 20,
                            color: selected
                                ? AppColors.primary
                                : (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary),
                          ),
                          if (!collapsed) ...[
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                item.label,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                                  color: selected
                                      ? AppColors.primary
                                      : (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (selected)
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: AppColors.accent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const Divider(),
        Padding(
          padding: const EdgeInsets.all(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => ref.read(authProvider.notifier).logout(),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: collapsed ? 0 : 12,
                vertical: 10,
              ),
              child: Row(
                mainAxisAlignment:
                    collapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
                children: [
                  const Icon(Icons.logout, size: 19, color: AppColors.error),
                  if (!collapsed) ...[
                    const SizedBox(width: 12),
                    const Text(
                      'Sign Out',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
