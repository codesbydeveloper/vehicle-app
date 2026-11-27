import '../../../shared/data/dummy_data.dart';
import '../../../shared/models/equipment_category.dart';

class AnalysisFilterCatalog {
  AnalysisFilterCatalog._();

  static const subCategoriesByCategory = <String, List<String>>{
    'b_veh': DummyData.vehicleOptions,
    'ee_mech': ['ACSFP', 'WE', 'OP WKS'],
    'tcm': ['ACSFP', 'WE'],
    'opto': ['ACSFP', 'WE', 'SECTOR'],
    'nsc': ['ACSFP', 'WE', 'OP WKS'],
    'small_arms': [
      'INSAS Rif/LMG',
      'AK',
      'SIG SAUR',
      'PISTOL',
      'RL',
      'AGL/AGS',
    ],
    'gun': ['105mm IFG', '105mm LFG', '120mm MORTAR'], 
  };

  static List<EquipmentCategory> get categories => EquipmentCategories.all;

  static List<String> subCategoriesFor(String categoryId) {
    return subCategoriesByCategory[categoryId] ?? const [];
  }

  static String defaultSubCategory(String categoryId) {
    final items = subCategoriesFor(categoryId);
    return items.isNotEmpty ? items.first : '';
  }
}
