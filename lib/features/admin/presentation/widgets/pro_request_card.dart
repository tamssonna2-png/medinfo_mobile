import 'package:flutter/material.dart';
import 'package:medinfo/features/admin/domain/entities/pro_request_entity.dart';

class ProRequestCard extends StatelessWidget {
  final ProRequestEntity request;
  final bool enabled;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const ProRequestCard({
    super.key,
    required this.request,
    required this.enabled,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.medical_services_outlined)),
        title: Text(
          request.username,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${request.email.isNotEmpty ? request.email : "Sans email"} • '
          '${request.statutProLabel.isNotEmpty ? request.statutProLabel : request.statutPro}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Valider',
              icon: const Icon(Icons.check_circle, color: Colors.green),
              onPressed: enabled ? onApprove : null,
            ),
            IconButton(
              tooltip: 'Refuser',
              icon: const Icon(Icons.cancel, color: Colors.red),
              onPressed: enabled ? onReject : null,
            ),
          ],
        ),
      ),
    );
  }
}
