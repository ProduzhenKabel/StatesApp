import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:path_drawing/path_drawing.dart';
import 'package:xml/xml.dart';
import '../models/game_models.dart';
import 'map_data.dart';

class LoadedMap {
  final List<Territory> territories;
  final Size viewBoxSize;

  LoadedMap({required this.territories, required this.viewBoxSize});
}

class SvgMapLoader {
  static Future<LoadedMap> load() async {
    final svg = await rootBundle.loadString(MapData.assetPath);
    final document = XmlDocument.parse(svg);
    final seeds = <String, TerritorySeed>{for (final seed in MapData.seeds) seed.keyName: seed};
    final territories = <Territory>[];

    for (final node in document.findAllElements('path')) {
      final id = node.getAttribute('id');
      final d = node.getAttribute('d');
      if (id == null || d == null) continue;
      final seed = seeds[id];
      if (seed == null) continue;
      territories.add(
        Territory(
          id: seed.id,
          keyName: seed.keyName,
          name: seed.name,
          center: seed.center,
          regionPath: parseSvgPathData(d),
          owner: seed.owner,
          soldiers: seed.soldiers,
          productionPerSecond: seed.productionPerSecond,
        ),
      );
    }

    territories.sort((a, b) => a.id.compareTo(b.id));
    return LoadedMap(territories: territories, viewBoxSize: MapData.viewBoxSize);
  }
}