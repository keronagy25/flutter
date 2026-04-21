import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// TravelMate - Custom TripCard Widget
/// Author: Your Name
/// GitHub: https://github.com/yourusername/trip_card_widget
///
/// A beautifully designed trip card widget that displays
/// trip information with animations and gradient backgrounds.

class TripCardWidget extends StatefulWidget {
  /// Trip title
  final String title;

  /// Destination name
  final String destination;

  /// Trip start date
  final DateTime startDate;

  /// Trip end date
  final DateTime endDate;

  /// Optional cover image URL
  final String? coverImageUrl;

  /// Trip status
  final TripCardStatus status;

  /// Budget amount
  final double budget;

  /// Optional rating (1-5)
  final double? rating;

  /// Callback when card is tapped
  final VoidCallback? onTap;

  /// Callback when delete is pressed
  final VoidCallback? onDelete;

  /// Card height (defaults to 200)
  final double height;

  /// Show delete button
  final bool showDeleteButton;

  const TripCardWidget({
    super.key,
    required this.title,
    required this.destination,
    required this.startDate,
    required this.endDate,
    this.coverImageUrl,
    this.status = TripCardStatus.planned,
    required this.budget,
    this.rating,
    this.onTap,
    this.onDelete,
    this.height = 200,
    this.showDeleteButton = false,
  });

  @override
  State<TripCardWidget> createState() => _TripCardWidgetState();
}

