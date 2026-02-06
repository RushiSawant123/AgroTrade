import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:reorderables/reorderables.dart';

import '../../../l10n/app_localizations.dart';

class AddCropScreen extends StatefulWidget {
  const AddCropScreen({super.key});

  @override
  State<AddCropScreen> createState() => _AddCropScreenState();
}

class _AddCropScreenState extends State<AddCropScreen> {
  final supabase = Supabase.instance.client;
  final picker = ImagePicker();
  final _formKey = GlobalKey<FormState>();

  final weightCtrl = TextEditingController();
  final pricePerKgCtrl = TextEditingController();
  final totalPriceCtrl = TextEditingController();

  bool loading = false;

  /// 🔥 IMAGES (ordered, index 0 = thumbnail)
  final List<File> images = [];

  String? farmerId;
  String? farmId;

  int? wasteTypeId;
  int? sourceId;
  int? wasteItemId;

  List<Map<String, dynamic>> farms = [];
  List<Map<String, dynamic>> wasteTypes = [];
  List<Map<String, dynamic>> sources = [];
  List<Map<String, dynamic>> items = [];

  @override
  void initState() {
    super.initState();

    /// 🔁 Reversed pricing logic (SAFE)
    weightCtrl.addListener(_recalculateTotalPrice);
    pricePerKgCtrl.addListener(_recalculateTotalPrice);

    _init();
  }

  @override
  void dispose() {
    weightCtrl.dispose();
    pricePerKgCtrl.dispose();
    totalPriceCtrl.dispose();
    super.dispose();
  }

  /// 🔢 Auto calculate TOTAL PRICE
  void _recalculateTotalPrice() {
    final w = double.tryParse(weightCtrl.text);
    final p = double.tryParse(pricePerKgCtrl.text);

    if (w != null && w > 0 && p != null && p > 0) {
      totalPriceCtrl.text = (w * p).toStringAsFixed(2);
    } else {
      totalPriceCtrl.clear();
    }
  }

  /// 🔐 Init farmer
  Future<void> _init() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final farmer = await supabase
        .from('farmers')
        .select('id')
        .eq('firebase_uid', user.uid)
        .single();

