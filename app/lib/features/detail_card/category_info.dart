import 'package:material_ui/material_ui.dart';

import '../../domain/inventory/catalog.dart';

/// Symbol je Bereich. Die Texte (Warum, Praxistipp) stehen in `S`;
/// sicherheitskritische Hinweise vor Release redaktionell prüfen.
class CategoryInfo {
  const CategoryInfo(this.icon);
  final IconData icon;
}

const categoryInfo = <Category, CategoryInfo>{
  Category.water: CategoryInfo(Icons.water_drop_outlined),
  Category.food: CategoryInfo(Icons.kitchen_outlined),
  Category.energy: CategoryInfo(Icons.flashlight_on_outlined),
  Category.info: CategoryInfo(Icons.radio_outlined),
  Category.health: CategoryInfo(Icons.medical_services_outlined),
  Category.documents: CategoryInfo(Icons.folder_outlined),
  Category.goBag: CategoryInfo(Icons.backpack_outlined),
};
