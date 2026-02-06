import 'package:flutter/material.dart';

import 'buyer_filter_state.dart';
import 'buyer_filter_service.dart';

class BuyerFilterScreen extends StatefulWidget {
  final BuyerFilterState initialState;

  const BuyerFilterScreen({
    super.key,
    required this.initialState,
  });

  @override
  State<BuyerFilterScreen> createState() => _BuyerFilterScreenState();
}

class _BuyerFilterScreenState extends State<BuyerFilterScreen> {
  final BuyerFilterService _service = BuyerFilterService();

  late BuyerFilterState filters;
  int selectedCategoryIndex = 0;

  final List<String> categories = [
    
    'Price',
    'Quantity',
    'Location',
  ];

  @override
  void initState() {
    super.initState();
    filters = widget.initialState.copy();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Filters'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Row(
        children: [
          _leftPanel(),
          Expanded(child: _rightPanel()),
        ],
      ),
      bottomNavigationBar: _bottomBar(),
    );
  }

  Widget _leftPanel() {
    return Container(
      width: 130,
      color: Colors.grey.shade100,
      child: ListView.builder(
        itemCount: categories.length,
        itemBuilder: (_, index) {
          final selected = selectedCategoryIndex == index;
          return InkWell(
            onTap: () => setState(() => selectedCategoryIndex = index),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              color: selected ? Colors.white : Colors.transparent,
              child: Text(
                categories[index],
                style: TextStyle(
                  fontWeight:
                      selected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _rightPanel() {
    switch (selectedCategoryIndex) {
      case 0:
        return _priceFilter();
      case 1:
        return _quantityFilter();
      case 2:
        return _locationFilter();

      default:
      return const SizedBox(); // 👈 REQUIRED
    }
  }

  // ---------------- WASTE TYPES ----------------



  // ---------------- WASTE SOURCES ----------------



  // ---------------- WASTE ITEMS ----------------


  // ---------------- PRICE ----------------

  Widget _priceFilter() {
    final ranges = [
      {'label': 'Below ₹5/kg', 'min': 0.0, 'max': 5.0},
      {'label': '₹5 – ₹10/kg', 'min': 5.0, 'max': 10.0},
      {'label': '₹10 – ₹20/kg', 'min': 10.0, 'max': 20.0},
      {'label': 'Above ₹20/kg', 'min': 20.0, 'max': null},
    ];

    return ListView(
      children: ranges.map((r) {
        final selected =
            filters.minPrice == r['min'] &&
            filters.maxPrice == r['max'];

        return CheckboxListTile(
          value: selected,
          title: Text(r['label'] as String),
          onChanged: (_) {
            setState(() {
              filters.minPrice = r['min'] as double?;
              filters.maxPrice = r['max'] as double?;
            });
          },
        );
      }).toList(),
    );
  }

  // ---------------- QUANTITY ----------------

  Widget _quantityFilter() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Minimum Quantity (kg)',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        Slider(
          min: 0,
          max: 1000,
          divisions: 20,
          value: filters.minQuantity ?? 0,
          label: '${filters.minQuantity ?? 0} kg',
          onChanged: (v) =>
              setState(() => filters.minQuantity = v),
        ),
      ],
    );
  }

  // ---------------- LOCATION ----------------

  Widget _locationFilter() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _dropdown(
          label: 'State',
          future: _service.getStates(),
          valueKey: 'state_id',
          labelKey: 'state_name',
          selected: filters.stateId,
          onChanged: (v) {
            setState(() {
              filters.stateId = v;
              filters.districtId = null;
              filters.talukaId = null;
            });
          },
        ),
      ],
    );
  }

  // ---------------- CHECKBOX LIST ----------------

  Widget _checkboxList({
    required List<Map<String, dynamic>> data,
    required String idKey,
    required String labelKey,
    required Set<int> selected,
    VoidCallback? onChanged,
  }) {
    return ListView(
      children: data.map((e) {
        final int id = e[idKey] as int;
        return CheckboxListTile(
          value: selected.contains(id),
          title: Text(e[labelKey]),
          onChanged: (_) {
            setState(() {
              selected.contains(id)
                  ? selected.remove(id)
                  : selected.add(id);
              onChanged?.call();
            });
          },
        );
      }).toList(),
    );
  }

  Widget _dropdown({
    required String label,
    required Future<List<Map<String, dynamic>>> future,
    required String valueKey,
    required String labelKey,
    required int? selected,
    required Function(int?) onChanged,
  }) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: future,
      builder: (_, snapshot) {
        if (!snapshot.hasData) return const SizedBox();

        return DropdownButtonFormField<int>(
          initialValue: selected,
          decoration: InputDecoration(labelText: label),
          items: snapshot.data!
              .map(
                (e) => DropdownMenuItem<int>(
                  value: e[valueKey] as int,
                  child: Text(e[labelKey]),
                ),
              )
              .toList(),
          onChanged: onChanged,
        );
      },
    );
  }

  // ---------------- BOTTOM BAR ----------------

  Widget _bottomBar() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => setState(() => filters.clear()),
              child: const Text('Clear'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context, filters),
              child: const Text('Apply'),
            ),
          ),
        ],
      ),
    );
  }
}
