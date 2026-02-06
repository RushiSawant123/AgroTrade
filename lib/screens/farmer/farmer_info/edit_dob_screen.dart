import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../l10n/app_localizations.dart';



class EditDobScreen extends StatefulWidget {
  final String farmerId;
  final String dobFromDb; // yyyy-MM-dd

  const EditDobScreen({
    super.key,
    required this.farmerId,
    required this.dobFromDb,
  });

  @override
  State<EditDobScreen> createState() => _EditDobScreenState();
}

class _EditDobScreenState extends State<EditDobScreen> {
  final supabase = Supabase.instance.client;

  int? _day;
  int? _month;
  int? _year;

  final List<int> _days = List.generate(31, (i) => i + 1);
  final List<int> _months = List.generate(12, (i) => i + 1);
  late final List<int> _years;

  bool loading = true;
  bool saving = false;

  @override
  void initState() {
    super.initState();

    _years = List.generate(
      80,
      (i) => DateTime.now().year - 18 - i,
    );

    _loadDob();
  }

  void _loadDob() {
    final dob = DateTime.parse(widget.dobFromDb);

    setState(() {
      _day = dob.day;
      _month = dob.month;
      _year = dob.year;
      loading = false;
    });
  }

  Future<void> _saveDob() async {
    final t = AppLocalizations.of(context)!;

    if (_day == null || _month == null || _year == null) {
      _showSnack(t.selectCompleteDob);
      return;
    }

    final dob = DateTime(_year!, _month!, _day!);

    final age = _calculateAge(dob);
    if (age < 18 || age > 75) {
      _showSnack(t.ageRangeError);
      return;
    }

    setState(() => saving = true);

    await supabase.from('farmers').update({
      'dob': DateFormat('yyyy-MM-dd').format(dob),
      'age': age,
    }).eq('id', widget.farmerId);

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  int _calculateAge(DateTime dob) {
    final today = DateTime.now();
    int age = today.year - dob.year;
    if (today.month < dob.month ||
        (today.month == dob.month && today.day < dob.day)) {
      age--;
    }
    return age;
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(t.editDob)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: _days.contains(_day) ? _day : null,
                    decoration: InputDecoration(
                      labelText: t.day,
                      border: const OutlineInputBorder(),
                    ),
                    items: _days
                        .map((d) => DropdownMenuItem(
                              value: d,
                              child: Text(d.toString()),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => _day = v),
                  ),
                ),
                const SizedBox(width: 8),

                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: _months.contains(_month) ? _month : null,
                    decoration: InputDecoration(
                      labelText: t.month,
                      border: const OutlineInputBorder(),
                    ),
                    items: _months
                        .map((m) => DropdownMenuItem(
                              value: m,
                              child: Text(m.toString()),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => _month = v),
                  ),
                ),
                const SizedBox(width: 8),

                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: _years.contains(_year) ? _year : null,
                    decoration: InputDecoration(
                      labelText: t.year,
                      border: const OutlineInputBorder(),
                    ),
                    items: _years
                        .map((y) => DropdownMenuItem(
                              value: y,
                              child: Text(y.toString()),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => _year = v),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: saving ? null : _saveDob,
                child: saving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(t.saveDob),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
