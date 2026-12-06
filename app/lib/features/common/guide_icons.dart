import 'package:material_ui/material_ui.dart';

/// Symbole für Ratgeber-Inhalte. Die Inhalte nennen nur einen Namen, damit
/// die Domäne frei von Flutter bleibt; ein Test prüft, dass jeder Name hier
/// steht.
const guideIcons = <String, IconData>{
  // Draußen
  'outdoor_grill': Icons.outdoor_grill_outlined,
  'forest': Icons.forest_outlined,
  'electrical_services': Icons.electrical_services_outlined,
  'water': Icons.water_outlined,
  'fire_extinguisher': Icons.fire_extinguisher_outlined,
  'local_fire_department': Icons.local_fire_department_outlined,
  // Auto
  'local_gas_station': Icons.local_gas_station_outlined,
  'oil_barrel': Icons.oil_barrel_outlined,
  'radio': Icons.radio_outlined,
  'charging_station': Icons.charging_station_outlined,
  'cable': Icons.cable_outlined,
  'battery_charging_full': Icons.battery_charging_full_outlined,
  'warning_amber': Icons.warning_amber_outlined,
  'luggage': Icons.luggage_outlined,
  'link': Icons.link,
  'directions_car': Icons.directions_car_outlined,
  // Wald
  'handyman': Icons.handyman_outlined,
  'roofing': Icons.roofing_outlined,
  'camping': Icons.holiday_village_outlined,
  'bed': Icons.bed_outlined,
  'explore': Icons.explore_outlined,
  'gpp_maybe': Icons.gpp_maybe_outlined,
  // Küche
  'shelves': Icons.shelves,
  'bakery_dining': Icons.bakery_dining_outlined,
  'propane': Icons.propane_outlined,
  'menu_book': Icons.menu_book_outlined,
  // Hausapotheke
  'healing': Icons.healing_outlined,
  'medical_services': Icons.medical_services_outlined,
  'change_history': Icons.change_history_outlined,
  'crop_square': Icons.crop_square_outlined,
  'back_hand': Icons.back_hand_outlined,
  'content_cut': Icons.content_cut_outlined,
  'thermostat': Icons.thermostat_outlined,
  'sanitizer': Icons.sanitizer_outlined,
  'ac_unit': Icons.ac_unit_outlined,
  'medication': Icons.medication_outlined,
  'water_drop': Icons.water_drop_outlined,
  'vaccines': Icons.vaccines_outlined,
  'description': Icons.description_outlined,
  'military_tech': Icons.military_tech_outlined,
  'power_off': Icons.power_off_outlined,
};

IconData guideIcon(String name) => guideIcons[name] ?? Icons.info_outline;
