// Job 4: Flutter Widgets
// Job 6: Reusable Widgets
//
// Widget untuk menampilkan fasilitas kos.

import 'package:flutter/material.dart';

class FacilityChip extends StatelessWidget {
  final String facility;
  final bool isSelected;
  final ValueChanged<bool>? onSelected;

  const FacilityChip({
    super.key,
    required this.facility,
    this.isSelected = false,
    this.onSelected,
  });

  IconData _getFacilityIcon() {
    switch (facility.toLowerCase()) {
      case 'wifi':
        return Icons.wifi;
      case 'ac':
        return Icons.ac_unit;
      case 'kamar mandi pribadi':
        return Icons.bathtub_outlined;
      case 'parkir motor':
        return Icons.two_wheeler;
      case 'dapur bersama':
        return Icons.kitchen_outlined;
      default:
        return Icons.check_circle_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      avatar: Icon(_getFacilityIcon(), size: 18),
      label: Text(facility),
      selected: isSelected,
      onSelected: onSelected == null ? null : (value) => onSelected!(value),
      showCheckmark: true,
      labelStyle: TextStyle(
        fontSize: 12,
        color: isSelected
            ? Theme.of(context).colorScheme.onSecondaryContainer
            : Theme.of(context).colorScheme.onSurface,
      ),
    );
  }
}
