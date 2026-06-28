import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static Future<Database> database() async {
    return openDatabase(
      join(await getDatabasesPath(), 'ai_chef_pro_v6.db'),
      onCreate: (db, version) {
        return db.execute(
          'CREATE TABLE favorites(id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT, content TEXT, date TEXT)',
        );
      },
      version: 1,
    );
  }

  static Future<void> insertFavorite(String title, String content) async {
    final db = await DBHelper.database();
    await db.insert(
        'favorites',
        {
          'title': title,
          'content': content,
          'date': DateTime.now().toString().substring(0, 16)
        },
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<List<Map<String, dynamic>>> searchFavorites(
      String query) async {
    final db = await DBHelper.database();
    return db.query(
      'favorites',
      where: "title LIKE ?",
      whereArgs: ['%$query%'],
      orderBy: 'id DESC',
    );
  }

  static Future<void> deleteFavorite(int id) async {
    final db = await DBHelper.database();
    await db.delete('favorites', where: 'id = ?', whereArgs: [id]);
  }
}
