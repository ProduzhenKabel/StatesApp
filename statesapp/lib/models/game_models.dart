import 'package:flutter/material.dart';

enum Owner { player1, player2, neutral }

Owner ownerFromString(String value) {
  switch (value) {
    case 'player1':
      return Owner.player1;
    case 'player2':
      return Owner.player2;
    default:
      return Owner.neutral;
  }
}

String ownerToString(Owner owner) {
  switch (owner) {
    case Owner.player1:
      return 'player1';
    case Owner.player2:
      return 'player2';
    case Owner.neutral:
      return 'neutral';
  }
}

class TerritorySeed {
  final int id;
  final String keyName;
  final String name;
  final Offset center;
  final Owner owner;
  final double soldiers;
  final double productionPerSecond;

  const TerritorySeed({
    required this.id,
    required this.keyName,
    required this.name,
    required this.center,
    required this.owner,
    required this.soldiers,
    required this.productionPerSecond,
  });
}

class Territory {
  final int id;
  final String keyName;
  final String name;
  final Offset center;
  final Path regionPath;
  Owner owner;
  double soldiers;
  double productionPerSecond;

  Territory({
    required this.id,
    required this.keyName,
    required this.name,
    required this.center,
    required this.regionPath,
    required this.owner,
    required this.soldiers,
    required this.productionPerSecond,
  });

  Territory copyWith({
    Owner? owner,
    double? soldiers,
    double? productionPerSecond,
  }) {
    return Territory(
      id: id,
      keyName: keyName,
      name: name,
      center: center,
      regionPath: regionPath,
      owner: owner ?? this.owner,
      soldiers: soldiers ?? this.soldiers,
      productionPerSecond: productionPerSecond ?? this.productionPerSecond,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'keyName': keyName,
        'name': name,
        'centerX': center.dx,
        'centerY': center.dy,
        'owner': ownerToString(owner),
        'soldiers': soldiers,
        'productionPerSecond': productionPerSecond,
      };
}

class MoveCommand {
  final String fromKey;
  final String toKey;
  final String playerId;
  final int clientTime;

  MoveCommand({
    required this.fromKey,
    required this.toKey,
    required this.playerId,
    required this.clientTime,
  });

  Map<String, dynamic> toJson() => {
        'fromKey': fromKey,
        'toKey': toKey,
        'playerId': playerId,
        'clientTime': clientTime,
      };
}

class GameRoomState {
  final String roomId;
  final String player1Id;
  final String? player2Id;
  final String currentTurn;
  final String status;
  final Map<String, dynamic> territories;
  final int version;

  GameRoomState({
    required this.roomId,
    required this.player1Id,
    required this.player2Id,
    required this.currentTurn,
    required this.status,
    required this.territories,
    required this.version,
  });

  factory GameRoomState.fromMap(String roomId, Map<dynamic, dynamic> map) {
    return GameRoomState(
      roomId: roomId,
      player1Id: map['player1Id'] as String? ?? '',
      player2Id: map['player2Id'] as String?,
      currentTurn: map['currentTurn'] as String? ?? 'player1',
      status: map['status'] as String? ?? 'waiting',
      territories: Map<String, dynamic>.from(map['territories'] as Map? ?? {}),
      version: (map['version'] as num?)?.toInt() ?? 0,
    );
  }
}