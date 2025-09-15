import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:braillely_app/helpers/database_helpers.dart';

class BrailleScreen extends StatefulWidget {
  const BrailleScreen({super.key});

  @override
  State<BrailleScreen> createState() => _BrailleScreenState();
}

class _BrailleScreenState extends State<BrailleScreen> {
  List<Map<String, dynamic>> letters = [];
  final AudioPlayer _audioPlayer = AudioPlayer();
  int? expandedIndex; // track which card is expanded

  @override
  void initState() {
    super.initState();
    _loadLetters();
  }

  Future<void> _loadLetters() async {
    // Optional: force update DB during development
    await DatabaseHelper.instance.updateDatabase();

    var data = await DatabaseHelper.instance.getBrailleLetters();
    setState(() {
      letters = data;
    });

    print("DEBUG: letters length = ${letters.length}");
  }

  void _playAudio(String audioPath) async {
    try {
      await _audioPlayer.stop(); // stop current audio
      await _audioPlayer.play(AssetSource(audioPath));
      print("Playing audio: $audioPath");
    } catch (e) {
      print("Audio play error: $e");
    }
  }

  void _onImageTap(int index) {
    var letter = letters[index];

    // Play audio
    if (letter['audio'] != null && letter['audio'].toString().isNotEmpty) {
      _playAudio(letter['audio']);
    }

    // Expand card
    setState(() {
      if (expandedIndex == index) {
        expandedIndex = null; // collapse if already expanded
      } else {
        expandedIndex = index;
      }
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Braille Chart")),
      body: letters.isEmpty
          ? const Center(child: Text("No data found in database."))
          : ListView.builder(
              itemCount: letters.length,
              itemBuilder: (context, index) {
                var letter = letters[index];
                bool isExpanded = expandedIndex == index;

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        leading: GestureDetector(
                          onTap: () => _onImageTap(index),
                          child: letter['image'] != null
                              ? Image.asset(
                                  letter['image'],
                                  width: 50,
                                  height: 50,
                                )
                              : const Icon(Icons.circle_outlined),
                        ),
                        title: Text(letter['letter'] ?? ''),
                        trailing: Icon(
                          isExpanded ? Icons.expand_less : Icons.expand_more,
                        ),
                        onTap: () => _onImageTap(index),
                      ),
                      if (isExpanded)
                        Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Text(
                            letter['description'] ??
                                "No description available.",
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
