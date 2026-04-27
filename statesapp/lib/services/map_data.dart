import 'package:flutter/material.dart';
import '../models/game_models.dart';

class MapData {
  static const String assetPath = 'assets/maps/island_map.svg';
  static const Size viewBoxSize = Size(1000, 1000);

  static const List<TerritorySeed> seeds = [
    TerritorySeed(id: 0, keyName: 'north_port', name: 'North Port', center: Offset(185, 155), owner: Owner.player1, soldiers: 34, productionPerSecond: 1.8),
    TerritorySeed(id: 1, keyName: 'baywatch', name: 'Baywatch', center: Offset(390, 150), owner: Owner.player1, soldiers: 24, productionPerSecond: 1.5),
    TerritorySeed(id: 2, keyName: 'crown_ridge', name: 'Crown Ridge', center: Offset(575, 165), owner: Owner.neutral, soldiers: 15, productionPerSecond: 1.2),
    TerritorySeed(id: 3, keyName: 'east_cliffs', name: 'East Cliffs', center: Offset(810, 250), owner: Owner.neutral, soldiers: 14, productionPerSecond: 1.1),
    TerritorySeed(id: 4, keyName: 'harbor_town', name: 'Harbor Town', center: Offset(170, 290), owner: Owner.neutral, soldiers: 12, productionPerSecond: 1.0),
    TerritorySeed(id: 5, keyName: 'green_hills', name: 'Green Hills', center: Offset(335, 305), owner: Owner.player1, soldiers: 22, productionPerSecond: 1.7),
    TerritorySeed(id: 6, keyName: 'kingsplain', name: 'Kingsplain', center: Offset(515, 320), owner: Owner.neutral, soldiers: 18, productionPerSecond: 1.4),
    TerritorySeed(id: 7, keyName: 'west_reach', name: 'West Reach', center: Offset(95, 430), owner: Owner.neutral, soldiers: 10, productionPerSecond: 0.9),
    TerritorySeed(id: 8, keyName: 'lowlands', name: 'Lowlands', center: Offset(225, 500), owner: Owner.neutral, soldiers: 16, productionPerSecond: 1.3),
    TerritorySeed(id: 9, keyName: 'central_fort', name: 'Central Fort', center: Offset(405, 485), owner: Owner.neutral, soldiers: 20, productionPerSecond: 1.6),
    TerritorySeed(id: 10, keyName: 'fjord_end', name: 'Fjord End', center: Offset(690, 450), owner: Owner.neutral, soldiers: 12, productionPerSecond: 1.0),
    TerritorySeed(id: 11, keyName: 'south_port', name: 'South Port', center: Offset(105, 635), owner: Owner.neutral, soldiers: 11, productionPerSecond: 0.9),
    TerritorySeed(id: 12, keyName: 'farmlands', name: 'Farmlands', center: Offset(285, 645), owner: Owner.player2, soldiers: 26, productionPerSecond: 1.8),
    TerritorySeed(id: 13, keyName: 'iron_cape', name: 'Iron Cape', center: Offset(525, 665), owner: Owner.player2, soldiers: 30, productionPerSecond: 2.0),
    TerritorySeed(id: 14, keyName: 'south_cliffs', name: 'South Cliffs', center: Offset(715, 715), owner: Owner.neutral, soldiers: 13, productionPerSecond: 1.1),
  ];
}