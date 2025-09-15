import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final _dbName = "braillely_app.db";
  static final _dbVersion = 1;
  static Database? _database;

  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, _dbName);

    if (!await File(path).exists()) {
      ByteData data = await rootBundle.load("assets/database/$_dbName");
      List<int> bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      await File(path).writeAsBytes(bytes, flush: true);
      print("Database copied from assets to runtime folder.");
    }

    return await openDatabase(path, version: _dbVersion);
  }

  // Force update DB from assets
  Future<void> updateDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, _dbName);

    ByteData data = await rootBundle.load("assets/database/$_dbName");
    List<int> bytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );
    await File(path).writeAsBytes(bytes, flush: true);

    print("Runtime database updated from assets.");
  }

  // Get all braille letters
  Future<List<Map<String, dynamic>>> getBrailleLetters() async {
    Database db = await database;
    return await db.query('brailleChart_letters'); // your table name
  }
}
