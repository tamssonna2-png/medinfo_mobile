import 'package:flutter/material.dart';
import 'package:medinfo/features/medicines/domain/entities/medicine_entity.dart';

class MedicineDetailScreen extends StatelessWidget {
  final MedicineEntity medicine;

  const MedicineDetailScreen({
    super.key,
    required this.medicine,
  });

  Widget _section(BuildContext context, String title, String content) {
    final displayText = content.trim().isNotEmpty
        ? content.trim()
        : 'Non renseigné dans le catalogue.';

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 6),
          Text(displayText),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(medicine.nom)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (medicine.dci.isNotEmpty)
                  Chip(label: Text('DCI : ${medicine.dci}')),
                if (medicine.dosage.isNotEmpty)
                  Chip(label: Text('Dosage : ${medicine.dosage}')),
                if (medicine.forme.isNotEmpty)
                  Chip(label: Text('Forme : ${medicine.forme}')),
              ],
            ),
            const SizedBox(height: 20),
            _section(context, 'Posologie', medicine.posologie),
            _section(context, 'Effets secondaires', medicine.effetsSecondaires),
            _section(context, 'Contre-indications', medicine.contreIndications),
            _section(context, 'Interactions médicamenteuses', medicine.interactions),
            if (medicine.ajouteParUsername != null &&
                medicine.ajouteParUsername!.isNotEmpty) ...[
              const Divider(),
              Text(
                'Ajouté par : ${medicine.ajouteParUsername}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Information générale uniquement : ne remplace pas l\'avis d\'un médecin ou d\'un pharmacien.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}