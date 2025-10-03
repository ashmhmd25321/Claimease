import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/claim_card.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/custom_modal.dart';
import '../../models/claim_model.dart';
import '../../services/supabase_service.dart';
import '../../services/auth_service.dart';

class ClaimHistoryScreen extends ConsumerStatefulWidget {
  const ClaimHistoryScreen({super.key});

  @override
  ConsumerState<ClaimHistoryScreen> createState() => _ClaimHistoryScreenState();
}

class _ClaimHistoryScreenState extends ConsumerState<ClaimHistoryScreen>
    with TickerProviderStateMixin {
  List<ClaimModel> _claims = [];
  bool _isLoading = true;
  ClaimStatus? _selectedFilter;
  String _searchQuery = '';

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    _loadClaims();
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadClaims() async {
    setState(() => _isLoading = true);

    try {
      // Get current user ID
      final currentUser = AuthService.currentUser;
      if (currentUser == null) {
        setState(() => _claims = []);
        return;
      }

      // Get claims from local storage
      // Get claims from Supabase
      final allClaims = await SupabaseService.getClaims(currentUser.id);
      setState(() => _claims = allClaims);
    } catch (e) {
      print('Error loading claims: $e');
      // If there's an error, show empty list
      setState(() => _claims = []);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteClaim(ClaimModel claim) async {
    final confirmed = await CustomModal.showConfirmationDialog(
      context: context,
      title: 'Delete Claim',
      message:
          'Are you sure you want to delete this claim? This action cannot be undone.',
      confirmText: 'Delete',
      cancelText: 'Cancel',
      icon: Icons.delete_outline,
      confirmColor: AppTheme.errorColor,
    );

    if (confirmed == true) {
      try {
        await SupabaseService.deleteClaim(claim.id);
        await _loadClaims();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Claim deleted successfully'),
              backgroundColor: AppTheme.successColor,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          await CustomModal.showErrorDialog(
            context: context,
            title: 'Delete Failed',
            message: e.toString(),
          );
        }
      }
    }
  }

  List<ClaimModel> get _filteredClaims {
    var filtered = _claims;

    // Apply status filter
    if (_selectedFilter != null) {
      filtered =
          filtered.where((claim) => claim.status == _selectedFilter).toList();
    }

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((claim) {
        return claim.policyNumber
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()) ||
            claim.description
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()) ||
            claim.incidentTypeDisplayName
                .toLowerCase()
                .contains(_searchQuery.toLowerCase());
      }).toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Claims'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
        actions: [
          IconButton(
            onPressed: _loadClaims,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: NetworkImage(
              'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=2070&q=80',
            ),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withValues(alpha: 0.95),
                Colors.white.withValues(alpha: 0.98),
              ],
            ),
          ),
          child: Column(
            children: [
              _buildSearchAndFilter(),
              Expanded(
                child: _isLoading
                    ? const ClaimListShimmer()
                    : _filteredClaims.isEmpty
                        ? _buildEmptyState()
                        : _buildClaimsList(),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/claims/new'),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSearchAndFilter() {
    return AnimatedBuilder(
      animation: _fadeAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: _slideAnimation.value * 20,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white,
                    AppTheme.primaryColor.withValues(alpha: 0.05),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Search Bar
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryColor.withValues(alpha: 0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: TextField(
                      onChanged: (value) {
                        setState(() => _searchQuery = value);
                      },
                      decoration: InputDecoration(
                        hintText: 'Search claims...',
                        hintStyle: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 16,
                        ),
                        prefixIcon: Container(
                          margin: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppTheme.primaryColor,
                                AppTheme.secondaryColor,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.search,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  setState(() => _searchQuery = '');
                                },
                                icon: const Icon(
                                  Icons.clear,
                                  color: AppTheme.textSecondary,
                                ),
                              )
                            : null,
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterChip('All', null),
                        const SizedBox(width: 12),
                        ...ClaimStatus.values.map((status) => Padding(
                              padding: const EdgeInsets.only(right: 12),
                              child: _buildFilterChip(
                                  status.statusDisplayName, status),
                            )),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFilterChip(String label, ClaimStatus? status) {
    final isSelected = _selectedFilter == status;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: AppTheme.primaryColor.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: FilterChip(
        label: Text(
          label,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            fontSize: 14,
          ),
        ),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _selectedFilter = selected ? status : null;
          });
        },
        selectedColor: AppTheme.primaryColor.withValues(alpha: 0.15),
        checkmarkColor: AppTheme.primaryColor,
        backgroundColor: Colors.white,
        side: BorderSide(
          color: isSelected ? AppTheme.primaryColor : Colors.grey.shade300,
          width: 1,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }

  Widget _buildClaimsList() {
    return RefreshIndicator(
      onRefresh: _loadClaims,
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 80),
        itemCount: _filteredClaims.length,
        itemBuilder: (context, index) {
          final claim = _filteredClaims[index];
          return ClaimCard(
            claim: claim,
            onTap: () => context.go('/claims/${claim.id}'),
            onEdit: () => context.go('/claims/${claim.id}/edit'),
            onDelete: () => _deleteClaim(claim),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    String title;
    String message;
    IconData icon;
    String? actionText;
    VoidCallback? onAction;

    if (_searchQuery.isNotEmpty || _selectedFilter != null) {
      title = 'No Claims Found';
      message =
          'No claims match your current filters. Try adjusting your search or filter criteria.';
      icon = Icons.search_off;
      actionText = 'Clear Filters';
      onAction = () {
        setState(() {
          _searchQuery = '';
          _selectedFilter = null;
        });
      };
    } else {
      title = 'No Claims Yet';
      message =
          'You haven\'t created any insurance claims yet. Create your first claim to get started.';
      icon = Icons.description_outlined;
      actionText = 'Create Claim';
      onAction = () => context.go('/claims/new');
    }

    return EmptyStateWidget(
      title: title,
      message: message,
      icon: icon,
      actionText: actionText,
      onAction: onAction,
    );
  }
}
