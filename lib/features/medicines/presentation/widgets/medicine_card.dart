import 'package:flutter/material.dart';
import 'package:medinfo/features/medicines/domain/entities/medicine_entity.dart';

class MedicineCard extends StatelessWidget {
  final MedicineEntity medicine;
  final VoidCallback onTap;

  const MedicineCard({
    super.key,
    required this.medicine,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final subtitleParts = <String>[
      if (medicine.dci.isNotEmpty) medicine.dci,
      if (medicine.dosage.isNotEmpty) medicine.dosage,
      if (medicine.forme.isNotEmpty) medicine.forme,
    ];

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
          child: const Icon(Icons.medication_outlined),
        ),
        title: Text(
          medicine.nom,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          subtitleParts.isNotEmpty ? subtitleParts.join(' • ') : 'Fiche médicament',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}