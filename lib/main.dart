import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'api.dart';

void main() => runApp(const FoodSenseApp());

class FoodSenseApp extends StatelessWidget {
  const FoodSenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FoodSense',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.green),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final picker = ImagePicker();

  Uint8List? imageBytes;
  String? mimeType;

  bool loading = false;
  String? error;
  Map<String, dynamic>? result;

  Future<void> pickImage() async {
    setState(() {
      error = null;
      result = null;
    });

    final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 90);
    if (file == null) return;

    final bytes = await file.readAsBytes();
    final name = file.name.toLowerCase();

    String mt = "image/jpeg";
    if (name.endsWith(".png")) mt = "image/png";
    if (name.endsWith(".webp")) mt = "image/webp";

    setState(() {
      imageBytes = bytes;
      mimeType = mt;
    });
  }

  Future<void> analyze() async {
    if (imageBytes == null || mimeType == null) {
      setState(() => error = "Upload an image first.");
      return;
    }

    setState(() {
      loading = true;
      error = null;
      result = null;
    });

    try {
      final b64 = base64Encode(imageBytes!);
      final data = await analyzeImage(imageBase64: b64, mimeType: mimeType!);
      setState(() => result = data);
    } catch (e) {
      setState(() => error = e.toString());
    } finally {
      setState(() => loading = false);
    }
  }

  String emoji(String lvl) {
    switch (lvl.toLowerCase()) {
      case "red":
        return "🔴";
      case "yellow":
        return "🟡";
      case "green":
        return "🟢";
      default:
        return "⚪";
    }
  }

  @override
  Widget build(BuildContext context) {
    final flags = (result?["flags"] as List?) ?? const [];
    final summary = (result?["summary"] as String?) ?? "";

    return Scaffold(
      appBar: AppBar(title: const Text("FoodSense")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ElevatedButton(
                  onPressed: loading ? null : pickImage,
                  child: const Text("Upload label photo"),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: loading ? null : analyze,
                  child: loading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text("Analyze"),
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (imageBytes != null)
              Container(
                width: double.infinity,
                height: 220,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black12),
                  borderRadius: BorderRadius.circular(12),
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.memory(imageBytes!, fit: BoxFit.contain),
              ),

            if (error != null) ...[
              const SizedBox(height: 10),
              Text(error!, style: const TextStyle(color: Colors.red)),
            ],

            const SizedBox(height: 12),

            Expanded(
              child: ListView(
                children: [
                  for (final f in flags)
                    Card(
                      child: ListTile(
                        title: Text("${emoji((f["level"] ?? "").toString())} ${(f["label"] ?? "").toString()}"),
                        subtitle: Text((f["reason"] ?? "").toString()),
                      ),
                    ),
                  if (summary.isNotEmpty) ...[
                    const Divider(),
                    Text(summary, style: const TextStyle(fontSize: 16)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
