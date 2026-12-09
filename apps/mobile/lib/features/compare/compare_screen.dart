import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/models/laptop_model.dart';
import '../../shared/providers/store_provider.dart';

class CompareScreen extends ConsumerWidget {
  const CompareScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ids = ref.watch(storeProvider).compareIds;
    final selected = kInitialLaptops.where((l) => ids.contains(l.id)).toList();

    if (selected.isEmpty) {
      return const Center(child: Text('Tap "+ Compare" on laptops to compare specs side-by-side.'));
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(16),
      child: DataTable(
        columns: [
          const DataColumn(label: Text('Spec')),
          ...selected.map((l) => DataColumn(label: Text('${l.brand} ${l.model}'))),
        ],
        rows: [
          DataRow(cells: [
            const DataCell(Text('Price')),
            ...selected.map((l) => DataCell(Text('\$${l.variants.first.price.toStringAsFixed(0)}'))),
          ]),
          DataRow(cells: [
            const DataCell(Text('CPU')),
            ...selected.map((l) => DataCell(Text(l.variants.first.cpu))),
          ]),
          DataRow(cells: [
            const DataCell(Text('GPU')),
            ...selected.map((l) => DataCell(Text(l.variants.first.gpu))),
          ]),
          DataRow(cells: [
            const DataCell(Text('RAM / SSD')),
            ...selected.map((l) => DataCell(Text('${l.variants.first.ramGb}GB / ${l.variants.first.storageGb}GB'))),
          ]),
          DataRow(cells: [
            const DataCell(Text('Display')),
            ...selected.map((l) => DataCell(Text('${l.variants.first.displayIn}" ${l.variants.first.displayHz}Hz ${l.variants.first.panelType}'))),
          ]),
          DataRow(cells: [
            const DataCell(Text('Weight')),
            ...selected.map((l) => DataCell(Text('${l.variants.first.weightKg} kg'))),
          ]),
        ],
      ),
    );
  }
}
