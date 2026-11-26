import 'package:flutter/material.dart';
import 'package:medinfo/features/ai_assistant/domain/entities/ai_response_entity.dart';

class AiResponseCard extends StatelessWidget {
  final AiResponseEntity response;

  const AiResponseCard({
    super.key,
    required this.response,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (response.medicamentTrouve != null &&
                response.medicamentTrouve!.isNotEmpty) ...[
              Chip(
                avatar: const Icon(Icons.medication_outlined, size: 18),
                label: Text('Médicament : ${response.medicamentTrouve}'),
              ),
              const SizedBox(height: 12),
            ],
            Text(
              response.reponse,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 12),
            Text(
              'Source : ${response.source}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (response.avertissement.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        response.avertissement,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}