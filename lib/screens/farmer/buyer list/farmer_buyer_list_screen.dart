import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

import '../../../l10n/app_localizations.dart';



class FarmerBuyerListScreen extends StatefulWidget {
  const FarmerBuyerListScreen({super.key});

  @override
  State<FarmerBuyerListScreen> createState() =>
      _FarmerBuyerListScreenState();
}

class _FarmerBuyerListScreenState extends State<FarmerBuyerListScreen> {
  final SupabaseClient supabase = Supabase.instance.client;

  bool loading = true;
  List<Map<String, dynamic>> requirements = [];

  @override
  void initState() {
    super.initState();
    _fetchBuyerRequirements();
  }

  Future<void> _fetchBuyerRequirements() async {
    try {
      final res = await supabase
          .from('buyer_waste_requirements')
          .select('''
            id,
            city,
            state,
            crop_name,
            waste_name,
            quantity,
            unit,
            created_at,
            buyers (
              first_name,
              last_name,
              buyer_type
            )
          ''')
          .order('created_at', ascending: false);

      requirements = List<Map<String, dynamic>>.from(res);
    } catch (e) {
      debugPrint('FETCH ERROR: $e');
      requirements = [];
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(t.buyerRequirements),
        centerTitle: true,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : requirements.isEmpty
              ? Center(child: Text(t.noBuyerRequirements))
              : RefreshIndicator(
                  onRefresh: _fetchBuyerRequirements,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: requirements.length,
                    itemBuilder: (_, i) =>
                        _buyerCard(requirements[i], t),
                  ),
                ),
    );
  }

  Widget _buyerCard(Map<String, dynamic> r, AppLocalizations t) {
    final buyer = r['buyers'];

    final String name =
        "${buyer?['first_name'] ?? ''} ${buyer?['last_name'] ?? ''}".trim();

    final String buyerType =
        buyer?['buyer_type']?.toString() ??
            t.individual;

    final String date = DateFormat('dd/MM/yyyy')
        .format(DateTime.parse(r['created_at']));

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CircleAvatar(
              radius: 28,
              child: Icon(Icons.person, size: 32),
            ),

            const SizedBox(width: 16),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name.isEmpty ? t.buyer : name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 2),
                  Text(buyerType),

                  const SizedBox(height: 2),
                  Text('${r['city']}, ${r['state']}'),

                  const SizedBox(height: 10),
                  Text(
                    '${t.requirement}: ${r['crop_name']} – ${r['waste_name']}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 4),
                  Text(
                    '${t.quantityShort}: ${r['quantity']} ${r['unit']}',
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 8),
                  Text(
                    '${t.postedOn}: $date',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
