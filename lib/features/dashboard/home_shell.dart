import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes.dart';
import '../../app/theme/app_theme.dart';
import '../../domain/entities/workspace.dart';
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
            title: Text(
              _destinations[_index].label,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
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
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                UserAccountsDrawerHeader(
                  decoration: const BoxDecoration(color: AppColors.primary),
                  accountName: Text(workspace.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  accountEmail: const Text('Offline Workspace'),
                  currentAccountPicture: CircleAvatar(
                    backgroundColor: Colors.white,
                    child: Text(workspace.name[0], style: const TextStyle(color: AppColors.primary, fontSize: 24, fontWeight: FontWeight.bold)),
                  ),
                ),
                for (int i = 0; i < _destinations.length; i++)
                  ListTile(
                    leading: Icon(_destinations[i].selectedIcon),
                    title: Text(_destinations[i].label),
                    selected: _index == i,
                    onTap: () {
                      setState(() => _index = i);
                      Navigator.pop(context);
                    },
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
}

class _Destination {
  const _Destination(this.label, this.icon, this.selectedIcon);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}