    farmerId = farmer['id'];
    await _fetchFarms();
    await _fetchWasteTypes();
  }

  Future<void> _fetchFarms() async {
    final res = await supabase
        .from('farmer_addresses')
        .select('id, farm_address, is_default')
        .eq('farmer_id', farmerId!)
        .order('is_default', ascending: false);

    setState(() {
      farms = List<Map<String, dynamic>>.from(res);
      if (farms.isNotEmpty) farmId = farms.first['id'];
    });
  }

  Future<void> _fetchWasteTypes() async {
    final res = await supabase
        .from('waste_types')
        .select('waste_type_id, waste_type_name')
        .order('waste_type_name');

    setState(() => wasteTypes = List<Map<String, dynamic>>.from(res));
  }

  Future<void> _fetchSources(int typeId) async {
    final res = await supabase
        .from('waste_sources')
        .select('source_id, source_name')
        .eq('waste_type_id', typeId)
        .order('source_name');

    setState(() => sources = List<Map<String, dynamic>>.from(res));
  }

  Future<void> _fetchItems(int srcId) async {
    final res = await supabase
        .from('waste_items')
        .select('waste_id, waste_name')
        .eq('source_id', srcId)
        .eq('waste_type_id', wasteTypeId!)
        .order('waste_name');

    setState(() => items = List<Map<String, dynamic>>.from(res));
  }

  /// 📸 Pick image
  Future<void> _pickImage(ImageSource source) async {
    if (images.length >= 5) {
      _snack('Maximum 5 images allowed');
      return;
    }

    final picked = await picker.pickImage(source: source);
    if (picked == null) return;

    final compressed = await _compressImage(File(picked.path));
    setState(() => images.add(compressed));
  }

  /// 🗜 Compress image
  Future<File> _compressImage(File file) async {
    final dir = await getTemporaryDirectory();
    final target =
        p.join(dir.path, 'img_${DateTime.now().millisecondsSinceEpoch}.jpg');

    final result = await FlutterImageCompress.compressAndGetFile(
      file.path,
      target,
      quality: 70,
      minWidth: 1080,
      minHeight: 1080,
      format: CompressFormat.jpeg,
    );

    return File(result!.path);
  }

  /// ⭐ Set thumbnail
  void _setAsThumbnail(int index) {
    setState(() {
      final img = images.removeAt(index);
      images.insert(0, img);
    });
  }

  /// 🚀 Submit
  Future<void> _submit() async {
    final t = AppLocalizations.of(context)!;

    if (!_formKey.currentState!.validate()) return;

    if (images.isEmpty) {
      _snack('Please add at least one image');
      return;
    }

    setState(() => loading = true);

    try {
      final imageUrls = <String>[];

      for (final img in images) {
        final path =
            'listing_${DateTime.now().millisecondsSinceEpoch}_${p.basename(img.path)}';
        await supabase.storage.from('crop-images').upload(path, img);
        imageUrls.add(
          supabase.storage.from('crop-images').getPublicUrl(path),
        );
      }

      await supabase.from('listings').insert({
        'farmer_id': farmerId,
        'farm_id': farmId,
        'waste_type_id': wasteTypeId,
        'waste_source_id': sourceId,
        'waste_item_id': wasteItemId,
        'weight': double.parse(weightCtrl.text),
        'unit': 'kg',
        'price_per_kg': double.parse(pricePerKgCtrl.text),
        'image_urls': imageUrls,
        'created_by_farmer': true,
      });

      Navigator.pop(context, true);
    } catch (e) {
      debugPrint(e.toString());
      _snack(t.createListingFailed);
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(t.addCrop)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _farmDropdown(t),
            const SizedBox(height: 12),

            _intDropdown(
              label: t.wasteType,
              list: wasteTypes,
              idKey: 'waste_type_id',
              nameKey: 'waste_type_name',
              value: wasteTypeId,
              onChanged: (v) {
                wasteTypeId = v;
                _fetchSources(v!);
              },
            ),

            _intDropdown(
              label: t.wasteSource,
              list: sources,
              idKey: 'source_id',
              nameKey: 'source_name',
              value: sourceId,
              onChanged: (v) {
                sourceId = v;
                _fetchItems(v!);
              },
            ),

            _intDropdown(
              label: t.wasteItem,
              list: items,
              idKey: 'waste_id',
              nameKey: 'waste_name',
              value: wasteItemId,
              onChanged: (v) => setState(() => wasteItemId = v),
            ),

            const SizedBox(height: 12),

            TextFormField(
              controller: weightCtrl,
              decoration: const InputDecoration(labelText: 'Weight (kg)'),
              keyboardType: TextInputType.number,
              validator: (v) =>
                  (double.tryParse(v ?? '') ?? 0) < 50
                      ? 'Minimum quantity is 50 kg'
                      : null,
            ),

            TextFormField(
              controller: pricePerKgCtrl,
              decoration:
                  const InputDecoration(labelText: 'Price (₹ / kg)'),
              keyboardType: TextInputType.number,
              validator: (v) {
                final val = double.tryParse(v ?? '');
                if (val == null || val <= 0) {
                  return 'Enter valid price';
                }
                return null;
              },
            ),

            TextFormField(
              controller: totalPriceCtrl,
              enabled: false,
              decoration:
                  const InputDecoration(labelText: 'Total Price (₹)'),
            ),

            const SizedBox(height: 12),

            const Text(
              'Drag to reorder · Long press to set thumbnail Add MINIMUM 1 MAXIMUM 5 images',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 8),

            /// 🖼 IMAGE GRID
            ReorderableWrap(
              spacing: 8,
              runSpacing: 8,
              onReorder: (oldIndex, newIndex) {
                setState(() {
                  final img = images.removeAt(oldIndex);
                  images.insert(newIndex, img);
                });
              },
              children: List.generate(images.length, (i) {
                final isThumb = i == 0;
                return Stack(
                  key: ValueKey(images[i].path),
                  children: [
                    GestureDetector(
                      onLongPress: () => _setAsThumbnail(i),
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: isThumb ? Colors.green : Colors.grey,
                            width: isThumb ? 3 : 1,
                          ),
                        ),
                        child: Image.file(
                          images[i],
                          height: 90,
                          width: 90,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      top: 0,
                      child: GestureDetector(
                        onTap: () {
                          if (images.length == 1) {
                            _snack('At least one image is required');
                            return;
                          }
                          setState(() => images.removeAt(i));
                        },
                        child: const CircleAvatar(
                          radius: 10,
                          backgroundColor: Colors.red,
                          child: Icon(Icons.close,
                              size: 12, color: Colors.white),
                        ),
                      ),
                    ),
                    if (isThumb)
                      Positioned(
                        left: 2,
                        bottom: 2,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 4, vertical: 2),
                          color: Colors.green,
                          child: const Text(
                            'Thumbnail',
                            style: TextStyle(
                                fontSize: 10, color: Colors.white),
                          ),
                        ),
                      ),
                  ],
                );
              }),
            ),

            const SizedBox(height: 12),

            /// 📷 IMAGE PICK BUTTONS (RESTORED ✅)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.photo),
                    label: const Text('Gallery'),
                    onPressed: () => _pickImage(ImageSource.gallery),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Camera'),
                    onPressed: () => _pickImage(ImageSource.camera),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: loading ? null : _submit,
              child: loading
                  ? const CircularProgressIndicator()
                  : Text(t.createListing),
            ),
          ],
        ),
      ),
    );
  }

  Widget _farmDropdown(AppLocalizations t) {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(labelText: t.farm),
      initialValue: farmId,
      items: farms.map<DropdownMenuItem<String>>((f) {
        return DropdownMenuItem(
          value: f['id'],
          child: Text(f['farm_address']),
        );
      }).toList(),
      onChanged: (v) => setState(() => farmId = v),
    );
  }

  Widget _intDropdown({
    required String label,
    required List<Map<String, dynamic>> list,
    required String idKey,
    required String nameKey,
    required int? value,
    required void Function(int?) onChanged,
  }) {
    return DropdownButtonFormField<int>(
      decoration: InputDecoration(labelText: label),
      initialValue: list.any((e) => e[idKey] == value) ? value : null,
      items: list.map<DropdownMenuItem<int>>((e) {
        return DropdownMenuItem(
          value: e[idKey],
          child: Text(e[nameKey].toString()),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }
}
