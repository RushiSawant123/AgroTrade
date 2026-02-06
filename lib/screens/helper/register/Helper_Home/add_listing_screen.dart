import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:reorderables/reorderables.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AddListingScreen extends StatefulWidget {
  final Map<String, dynamic> farmer;

  const AddListingScreen({super.key, required this.farmer});

  @override
  State<AddListingScreen> createState() => _AddListingScreenState();
}

class _AddListingScreenState extends State<AddListingScreen> {
  final supabase = Supabase.instance.client;
  final _formKey = GlobalKey<FormState>();

  final weightCtrl = TextEditingController();
  final priceCtrl = TextEditingController(); // price per kg
  final totalPriceCtrl = TextEditingController(); // auto calculated

  bool loading = false;
  final String unit = 'kg';

  /// Images
  List<File> imageFiles = [];
  int thumbnailIndex = 0;

  /// IDs
  String? farmId;
  int? wasteTypeId;
  int? sourceId;
  int? wasteItemId;
  String? helperId;

  /// Dropdown data
  List<Map<String, dynamic>> farms = [];
  List<Map<String, dynamic>> wasteTypes = [];
  List<Map<String, dynamic>> sources = [];
  List<Map<String, dynamic>> items = [];

  @override
  void initState() {
    super.initState();
    _loadInitial();
  }

  // ---------------- INITIAL LOAD ----------------
  Future<void> _loadInitial() async {
    await _fetchHelper();
    await _fetchFarms();
    await _fetchWasteTypes();
  }

  // ---------------- FETCH HELPER ----------------
  Future<void> _fetchHelper() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final helper = await supabase
        .from('helpers')
        .select('id')
        .eq('firebase_uid', user.uid)
        .maybeSingle();

