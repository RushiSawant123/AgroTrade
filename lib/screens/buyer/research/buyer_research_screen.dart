import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fl_chart/fl_chart.dart';

class BuyerResearchScreen extends StatefulWidget {
  const BuyerResearchScreen({super.key});

  @override
  State<BuyerResearchScreen> createState() => _BuyerResearchScreenState();
}

class _BuyerResearchScreenState extends State<BuyerResearchScreen> {
  final SupabaseClient supabase = Supabase.instance.client;

  String? selectedState;
  String? selectedDistrict;
  String? selectedCategory;
  String? selectedFruit;

  List<String> states = [];
  List<String> districts = [];
  List<String> categories = [];
  List<String> fruits = [];

  Map<String, dynamic>? researchData;

  bool loadingFilters = true;
  bool loadingResult = false;

  @override
  void initState() {
    super.initState();
    _loadStates();
  }

  /* ---------------- FILTER LOADING ---------------- */

  Future<void> _loadStates() async {
    final res =
        await supabase.from('buyer_research_data').select('state_name');

    states =
        res.map<String>((e) => e['state_name'] as String).toSet().toList();

    if (states.isNotEmpty) {
      selectedState = states.first;
      await _loadDistricts();
    }

    if (!mounted) return;
    setState(() => loadingFilters = false);
  }

  Future<void> _loadDistricts() async {
    final res = await supabase
        .from('buyer_research_data')
        .select('district_name')
        .eq('state_name', selectedState!);

    districts =
        res.map<String>((e) => e['district_name'] as String).toSet().toList();

    if (districts.isNotEmpty) {
      selectedDistrict = districts.first;
      await _loadCategories();
    }
  }

  Future<void> _loadCategories() async {
    final res = await supabase
        .from('buyer_research_data')
        .select('category')
        .eq('district_name', selectedDistrict!);

    categories =
        res.map<String>((e) => e['category'] as String).toSet().toList();

    if (categories.isNotEmpty) {
      selectedCategory = categories.first;
      await _loadFruits();
    }

    setState(() {});
  }

  Future<void> _loadFruits() async {
    final res = await supabase
        .from('buyer_research_data')
        .select('fruit')
        .eq('district_name', selectedDistrict!)
        .eq('category', selectedCategory!)
        .not('fruit', 'is', null);

    fruits = res.map<String>((e) => e['fruit'] as String).toSet().toList();

    if (fruits.isNotEmpty) {
      selectedFruit = fruits.first;
    }

    setState(() {});
  }

  /* ---------------- FETCH RESEARCH ---------------- */

  Future<void> _fetchResearch() async {
    setState(() => loadingResult = true);

    researchData = await supabase
        .from('buyer_research_data')
        .select()
        .eq('state_name', selectedState!)
        .eq('district_name', selectedDistrict!)
        .eq('category', selectedCategory!)
        .eq('fruit', selectedFruit!)

        .maybeSingle();

    setState(() => loadingResult = false);
  }

  /* ---------------- UI ---------------- */

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FFF8),
      appBar: AppBar(
        title: const Text("Waste Research"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: loadingFilters
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  /// FILTERS
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: _filters(),
                  ),

                  const SizedBox(height: 20),

                  _researchButton(),

                  const SizedBox(height: 24),

                  if (loadingResult)
                    const Center(child: CircularProgressIndicator())
                  else if (researchData != null)
                    _results(),
                ],
              ),
            ),
    );
  }

  /* ---------------- RESULTS ---------------- */

  Widget _results() {
    final loss = researchData!['loss_data'];
    final total = loss['total'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _title("Key Insights"),
        const SizedBox(height: 12),

        Row(
          children: [
            _kpi("Total Production",
                "${researchData!['total_production_mt']} MT"),
            const SizedBox(width: 12),
            _kpi("Total Loss", "${total['loss_percent']}%"),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _kpi("Loss (MT)", "${total['loss_mt']}"),
            const SizedBox(width: 12),
            _kpi("Loss (₹.cr)", "₹${total['loss_inr']}"),
          ],
        ),

        const SizedBox(height: 24),
        _title("Loss Distribution"),
        const SizedBox(height: 12),
        _pieChart(loss),

        const SizedBox(height: 24),
        _title("Supply Chain Loss (MT)"),
        const SizedBox(height: 12),
        _barChart(loss),
      ],
    );
  }

  /* ---------------- CHARTS ---------------- */

  Widget _pieChart(Map<String, dynamic> loss) {
    final sections = [
      _pie("Field", loss['field']['loss_mt'], Colors.green),
      _pie("Storage", loss['storage']['loss_mt'], Colors.orange),
      _pie("Transport", loss['transport']['loss_mt'], Colors.blue),
      _pie("Wholesale", loss['wholesale']['loss_mt'], Colors.purple),
      _pie("Retail", loss['retail']['loss_mt'], Colors.red),
    ];

    return SizedBox(
      height: 260,
      child: PieChart(
        PieChartData(
          sections: sections,
          sectionsSpace: 2,
          centerSpaceRadius: 40,
        ),
      ),
    );
  }

  PieChartSectionData _pie(String title, num value, Color color) {
    return PieChartSectionData(
      value: value.toDouble(),
      title: title,
      color: color,
      radius: 70,
      titleStyle: const TextStyle(fontSize: 12, color: Colors.white),
    );
  }

  Widget _barChart(Map<String, dynamic> loss) {
    final bars = [
      _bar(0, loss['field']['loss_mt']),
      _bar(1, loss['storage']['loss_mt']),
      _bar(2, loss['transport']['loss_mt']),
      _bar(3, loss['wholesale']['loss_mt']),
      _bar(4, loss['retail']['loss_mt']),
    ];

    return SizedBox(
      height: 260,
      child: BarChart(
        BarChartData(
          barGroups: bars,
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, _) {
                  const labels = [
                    'Field',
                    'Storage',
                    'Transport',
                    'Wholesale',
                    'Retail'
                  ];
                  return Text(labels[v.toInt()],
                      style: const TextStyle(fontSize: 10));
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  BarChartGroupData _bar(int x, num value) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: value.toDouble(),
          color: Colors.green,
          width: 18,
          borderRadius: BorderRadius.circular(6),
        ),
      ],
    );
  }

  /* ---------------- UI HELPERS ---------------- */

  Widget _filters() {
    return Column(
      children: [
        _dropdown("State", selectedState, states, (v) async {
          selectedState = v;
          await _loadDistricts();
        }),
        const SizedBox(height: 12),
        _dropdown("District", selectedDistrict, districts, (v) async {
          selectedDistrict = v;
          await _loadCategories();
        }),
        const SizedBox(height: 12),
        _dropdown("Category", selectedCategory, categories,
            (v) => setState(() => selectedCategory = v)),
        const SizedBox(height: 12),
        _dropdown("Fruit", selectedFruit, fruits,
            (v) => setState(() => selectedFruit = v)),
      ],
    );
  }

  Widget _researchButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
        onPressed: _fetchResearch,
        child: const Text(
          "Research",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _dropdown(
    String label,
    String? value,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      items:
          items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: items.isEmpty ? null : onChanged,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _kpi(String title, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _title(String t) => Text(
        t,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      );
}
