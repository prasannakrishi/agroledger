import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes.dart';
import '../about/about_page.dart';
import '../farms/farm_list_page.dart';
import 'dashboard_page.dart';

/// Main navigation shell. Uses a bottom navigation bar on narrow screens
/// (phones) and a navigation rail on wide screens (tablets, web).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const double _wideBreakpoint = 840;
  static const int _farmsIndex = 1;

  int _index = 0;

  static const List<_Destination> _destinations = <_Destination>[
    _Destination('nav.dashboard', Icons.dashboard_outlined, Icons.dashboard),
    _Destination('nav.farms', Icons.agriculture_outlined, Icons.agriculture),
    _Destination('nav.about', Icons.info_outline, Icons.info),
  ];

  Widget _page() {
    switch (_index) {
      case 0:
        return DashboardPage(
          onOpenFarms: () => setState(() => _index = _farmsIndex),
        );
      case _farmsIndex:
        return const FarmListPage();
      default:
        return const AboutPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= _wideBreakpoint;
        return Scaffold(
          appBar: AppBar(title: Text(_destinations[_index].labelKey.tr)),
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
                            label: Text(d.labelKey.tr),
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
                  destinations: [
                    for (final d in _destinations)
                      NavigationDestination(
                        icon: Icon(d.icon),
                        selectedIcon: Icon(d.selectedIcon),
                        label: d.labelKey.tr,
                      ),
                  ],
                ),
          floatingActionButton: _index == _farmsIndex
              ? FloatingActionButton.extended(
                  onPressed: () => Get.toNamed(Routes.farmNew),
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
  const _Destination(this.labelKey, this.icon, this.selectedIcon);

  final String labelKey;
  final IconData icon;
  final IconData selectedIcon;
}
