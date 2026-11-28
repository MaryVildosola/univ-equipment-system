import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../models/borrowing_model.dart';
import '../../services/borrowing_service.dart';
import '../../utils/date_utils.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/search_filter_bar.dart';
import '../../widgets/status_badge.dart';
import 'issue_equipment_screen.dart';
import 'return_equipment_screen.dart';

class BorrowingRecordsScreen extends StatefulWidget {
  final int initialTabIndex;
  final VoidCallback onOpenScanner;

  const BorrowingRecordsScreen({
    super.key,
    this.initialTabIndex = 0,
    required this.onOpenScanner,
  });

  @override
  State<BorrowingRecordsScreen> createState() => _BorrowingRecordsScreenState();
}

class _BorrowingRecordsScreenState extends State<BorrowingRecordsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final BorrowingService _borrowingService = BorrowingService();
  final TextEditingController _searchController = TextEditingController();

  List<BorrowingRecordModel> _allBorrowings = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
        length: 3, vsync: this, initialIndex: widget.initialTabIndex);
    _loadBorrowings();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadBorrowings() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final items = await _borrowingService.getBorrowings(
        searchQuery: _searchController.text.trim().isNotEmpty
            ? _searchController.text.trim()
            : null,
      );
      if (mounted) {
        setState(() {
          _allBorrowings = items;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = e.toString();
        });
      }
    }
  }

  void _openReturnScreen(BorrowingRecordModel record) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReturnEquipmentScreen(record: record),
      ),
    ).then((val) {
      if (val == true) _loadBorrowings();
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeList = _allBorrowings.where((b) => b.isActive).toList();
    final overdueList = _allBorrowings
        .where((b) => b.isOverdue || b.status.toLowerCase() == 'overdue')
        .toList();
    final returnedList = _allBorrowings.where((b) => b.isReturned).toList();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Issuance & Returns'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: AppTheme.primaryGradient,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                  color: Colors.white.withValues(alpha: 0.25), width: 1),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelColor: AppTheme.primary,
              unselectedLabelColor: Colors.white.withValues(alpha: 0.85),
              labelStyle:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
              unselectedLabelStyle:
                  const TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
              tabs: [
                Tab(text: 'Active (${activeList.length})'),
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Overdue'),
                      if (overdueList.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.statusOverdueIcon,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${overdueList.length}',
                            style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.white),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Tab(text: 'Returned (${returnedList.length})'),
              ],
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'New Issuance',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const IssueEquipmentScreen()),
              ).then((_) => _loadBorrowings());
            },
          ),
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            tooltip: 'Scan Asset QR',
            onPressed: widget.onOpenScanner,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadBorrowings,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: SearchFilterBar(
              controller: _searchController,
              hintText: 'Search by borrower, equipment, or code...',
              onChanged: (_) => _loadBorrowings(),
              onClear: () => _loadBorrowings(),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppTheme.primary))
                : _errorMessage != null
                    ? EmptyState(
                        icon: Icons.cloud_off,
                        title: 'Connection Issue',
                        message: _errorMessage!,
                        actionLabel: 'Try Again',
                        onAction: _loadBorrowings,
                      )
                    : TabBarView(
                        controller: _tabController,
                        children: [
                          _buildBorrowingsList(activeList,
                              showReturnAction: true),
                          _buildBorrowingsList(overdueList,
                              showReturnAction: true, isOverdueTab: true),
                          _buildBorrowingsList(returnedList,
                              showReturnAction: false),
                        ],
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildBorrowingsList(
    List<BorrowingRecordModel> list, {
    required bool showReturnAction,
    bool isOverdueTab = false,
  }) {
    if (list.isEmpty) {
      return EmptyState(
        icon: isOverdueTab ? Icons.verified : Icons.outbox,
        imagePath: isOverdueTab
            ? 'assets/images/clipboard_check.jpg'
            : 'assets/images/history_clock.jpg',
        title: isOverdueTab
            ? 'No Overdue Equipment'
            : 'No Records in this Section',
        message: isOverdueTab
            ? 'All active equipment loans are within their scheduled return deadlines.'
            : 'No matching borrowing records found.',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadBorrowings,
      color: AppTheme.primary,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
        itemCount: list.length,
        itemBuilder: (context, index) {
          final item = list[index];

          return GlassCard(
            margin: const EdgeInsets.only(bottom: 12),
            borderRadius: 22,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryTint,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.primaryBorder),
                      ),
                      child: Text(
                        item.equipment?.assetCode ?? 'ASSET',
                        style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primary),
                      ),
                    ),
                    StatusBadge(status: item.status),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  item.equipment?.name ?? 'Equipment Item',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                _buildRow(
                    Icons.person,
                    'Borrower',
                    item.borrower != null
                        ? '${item.borrower!.fullName}${item.borrower!.studentOrEmployeeId != null && item.borrower!.studentOrEmployeeId!.isNotEmpty ? ' (${item.borrower!.studentOrEmployeeId})' : ''}'
                        : 'N/A'),
                if (item.issuedAt != null)
                  _buildRow(Icons.output, 'Issued',
                      AppDateUtils.format(item.issuedAt)),
                if (item.expectedReturnDate != null)
                  _buildRow(
                    Icons.alarm,
                    'Deadline',
                    AppDateUtils.format(item.expectedReturnDate),
                    isAlert: item.isOverdue,
                  ),
                if (item.timeRemainingOrOverdue != null &&
                    item.timeRemainingOrOverdue!.isNotEmpty)
                  _buildRow(
                    Icons.timer_outlined,
                    'Timeline',
                    item.timeRemainingOrOverdue!,
                    isAlert: item.isOverdue,
                  ),
                _buildRow(Icons.verified_outlined, 'Condition on Issue',
                    item.conditionOnRelease),
                if (item.conditionOnReturn != null)
                  _buildRow(Icons.assessment_outlined, 'Condition Returned',
                      item.conditionOnReturn!),
                if (showReturnAction) ...[
                  const Divider(height: 18),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton.icon(
                      onPressed: () => _openReturnScreen(item),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                      ),
                      icon: const Icon(Icons.assignment_turned_in, size: 16),
                      label: const Text('Process Return',
                          style: TextStyle(fontSize: 13)),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildRow(IconData icon, String label, String value,
      {bool isAlert = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon,
              size: 14,
              color: isAlert ? AppTheme.errorRed : AppTheme.textSecondary),
          const SizedBox(width: 6),
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isAlert ? AppTheme.errorRed : AppTheme.textSecondary,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isAlert ? FontWeight.w800 : FontWeight.w600,
                color: isAlert ? AppTheme.errorRed : AppTheme.textPrimary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
