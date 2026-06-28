import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'db_helper.dart';

void main() => runApp(const AIChefApp());

class AIChefApp extends StatelessWidget {
  const AIChefApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.orange),
      home: const MainTabController(),
    );
  }
}

class MainTabController extends StatelessWidget {
  const MainTabController({super.key});
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("AI CHEF MASTER"),
          bottom: const TabBar(tabs: [
            Tab(icon: Icon(Icons.restaurant_menu), text: "Şeften Tarif İste"),
            Tab(icon: Icon(Icons.inventory_2), text: "Mutfak Planlayıcı"),
          ]),
          actions: [
            IconButton(
                icon: const Icon(Icons.bookmarks),
                onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (c) => const FavoritesScreen()))),
          ],
        ),
        body: const TabBarView(children: [ChefHome(), InventoryHome()]),
      ),
    );
  }
}

class ChefHome extends StatefulWidget {
  const ChefHome({super.key});
  @override
  State<ChefHome> createState() => _ChefHomeState();
}

class _ChefHomeState extends State<ChefHome> {
  File? _image;
  String _result = "";
  bool _isLoading = false;
  String _dietType = 'Normal';
  final TextEditingController _allergyController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  final String baseUrl = "http://10.91.126.97:8001";

  void _showSaveDialog() {
    String suggested = _result.split('\n')[0].replaceAll('#', '').trim();
    if (suggested.length > 35) suggested = suggested.substring(0, 35);
    final TextEditingController _titleController =
        TextEditingController(text: suggested);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Tarifi İsimlendir"),
        content: TextField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: "Başlık")),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("İptal")),
          ElevatedButton(
              onPressed: () async {
                await DBHelper.insertFavorite(_titleController.text, _result);
                Navigator.pop(context);
                ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text("Kaydedildi!")));
              },
              child: const Text("Kaydet")),
        ],
      ),
    );
  }

  Future<void> _processImage(ImageSource source) async {
    final photo =
        await ImagePicker().pickImage(source: source, imageQuality: 80);
    if (photo == null) return;
    setState(() {
      _image = File(photo.path);
      _isLoading = true;
      _result = "";
    });
    try {
      var request =
          http.MultipartRequest('POST', Uri.parse('$baseUrl/chef-analiz'));
      request.files
          .add(await http.MultipartFile.fromPath('file', _image!.path));
      request.fields['diet'] = _dietType;
      request.fields['allergy'] = _allergyController.text;
      request.fields['special_note'] = _noteController.text;
      var res = await http.Response.fromStream(await request.send());
      setState(() {
        _result = json.decode(res.body)['analiz'];
      });
    } catch (e) {
      setState(() {
        _result = "Hata oluştu.";
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(children: [
        if (_image != null)
          ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Image.file(_image!, height: 180)),
        const SizedBox(height: 15),
        // FİLTRELERİN DURDUĞU ESKİ KART YAPISI
        Card(
          child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(children: [
                DropdownButtonFormField<String>(
                  value: _dietType,
                  items: ['Normal', 'Glutensiz', 'Vegan', 'Keto']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => setState(() => _dietType = v!),
                  decoration: const InputDecoration(labelText: "Diyet Tercihi"),
                ),
                TextField(
                    controller: _allergyController,
                    decoration: const InputDecoration(labelText: "Alerjiler")),
                TextField(
                    controller: _noteController,
                    decoration: const InputDecoration(
                        labelText: "Kişi Sayısı / Özel Not")),
              ])),
        ),
        const SizedBox(height: 15),

        Row(children: [
          Expanded(
              child: ElevatedButton.icon(
                  onPressed: () => _processImage(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt),
                  label: const Text("Kamera"))),
          const SizedBox(width: 10),
          Expanded(
              child: OutlinedButton.icon(
                  onPressed: () => _processImage(ImageSource.gallery),
                  icon: const Icon(Icons.image),
                  label: const Text("Galeri"))),
        ]),
        const SizedBox(height: 20),
        if (_isLoading) const CircularProgressIndicator(),
        if (_result.isNotEmpty) ...[
          MarkdownBody(data: _result),
          const SizedBox(height: 15),
          ElevatedButton.icon(
              onPressed: _showSaveDialog,
              icon: const Icon(Icons.favorite),
              label: const Text("Favorilere Ekle")),
        ]
      ]),
    );
  }
}

