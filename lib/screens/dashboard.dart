import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'chat_service.dart'; // make sure this is your correct path

class AssistantHome extends StatefulWidget {
  const AssistantHome({super.key});

  @override
  State<AssistantHome> createState() => _AssistantHomeState();
}

class _AssistantHomeState extends State<AssistantHome> {
  late stt.SpeechToText _speech;
  bool _isListening = false;
  String recognizedWords = 'Press the mic and speak!';
  final FlutterTts _tts = FlutterTts();
  final GeminiService _chatService = GeminiService();
  final List<Map<String, String>> _conversationHistory = [];
  String? _lastUserQuery;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _initTTS();
  }

  void _initTTS() async {
    await _tts.setLanguage("en-US");
    await _tts.setPitch(1.0);
    await _tts.setSpeechRate(0.45);
    await _tts.awaitSpeakCompletion(true);
  }

  Future<void> _listen() async {
    if (!_isListening) {
      final status = await Permission.microphone.request();
      if (status != PermissionStatus.granted) {
        await _tts.speak("Microphone permission denied.");
        return;
      }

      bool available = await _speech.initialize(
        onStatus: (status) => print('Speech status: $status'),
        onError: (error) => print('Speech error: $error'),
      );

      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          onResult: (result) {
            if (result.finalResult) {
              setState(() {
                _isListening = false;
              });
              _speech.stop();
              _handleCommand(result.recognizedWords);
            }
          },
        );
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  Future<void> _speakResponse(String input) async {
    await _tts.stop();
    recognizedWords = "Thinking...";
    setState(() {});

    try {
      final response = await _chatService.getResponse(input);
      print("[DEBUG] Full response: $response");

      setState(() {
        recognizedWords = response;
      });

      await _tts.speak(response);
    } catch (e) {
      print("[ERROR] $e");
      await _tts.speak("Sorry, I couldn't get a response.");
    }
  }

  void _handleCommand(String input) async {
    final normalizedInput = input.toLowerCase().trim();
    _conversationHistory.add({"role": "user", "text": normalizedInput});
    if (normalizedInput.contains("who made you")) {
      await _tts.speak("I was created by Harshit Sharma!");
      return;
    }
    if (["elaborate", "tell me more", "more info", "explain more"]
        .any((phrase) => normalizedInput.contains(phrase))) {
      if (_lastUserQuery != null) {
        String followUpPrompt = "Tell me more about: $_lastUserQuery";
        _conversationHistory.add({"role": "user", "text": followUpPrompt});
        await _speakResponse(followUpPrompt);
        return;
      } else {
        await _tts.speak("Sorry, I don't know what to elaborate on.");
        return;
      }
    }

    _lastUserQuery = normalizedInput;
    await _speakResponse(normalizedInput);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 50),
            const Text(
              'Nexus Voice Assistant',
              style: TextStyle(
                fontSize: 24,
                color: Colors.cyanAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 40),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Text(
                    recognizedWords,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      color: Colors.white,
                      height: 1.4,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),
            GestureDetector(
              onTap: _listen,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _isListening ? Colors.red : Colors.cyanAccent,
                  boxShadow: [
                    BoxShadow(
                      color: _isListening
                          ? Colors.redAccent.withOpacity(0.6)
                          : Colors.cyanAccent.withOpacity(0.6),
                      blurRadius: 30,
                      spreadRadius: 10,
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    _isListening ? Icons.mic : Icons.mic_none,
                    size: 40,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 50),
            ElevatedButton.icon(
              onPressed: () async {
                await _tts.stop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueGrey,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.stop_circle_outlined),
              label: const Text("Stop Speaking"),
            ),

            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }
}
