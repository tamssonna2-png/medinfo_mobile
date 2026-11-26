import 'package:flutter/material.dart';
import 'package:medinfo/features/medicines/domain/entities/medicine_entity.dart';
import 'package:medinfo/features/medicines/domain/usecases/add_medicine_usecase.dart';
import 'package:medinfo/features/medicines/domain/usecases/get_medicines_usecase.dart';
import 'package:medinfo/features/medicines/presentation/screens/add_medicine_screen.dart';
import 'package:medinfo/features/medicines/presentation/screens/medicine_detail_screen.dart';
import 'package:medinfo/features/medicines/presentation/widgets/medicine_card.dart';

class MedicineListScreen extends StatefulWidget {
  final GetMedicinesUseCase getMedicinesUseCase;
  final AddMedicineUseCase? addMedicineUseCase;
  final bool canAddMedicine;
  final bool showPendingProBanner;

  const MedicineListScreen({
    super.key,
    required this.getMedicinesUseCase,
    this.addMedicineUseCase,
    this.canAddMedicine = false,
    this.showPendingProBanner = false,
  });

  @override
  State<MedicineListScreen> createState() => _MedicineListScreenState();
}

class _MedicineListScreenState extends State<MedicineListScreen> {
  final _searchController = TextEditingController();

  List<MedicineEntity> _medicines = const [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadMedicines();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadMedicines({String query = ''}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await widget.getMedicinesUseCase(query: query);

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      if (result.failure != null) {
        _errorMessage = result.failure!.message;
      } else {
        _medicines = result.medicines ?? const [];
      }
    });
  }

  Future<void> _openAddScreen() async {
    if (!widget.canAddMedicine || widget.addMedicineUseCase == null) return;

    final created = await Navigator.of(context).push<MedicineEntity>(
      MaterialPageRoute<MedicineEntity>(
        builder: (_) => AddMedicineScreen(
          addMedicineUseCase: widget.addMedicineUseCase!,
        ),
      ),
    );

    if (created != null && mounted) {
      await _loadMedicines(query: _searchController.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catalogue Médicaments'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _loadMedicines(query: _searchController.text),
          ),
        ],
      ),
      floatingActionButton: (widget.canAddMedicine && widget.addMedicineUseCase != null)
          ? FloatingActionButton.extended(
              onPressed: _openAddScreen,
              icon: const Icon(Icons.add),
              label: const Text('Ajouter'),
            )
          : null,
      body: Column(
        children: [
          if (widget.showPendingProBanner && !widget.canAddMedicine)
            Container(
              width: double.infinity,
              color: Theme.of(context).colorScheme.secondaryContainer,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Text(
                'Votre compte PRO est en attente de validation par un administrateur pour ajouter des médicaments.',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSecondaryContainer,
                  fontSize: 13,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (value) => _loadMedicines(query: value),
              decoration: InputDecoration(
                hintText: 'Rechercher par nom ou DCI...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _loadMedicines(query: '');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(_errorMessage!, textAlign: TextAlign.center),
                              const SizedBox(height: 12),
                              FilledButton(
                                onPressed: () =>
                                    _loadMedicines(query: _searchController.text),
                                child: const Text('Réessayer'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : _medicines.isEmpty
                        ? const Center(
                            child: Text('Aucun médicament trouvé.'),
                          )
                        : RefreshIndicator(
                            onRefresh: () =>
                                _loadMedicines(query: _searchController.text),
                            child: ListView.builder(
                              itemCount: _medicines.length,
                              itemBuilder: (context, index) {
                                final med = _medicines[index];
                                return MedicineCard(
                                  medicine: med,
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) =>
                                            MedicineDetailScreen(medicine: med),
                                      ),
                                    );
                                  },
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