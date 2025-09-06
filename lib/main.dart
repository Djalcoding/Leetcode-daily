import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Leetcode Daily',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Leetcode Daily'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  late Future<_Question> futureDailyQuestion;
  _Question? question = null;

  @override
  void initState() {
    super.initState();
    futureDailyQuestion = fetchQuestion();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(child: buildMainArea()),
    );
  }

  Widget buildMainArea() {
    return Scrollbar(
      thickness: 6.0,
      child: SingleChildScrollView(
        padding: EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [buildDescriptionArea()],
        ),
      ),
    );
  }

  Widget buildDescriptionArea() {
    return Container(
      decoration: BoxDecoration(
        color: Color.fromRGBO(40, 36, 36, 1.0),
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: FutureBuilder<_Question>(
          future: futureDailyQuestion,
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    snapshot.data!.id + ". " + snapshot.data!.title,
                    style: TextStyle(fontSize: 20.0, color: Colors.white),
                  ),
                  SizedBox(height: 1.0),
                  buildDifficultyBox(snapshot.data!.difficulty),
                  Divider(),
                  Html(
                    data: snapshot.data!.description,
                    style: {
                      "*": Style(color: Colors.white),
                      "code": Style(
                        color: Colors.white,
                        backgroundColor: Colors.grey.shade800,
                        padding: HtmlPaddings.all(4),
                        fontFamily: 'monospace',
                        border: Border.all(color: Colors.transparent),
                      ),
                      "sup": Style(
                        fontSize: FontSize.smaller,
                        verticalAlign: VerticalAlign.sup,
                      ),
                      "sub": Style(
                        fontSize: FontSize.smaller,
                        verticalAlign: VerticalAlign.sub,
                      ),
                      "strong": Style(fontWeight: FontWeight.bold),
                      "em": Style(fontStyle: FontStyle.italic),
                      "pre": Style(
                        backgroundColor: Colors.grey.shade900,
                        padding: HtmlPaddings.all(8),
                        fontFamily: 'monospace',
                        whiteSpace: WhiteSpace.pre,
                      ),
                    },
                  ),
                ],
              );
            } else {
              return Column(
                children: [
                  CircularProgressIndicator(color: Colors.yellow),
                  SizedBox(height: 3.0),
                  Text(
                    "Loading the daily question",
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              );
            }
          },
        ),
      ),
    );
  }

  Widget buildDifficultyBox(String content) {
    double fontSize = 15.0;
    Color color;
    switch (content) {
      case "Easy":
        color = Colors.green;
      case "Medium":
        color = Colors.yellow;
      case "Hard":
        color = Colors.red;
      default:
        color = Colors.pink;
    }
    return Container(
      decoration: BoxDecoration(
        color: Color.fromRGBO(50, 50, 50, 1.0),
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(1.0),
        child: Text(
          content,
          style: TextStyle(color: color, fontSize: fontSize),
        ),
      ),
    );
  }
}

class _Question {
  final String description;
  final String id;
  final String title;
  final String difficulty;

  const _Question({
    required this.description,
    required this.id,
    required this.title,
    required this.difficulty,
  });

  factory _Question.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'content': String description,
        'questionFrontendId': String id,
        'title': String title,
        'difficulty': String difficulty,
      } =>
        _Question(
          description: description,
          id: id,
          title: title,
          difficulty: difficulty,
        ),
      _ => throw const FormatException('Failed to load question.'),
    };
  }
}

Future<_Question> fetchQuestion() async {
  final response = await http.get(
    Uri.parse('https://leetcode-api-pied.vercel.app/daily'),
  );
  if (response.statusCode == 200) {
    final Map<String, dynamic> data = jsonDecode(response.body);
    return _Question.fromJson(data['question']);
  } else {
    throw Exception('Failed to load album');
  }
}