    helperId = helper?['id'];
  }

  // ---------------- FARMS ----------------
  Future<void> _fetchFarms() async {
    final res = await supabase
        .from('farmer_addresses')
        .select('id, farm_address, is_default')
        .eq('farmer_id', widget.farmer['id'])
        .order('is_default', ascending: false);

    farms = List<Map<String, dynamic>>.from(res);
    if (farms.isNotEmpty) farmId = farms.first['id'];
    setState(() {});
  }

  // ---------------- WASTE TYPES ----------------
  Future<void> _fetchWasteTypes() async {
    final res = await supabase
        .from('waste_types')
        .select('waste_type_id, waste_type_name')
        .order('waste_type_name');

    wasteTypes = List<Map<String, dynamic>>.from(res);
    setState(() {});
  }

  // ---------------- SOURCES ----------------
  Future<void> _fetchSources(int typeId) async {
    final res = await supabase
        .from('waste_sources')
        .select('source_id, source_name')
        .eq('waste_type_id', typeId)
        .order('source_name');

    sources = List<Map<String, dynamic>>.from(res);
    sourceId = null;
    wasteItemId = null;
    items.clear();
    setState(() {});
  }

  // ---------------- ITEMS ----------------
  Future<void> _fetchItems(int srcId) async {
    final res = await supabase
        .from('waste_items')
        .select('waste_id, waste_name')
        .eq('source_id', srcId)
        .eq('waste_type_id', wasteTypeId!)
        .order('waste_name');

    items = List<Map<String, dynamic>>.from(res);
    wasteItemId = null;
    setState(() {});
  }

  // ---------------- PRICE CALC ----------------
  void _recalculateTotalPrice() {
    final weight = double.tryParse(weightCtrl.text);
    final pricePerKg = double.tryParse(priceCtrl.text);

    if (weight != null && weight > 0 && pricePerKg != null) {
      totalPriceCtrl.text =
          (weight * pricePerKg).toStringAsFixed(2);
    } else {
      totalPriceCtrl.clear();
    }
  }

  // ---------------- IMAGE PICK ----------------
  Future<void> _pickImage() async {
    if (imageFiles.length >= 5) {
      _snack('Maximum 5 images allowed');
      return;
    }

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo),
              title: const Text('Gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source == null) return;

    final picked = await ImagePicker().pickImage(source: source);
    if (picked == null) return;

    final compressed = await _compressImage(File(picked.path));
    setState(() => imageFiles.add(compressed));
  }

  // ---------------- IMAGE COMPRESS ----------------
  Future<File> _compressImage(File file) async {
    final dir = await getTemporaryDirectory();
    final targetPath =
        '${dir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';

    final XFile? xfile = await FlutterImageCompress.compressAndGetFile(
      file.path,
      targetPath,
      quality: 75,
      format: CompressFormat.jpeg,
    );

    return xfile != null ? File(xfile.path) : file;
  }

  // ---------------- SUBMIT ----------------
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (farmId == null ||
        wasteTypeId == null ||
        sourceId == null ||
        wasteItemId == null ||
        imageFiles.isEmpty) {
      _snack('Please complete all fields and add images');
      return;
    }

    setState(() => loading = true);

    try {
      final orderedImages = [
        imageFiles[thumbnailIndex],
        ...imageFiles.where((e) => e != imageFiles[thumbnailIndex]),
      ];

      final List<String> imageUrls = [];

      for (int i = 0; i < orderedImages.length; i++) {
        final path =
            'listing_${DateTime.now().millisecondsSinceEpoch}_$i.jpg';

        await supabase.storage
            .from('crop-images')
            .upload(path, orderedImages[i]);

        imageUrls.add(
          supabase.storage.from('crop-images').getPublicUrl(path),
        );
      }

      await supabase.from('listings').insert({
        'farmer_id': widget.farmer['id'],
        'farm_id': farmId,
        'waste_type_id': wasteTypeId,
        'waste_source_id': sourceId,
        'waste_item_id': wasteItemId,
        'weight': double.parse(weightCtrl.text),
        'unit': unit,
        'price_per_kg': double.parse(priceCtrl.text),
        'image_urls': imageUrls,
        'created_by_helper': helperId,
        'status': 'active',
      });

      Navigator.pop(context, true);
    } catch (e) {
      _snack('Create listing failed');
    } finally {
      setState(() => loading = false);
    }
  }

  // ---------------- IMAGE GRID ----------------
  Widget _imageGrid() {
    return ReorderableWrap(
      spacing: 8,
      runSpacing: 8,
      onReorder: (oldIndex, newIndex) {
        setState(() {
          final file = imageFiles.removeAt(oldIndex);
          imageFiles.insert(newIndex, file);

          if (thumbnailIndex == oldIndex) {
            thumbnailIndex = newIndex;
          } else if (thumbnailIndex > oldIndex &&
              thumbnailIndex <= newIndex) {
            thumbnailIndex--;
          } else if (thumbnailIndex < oldIndex &&
              thumbnailIndex >= newIndex) {
            thumbnailIndex++;
          }
        });
      },
      children: List.generate(imageFiles.length, (i) {
        return Stack(
          key: ValueKey(imageFiles[i].path),
          children: [
            GestureDetector(
              onTap: () => setState(() => thumbnailIndex = i),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: thumbnailIndex == i
                        ? Colors.green
                        : Colors.grey,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image.file(
                    imageFiles[i],
                    width: 110,
                    height: 110,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            if (thumbnailIndex == i)
              Positioned(
                top: 4,
                left: 4,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'THUMB',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            Positioned(
              top: 4,
              right: 4,
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    imageFiles.removeAt(i);
                    if (thumbnailIndex == i) {
                      thumbnailIndex = 0;
                    } else if (thumbnailIndex > i) {
                      thumbnailIndex--;
                    }
                  });
                },
                child: const CircleAvatar(
                  radius: 10,
                  backgroundColor: Colors.black54,
                  child: Icon(Icons.close, size: 14, color: Colors.white),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Listing')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _farmDropdown(),
            const SizedBox(height: 12),
            _intDropdown(
              label: 'Waste Type',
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
              label: 'Waste Source',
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
              label: 'Waste Item',
              list: items,
              idKey: 'waste_id',
              nameKey: 'waste_name',
              value: wasteItemId,
              onChanged: (v) => setState(() => wasteItemId = v),
            ),
            TextFormField(
              controller: weightCtrl,
              decoration: const InputDecoration(labelText: 'Weight (kg)'),
              keyboardType: TextInputType.number,
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              onChanged: (_) => _recalculateTotalPrice(),
            ),
            TextFormField(
              controller: priceCtrl,
              decoration: const InputDecoration(labelText: 'Price per kg'),
              keyboardType: TextInputType.number,
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              onChanged: (_) => _recalculateTotalPrice(),
            ),
            TextFormField(
              controller: totalPriceCtrl,
              enabled: false,
              decoration: const InputDecoration(labelText: 'Total Price'),
            ),
            const SizedBox(height: 12),
            if (imageFiles.isNotEmpty) _imageGrid(),
            TextButton.icon(
              icon: const Icon(Icons.add_a_photo),
              label: const Text('Add Image'),
              onPressed: _pickImage,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: loading ? null : _submit,
              child: loading
                  ? const CircularProgressIndicator()
                  : const Text('Create Listing'),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- HELPERS ----------------
  Widget _farmDropdown() {
    return DropdownButtonFormField<String>(
      decoration: const InputDecoration(labelText: 'Farm'),
      initialValue: farmId,
      items: farms.map((f) {
        return DropdownMenuItem<String>(
          value: f['id'],
          child: Text(f['farm_address'] ?? 'Farm'),
        );
      }).toList(),
      onChanged: (v) => setState(() => farmId = v),
      validator: (v) => v == null ? 'Required' : null,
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
      initialValue: value,
      items: list
          .map(
            (e) => DropdownMenuItem<int>(
              value: e[idKey],
              child: Text(e[nameKey].toString()),
            ),
          )
          .toList(),
      onChanged: onChanged,
      validator: (v) => v == null ? 'Required' : null,
    );
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }
}
