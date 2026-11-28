import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../models/category_model.dart';
import '../../models/equipment_model.dart';
import '../../services/equipment_service.dart';
import '../../state/auth_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/equipment_bento_card.dart';
import '../common/equipment_detail_screen.dart';

class EquipmentCatalogScreen extends StatefulWidget {
  final VoidCallback onOpenScanner;
  final AuthProvider? authProvider;

  const EquipmentCatalogScreen({
    super.key,
    required this.onOpenScanner,
    this.authProvider,
  });

  @override
  State<EquipmentCatalogScreen> createState() => _EquipmentCatalogScreenState();
}

class _EquipmentCatalogScreenState extends State<EquipmentCatalogScreen> {
  final EquipmentService _equipmentService = EquipmentService();
  final TextEditingController _searchController = TextEditingController();

  List<EquipmentModel> _allEquipment = [];
  List<CategoryModel> _categories = [];
  bool _isLoading = true;
  String? _errorMessage;

  int? _selectedCategoryId;
  String? _selectedStatus;

  final List<String> _statusOptions = [
    'All',
    'Available',
    'Reserved',
    'Borrowed',
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final futures = await Future.wait([
        _equipmentService.getEquipment(
          categoryId: _selectedCategoryId,
          status: _selectedStatus == 'All' ? null : _selectedStatus,
          isActive: true,
          searchQuery: _searchController.text,
        ),
        _equipmentService.getCategories(),
      ]);

      if (mounted) {
        setState(() {
          _allEquipment = futures[0] as List<EquipmentModel>;
          _categories = futures[1] as List<CategoryModel>;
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

  Future<void> _refreshCatalog() async {
    try {
      final items = await _equipmentService.getEquipment(
        categoryId: _selectedCategoryId,
        status: _selectedStatus == 'All' ? null : _selectedStatus,
        isActive: true,
        searchQuery: _searchController.text,
      );
      if (mounted) {
        setState(() {
          _allEquipment = items;
          _errorMessage = null;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to refresh: $e')),
        );
      }
    }
  }

  void _onCategorySelected(int? categoryId) {
    setState(() {
      _selectedCategoryId =
          (_selectedCategoryId == categoryId) ? null : categoryId;
    });
    _refreshCatalog();
  }

  void _onStatusSelected(String status) {
    setState(() {
      _selectedStatus = status == 'All' ? null : status;
    });
    _refreshCatalog();
  }

  void _navigateToDetail(EquipmentModel equipment) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EquipmentDetailScreen(
          equipmentId: equipment.id,
          initialEquipment: equipment,
          authProvider: widget.authProvider,
        ),
      ),
    ).then((_) => _refreshCatalog());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: RefreshIndicator(
        onRefresh: _loadData,
        color: AppTheme.primary,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // 1. Primary-Colored Curved Top Header
            SliverToBoxAdapter(
              child: _buildCurvedHeader(context),
            ),

            // 2. Compact Filter Chips Area
            SliverToBoxAdapter(
              child: _buildFilterChipsSection(),
            ),

            // 3. Bento Card Layout Content
            _buildBentoContentSliver(),
          ],
        ),
      ),
    );
  }

  Widget _buildCurvedHeader(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Container(
      decoration: const BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Color(0x337C69B8),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(20, topPadding + 12, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: Screen identifier + Circular translucent icon buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.inventory_2_rounded, size: 13, color: Colors.white),
                    SizedBox(width: 5),
                    Text(
                      'CAMPUS CATALOG',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: widget.onOpenScanner,
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.4),
                      width: 1.2,
                    ),
                  ),
                  child: const Icon(
                    Icons.qr_code_scanner_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Bold 2-Line Headline
          const Text(
            'Find The Right\nEquipment',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.5,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 18),

          // Floating Full-Width White Pill Search Bar with circular filter icon button
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => _refreshCatalog(),
                    decoration: InputDecoration(
                      hintText: 'Search by model, code, room...',
                      hintStyle: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textMuted,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: AppTheme.primary,
                        size: 20,
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                _refreshCatalog();
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 13),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              InkWell(
                onTap: () {
                  setState(() {
                    _selectedCategoryId = null;
                    _selectedStatus = null;
                    _searchController.clear();
                  });
                  _loadData();
                },
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.tune_rounded,
                    color: AppTheme.primary,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChipsSection() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category Horizontal Filter Pills
          if (_categories.isNotEmpty)
            SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: FilterChip(
                      label: const Text('All Categories'),
                      selected: _selectedCategoryId == null,
                      onSelected: (_) => _onCategorySelected(null),
                      selectedColor: AppTheme.primary,
                      checkmarkColor: Colors.white,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: _selectedCategoryId == null
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: _selectedCategoryId == null
                            ? Colors.white
                            : AppTheme.textSecondary,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20)),
                      side: BorderSide(
                        color: _selectedCategoryId == null
                            ? AppTheme.primary
                            : AppTheme.border,
                      ),
                    ),
                  ),
                  ..._categories.map((c) {
                    final isSel = _selectedCategoryId == c.id;
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: FilterChip(
                        label: Text(c.name),
                        selected: isSel,
                        onSelected: (_) => _onCategorySelected(c.id),
                        selectedColor: AppTheme.primary,
                        checkmarkColor: Colors.white,
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              isSel ? FontWeight.w700 : FontWeight.w500,
                          color: isSel ? Colors.white : AppTheme.textSecondary,
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20)),
                        side: BorderSide(
                          color: isSel ? AppTheme.primary : AppTheme.border,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          const SizedBox(height: 8),

          // Status Selector Segment
          SizedBox(
            height: 30,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _statusOptions.length,
              itemBuilder: (context, index) {
                final st = _statusOptions[index];
                final isSel = (_selectedStatus == null && st == 'All') ||
                    (_selectedStatus == st);
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(st),
                    selected: isSel,
                    onSelected: (_) => _onStatusSelected(st),
                    selectedColor: AppTheme.primaryTint,
                    labelStyle: TextStyle(
                      fontSize: 11,
                      fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                      color: isSel ? AppTheme.primary : AppTheme.textSecondary,
                    ),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    side: BorderSide(
                      color: isSel ? AppTheme.primaryBorder : AppTheme.border,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBentoContentSliver() {
    if (_isLoading) {
      return const SliverFillRemaining(
        child: Center(
          child: CircularProgressIndicator(color: AppTheme.primary),
        ),
      );
    }

    if (_errorMessage != null) {
      return SliverFillRemaining(
        child: EmptyState(
          icon: Icons.cloud_off,
          title: 'Connection Issue',
          message: _errorMessage!,
          actionLabel: 'Try Again',
          onAction: _loadData,
        ),
      );
    }

    if (_allEquipment.isEmpty) {
      return SliverFillRemaining(
        child: EmptyState(
          icon: Icons.inventory_2_outlined,
          imagePath: 'assets/images/hero_media.jpg',
          title: 'No Equipment Found',
          message:
              'No matching equipment items were found for your filter criteria.',
          actionLabel: 'Reset Filters',
          onAction: () {
            _searchController.clear();
            setState(() {
              _selectedCategoryId = null;
              _selectedStatus = null;
            });
            _loadData();
          },
        ),
      );
    }

    // Bento Card Layout: First item featured wide, subsequent items in 2-column grid
    final firstItem = _allEquipment.first;
    final gridItems = _allEquipment.length > 1 ? _allEquipment.sublist(1) : <EquipmentModel>[];

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
      sliver: SliverList(
        delegate: SliverChildListDelegate([
          // Prominent Wide Featured Bento Card
          EquipmentBentoCard(
            equipment: firstItem,
            isWide: true,
            onTap: () => _navigateToDetail(firstItem),
          ),

          if (gridItems.isNotEmpty) ...[
            const SizedBox(height: 14),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: 220,
              ),
              itemCount: gridItems.length,
              itemBuilder: (context, index) {
                final eq = gridItems[index];
                return EquipmentBentoCard(
                  equipment: eq,
                  isWide: false,
                  onTap: () => _navigateToDetail(eq),
                );
              },
            ),
          ],
        ]),
      ),
    );
  }
}
