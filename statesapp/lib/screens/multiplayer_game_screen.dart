import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/game_models.dart';
import '../services/game_room_service.dart';
import '../services/map_data.dart';
import '../services/svg_map_loader.dart';

class MultiplayerGameScreen extends StatefulWidget {
  final String roomId;
  final String playerId;
  final String playerRole;

  const MultiplayerGameScreen({
    super.key,
    required this.roomId,
    required this.playerId,
    required this.playerRole,
  });

  @override
  State<MultiplayerGameScreen> createState() => _MultiplayerGameScreenState();
}

class _MultiplayerGameScreenState extends State<MultiplayerGameScreen> {
  final roomService = GameRoomService();
  List<Territory> territories = [];
  StreamSubscription<GameRoomState?>? roomSub;
  Timer? productionTimer;
  bool mapLoaded = false;
  String statusText = 'Loading multiplayer room...';
  String currentTurn = 'player1';
  String roomStatus = 'waiting';
  int? selectedTerritoryId;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final loaded = await SvgMapLoader.load();
    territories = loaded.territories;
    mapLoaded = true;
    _watchRoom();
    if (widget.playerRole == 'player1') {
      productionTimer = Timer.periodic(const Duration(seconds: 4), (_) {
        roomService.tickProduction(widget.roomId);
      });
    }
    setState(() {});
  }

  void _watchRoom() {
    roomSub = roomService.watchRoom(widget.roomId).listen((room) {
      if (room == null) return;
      currentTurn = room.currentTurn;
      roomStatus = room.status;
      for (final territory in territories) {
        final data = room.territories[territory.keyName];
        if (data is Map) {
          territory.owner = ownerFromString(data['owner'] as String? ?? 'neutral');
          territory.soldiers = (data['soldiers'] as num?)?.toDouble() ?? territory.soldiers;
          territory.productionPerSecond = (data['productionPerSecond'] as num?)?.toDouble() ?? territory.productionPerSecond;
        }
      }
      setState(() {
        statusText = room.status == 'waiting'
            ? 'Room ${widget.roomId} waiting for player 2'
            : 'Room ${widget.roomId} • Turn: $currentTurn • You are ${widget.playerRole}';
      });
    });
  }

  @override
  void dispose() {
    roomSub?.cancel();
    productionTimer?.cancel();
    super.dispose();
  }

  Territory _territoryById(int id) => territories.firstWhere((t) => t.id == id);

  void _onTerritoryTap(Territory tapped) async {
    if (roomStatus != 'active') return;
    if (currentTurn != widget.playerRole) {
      setState(() {
        statusText = 'Wait for your turn';
      });
      return;
    }

    if (selectedTerritoryId == null) {
      final owner = tapped.owner == Owner.player1 ? 'player1' : tapped.owner == Owner.player2 ? 'player2' : 'neutral';
      if (owner == widget.playerRole) {
        setState(() {
          selectedTerritoryId = tapped.id;
          statusText = 'Selected ${tapped.name}. Tap target territory.';
        });
      }
      return;
    }

    final from = _territoryById(selectedTerritoryId!);
    if (from.id == tapped.id) {
      setState(() {
        selectedTerritoryId = null;
        statusText = 'Selection cleared';
      });
      return;
    }

    await roomService.sendMove(
      roomId: widget.roomId,
      playerId: widget.playerId,
      playerRole: widget.playerRole,
      fromKey: from.keyName,
      toKey: tapped.keyName,
    );

    setState(() {
      selectedTerritoryId = null;
    });
  }

  Color _ownerColor(Owner owner) {
    switch (owner) {
      case Owner.player1:
        return const Color(0xFF5AA9FF);
      case Owner.player2:
        return const Color(0xFFE16363);
      case Owner.neutral:
        return const Color(0xFF9BA4AA);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Room ${widget.roomId}'),
        centerTitle: true,
        backgroundColor: const Color(0xFF0B1720),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: const Color(0xFF0B1720),
            padding: const EdgeInsets.all(12),
            child: Text(statusText),
          ),
          Expanded(
            child: mapLoaded
                ? LayoutBuilder(
                    builder: (context, constraints) {
                      final side = min(constraints.maxWidth, constraints.maxHeight);
                      final scale = side / MapData.viewBoxSize.width;
                      return Center(
                        child: SizedBox(
                          width: side,
                          height: side,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: const Color(0xFF08121A),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.white12),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTapDown: (details) {
                                  final point = details.localPosition / scale;
                                  for (final territory in territories.reversed) {
                                    if (territory.regionPath.contains(point)) {
                                      _onTerritoryTap(territory);
                                      return;
                                    }
                                  }
                                },
                                child: CustomPaint(
                                  painter: MultiplayerWorldPainter(
                                    territories: territories,
                                    selectedTerritoryId: selectedTerritoryId,
                                    ownerColorGetter: _ownerColor,
                                  ),
                                  child: const SizedBox.expand(),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  )
                : const Center(child: CircularProgressIndicator()),
          ),
          Container(
            width: double.infinity,
            color: const Color(0xFF0B1720),
            padding: const EdgeInsets.all(12),
            child: Text(
              'You are ${widget.playerRole}. ${currentTurn == widget.playerRole ? 'Your move.' : 'Opponent turn.'}',
            ),
          ),
        ],
      ),
    );
  }
}

