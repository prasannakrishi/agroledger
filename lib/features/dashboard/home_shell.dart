import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes.dart';
import '../../app/theme/app_theme.dart';
import '../../domain/entities/workspace.dart';
import '../../shared/widgets/app_card.dart';
import '../about/about_page.dart';
import '../farms/farm_list_page.dart';
import 'dashboard_page.dart';

/// Professional responsive navigation shell matching the modern AgroLedger design.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const double _wideBreakpoint = 900;
  static const int _farmsIndex = 2;

  int _index = 0;

  static const List<_Destination> _destinations = <_Destination>[
    _Destination('Home', Icons.home_outlined, Icons.home),
    _Destination('My crops', Icons.eco_outlined, Icons.eco),
    _Destination('Farms', Icons.agriculture_outlined, Icons.agriculture),
    _Destination('Entries', Icons.menu_book_outlined, Icons.menu_book),
    _Destination('About', Icons.info_outline, Icons.info),
  ];

  Widget _page() {
    switch (_index) {
      case 0:
        return DashboardPage(
          onOpenFarms: () => setState(() => _index = _farmsIndex),
        );
      case 1:
        return const Center(child: Text('My Crops Module'));
      case _farmsIndex:
        return const FarmListPage();
      case 3:
        return const Center(child: Text('Entries Module'));
      default:
        return const AboutPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    final workspace = Get.find<Workspace>();
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= _wideBreakpoint;
        return Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            leading: Builder(
              builder: (context) => IconButton(
                icon: const Icon(Icons.menu),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),
            // Always show selected farm / workspace name in the app bar with dropdown arrow
            title: Row(
              children: [
                Text(
                  workspace.name,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const Icon(Icons.arrow_drop_down, color: Colors.white70),
              ],
            ),
            actions: [
              // Points / Sparkles Badge
              Container(
                margin: const EdgeInsets.symmetric(vertical: 8),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: AppRadius.rFull,
                ),
                child: const Row(
                  children: [
                    Icon(Icons.auto_awesome, size: 14, color: Colors.white),
                    SizedBox(width: 4),
                    Text('0', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.card_giftcard_outlined),
                onPressed: () {},
                tooltip: 'Rewards',
              ),
              IconButton(
                icon: const Icon(Icons.notifications_outlined),
                onPressed: () {},
                tooltip: 'Notifications',
              ),
              const SizedBox(width: 8),
            ],
          ),
          drawer: Drawer(
            backgroundColor: AppColors.backgroundLight,
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                // Drawer Header matching screenshot
                Container(
                  color: AppColors.primary,
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top + 20,
                    bottom: 20,
                    left: 20,
                    right: 20,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: AppRadius.rSm,
                        ),
                        child: const Icon(Icons.menu_book, color: Colors.white, size: 24),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              workspace.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Change book',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: Colors.white70),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDrawerSection('MONEY', [
                        _DrawerItem('Entries', Icons.receipt_long_outlined, () {
                          setState(() => _index = 3);
                          Navigator.pop(context);
                        }),
                        _DrawerItem('Reports', Icons.bar_chart_outlined, () {
                          Navigator.pop(context);
                        }),
                      ]),
                      const SizedBox(height: 20),
                      _buildDrawerSection('CROPS & LAND', [
                        _DrawerItem('My crops', Icons.eco_outlined, () {
                          setState(() => _index = 1);
                          Navigator.pop(context);
                        }),
                        _DrawerItem('Farms', Icons.agriculture_outlined, () {
                          setState(() => _index = _farmsIndex);
                          Navigator.pop(context);
                        }),
                        _DrawerItem('Farm work', Icons.assignment_outlined, () {
                          Navigator.pop(context);
                        }, badge: 'PRO'),
                      ]),
                      const SizedBox(height: 20),
                      _buildDrawerSection('PEOPLE', [
                        _DrawerItem('Attendance', Icons.assignment_turned_in_outlined, () {
                          Navigator.pop(context);
                        }),
                        _DrawerItem('Parties', Icons.people_outline, () {
                          Navigator.pop(context);
                        }),
                      ]),
                      const SizedBox(height: 20),
                      _buildDrawerSection('SETUP', [
                        _DrawerItem('Crop list', Icons.list_alt_outlined, () {
                          Navigator.pop(context);
                        }),
                        _DrawerItem('Categories', Icons.category_outlined, () {
                          Navigator.pop(context);
                        }),
                        _DrawerItem('About', Icons.info_outline, () {
                          setState(() => _index = 4);
                          Navigator.pop(context);
                        }),
                      ]),
                    ],
                  ),
                ),
              ],
            ),
          ),
          body: wide
              ? Row(
                  children: [
                    NavigationRail(
                      selectedIndex: _index,
                      labelType: NavigationRailLabelType.all,
                      onDestinationSelected: (i) => setState(() => _index = i),
                      destinations: [
                        for (final d in _destinations)
                          NavigationRailDestination(
                            icon: Icon(d.icon),
                            selectedIcon: Icon(d.selectedIcon),
                            label: Text(d.label),
                          ),
                      ],
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: _page()),
                  ],
                )
              : _page(),
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  selectedIndex: _index,
                  onDestinationSelected: (i) => setState(() => _index = i),
                  backgroundColor: AppColors.surfaceLight,
                  indicatorColor: AppColors.primary.withOpacity(0.15),
                  destinations: [
                    for (final d in _destinations)
                      NavigationDestination(
                        icon: Icon(d.icon),
                        selectedIcon: Icon(d.selectedIcon, color: AppColors.primary),
                        label: d.label,
                      ),
                  ],
                ),
          floatingActionButton: _index == _farmsIndex
              ? FloatingActionButton.extended(
                  onPressed: () => Get.toNamed(Routes.farmNew),
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  icon: const Icon(Icons.add),
                  label: Text('farm.add'.tr),
                )
              : null,
        );
      },
    );
  }

  Widget _buildDrawerSection(String title, List<_DrawerItem> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: AppColors.textMuted,
              letterSpacing: 1.1,
            ),
          ),
        ),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (int i = 0; i < items.length; i++) ...[
                InkWell(
                  onTap: items[i].onTap,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        Icon(items[i].icon, color: AppColors.primary, size: 20),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            items[i].label,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textDark,
                            ),
                          ),
                        ),
                        if (items[i].badge != null)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.accent,
                              borderRadius: AppRadius.rSm,
                            ),
                            child: Text(
                              items[i].badge!,
                              style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (i < items.length - 1)
                  const Divider(height: 1, color: AppColors.borderLight, indent: 50),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Destination {
  const _Destination(this.label, this.icon, this.selectedIcon);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class _DrawerItem {
  const _DrawerItem(this.label, this.icon, this.onTap, {this.badge});

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final String? badge;
}
