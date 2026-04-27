import 'dart:math';
import 'package:firebase_database/firebase_database.dart';
import '../models/game_models.dart';
import 'map_data.dart';

class GameRoomService {
  final db = FirebaseDatabase.instance.ref();

  String randomId() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final r = Random();
    return List.generate(6, (_) => chars[r.nextInt(chars.length)]).join();
  }

  Future<String> createRoom(String playerId) async {
    final roomId = randomId();
    final territories = {
      for (final seed in MapData.seeds)
        seed.keyName: {
          'id': seed.id,
          'name': seed.name,
          'owner': ownerToString(seed.owner),
          'soldiers': seed.soldiers,
          'productionPerSecond': seed.productionPerSecond,
          'centerX': seed.center.dx,
          'centerY': seed.center.dy,
        }
    };

    await db.child('rooms/$roomId').set({
      'player1Id': playerId,
      'player2Id': null,
      'currentTurn': 'player1',
      'status': 'waiting',
      'version': 1,
      'territories': territories,
    });

    return roomId;
  }

  Future<bool> joinRoom(String roomId, String playerId) async {
    final roomRef = db.child('rooms/$roomId');
    final snapshot = await roomRef.get();
    if (!snapshot.exists) return false;
    final data = Map<dynamic, dynamic>.from(snapshot.value as Map);
    if (data['player2Id'] != null) return false;
    await roomRef.update({'player2Id': playerId, 'status': 'active'});
    return true;
  }

  Stream<GameRoomState?> watchRoom(String roomId) {
    return db.child('rooms/$roomId').onValue.map((event) {
      final value = event.snapshot.value;
      if (value == null) return null;
      return GameRoomState.fromMap(roomId, Map<dynamic, dynamic>.from(value as Map));
    });
  }

  Future<void> sendMove({
    required String roomId,
    required String playerId,
    required String playerRole,
    required String fromKey,
    required String toKey,
  }) async {
    final roomRef = db.child('rooms/$roomId');
    final snapshot = await roomRef.get();
    if (!snapshot.exists) return;

    final room = Map<dynamic, dynamic>.from(snapshot.value as Map);
    if (room['currentTurn'] != playerRole) return;

    final territories = Map<String, dynamic>.from(room['territories'] as Map);
    final from = Map<String, dynamic>.from(territories[fromKey] as Map);
    final to = Map<String, dynamic>.from(territories[toKey] as Map);
    if (fromKey == toKey) return;
    if (ownerFromString(from['owner'] as String) != ownerFromString(playerRole)) return;

    final fromSoldiers = (from['soldiers'] as num).toDouble();
    if (fromSoldiers < 2) return;

    final sendAmount = fromSoldiers * 0.5;
    from['soldiers'] = fromSoldiers - sendAmount;

    final toOwner = ownerFromString(to['owner'] as String);
    var toSoldiers = (to['soldiers'] as num).toDouble();

    if (toOwner == ownerFromString(playerRole)) {
      toSoldiers += sendAmount;
    } else {
      toSoldiers -= sendAmount;
      if (toSoldiers < 0) {
        to['owner'] = playerRole;
        toSoldiers = toSoldiers.abs();
      }
    }

    to['soldiers'] = toSoldiers;
    territories[fromKey] = from;
    territories[toKey] = to;

    final nextTurn = playerRole == 'player1' ? 'player2' : 'player1';

    await roomRef.update({
      'territories': territories,
      'currentTurn': nextTurn,
      'version': ((room['version'] as num?)?.toInt() ?? 0) + 1,
    });
  }

  Future<void> tickProduction(String roomId) async {
    final roomRef = db.child('rooms/$roomId');
    final snapshot = await roomRef.get();
    if (!snapshot.exists) return;
    final room = Map<dynamic, dynamic>.from(snapshot.value as Map);
    final territories = Map<String, dynamic>.from(room['territories'] as Map);

    territories.updateAll((key, value) {
      final t = Map<String, dynamic>.from(value as Map);
      final owner = ownerFromString(t['owner'] as String);
      if (owner != Owner.neutral) {
        t['soldiers'] = ((t['soldiers'] as num).toDouble() + (t['productionPerSecond'] as num).toDouble()).clamp(0, 9999);
      }
      return t;
    });

    await roomRef.update({'territories': territories});
  }
}