import 'package:flutter/material.dart';
import '../models/post_model.dart';
import '../utils/app_theme.dart';

class ItemCard extends StatelessWidget {
  final PostModel item;
  final VoidCallback onTap;
  final VoidCallback? onActionButtonTap;

  const ItemCard({
    super.key,
    required this.item,
    required this.onTap,
    this.onActionButtonTap,
  });

  bool get isLost => (item.postType ?? 'Lost').toLowerCase() == 'lost';

  String get location {
    final b = item.campusBuilding ?? '';
    final s = item.specificLocation ?? '';
    if (b.isNotEmpty && s.isNotEmpty) return '$b ($s)';
    if (b.isNotEmpty) return b;
    return s;
  }

  @override
  Widget build(BuildContext context) {
    final photo = item.itemPhoto ?? '';
    final category = item.itemCategory ?? 'Other';
    final postType = item.postType ?? 'Lost';
    final title = item.itemTitle ?? 'Untitled Item';
    final date = item.date ?? '';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Header / Visual Banner
            Stack(
              children: [
                Container(
                  height: 150,
                  width: double.infinity,
                  color: AppTheme.surfaceVariant,
                  child: photo.isNotEmpty
                      ? Image.network(
                          photo,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              _buildPlaceholderImage(category),
                        )
                      : _buildPlaceholderImage(category),
                ),
                // Post Type Badge (Lost vs Found)
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: isLost ? AppTheme.lostColor : AppTheme.foundColor,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isLost ? Icons.search : Icons.check_circle_outline,
                          size: 13,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          postType.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // Card Body Content
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Categories Chips Row
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          category,
                          style: const TextStyle(
                            color: AppTheme.primary,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Title
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),

                  // Location
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 14,
                        color: AppTheme.textMuted,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          location.isNotEmpty ? location : 'Campus Location',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // Date
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 13,
                        color: AppTheme.textMuted,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        date,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Action Button ("Found" for lost posts, "Return" for found posts)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        if (onActionButtonTap != null) {
                          onActionButtonTap!();
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isLost
                                    ? 'Marked "$title" as Found'
                                    : 'Marked "$title" as Returned',
                              ),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        }
                      },
                      icon: Icon(
                        isLost
                            ? Icons.check_circle_outline
                            : Icons.assignment_return_outlined,
                        size: 16,
                        color: Colors.white,
                      ),
                      label: Text(
                        isLost ? 'Found' : 'Return',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            isLost ? AppTheme.foundColor : AppTheme.primary,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholderImage(String category) {
    IconData icon;
    switch (category) {
      case 'Electronics':
        icon = Icons.devices;
        break;
      case 'ID & Cards':
        icon = Icons.badge;
        break;
      case 'Books & Stationery':
        icon = Icons.menu_book;
        break;
      case 'Clothing & Apparel':
        icon = Icons.checkroom;
        break;
      case 'Keys':
        icon = Icons.vpn_key;
        break;
      case 'Accessories':
        icon = Icons.watch;
        break;
      default:
        icon = Icons.inventory_2_outlined;
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 44,
            color: isLost ? AppTheme.lostColor : AppTheme.foundColor,
          ),
          const SizedBox(height: 4),
          Text(
            category,
            style: const TextStyle(
              fontSize: 11,
              color: AppTheme.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
