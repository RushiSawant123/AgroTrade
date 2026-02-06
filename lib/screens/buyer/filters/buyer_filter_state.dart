class BuyerFilterState {
  /// Waste hierarchy
  Set<int> wasteTypeIds;
  Set<int> wasteSourceIds;
  Set<int> wasteItemIds;

  /// Price
  double? minPrice;
  double? maxPrice;

  /// Quantity
  double? minQuantity;

  /// Location
  int? stateId;
  int? districtId;
  int? talukaId;

  BuyerFilterState({
    Set<int>? wasteTypeIds,
    Set<int>? wasteSourceIds,
    Set<int>? wasteItemIds,
    this.minPrice,
    this.maxPrice,
    this.minQuantity,
    this.stateId,
    this.districtId,
    this.talukaId, 
  })  : wasteTypeIds = wasteTypeIds ?? <int>{},
        wasteSourceIds = wasteSourceIds ?? <int>{},
        wasteItemIds = wasteItemIds ?? <int>{};

  // --------------------------------------------------
  // COPY (CRITICAL FOR FILTER SCREEN)
  // --------------------------------------------------
  BuyerFilterState copy() {
    return BuyerFilterState(
      wasteTypeIds: Set<int>.from(wasteTypeIds),
      wasteSourceIds: Set<int>.from(wasteSourceIds),
      wasteItemIds: Set<int>.from(wasteItemIds),
      minPrice: minPrice,
      maxPrice: maxPrice,
      minQuantity: minQuantity,
      stateId: stateId,
      districtId: districtId,
      talukaId: talukaId,
    );
  }

  // --------------------------------------------------
  // CLEAR ALL FILTERS
  // --------------------------------------------------
  void clear() {
    wasteTypeIds.clear();
    wasteSourceIds.clear();
    wasteItemIds.clear();
    minPrice = null;
    maxPrice = null;
    minQuantity = null;
    stateId = null;
    districtId = null;
    talukaId = null;
  }

  // --------------------------------------------------
  // HELPERS
  // --------------------------------------------------
  bool get isEmpty =>
      wasteTypeIds.isEmpty &&
      wasteSourceIds.isEmpty &&
      wasteItemIds.isEmpty &&
      minPrice == null &&
      maxPrice == null &&
      minQuantity == null &&
      stateId == null &&
      districtId == null &&
      talukaId == null;
}
