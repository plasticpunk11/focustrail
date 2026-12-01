import '../models/cozy_furniture.dart';

const List<CozyFurnitureItem> defaultCozyFurniture = <CozyFurnitureItem>[
  CozyFurnitureItem(
    id: 'wardrobe_main',
    type: CozyFurnitureType.wardrobe,
    gx: 0,
    gy: 1,
    orientation: 1,
  ),
  CozyFurnitureItem(
    id: 'desk_diary',
    type: CozyFurnitureType.deskDiary,
    gx: 3,
    gy: 0,
    orientation: 0,
  ),
  CozyFurnitureItem(
    id: 'drawer_collect',
    type: CozyFurnitureType.drawer,
    gx: 5,
    gy: 1,
    orientation: 0,
  ),
  CozyFurnitureItem(
    id: 'bed_cozy',
    type: CozyFurnitureType.bed,
    gx: 0,
    gy: 4,
    orientation: 1,
  ),
  CozyFurnitureItem(
    id: 'lamp_warm',
    type: CozyFurnitureType.lamp,
    gx: 2,
    gy: 5,
    orientation: 0,
    isActive: true,
  ),
  CozyFurnitureItem(
    id: 'plant_monstera',
    type: CozyFurnitureType.plant,
    gx: 5,
    gy: 4,
    orientation: 0,
  ),
  CozyFurnitureItem(
    id: 'rug_center',
    type: CozyFurnitureType.rug,
    gx: 3,
    gy: 3,
    orientation: 0,
  ),
];