class MultiplayerWorldPainter extends CustomPainter {
  final List<Territory> territories;
  final int? selectedTerritoryId;
  final Color Function(Owner) ownerColorGetter;

  MultiplayerWorldPainter({
    required this.territories,
    required this.selectedTerritoryId,
    required this.ownerColorGetter,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / MapData.viewBoxSize.width;
    final scaleY = size.height / MapData.viewBoxSize.height;
    final scale = min(scaleX, scaleY);

    canvas.save();
    canvas.scale(scale);
    _drawSea(canvas);
    _drawTerrainBase(canvas);
    _drawTerritories(canvas);
    _drawBorders(canvas);
    _drawSelection(canvas);
    _drawCities(canvas);
    _drawLabels(canvas);
    canvas.restore();
  }

  /// Tells the framework whether this painter should repaint when the delegate changes.
  /// Return true if any of the fields that affect the painting have changed.
  @override
  bool shouldRepaint(covariant MultiplayerWorldPainter oldDelegate) {
    // Repaint if the territory list, selection, or owner coloring changed.
    if (territories.length != oldDelegate.territories.length) return true;
    if (selectedTerritoryId != oldDelegate.selectedTerritoryId) return true;
    // If you want to be extra conservative, always repaint on any update:
    return true;
  }

  void _drawSea(Canvas canvas) {
    final rect = Offset.zero & Size(MapData.viewBoxSize.width, MapData.viewBoxSize.height);
    final seaPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF07111A), Color(0xFF0A2130), Color(0xFF14374D)],
      ).createShader(rect);
    canvas.drawRect(rect, seaPaint);
  }

  void _drawTerrainBase(Canvas canvas) {
    final landPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF6D8B57), Color(0xFF637C4D), Color(0xFF8A7556)],
      ).createShader(const Rect.fromLTWH(0, 0, 1000, 1000));
    for (final t in territories) {
      canvas.drawPath(t.regionPath, landPaint);
    }
  }

  void _drawTerritories(Canvas canvas) {
    for (final territory in territories) {
      final ownerColor = ownerColorGetter(territory.owner);
      final fill = Paint()
        ..color = Color.lerp(ownerColor, const Color(0xFFAE9A7B), territory.owner == Owner.neutral ? 0.62 : 0.38)!.withOpacity(0.52)
        ..style = PaintingStyle.fill;
      canvas.drawPath(territory.regionPath, fill);
    }
  }

  void _drawBorders(Canvas canvas) {
    final darkBorder = Paint()
      ..color = const Color(0xFF2A2117)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8;
    final lightBorder = Paint()
      ..color = const Color(0x66FFF2D0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;
    for (final territory in territories) {
      canvas.drawPath(territory.regionPath, darkBorder);
      canvas.drawPath(territory.regionPath, lightBorder);
    }
  }

  void _drawSelection(Canvas canvas) {
    if (selectedTerritoryId == null) return;
    final selected = territories.firstWhere((t) => t.id == selectedTerritoryId);
    final glow = Paint()
      ..color = const Color(0x88FFE082)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    final outline = Paint()
      ..color = const Color(0xFFFFE082)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawPath(selected.regionPath, glow);
    canvas.drawPath(selected.regionPath, outline);
  }

  void _drawCities(Canvas canvas) {
    for (final territory in territories) {
      final c = territory.center;
      final ownerColor = ownerColorGetter(territory.owner);
      canvas.drawCircle(
        c.translate(4, 5),
        18,
        Paint()..color = Colors.black.withOpacity(0.22),
      );
      canvas.drawCircle(c, 16, Paint()..color = const Color(0xFFD8CFB8));
      canvas.drawCircle(c, 10, Paint()..color = ownerColor);

      // Left and right rooftop tiles
      canvas.drawRect(
        Rect.fromCenter(center: c.translate(-8, -14), width: 10, height: 10),
        Paint()..color = const Color(0xFFD8CFB8),
      );
      canvas.drawRect(
        Rect.fromCenter(center: c.translate(8, -14), width: 10, height: 10),
        Paint()..color = const Color(0xFFD8CFB8),
      );
      // Bottom base block
      canvas.drawRect(
        Rect.fromCenter(center: c.translate(0, 14), width: 14, height: 9),
        Paint()..color = const Color(0xFFD8CFB8),
      );
    }
  }

  void _drawLabels(Canvas canvas) {
    for (final territory in territories) {
      final namePainter = TextPainter(
        text: TextSpan(
          text: territory.name,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
            shadows: [Shadow(blurRadius: 10, color: Colors.black)],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 160);

      namePainter.paint(
        canvas,
        Offset(
          territory.center.dx - namePainter.width / 2,
          territory.center.dy + 26,
        ),
      );

      final statPainter = TextPainter(
        text: TextSpan(
          text:
              '${territory.soldiers.toInt()}  +${territory.productionPerSecond.toStringAsFixed(1)}/t',
          style: const TextStyle(
            color: Color(0xFFF6EDD7),
            fontSize: 19,
            fontWeight: FontWeight.w700,
            shadows: [Shadow(blurRadius: 10, color: Colors.black)],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      statPainter.paint(
        canvas,
        Offset(
          territory.center.dx - statPainter.width / 2,
          territory.center.dy + 56,
        ),
      );
    }
  }
}