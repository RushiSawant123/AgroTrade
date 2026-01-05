import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class AddCropScreen extends StatefulWidget {
  const AddCropScreen({super.key});

  @override
  State<AddCropScreen> createState() => _AddCropScreenState();
}

class _AddCropScreenState extends State<AddCropScreen> {
  final _formKey = GlobalKey<FormState>();

  File? _imageFile;

  // Dummy farms (will come from AWS later)
  final List<String> farms = [
    "Farm – Wagholi, Haveli",
    "Farm – Katraj, Pune",
    "➕ Add new farm",
  ];
  String? selectedFarm;

  final List<String> wasteTypes = [
    "Rice husk",
    "Wheat straw",
    "Corn stalks",
    "Sugarcane bagasse",
    "Leaves",
  ];
  String? selectedWaste;

  final List<String> weightUnits = ["kg", "ton"];
  String? selectedUnit;

  final TextEditingController weightController = TextEditingController();
  final TextEditingController priceController = TextEditingController();

  final ImagePicker _picker = ImagePicker();

  // ---------------- IMAGE PICK ----------------
  Future<void> _pickFromGallery() async {
    final XFile? picked =
        await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _imageFile = File(picked.path));
    }
  }

  Future<void> _pickFromCamera() async {
    final XFile? picked =
        await _picker.pickImage(source: ImageSource.camera);
    if (picked != null) {
      setState(() => _imageFile = File(picked.path));
    }
  }

  bool get isFormValid {
    return _imageFile != null &&
        selectedFarm != null &&
        selectedWaste != null &&
        selectedUnit != null &&
        weightController.text.isNotEmpty &&
        priceController.text.isNotEmpty;
  }

  // ---------------- SUBMIT ----------------
  void _submitListing() {
    if (!_formKey.currentState!.validate() || !isFormValid) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Listing submitted (UI only)")),
    );

    // Later:
    // 1. Upload image to S3
    // 2. Save listing to AWS
    // 3. Navigate to My Crops
  }

  @override
  void dispose() {
    weightController.dispose();
    priceController.dispose();
    super.dispose();
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Waste"),
        centerTitle: true,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Icon(Icons.account_circle, size: 28),
          ),
        ],
      ),

      // 🔽 Bottom fixed button
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          height: 50,
          child: ElevatedButton(
            onPressed: isFormValid ? _submitListing : null,
            child: const Text("Submit Listing"),
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // IMAGE PICKER
              GestureDetector(
                onTap: _pickFromGallery,
                child: Container(
                  height: 180,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: _imageFile == null
                      ? const Center(
                          child: Text("Tap to select image from gallery"),
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            _imageFile!,
                            fit: BoxFit.cover,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 8),
              const Center(child: Text("OR")),
              const SizedBox(height: 8),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _pickFromCamera,
                  icon: const Icon(Icons.camera_alt),
                  label: const Text("Take Photo"),
                ),
              ),

              const SizedBox(height: 20),

              // SELECT FARM
              DropdownButtonFormField<String>(
                value: selectedFarm,
                decoration: const InputDecoration(
                  labelText: "Select Farm",
                  border: OutlineInputBorder(),
                ),
                items: farms
                    .map(
                      (farm) => DropdownMenuItem(
                        value: farm,
                        child: Text(farm),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value == "➕ Add new farm") {
                    // Later: navigate to Farm Address screen
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Add Farm clicked")),
                    );
                  } else {
                    setState(() => selectedFarm = value);
                  }
                },
                validator: (value) =>
                    value == null ? "Select a farm" : null,
              ),

              const SizedBox(height: 16),

              // WASTE TYPE
              DropdownButtonFormField<String>(
                value: selectedWaste,
                decoration: const InputDecoration(
                  labelText: "Waste Type",
                  border: OutlineInputBorder(),
                ),
                items: wasteTypes
                    .map(
                      (waste) => DropdownMenuItem(
                        value: waste,
                        child: Text(waste),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => selectedWaste = value),
                validator: (value) =>
                    value == null ? "Select waste type" : null,
              ),

              const SizedBox(height: 16),

              // WEIGHT + UNIT
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: weightController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Weight",
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value == null || value.isEmpty
                              ? "Enter weight"
                              : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 100,
                    child: DropdownButtonFormField<String>(
                      value: selectedUnit,
                      decoration: const InputDecoration(
                        labelText: "Unit",
                        border: OutlineInputBorder(),
                      ),
                      items: weightUnits
                          .map(
                            (unit) => DropdownMenuItem(
                              value: unit,
                              child: Text(unit),
                            ),
                          )
                          .toList(),
                      onChanged: (value) =>
                          setState(() => selectedUnit = value),
                      validator: (value) =>
                          value == null ? "Unit" : null,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // PRICE
              TextFormField(
                controller: priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Price (₹)",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.isEmpty
                        ? "Enter price"
                        : null,
              ),

              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }
}
