class FarmModel {
  final String id;
  final String farmAddress;

  FarmModel({
    required this.id,
    required this.farmAddress,
  });

  factory FarmModel.fromMap(Map<String, dynamic> map) {
    return FarmModel(
      id: map['id'] as String,
      farmAddress: map['farm_address'] as String,
    );
  }
}