class _TripCardWidgetState extends State<TripCardWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.97,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────
  // PRESS HANDLERS
  // ─────────────────────────────────────────
  void _handleTapDown(TapDownDetails details) {
    _animationController.forward();
  }

  void _handleTapUp(TapUpDetails details) {
    _animationController.reverse();
    widget.onTap?.call();
  }

  void _handleTapCancel() {
    _animationController.reverse();
  }

  // ─────────────────────────────────────────
  // STATUS HELPERS
  // ─────────────────────────────────────────
  Color get _statusColor {
    switch (widget.status) {
      case TripCardStatus.planned:
        return const Color(0xFF2196F3);
      case TripCardStatus.ongoing:
        return const Color(0xFF4CAF50);
      case TripCardStatus.completed:
        return const Color(0xFF9C27B0);
      case TripCardStatus.cancelled:
        return const Color(0xFFE53935);
    }
  }

  String get _statusLabel {
    switch (widget.status) {
      case TripCardStatus.planned:
        return 'Planned';
      case TripCardStatus.ongoing:
        return 'Ongoing';
      case TripCardStatus.completed:
        return 'Completed';
      case TripCardStatus.cancelled:
        return 'Cancelled';
    }
  }

  IconData get _statusIcon {
    switch (widget.status) {
      case TripCardStatus.planned:
        return Icons.schedule_rounded;
      case TripCardStatus.ongoing:
        return Icons.flight_takeoff_rounded;
      case TripCardStatus.completed:
        return Icons.check_circle_rounded;
      case TripCardStatus.cancelled:
        return Icons.cancel_rounded;
    }
  }

  // ─────────────────────────────────────────
  // HELPERS
  // ─────────────────────────────────────────
  String _formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy').format(date);
  }

  int get _tripDuration {
    return widget.endDate.difference(widget.startDate).inDays + 1;
  }

  // Default gradient based on destination name
  List<Color> get _defaultGradient {
    final gradients = [
      [const Color(0xFF0077B6), const Color(0xFF00B4D8)],
      [const Color(0xFF2196F3), const Color(0xFF1565C0)],
      [const Color(0xFF4CAF50), const Color(0xFF1B5E20)],
      [const Color(0xFFFF6B35), const Color(0xFFFF8E53)],
      [const Color(0xFF9C27B0), const Color(0xFF4A148C)],
    ];
    final index = widget.destination.length % gradients.length;
    return gradients[index];
  }

  // ─────────────────────────────────────────
  // BUILD
  // ─────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: child,
        );
      },
      child: GestureDetector(
        onTapDown: _handleTapDown,
        onTapUp: _handleTapUp,
        onTapCancel: _handleTapCancel,
        child: Container(
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.18),
                blurRadius: 16,
                offset: const Offset(0, 8),
                spreadRadius: 0,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // 1 - Background
                _buildBackground(),
                // 2 - Gradient Overlay
                _buildGradientOverlay(),
                // 3 - Main Content
                _buildContent(),
                // 4 - Status Badge
                _buildStatusBadge(),
                // 5 - Delete Button
                if (widget.showDeleteButton) _buildDeleteButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────
  // BACKGROUND
  // ─────────────────────────────────────────
  Widget _buildBackground() {
    if (widget.coverImageUrl != null &&
        widget.coverImageUrl!.isNotEmpty) {
      return Image.network(
        widget.coverImageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            _buildDefaultBackground(),
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return _buildDefaultBackground();
        },
      );
    }
    return _buildDefaultBackground();
  }

  Widget _buildDefaultBackground() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _defaultGradient,
        ),
      ),
      child: Center(
        child: Icon(
          Icons.travel_explore_rounded,
          size: 90,
          color: Colors.white.withOpacity(0.15),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────
  // GRADIENT OVERLAY
  // ─────────────────────────────────────────
  Widget _buildGradientOverlay() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.black.withOpacity(0.25),
            Colors.black.withOpacity(0.82),
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────
  // MAIN CONTENT
  // ─────────────────────────────────────────
  Widget _buildContent() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Destination Row
            Row(
              children: [
                const Icon(
                  Icons.location_on_rounded,
                  color: Colors.white70,
                  size: 13,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    widget.destination,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 3),

            // Title
            Text(
              widget.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.3,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(height: 10),

            // Info Chips Row
            Row(
              children: [
                // Date
                _buildInfoChip(
                  icon: Icons.calendar_today_rounded,
                  label: _formatDate(widget.startDate),
                ),
                const SizedBox(width: 6),

                // Duration
                _buildInfoChip(
                  icon: Icons.access_time_rounded,
                  label: '$_tripDuration days',
                ),

                const Spacer(),

                // Budget
                _buildInfoChip(
                  icon: Icons.attach_money_rounded,
                  label: '\$${widget.budget.toStringAsFixed(0)}',
                  backgroundColor: Colors.white.withOpacity(0.22),
                ),
              ],
            ),

            // Rating Row
            if (widget.rating != null) ...[
              const SizedBox(height: 6),
              _buildRatingRow(),
            ],
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────
  // INFO CHIP
  // ─────────────────────────────────────────
  Widget _buildInfoChip({
    required IconData icon,
    required String label,
    Color? backgroundColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.black.withOpacity(0.28),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 10),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────
  // RATING ROW
  // ─────────────────────────────────────────
  Widget _buildRatingRow() {
    return Row(
      children: [
        // Stars
        ...List.generate(5, (index) {
          final filled = index < (widget.rating ?? 0).floor();
          final halfFilled =
              !filled && index < (widget.rating ?? 0);
          return Icon(
            filled
                ? Icons.star_rounded
                : halfFilled
                    ? Icons.star_half_rounded
                    : Icons.star_outline_rounded,
            color: const Color(0xFFFFD700),
            size: 14,
          );
        }),
        const SizedBox(width: 6),
        Text(
          widget.rating!.toStringAsFixed(1),
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────
  // STATUS BADGE
  // ─────────────────────────────────────────
  Widget _buildStatusBadge() {
    return Positioned(
      top: 12,
      left: 12,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 5,
        ),
        decoration: BoxDecoration(
          color: _statusColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: _statusColor.withOpacity(0.45),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_statusIcon, color: Colors.white, size: 11),
            const SizedBox(width: 4),
            Text(
              _statusLabel,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────
  // DELETE BUTTON
  // ─────────────────────────────────────────
  Widget _buildDeleteButton() {
    return Positioned(
      top: 8,
      right: 8,
      child: GestureDetector(
        onTap: widget.onDelete,
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(0.85),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.red.withOpacity(0.3),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Icon(
            Icons.delete_rounded,
            color: Colors.white,
            size: 16,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
// STATUS ENUM
// ─────────────────────────────────────────
enum TripCardStatus {
  planned,
  ongoing,
  completed,
  cancelled,
}