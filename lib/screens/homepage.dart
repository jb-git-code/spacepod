import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:spacepod/screens/message_screen.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  TextEditingController controller = TextEditingController();

  List<Map<String, dynamic>> messages = [];

  String? result;

  Future<void> generateText() async {
    final userMessage = controller.text;

    setState(() {
      messages.add({'isUser': true, 'message': userMessage});
    });

    controller.clear();

    final apiKey = dotenv.env['api_key'];
    final url = Uri.parse(
      "https://generativelanguage.googleapis.com/v1beta/models/gemini-flash-latest:generateContent",
    );

    final response = await http.post(
      url,

      headers: {"Content-Type": "application/json", "X-goog-api-key": apiKey!},

      body: jsonEncode({
        "contents": [
          {
            "parts": [
              {"text": userMessage},
            ],
          },
        ],

        "generationConfig": {"temperature": 0.2, "maxOutputTokens": 2000},
      }),
    );

    print('success');

    final data = jsonDecode(response.body);
    print(data);
    final text = data['candidates'][0]['content']['parts'][0]['text'];

    setState(() {
      messages.add({'isUser': false, 'message': text});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('SpacePod'),
        centerTitle: true,
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: Container(
        color: Colors.red,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(child: Center(child: Text('Explore the Space'))),
            Expanded(child: MessageScreen(messages: messages)),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              color: Colors.blue[100],
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(border: OutlineInputBorder()),
                      controller: controller,
                    ),
                  ),
                  IconButton(
                    onPressed: () async {
                      await generateText();
                    },
                    icon: Icon(color: Colors.black, Icons.send),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
