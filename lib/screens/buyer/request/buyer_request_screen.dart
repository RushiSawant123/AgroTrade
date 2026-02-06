import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;

import 'buyer_add_request_screen.dart';
import 'buyer_edit_request_screen.dart';

class BuyerRequestScreen extends StatefulWidget {
  const BuyerRequestScreen({super.key});

  @override
  State<BuyerRequestScreen> createState() => _BuyerRequestScreenState();
}

class _BuyerRequestScreenState extends State<BuyerRequestScreen> {
  final supabase = Supabase.instance.client;

  bool loading = true;
  List<Map<String, dynamic>> requests = [];

  Timer? _timeUpdateTimer;

  @override
  void initState() {
    super.initState();
    _fetchRequests();

    // 🔄 Refresh "time ago" labels every minute
    _timeUpdateTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) {
        if (mounted) {
          setState(() {}); // UI refresh only
        }
      },
    );
  }

  @override
  void dispose() {
    _timeUpdateTimer?.cancel();
    super.dispose();
  }

  // ---------------- FETCH REQUESTS ----------------
  Future<void> _fetchRequests() async {
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;

      final buyer = await supabase
          .from('buyers')
          .select('id')
          .eq('firebase_uid', uid)
          .single();

      final res = await supabase
          .from('buyer_waste_requirements')
          .select()
          .eq('buyer_id', buyer['id'])
          .order('created_at', ascending: false);

      requests = List<Map<String, dynamic>>.from(res);
    } catch (_) {
      requests = [];
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  // ---------------- DELETE ----------------
  Future<void> _confirmDelete(String id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Request"),
        content: const Text("Are you sure you want to delete this request?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (ok != true) return;

    await supabase
        .from('buyer_waste_requirements')
        .delete()
        .eq('id', id);

    setState(() => loading = true);
    _fetchRequests();
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Requests"),
        centerTitle: true,
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final added = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const BuyerAddRequestScreen()),
          );

          if (added == true) {
            setState(() => loading = true);
            _fetchRequests();
          }
        },
        child: const Icon(Icons.add),
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : requests.isEmpty
              ? const Center(child: Text("No requests yet"))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: requests.length,
                  itemBuilder: (_, i) => _requestCard(requests[i]),
                ),
    );
  }

  // ---------------- CARD ----------------
  Widget _requestCard(Map<String, dynamic> r) {
    final createdAt = DateTime.parse(r['created_at']);
    final formattedDate = DateFormat('dd MMM yyyy').format(createdAt);
    final timeAgo = timeago.format(createdAt);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // TITLE + ACTIONS
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    "${r['crop_name']} – ${r['waste_name']}",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                Column(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () async {
                        final updated = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                BuyerEditRequestScreen(request: r),
                          ),
                        );

                        if (updated == true) {
                          setState(() => loading = true);
                          _fetchRequests();
                        }
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _confirmDelete(r['id']),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 6),

            Text(
              "Qty: ${r['quantity']} ${r['unit']}",
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),

            Text(
              "${r['city']}, ${r['state']}",
              style: const TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 8),

            // DATE + TIME AGO
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Date: $formattedDate",
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                Text(
                  timeAgo,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.green,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
