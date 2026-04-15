import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:badges/badges.dart' as badges;
import '../../blocs/dossier/dossier_bloc.dart';
import '../../blocs/dossier/dossier_state.dart';
import '../../screens/dashboard/dashboard_screen.dart';
import '../../screens/dossiers/dossiers_list_screen.dart';
import '../../screens/alertes/alertes_screen.dart';
import '../../screens/scanner/scanner_screen.dart';
import '../../../core/theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    DashboardScreen(),
    DossiersListScreen(),
    AlertesScreen(),
    ScannerScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 800;

        if (isDesktop) {
          return _buildDesktopLayout();
        } else {
          return _buildMobileLayout();
        }
      },
    );
  }

  Widget _buildMobileLayout() {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BlocBuilder<DossierBloc, DossierState>(
        builder: (context, state) {
          final alertCount = state.enRetardCount;
          return BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: (index) {
              setState(() {
                _selectedIndex = index;
              });
            },
            items: [
              const BottomNavigationBarItem(
                icon: Icon(Icons.dashboard_outlined),
                activeIcon: Icon(Icons.dashboard),
                label: 'Dashboard',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.folder_outlined),
                activeIcon: Icon(Icons.folder),
                label: 'Dossiers',
              ),
              BottomNavigationBarItem(
                icon: alertCount > 0
                    ? badges.Badge(
                        badgeContent: Text(
                          alertCount.toString(),
                          style: const TextStyle(color: Colors.white, fontSize: 10),
                        ),
                        child: const Icon(Icons.notifications_outlined),
                      )
                    : const Icon(Icons.notifications_outlined),
                activeIcon: alertCount > 0
                    ? badges.Badge(
                        badgeContent: Text(
                          alertCount.toString(),
                          style: const TextStyle(color: Colors.white, fontSize: 10),
                        ),
                        child: const Icon(Icons.notifications),
                      )
                    : const Icon(Icons.notifications),
                label: 'Alertes',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.qr_code_scanner_outlined),
                activeIcon: Icon(Icons.qr_code_scanner),
                label: 'Scanner',
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDesktopLayout() {
    return Scaffold(
      body: Row(
        children: [
          BlocBuilder<DossierBloc, DossierState>(
            builder: (context, state) {
              final alertCount = state.enRetardCount;
              return NavigationRail(
                selectedIndex: _selectedIndex,
                onDestinationSelected: (index) {
                  setState(() {
                    _selectedIndex = index;
                  });
                },
                labelType: NavigationRailLabelType.all,
                leading: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Column(
                    children: [
                      Icon(
                        Icons.local_shipping,
                        size: 40,
                        color: AppTheme.primaryColor,
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'DACHSER',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                destinations: [
                  const NavigationRailDestination(
                    icon: Icon(Icons.dashboard_outlined),
                    selectedIcon: Icon(Icons.dashboard),
                    label: Text('Dashboard'),
                  ),
                  const NavigationRailDestination(
                    icon: Icon(Icons.folder_outlined),
                    selectedIcon: Icon(Icons.folder),
                    label: Text('Dossiers'),
                  ),
                  NavigationRailDestination(
                    icon: alertCount > 0
                        ? badges.Badge(
                            badgeContent: Text(
                              alertCount.toString(),
                              style: const TextStyle(color: Colors.white, fontSize: 10),
                            ),
                            child: const Icon(Icons.notifications_outlined),
                          )
                        : const Icon(Icons.notifications_outlined),
                    selectedIcon: alertCount > 0
                        ? badges.Badge(
                            badgeContent: Text(
                              alertCount.toString(),
                              style: const TextStyle(color: Colors.white, fontSize: 10),
                            ),
                            child: const Icon(Icons.notifications),
                          )
                        : const Icon(Icons.notifications),
                    label: const Text('Alertes'),
                  ),
                  const NavigationRailDestination(
                    icon: Icon(Icons.qr_code_scanner_outlined),
                    selectedIcon: Icon(Icons.qr_code_scanner),
                    label: Text('Scanner'),
                  ),
                ],
              );
            },
          ),
          const VerticalDivider(thickness: 1, width: 1),
          Expanded(
            child: _screens[_selectedIndex],
          ),
        ],
      ),
    );
  }
}
