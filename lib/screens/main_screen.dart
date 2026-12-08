import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'bookmark_screen.dart';
import '../theme/app_colors.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final List<GlobalKey<NavigatorState>> _tabNavigatorKeys = List.generate(
    _destinations.length,
    (_) => GlobalKey<NavigatorState>(),
  );
  final List<bool> _tabCanPop = List<bool>.filled(_destinations.length, false);
  late final List<_TabNavigatorObserver> _tabNavigatorObservers = List.generate(
    _destinations.length,
    (index) => _TabNavigatorObserver(
      onCanPopChanged: (canPop) {
        if (_tabCanPop[index] != canPop) {
          setState(() {
            _tabCanPop[index] = canPop;
          });
        }
      },
    ),
  );

  int selectedIndex = 0;
  int bookmarkRefreshToken = 0;

  static const _destinations = [
    _NavDestination(
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
      label: 'Home',
    ),
    _NavDestination(
      icon: Icons.bookmark_outline_rounded,
      selectedIcon: Icons.bookmark_rounded,
      label: 'Bookmarks',
    ),
    _NavDestination(
      icon: Icons.search_rounded,
      selectedIcon: Icons.search_rounded,
      label: 'Search',
    ),
  ];

  Widget _screenForIndex(int index) {
    switch (index) {
      case 1:
        return BookmarkScreen(refreshToken: bookmarkRefreshToken);
      case 2:
        return const _ComingSoonScreen(
          title: 'Search',
          icon: Icons.search_rounded,
        );
      default:
        return const HomeScreen();
    }
  }

  void _selectTab(int index) {
    setState(() {
      selectedIndex = index;
      if (index == 1) {
        bookmarkRefreshToken++;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: selectedIndex == 0 && !_tabCanPop[0],
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          return;
        }
        if (_tabCanPop[selectedIndex]) {
          _tabNavigatorKeys[selectedIndex].currentState?.pop();
        } else if (selectedIndex != 0) {
          _selectTab(0);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: IndexedStack(
          index: selectedIndex,
          children: List.generate(_destinations.length, (index) {
            return Navigator(
              key: _tabNavigatorKeys[index],
              observers: [_tabNavigatorObservers[index]],
              onGenerateRoute: (settings) => MaterialPageRoute<void>(
                settings: settings,
                builder: (_) => _screenForIndex(index),
              ),
            );
          }),
        ),
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Container(
            height: 76,
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.08),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.14),
                  blurRadius: 28,
                  offset: const Offset(0, 10),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              children: List.generate(_destinations.length, (index) {
                final destination = _destinations[index];
                final selected = selectedIndex == index;

                return Expanded(
                  child: _NavBarItem(
                    destination: destination,
                    selected: selected,
                    onTap: () => _selectTab(index),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _TabNavigatorObserver extends NavigatorObserver {
  _TabNavigatorObserver({required this.onCanPopChanged});

  final ValueChanged<bool> onCanPopChanged;
  int _routeCount = 0;

  void _updateRouteCount(int change) {
    _routeCount += change;
    onCanPopChanged(_routeCount > 1);
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _updateRouteCount(1);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    _updateRouteCount(-1);
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didRemove(route, previousRoute);
    _updateRouteCount(-1);
  }
}

class _NavDestination {
  const _NavDestination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

class _NavBarItem extends StatelessWidget {
  const _NavBarItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final _NavDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.subtitle;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        splashColor: Colors.transparent,
        highlightColor: AppColors.primary.withValues(alpha: 0.06),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.12)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                selected ? destination.selectedIcon : destination.icon,
                size: 24,
                color: color,
              ),
              const SizedBox(height: 4),
              Text(
                destination.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ComingSoonScreen extends StatelessWidget {
  const _ComingSoonScreen({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Text(
          title,
          style: const TextStyle(
            color: AppColors.textForInsidePrimaryColoLikeAppBarr,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 48,
              color: AppColors.primary.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 12),
            Text(
              '$title is coming soon',
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.subtitle,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
