import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(MaterialApp(home: DigitalPetApp()));
}

class DigitalPetApp extends StatefulWidget {
  @override
  _DigitalPetAppState createState() => _DigitalPetAppState();
}

class _DigitalPetAppState extends State<DigitalPetApp> {
  String petName = "Your Pet";
  int happinessLevel = 50;
  int hungerLevel = 50;

  double _energyLevel = 0.7;

  final TextEditingController _nameController = TextEditingController();

  bool _gameOver = false;
  bool _gameWon = false;
  DateTime? _happinessHighStart;

  Timer? _hungerTimer;
  Timer? _winCheckTimer;

  @override
  void initState() {
    super.initState();

    _hungerTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!_gameOver && !_gameWon) {
        setState(() {
          hungerLevel = (hungerLevel + 5).clamp(0, 100);
          _checkLossCondition();
        });
      }
    });

    _winCheckTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_gameOver && !_gameWon) _checkWinCondition();
    });
  }

  @override
  void dispose() {
    _hungerTimer?.cancel();
    _winCheckTimer?.cancel();
    _nameController.dispose();
    super.dispose();
  }

  void _checkWinCondition() {
    if (happinessLevel > 80) {
      _happinessHighStart ??= DateTime.now();
      if (DateTime.now().difference(_happinessHighStart!) >=
          const Duration(minutes: 3)) {
        setState(() => _gameWon = true);
      }
    } else {
      _happinessHighStart = null;
    }
  }

  void _checkLossCondition() {
    if (hungerLevel >= 100 && happinessLevel <= 10) {
      setState(() => _gameOver = true);
    }
  }

  Color _moodColor(double happinessLevel) {
    if (happinessLevel > 70) return Colors.green;
    if (happinessLevel >= 30) return Colors.yellow;
    return Colors.red;
  }

  String _moodLabel(double level) {
    if (level > 70) return 'Happy 😄';
    if (level >= 30) return 'Neutral 😐';
    return 'Unhappy 😢';
  }

  void _playWithPet() {
    if (_gameOver || _gameWon) return;
    setState(() {
      happinessLevel = (happinessLevel + 10).clamp(0, 100);
      hungerLevel = (hungerLevel + 5).clamp(0, 100);
      _energyLevel = (_energyLevel - 0.1).clamp(0.0, 1.0);
      _checkLossCondition();
    });
  }

  void _feedPet() {
    if (_gameOver || _gameWon) return;
    setState(() {
      hungerLevel = (hungerLevel - 10).clamp(0, 100);
      if (hungerLevel < 30) {
        happinessLevel = (happinessLevel - 20).clamp(0, 100);
      } else {
        happinessLevel = (happinessLevel + 10).clamp(0, 100);
      }
      _energyLevel = (_energyLevel + 0.05).clamp(0.0, 1.0);
      _checkLossCondition();
    });
  }

  void _setName() {
    final name = _nameController.text.trim();
    if (name.isNotEmpty) {
      setState(() => petName = name);
      _nameController.clear();
      FocusScope.of(context).unfocus();
    }
  }

  void _resetGame() {
    setState(() {
      petName = "Your Pet";
      happinessLevel = 50;
      hungerLevel = 50;
      _energyLevel = 0.7;
      _gameOver = false;
      _gameWon = false;
      _happinessHighStart = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_gameOver || _gameWon) return _buildEndScreen();

    return Scaffold(
      appBar: AppBar(
        title: const Text('🐾 Digital Pet'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      backgroundColor: const Color(0xFFF3E5F5),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ── Pet Name ──
            Text(
              petName,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
            const SizedBox(height: 8),

            // ── Name Input ──
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      hintText: 'Enter new name…',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _setName,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Set Name'),
                ),
              ],
            ),

            const SizedBox(height: 24),

            ColorFiltered(
              colorFilter: ColorFilter.mode(
                _moodColor(happinessLevel.toDouble()),
                BlendMode.modulate,
              ),
              child: Image.asset(
                'assets/pet_image.png',
                width: 140,
                height: 140,
              ),
            ),

            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: _moodColor(happinessLevel.toDouble()).withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: _moodColor(happinessLevel.toDouble()),
                ),
              ),
              child: Text(
                _moodLabel(happinessLevel.toDouble()),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: _moodColor(happinessLevel.toDouble()) == Colors.yellow
                      ? Colors.orange[800]
                      : _moodColor(happinessLevel.toDouble()),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ── Happiness Bar ──
            _buildStatBar(
              label: ' Happiness',
              value: happinessLevel / 100,
              displayValue: happinessLevel,
              color: _moodColor(happinessLevel.toDouble()),
            ),
            const SizedBox(height: 12),

            _buildStatBar(
              label: ' Hunger',
              value: hungerLevel / 100,
              displayValue: hungerLevel,
              color: Colors.orange,
            ),
            const SizedBox(height: 12),

            _buildEnergyBar(),

            const SizedBox(height: 28),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _actionButton('Play', Colors.blue, _playWithPet),
                _actionButton('Feed', Colors.orange, _feedPet),
              ],
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildStatBar({
    required String label,
    required double value,
    required int displayValue,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            Text(
              '$displayValue / 100',
              style: TextStyle(color: color, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: value,
            minHeight: 12,
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _buildEnergyBar() {
    final Color energyColor = _energyLevel > 0.6
        ? Colors.teal
        : _energyLevel >= 0.3
        ? Colors.amber
        : Colors.red;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              '⚡ Energy',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            Text(
              '${(_energyLevel * 100).round()} / 100',
              style: TextStyle(color: energyColor, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: _energyLevel,
            minHeight: 12,
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(energyColor),
          ),
        ),
      ],
    );
  }

  Widget _actionButton(String label, Color color, VoidCallback onTap) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 4,
      ),
      child: Text(label, style: const TextStyle(fontSize: 16)),
    );
  }

  Widget _buildEndScreen() {
    final isWin = _gameWon;
    return Scaffold(
      backgroundColor: isWin ? Colors.green[50] : Colors.red[50],
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(isWin ? '🏆' : '💀', style: const TextStyle(fontSize: 80)),
            const SizedBox(height: 16),
            Text(
              isWin ? 'You Won!' : 'Game Over',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: isWin ? Colors.green[700] : Colors.red[700],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              isWin
                  ? '$petName was happy for 3 minutes! '
                  : '$petName was too hungry and sad ',
              style: const TextStyle(fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _resetGame,
              style: ElevatedButton.styleFrom(
                backgroundColor: isWin ? Colors.green[700] : Colors.red[700],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('Play Again', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }
}
