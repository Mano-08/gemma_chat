import 'package:flutter/material.dart';
import 'package:flutter_gemma/flutter_gemma.dart';
import 'package:flutter_gemma_litertlm/flutter_gemma_litertlm.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: ChatScreen(),
    );
  }
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<String> _messages = [];
  bool _modelReady = false;
  bool _loading = false;
  dynamic _chat;

  @override
  void initState() {
    super.initState();
    _setup();
  }

  Future<void> _setup() async {
  setState(() => _loading = true);

  await FlutterGemma.initialize(
    huggingFaceToken: 'hf_your_token_here', // needed for gated models
  );

  await FlutterGemma.installModel(modelType: ModelType.gemma4)
      .fromNetwork('https://huggingface.co/litert-community/gemma-4-E2B-it-litert-lm/resolve/main/gemma-4-E2B-it.litertlm')
      .install();

      print('Model installed, getting active model...');






  final model = await FlutterGemma.getActiveModel(
    maxTokens: 2048,
    preferredBackend: PreferredBackend.gpu,
  );
  print('Model loaded, creating chat...');
  _chat = await model.createChat();
  print('Chat ready');

  setState(() {
    _modelReady = true;
    _loading = false;
  });
}

  Future<void> _sendMessage() async {
  final text = _controller.text.trim();
  if (text.isEmpty || _chat == null) return;

  setState(() {
    _messages.add('You: $text');
    _controller.clear();
    _loading = true;
  });

  await _chat.addQueryChunk(Message.text(text: text, isUser: true));
  final response = await _chat.generateChatResponse();

  setState(() {
    _messages.add('Gemma: $response');
    _loading = false;
  });
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Local Gemma chat')),
      body: !_modelReady
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _messages.length,
                    itemBuilder: (context, i) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(_messages[i]),
                    ),
                  ),
                ),
                if (_loading) const LinearProgressIndicator(),
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          decoration: const InputDecoration(
                            hintText: 'Ask something...',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.send),
                        onPressed: _loading ? null : _sendMessage,
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}