import 'package:flutter/material.dart';

import '../../features/orders/data/order_models.dart';

class OrderStatusBadge extends StatelessWidget {
  const OrderStatusBadge({super.key, required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (status) {
      OrderStatus.open => (const Color(0xFFFFE9D6), const Color(0xFFB5541B)),
      OrderStatus.accepted => (const Color(0xFFDDEBFF), const Color(0xFF1F5FAD)),
      OrderStatus.completed => (const Color(0xFFFFF1C2), const Color(0xFF8A6200)),
      OrderStatus.settled => (const Color(0xFFD9F2E1), const Color(0xFF1F7A45)),
      OrderStatus.canceled => (const Color(0xFFEAEAEA), const Color(0xFF6B6B6B)),
    };
    return _Badge(
      label: status.label,
      background: background,
      foreground: foreground,
    );
  }
}

class OfferStatusBadge extends StatelessWidget {
  const OfferStatusBadge({super.key, required this.status});

  final OfferStatus status;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (status) {
      OfferStatus.pending => (const Color(0xFFFFE9D6), const Color(0xFFB5541B)),
      OfferStatus.accepted => (const Color(0xFFD9F2E1), const Color(0xFF1F7A45)),
      OfferStatus.declined => (const Color(0xFFFADADA), const Color(0xFF9E2A2A)),
      OfferStatus.canceled => (const Color(0xFFEAEAEA), const Color(0xFF6B6B6B)),
    };
    return _Badge(
      label: status.label,
      background: background,
      foreground: foreground,
    );
  }
}

class TagBadge extends StatelessWidget {
  const TagBadge({
    super.key,
    required this.label,
    this.background = const Color(0xFFF0EAE2),
    this.foreground = const Color(0xFF5A4636),
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return _Badge(label: label, background: background, foreground: foreground);
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
      ),
    );
  }
}