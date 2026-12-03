import 'package:material_ui/material_ui.dart';

import '../../domain/inventory/catalog.dart';

/// Kurztexte je Bereich. Sicherheitskritische Hinweise eng an die
/// Behördenempfehlungen angelehnt; vor Release redaktionell prüfen.
class CategoryInfo {
  const CategoryInfo(this.icon, this.why, this.tip);
  final IconData icon;
  final String why;
  final String tip;
}

const categoryInfo = <Category, CategoryInfo>{
  Category.water: CategoryInfo(
    Icons.water_drop_outlined,
    'Ohne Trinkwasser hält der Mensch nur wenige Tage durch. '
        'Die Empfehlung umfasst Trinken und etwas Wasser zum Kochen.',
    'Wasser kühl und dunkel lagern und das Mindesthaltbarkeitsdatum im '
        'Blick behalten.',
  ),
  Category.food: CategoryInfo(
    Icons.kitchen_outlined,
    'Lebensmittel, die lange halten und auch kalt gegessen werden können, '
        'machen den Haushalt unabhängig.',
    'Kaufen, was ihr ohnehin esst, und im Alltag nach dem Prinzip '
        '„Was zuerst abläuft, wird zuerst gegessen“ verbrauchen.',
  ),
  Category.energy: CategoryInfo(
    Icons.flashlight_on_outlined,
    'Bei Stromausfall braucht ihr Licht und, wenn ihr kochen wollt, '
        'eine Kochstelle mit Brennstoff.',
    'Campingkocher nur im Freien oder bei guter Belüftung verwenden: '
        'Kohlenmonoxid ist geruchlos und lebensgefährlich.',
  ),
  Category.info: CategoryInfo(
    Icons.radio_outlined,
    'Ein batterie- oder kurbelbetriebenes Radio bringt Behördeninformationen, '
        'auch wenn Handynetz und Internet ausfallen.',
    'Batterien regelmäßig prüfen, zum Beispiel bei jeder Zeitumstellung.',
  ),
  Category.health: CategoryInfo(
    Icons.medical_services_outlined,
    'Hausapotheke und Hygieneartikel verhindern, dass kleine Probleme im '
        'Ernstfall groß werden.',
    'Persönlich benötigte Medikamente mit der Ärztin oder dem Arzt '
        'besprechen. Die App gibt keine Dosierungshinweise.',
  ),
  Category.documents: CategoryInfo(
    Icons.folder_outlined,
    'Wichtige Dokumente griffbereit und als Kopie zu haben, spart nach '
        'einem Notfall viel Zeit.',
    'Ausweise, Urkunden, Versicherungen und Impfpass gesammelt in einer '
        'wasserdichten Mappe aufbewahren.',
  ),
  Category.goBag: CategoryInfo(
    Icons.backpack_outlined,
    'Wenn ihr die Wohnung schnell verlassen müsst, zählt ein fertig '
        'gepackter Rucksack.',
    'Die Packliste für den Rucksack folgt in einer späteren Version.',
  ),
};
