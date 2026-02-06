import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TrashListingsScreen extends StatefulWidget {
  const TrashListingsScreen({super.key});

  @override
  State<TrashListingsScreen> createState() => _TrashListingsScreenState();
}

class _TrashListingsScreenState extends State<TrashListingsScreen> {
  final supabase = Supabase.instance.client;

  bool loading = true;
  String? farmerId;
  List<Map<String, dynamic>> listings = [];

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final farmer = await supabase
        .from('farmers')
        .select('id')
        .eq('firebase_uid', user.uid)
        .single();

    farmerId = farmer['id'];
    await _fetchTrash();
  }

  Future<void> _fetchTrash() async {
    final res = await supabase
        .from('listings')
        .select('''
          id,
          waste_item_name,
          weight,
          unit,
          price_per_kg,
          image_urls,
          deleted_at
        ''')
        .eq('farmer_id', farmerId!)
        .eq('status', 'disabled')
        .order('deleted_at', ascending: false);

    setState(() {
      listings = List<Map<String, dynamic>>.from(res);
      loading = false;
    });
  }

  Future<void> _restore(String id) async {
    await supabase.from('listings').update({
      'status': 'active',
      'deleted_at': null,
    }).eq('id', id);

    _fetchTrash();
  }

  Future<void> _hardDelete(String id) async {
    await supabase.from('listings').delete().eq('id', id);
    _fetchTrash();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Trash')),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : listings.isEmpty
              ? const Center(child: Text('Trash is empty'))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: listings.length,
                  itemBuilder: (_, i) {
                    final l = listings[i];
                    final images = (l['image_urls'] ?? []) as List;
                    final thumbnail =
                        images.isNotEmpty ? images.first : null;

                    return Card(
                      child: ListTile(
                        leading: thumbnail != null
                            ? Image.network(thumbnail, width: 56)
                            : const Icon(Icons.image),
                        title: Text(l['waste_item_name'] ?? '—'),
                        subtitle: Text(
                          '${l['weight']} ${l['unit']} • ₹${l['price_per_kg']}/kg',
                        ),
                        trailing: PopupMenuButton(
                          itemBuilder: (_) => [
                            const PopupMenuItem(
                              value: 'restore',
                              child: Text('Restore'),
                            ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Text(
                                'Delete permanently',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                          onSelected: (v) {
                            if (v == 'restore') _restore(l['id']);
                            if (v == 'delete') _hardDelete(l['id']);
                          },
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
