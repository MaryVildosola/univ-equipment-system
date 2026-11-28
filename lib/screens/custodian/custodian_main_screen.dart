import 'package:flutter/material.dart';
import '../../state/auth_provider.dart';
import '../../widgets/floating_dock_nav_bar.dart';
import '../borrower/equipment_catalog_screen.dart';
import '../common/profile_screen.dart';
import '../common/qr_scanner_screen.dart';
import 'borrowing_records_screen.dart';
import 'custodian_dashboard_screen.dart';
import 'pending_requests_screen.dart';

class CustodianMainScreen extends StatefulWidget {
  final AuthProvider authProvider;
  final VoidCallback onLogout;

  const CustodianMainScreen({
    super.key,
    required this.authProvider,
    required this.onLogout,
  });

  @override
  State<CustodianMainScreen> createState() => _CustodianMainScreenState();
}

class _CustodianMainScreenState extends State<CustodianMainScreen> {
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
      CustodianDashboardScreen(
        onOpenScanner: _openQrScanner,
        onOpenPendingQueue: () => _navigateToTab(1),
        onOpenBorrowings: () => _navigateToTab(2),
        onOpenOverdue: () => _navigateToTab(2),
        authProvider: widget.authProvider,
      ),
      PendingRequestsScreen(onOpenScanner: _openQrScanner),
      BorrowingRecordsScreen(onOpenScanner: _openQrScanner),
      EquipmentCatalogScreen(
        onOpenScanner: _openQrScanner,
        authProvider: widget.authProvider,
      ),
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
            icon: Icons.dashboard_outlined,
            activeIcon: Icons.dashboard,
            label: 'Overview',
          ),
          DockNavItem(
            icon: Icons.pending_actions_outlined,
            activeIcon: Icons.pending_actions,
            label: 'Pending',
          ),
          DockNavItem(
            icon: Icons.sync_alt_outlined,
            activeIcon: Icons.sync_alt,
            label: 'Borrowings',
          ),
          DockNavItem(
            icon: Icons.inventory_2_outlined,
            activeIcon: Icons.inventory_2,
            label: 'Catalog',
          ),
          DockNavItem(
            icon: Icons.person_outline,
            activeIcon: Icons.person,
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
