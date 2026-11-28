import 'package:flutter/material.dart';
import '../../state/auth_provider.dart';
import '../../widgets/floating_dock_nav_bar.dart';
import '../common/profile_screen.dart';
import '../common/qr_scanner_screen.dart';
import 'borrower_home_screen.dart';
import 'equipment_catalog_screen.dart';
import 'my_bookings_loans_screen.dart';

class BorrowerMainScreen extends StatefulWidget {
  final AuthProvider authProvider;
  final VoidCallback onLogout;

  const BorrowerMainScreen({
    super.key,
    required this.authProvider,
    required this.onLogout,
  });

  @override
  State<BorrowerMainScreen> createState() => _BorrowerMainScreenState();
}

class _BorrowerMainScreenState extends State<BorrowerMainScreen> {
  int _currentIndex = 0;

  void _openQrScanner() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QrScannerScreen(authProvider: widget.authProvider),
      ),
    );
  }

  void _navigateToTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      BorrowerHomeScreen(
        onOpenScanner: _openQrScanner,
        onNavigateToTab: _navigateToTab,
        authProvider: widget.authProvider,
      ),
      EquipmentCatalogScreen(
        onOpenScanner: _openQrScanner,
        authProvider: widget.authProvider,
      ),
      MyBookingsLoansScreen(onOpenScanner: _openQrScanner),
      ProfileScreen(
        authProvider: widget.authProvider,
        onLogout: widget.onLogout,
        onOpenScanner: _openQrScanner,
      ),
    ];

    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: FloatingDockNavBar(
        selectedIndex: _currentIndex,
        onItemSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          DockNavItem(
            icon: Icons.home_outlined,
            activeIcon: Icons.home_rounded,
            label: 'Home',
          ),
          DockNavItem(
            icon: Icons.inventory_2_outlined,
            activeIcon: Icons.inventory_2_rounded,
            label: 'Catalog',
          ),
          DockNavItem(
            icon: Icons.bookmark_outline_rounded,
            activeIcon: Icons.bookmark_rounded,
            label: 'My Loans',
          ),
          DockNavItem(
            icon: Icons.person_outline_rounded,
            activeIcon: Icons.person_rounded,
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
