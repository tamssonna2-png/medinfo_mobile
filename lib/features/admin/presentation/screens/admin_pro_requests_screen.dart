import 'package:flutter/material.dart';
import 'package:medinfo/features/admin/presentation/providers/admin_pro_provider.dart';
import 'package:medinfo/features/admin/presentation/widgets/pro_request_card.dart';

class AdminProRequestsScreen extends StatefulWidget {
  final AdminProProvider provider;

  const AdminProRequestsScreen({
    super.key,
    required this.provider,
  });

  @override
  State<AdminProRequestsScreen> createState() => _AdminProRequestsScreenState();
}

class _AdminProRequestsScreenState extends State<AdminProRequestsScreen> {
  static const List<String> _statuts = ['PENDING', 'VERIFIED', 'REJECTED', 'ALL'];

  @override
  void initState() {
    super.initState();
    widget.provider.addListener(_onProviderChanged);
    widget.provider.loadRequests();
  }

  void _onProviderChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.provider.removeListener(_onProviderChanged);
    super.dispose();
  }

  Future<void> _handleApprove(int userId, String username) async {
    final err = await widget.provider.approve(userId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(err ?? 'Compte PRO de $username validé.'),
      ),
    );
  }

  Future<void> _handleReject(int userId, String username) async {
    final err = await widget.provider.reject(userId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(err ?? 'Compte PRO de $username refusé.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.provider;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Administration — Comptes PRO'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: p.isSubmitting ? null : () => p.loadRequests(),
          ),
        ],
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: _statuts.map((statut) {
                final selected = p.selectedStatut == statut;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(statut),
                    selected: selected,
                    onSelected: p.isSubmitting
                        ? null
                        : (_) => p.loadRequests(statut: statut),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: p.isLoading
                ? const Center(child: CircularProgressIndicator())
                : p.errorMessage != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(p.errorMessage!, textAlign: TextAlign.center),
                              const SizedBox(height: 12),
                              FilledButton(
                                onPressed: () => p.loadRequests(),
                                child: const Text('Réessayer'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : p.requests.isEmpty
                        ? const Center(child: Text('Aucune demande PRO trouvée.'))
                        : RefreshIndicator(
                            onRefresh: () => p.loadRequests(),
                            child: ListView.builder(
                              itemCount: p.requests.length,
                              itemBuilder: (context, index) {
                                final item = p.requests[index];
                                return ProRequestCard(
                                  request: item,
                                  enabled: !p.isSubmitting,
                                  onApprove: () => _handleApprove(item.id, item.username),
                                  onReject: () => _handleReject(item.id, item.username),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}
