class EquipmentCategory {
  const EquipmentCategory({
    required this.id,
    required this.label,
    required this.count,
  });

  final String id;
  final String label;
  final int count;
}

class EquipmentCategories {
  static const List<EquipmentCategory> all = [
    EquipmentCategory(id: 'b_veh', label: 'B Veh', count: 16),
    EquipmentCategory(id: 'ee_mech', label: 'EE Mech', count: 14),
    EquipmentCategory(id: 'tcm', label: 'TCM', count: 8),
    EquipmentCategory(id: 'opto', label: 'Opto', count: 14),
    EquipmentCategory(id: 'nsc', label: 'NSC', count: 10),
    EquipmentCategory(id: 'small_arms', label: 'Small Arms', count: 12),
    EquipmentCategory(id: 'gun', label: 'Gun', count: 6),
  ];
}