class InventoryHome extends StatefulWidget {
  const InventoryHome({super.key});
  @override
  State<InventoryHome> createState() => _InventoryHomeState();
}

class _InventoryHomeState extends State<InventoryHome> {
  final List<String> _ingredients = [];
  final TextEditingController _ingController = TextEditingController();
  final TextEditingController _dayController = TextEditingController();
  final TextEditingController _promptController = TextEditingController();
  bool _isLoading = false;
  String _result = "";

  void _showSaveMenuDialog() {
    String suggested = "${_dayController.text} Günlük Plan";
    final TextEditingController _titleController =
        TextEditingController(text: suggested);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Menüyü İsimlendir"),
        content: TextField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: "Başlık")),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("İptal")),
          ElevatedButton(
              onPressed: () async {
                await DBHelper.insertFavorite(_titleController.text, _result);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Plan Kaydedildi!")));
              },
              child: const Text("Kaydet")),
        ],
      ),
    );
  }

  Future<void> _generate() async {
    if (_ingredients.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      var res = await http
          .post(Uri.parse("http://10.91.126.97:8001/envanter-menu"), body: {
        'ingredients': _ingredients.join(", "),
        'day_count': _dayController.text,
        'user_prompt': _promptController.text,
      });
      setState(() {
        _result = json.decode(res.body)['analiz'];
      });
    } catch (e) {
      setState(() {
        _result = "Hata oluştu.";
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(children: [
        TextField(
            controller: _ingController,
            decoration: InputDecoration(
                labelText: "Malzeme Ekle",
                suffixIcon: IconButton(
                    icon: const Icon(Icons.add_circle),
                    onPressed: () {
                      if (_ingController.text.isNotEmpty)
                        setState(() {
                          _ingredients.add(_ingController.text);
                          _ingController.clear();
                        });
                    }))),
        Wrap(
            spacing: 8,
            children: _ingredients
                .map((i) => Chip(
                    label: Text(i),
                    onDeleted: () => setState(() => _ingredients.remove(i))))
                .toList()),
        const Divider(),
        TextField(
            controller: _dayController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: "Kaç Günlük Plan?")),
        TextField(
            controller: _promptController,
            maxLines: 2,
            decoration: const InputDecoration(labelText: "Şefe Not")),
        const SizedBox(height: 20),
        ElevatedButton.icon(
            onPressed: _generate,
            icon: const Icon(Icons.auto_awesome),
            label: const Text("Özel Plan Oluştur")),
        const SizedBox(height: 20),
        if (_isLoading) const CircularProgressIndicator(),
        if (_result.isNotEmpty) ...[
          MarkdownBody(data: _result),
          const SizedBox(height: 15),
          ElevatedButton.icon(
              onPressed: _showSaveMenuDialog,
              icon: const Icon(Icons.bookmark),
              label: const Text("Bu Planı Kaydet")),
        ]
      ]),
    );
  }
}

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});
  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  String _query = "";
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Favorilerim"),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
              padding: const EdgeInsets.all(10),
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: "Tarif ara...",
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none),
                ),
              )),
        ),
      ),
      body: FutureBuilder(
        future: DBHelper.searchFavorites(_query),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());
          final favs = snapshot.data as List<Map<String, dynamic>>;
          return ListView.builder(
            itemCount: favs.length,
            itemBuilder: (c, i) => ListTile(
              title: Text(favs[i]['title'],
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(favs[i]['date']),
              trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () async {
                    await DBHelper.deleteFavorite(favs[i]['id']);
                    setState(() {});
                  }),
              onTap: () => showDialog(
                  context: context,
                  builder: (c) => AlertDialog(
                        title: Text(favs[i]['title']),
                        content: SingleChildScrollView(
                            child: MarkdownBody(data: favs[i]['content'])),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(c),
                              child: const Text("Kapat"))
                        ],
                      )),
            ),
          );
        },
      ),
    );
  }
}
