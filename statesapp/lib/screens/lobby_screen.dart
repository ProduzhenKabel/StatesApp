import 'dart:math';
import 'package:flutter/material.dart';
import '../services/game_room_service.dart';
import 'multiplayer_game_screen.dart';

class LobbyScreen extends StatefulWidget {
  const LobbyScreen({super.key});

  @override
  State<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends State<LobbyScreen> {
  final roomService = GameRoomService();
  final roomController = TextEditingController();
  late final String playerId;
  bool loading = false;

  @override
  void initState() {
    super.initState();
    playerId = 'p${DateTime.now().millisecondsSinceEpoch}${Random().nextInt(999)}';
  }

  Future<void> createRoom() async {
    setState(() => loading = true);
    final roomId = await roomService.createRoom(playerId);
    if (!mounted) return;
    setState(() => loading = false);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MultiplayerGameScreen(
          roomId: roomId,
          playerId: playerId,
          playerRole: 'player1',
        ),
      ),
    );
  }

  Future<void> joinRoom() async {
    final roomId = roomController.text.trim().toUpperCase();
    if (roomId.isEmpty) return;
    setState(() => loading = true);
    final joined = await roomService.joinRoom(roomId, playerId);
    if (!mounted) return;
    setState(() => loading = false);
    if (!joined) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not join room')));
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MultiplayerGameScreen(
          roomId: roomId,
          playerId: playerId,
          playerRole: 'player2',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('States App Multiplayer')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SelectableText('Your player id: $playerId'),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: loading ? null : createRoom, child: const Text('Create Room')),
            const SizedBox(height: 20),
            TextField(
              controller: roomController,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(labelText: 'Room code'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: loading ? null : joinRoom, child: const Text('Join Room')),
            const SizedBox(height: 20),
            const Text('Player 1 starts in the north, Player 2 starts in the south. Moves are turn-based, and production is applied by the host refresh flow.'),
          ],
        ),
      ),
    );
  }
}