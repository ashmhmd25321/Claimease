import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import '../../core/theme/app_theme.dart';
import '../../widgets/custom_modal.dart';
import '../../widgets/loading_widget.dart';
import '../../models/claim_model.dart';
import '../../services/hive_service.dart';
import '../../services/sync_service.dart';
import '../../services/supabase_service.dart';

class ClaimDetailScreen extends ConsumerStatefulWidget {
  final String claimId;

  const ClaimDetailScreen({
    super.key,
    required this.claimId,
  });

  @override
  ConsumerState<ClaimDetailScreen> createState() => _ClaimDetailScreenState();
}

class _ClaimDetailScreenState extends ConsumerState<ClaimDetailScreen>
    with TickerProviderStateMixin {
  ClaimModel? _claim;
  bool _isLoading = true;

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

    _loadClaim();
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadClaim() async {
    setState(() => _isLoading = true);

    try {
      final claim = HiveService.getClaim(widget.claimId);
      setState(() => _claim = claim);
    } catch (e) {
      print('Error loading claim: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteClaim() async {
    if (_claim == null) return;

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
        await SupabaseService.deleteClaim(_claim!.id);

        if (mounted) {
          context.go('/claims');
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

  Future<void> _syncClaim() async {
    if (_claim == null) return;

    try {
      await SyncService.syncClaim(_claim!);
      await _loadClaim();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Claim synced successfully'),
            backgroundColor: AppTheme.successColor,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        await CustomModal.showErrorDialog(
          context: context,
          title: 'Sync Failed',
          message: e.toString(),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Claim Details'),
          backgroundColor: AppTheme.primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/claims');
              }
            },
          ),
        ),
        body: const LoadingWidget(message: 'Loading claim details...'),
      );
    }

    if (_claim == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Claim Details'),
          backgroundColor: AppTheme.primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/claims');
              }
            },
          ),
        ),
        body: const Center(
          child: Text('Claim not found'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Claim Details'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/claims');
            }
          },
        ),
        actions: [
          IconButton(
            onPressed: () => context.go('/claims/${widget.claimId}/edit'),
            icon: const Icon(Icons.edit),
            tooltip: 'Edit Claim',
          ),
          if (_claim!.isOffline)
            IconButton(
              onPressed: _syncClaim,
              icon: const Icon(Icons.sync),
              tooltip: 'Sync Claim',
            ),
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'delete':
                  _deleteClaim();
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, size: 20, color: AppTheme.errorColor),
                    SizedBox(width: 8),
                    Text('Delete',
                        style: TextStyle(color: AppTheme.errorColor)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatusCard(),
            const SizedBox(height: 16),
            _buildClaimInfo(),
            const SizedBox(height: 16),
            _buildIncidentInfo(),
            const SizedBox(height: 16),
            _buildPhotosSection(),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard() {
    Color backgroundColor;
    Color textColor;
    IconData icon;

    switch (_claim!.status) {
      case ClaimStatus.draft:
        backgroundColor = AppTheme.lightGreyColor;
        textColor = AppTheme.textSecondary;
        icon = Icons.edit;
        break;
      case ClaimStatus.pending:
        backgroundColor = AppTheme.warningColor.withValues(alpha: 0.2);
        textColor = AppTheme.warningColor;
        icon = Icons.schedule;
        break;
      case ClaimStatus.synced:
        backgroundColor = AppTheme.successColor.withValues(alpha: 0.2);
        textColor = AppTheme.successColor;
        icon = Icons.sync;
        break;
      case ClaimStatus.submitted:
        backgroundColor = AppTheme.primaryColor.withValues(alpha: 0.2);
        textColor = AppTheme.primaryColor;
        icon = Icons.send;
        break;
      case ClaimStatus.approved:
        backgroundColor = AppTheme.successColor.withValues(alpha: 0.2);
        textColor = AppTheme.successColor;
        icon = Icons.check_circle;
        break;
      case ClaimStatus.rejected:
        backgroundColor = AppTheme.errorColor.withValues(alpha: 0.2);
        textColor = AppTheme.errorColor;
        icon = Icons.cancel;
        break;
    }

    return AnimatedBuilder(
      animation: _fadeAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: _slideAnimation.value * 20,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    backgroundColor,
                    backgroundColor.withValues(alpha: 0.5),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: textColor.withValues(alpha: 0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
                border: Border.all(
                  color: textColor.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          textColor,
                          textColor.withValues(alpha: 0.8),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: textColor.withValues(alpha: 0.4),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Icon(
                      icon,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Status',
                          style: TextStyle(
                            fontSize: 14,
                            color: textColor.withValues(alpha: 0.8),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _claim!.status.statusDisplayName,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                        if (_claim!.isOffline) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  AppTheme.warningColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppTheme.warningColor
                                    .withValues(alpha: 0.3),
                              ),
                            ),
                            child: const Text(
                              'Offline',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.warningColor,
                              ),
                            ),
                          ),
                        ],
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

  Widget _buildClaimInfo() {
    final dateFormat = DateFormat('MMM dd, yyyy • HH:mm');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Claim Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Claim ID', '${_claim!.id.substring(0, 8)}...'),
            _buildInfoRow('Policy Number', _claim!.policyNumber),
            _buildInfoRow('Created', dateFormat.format(_claim!.createdAt)),
            if (_claim!.updatedAt != null &&
                _claim!.updatedAt != _claim!.createdAt)
              _buildInfoRow(
                  'Last Updated', dateFormat.format(_claim!.updatedAt!)),
          ],
        ),
      ),
    );
  }

  Widget _buildIncidentInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Incident Details',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Type', _claim!.incidentTypeDisplayName),
            const SizedBox(height: 16),
            const Text(
              'Description',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.surfaceColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _claim!.description,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotosSection() {
    if (_claim!.photoUrls.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Icon(
                Icons.photo_library_outlined,
                size: 48,
                color: AppTheme.textLight,
              ),
              const SizedBox(height: 8),
              const Text(
                'No Photos',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textSecondary,
                ),
              ),
              const Text(
                'No photos were attached to this claim',
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.textLight,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.photo_library,
                  color: AppTheme.primaryColor,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Photos',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${_claim!.photoUrls.length}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 1,
              ),
              itemCount: _claim!.photoUrls.length,
              itemBuilder: (context, index) {
                final imageUrl = _claim!.photoUrls[index];
                return ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: GestureDetector(
                    onTap: () => _showPhotoViewer(index),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppTheme.lightGreyColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: imageUrl.startsWith('data:')
                          ? Image.memory(
                              base64Decode(imageUrl.split(',')[1]),
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return const Center(
                                  child: Icon(
                                    Icons.broken_image,
                                    size: 32,
                                    color: AppTheme.textSecondary,
                                  ),
                                );
                              },
                            )
                          : Image.network(
                              imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return const Center(
                                  child: Icon(
                                    Icons.broken_image,
                                    size: 32,
                                    color: AppTheme.textSecondary,
                                  ),
                                );
                              },
                            ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showPhotoViewer(int initialIndex) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.black,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              title: Text(
                  'Photo ${initialIndex + 1} of ${_claim!.photoUrls.length}'),
              actions: [
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            Expanded(
              child: PageView.builder(
                controller: PageController(initialPage: initialIndex),
                itemCount: _claim!.photoUrls.length,
                itemBuilder: (context, index) {
                  final imageUrl = _claim!.photoUrls[index];
                  return InteractiveViewer(
                    child: Center(
                      child: imageUrl.startsWith('data:')
                          ? Image.memory(
                              base64Decode(imageUrl.split(',')[1]),
                              fit: BoxFit.contain,
                            )
                          : Image.network(
                              imageUrl,
                              fit: BoxFit.contain,
                            ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
