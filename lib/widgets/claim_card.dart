import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/claim_model.dart';
import '../core/theme/app_theme.dart';

class ClaimCard extends StatelessWidget {
  final ClaimModel claim;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool showActions;

  const ClaimCard({
    super.key,
    required this.claim,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.showActions = true,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 12),
              _buildContent(),
              const SizedBox(height: 12),
              _buildFooter(),
              if (showActions) ...[
                const SizedBox(height: 12),
                _buildActions(context),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Claim #${claim.id.substring(0, 8)}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                claim.policyNumber,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
        _buildStatusChip(),
        if (claim.isOffline)
          Container(
            margin: const EdgeInsets.only(left: 8),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.warningColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'Offline',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.category_outlined,
              size: 16,
              color: AppTheme.textSecondary,
            ),
            const SizedBox(width: 8),
            Text(
              claim.incidentTypeDisplayName,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          claim.description,
          style: const TextStyle(
            fontSize: 14,
            color: AppTheme.textSecondary,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        if (claim.photoUrls.isNotEmpty) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.photo_library_outlined,
                size: 16,
                color: AppTheme.textSecondary,
              ),
              const SizedBox(width: 8),
              Text(
                '${claim.photoUrls.length} photo${claim.photoUrls.length == 1 ? '' : 's'}',
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildFooter() {
    final dateFormat = DateFormat('MMM dd, yyyy • HH:mm');

    return Row(
      children: [
        Icon(
          Icons.access_time,
          size: 14,
          color: AppTheme.textLight,
        ),
        const SizedBox(width: 4),
        Text(
          dateFormat.format(claim.createdAt),
          style: const TextStyle(
            fontSize: 12,
            color: AppTheme.textLight,
          ),
        ),
        const Spacer(),
        if (claim.updatedAt != null && claim.updatedAt != claim.createdAt) ...[
          const Icon(
            Icons.update,
            size: 14,
            color: AppTheme.textLight,
          ),
          const SizedBox(width: 4),
          Text(
            'Updated ${dateFormat.format(claim.updatedAt!)}',
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textLight,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildActions(BuildContext context) {
    return Row(
      children: [
        if (claim.status == ClaimStatus.draft || claim.isOffline) ...[
          Expanded(
            child: OutlinedButton.icon(
              onPressed: onEdit,
              icon: const Icon(Icons.edit, size: 16),
              label: const Text('Edit'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.primaryColor,
                side: const BorderSide(color: AppTheme.primaryColor),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(vertical: 8),
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline, size: 16),
            label: const Text('Delete'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.errorColor,
              side: const BorderSide(color: AppTheme.errorColor),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(vertical: 8),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusChip() {
    Color backgroundColor;
    Color textColor;

    switch (claim.status) {
      case ClaimStatus.draft:
        backgroundColor = AppTheme.lightGreyColor;
        textColor = AppTheme.textSecondary;
        break;
      case ClaimStatus.pending:
        backgroundColor = AppTheme.warningColor.withValues(alpha: 0.2);
        textColor = AppTheme.warningColor;
        break;
      case ClaimStatus.synced:
        backgroundColor = AppTheme.successColor.withValues(alpha: 0.2);
        textColor = AppTheme.successColor;
        break;
      case ClaimStatus.submitted:
        backgroundColor = AppTheme.primaryColor.withValues(alpha: 0.2);
        textColor = AppTheme.primaryColor;
        break;
      case ClaimStatus.approved:
        backgroundColor = AppTheme.successColor.withValues(alpha: 0.2);
        textColor = AppTheme.successColor;
        break;
      case ClaimStatus.rejected:
        backgroundColor = AppTheme.errorColor.withValues(alpha: 0.2);
        textColor = AppTheme.errorColor;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        claim.statusDisplayName,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: textColor,
        ),
      ),
    );
  }
}

// Compact version for lists
class ClaimCardCompact extends StatelessWidget {
  final ClaimModel claim;
  final VoidCallback? onTap;

  const ClaimCardCompact({
    super.key,
    required this.claim,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Claim #${claim.id.substring(0, 8)}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      claim.incidentTypeDisplayName,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _buildStatusChip(),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('MMM dd').format(claim.createdAt),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textLight,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip() {
    Color backgroundColor;
    Color textColor;

    switch (claim.status) {
      case ClaimStatus.draft:
        backgroundColor = AppTheme.lightGreyColor;
        textColor = AppTheme.textSecondary;
        break;
      case ClaimStatus.pending:
        backgroundColor = AppTheme.warningColor.withValues(alpha: 0.2);
        textColor = AppTheme.warningColor;
        break;
      case ClaimStatus.synced:
        backgroundColor = AppTheme.successColor.withValues(alpha: 0.2);
        textColor = AppTheme.successColor;
        break;
      case ClaimStatus.submitted:
        backgroundColor = AppTheme.primaryColor.withValues(alpha: 0.2);
        textColor = AppTheme.primaryColor;
        break;
      case ClaimStatus.approved:
        backgroundColor = AppTheme.successColor.withValues(alpha: 0.2);
        textColor = AppTheme.successColor;
        break;
      case ClaimStatus.rejected:
        backgroundColor = AppTheme.errorColor.withValues(alpha: 0.2);
        textColor = AppTheme.errorColor;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        claim.statusDisplayName,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w500,
          color: textColor,
        ),
      ),
    );
  }
}

