import 'dart:convert';
import 'package:boilerplate/features/exercises/data/models/exercise_models.dart';
import 'package:boilerplate/features/quiz/data/models/quiz_models.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../models/grade_model.dart';
import '../models/lesson_model.dart';
import '../models/material_model.dart';
import '../models/shared_product_model.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = join(dir.path, 'study_app.db');
    return await openDatabase(
      path,
      version: 7,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // SCHEMA
  // ═══════════════════════════════════════════════════════════════════════════

  Future<void> _onCreate(Database db, int version) async {
    await _createCoreTables(db);
    await _createGamificationTables(db);
    await _insertDummyData(db);
  }

  Future<void> _createCoreTables(Database db) async {
    await db.execute('''
      CREATE TABLE grades (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        number INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE lessons (
        id INTEGER PRIMARY KEY,
        gradeId INTEGER NOT NULL,
        title TEXT NOT NULL,
        imageUrl TEXT NOT NULL,
        videoUrl TEXT NOT NULL,
        FOREIGN KEY (gradeId) REFERENCES grades (id)
      )
    ''');
    await db.execute('''
      CREATE TABLE lesson_stages (
        id INTEGER PRIMARY KEY,
        lessonId INTEGER NOT NULL,
        stageNumber INTEGER NOT NULL,
        description TEXT NOT NULL,
        imageUrl TEXT NOT NULL,
        FOREIGN KEY (lessonId) REFERENCES lessons (id)
      )
    ''');
    await db.execute('''
      CREATE TABLE shared_products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        uploaderName TEXT NOT NULL,
        gradeId INTEGER NOT NULL,
        gradeName TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        imageUrl TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE materials (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        imageUrl TEXT NOT NULL,
        description TEXT NOT NULL,
        suitableGrades TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE completed_lessons (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        lessonId INTEGER NOT NULL UNIQUE,
        completedAt TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE lesson_materials (
        lessonId INTEGER NOT NULL,
        materialId INTEGER NOT NULL,
        PRIMARY KEY (lessonId, materialId)
      )
    ''');
  }

  Future<void> _createGamificationTables(Database db) async {
    await db.execute('''
      CREATE TABLE quiz_questions (
        id INTEGER PRIMARY KEY,
        lessonTitle TEXT NOT NULL,
        question TEXT NOT NULL,
        type TEXT NOT NULL,
        options TEXT NOT NULL,
        answer TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE quiz_results (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        lessonId INTEGER NOT NULL,
        score INTEGER NOT NULL,
        totalQ INTEGER NOT NULL,
        pointsEarned INTEGER NOT NULL,
        takenAt TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE exercises (
        id INTEGER PRIMARY KEY,
        lessonTitle TEXT NOT NULL,
        type TEXT NOT NULL,
        title TEXT NOT NULL,
        data TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE exercise_results (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        exerciseId INTEGER NOT NULL,
        lessonId INTEGER NOT NULL,
        passed INTEGER NOT NULL,
        pointsEarned INTEGER NOT NULL,
        completedAt TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE user_points (
        id INTEGER PRIMARY KEY,
        totalPoints INTEGER NOT NULL DEFAULT 0,
        currentLevel INTEGER NOT NULL DEFAULT 1
      )
    ''');
    await db.execute('''
      CREATE TABLE earned_badges (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        badgeId TEXT NOT NULL UNIQUE,
        earnedAt TEXT NOT NULL
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS shared_products (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          uploaderName TEXT NOT NULL,
          gradeId INTEGER NOT NULL,
          gradeName TEXT NOT NULL,
          title TEXT NOT NULL,
          description TEXT NOT NULL,
          imageUrl TEXT NOT NULL,
          createdAt TEXT NOT NULL
        )
      ''');
    }
    if (oldVersion < 3) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS materials (
          id INTEGER PRIMARY KEY,
          name TEXT NOT NULL,
          imageUrl TEXT NOT NULL,
          description TEXT NOT NULL,
          suitableGrades TEXT NOT NULL
        )
      ''');
      await _insertDummyMaterials(db);
    }
    if (oldVersion < 4) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS completed_lessons (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          lessonId INTEGER NOT NULL UNIQUE,
          completedAt TEXT NOT NULL
        )
      ''');
      await _insertDummySharedProducts(db);
    }
    if (oldVersion < 5) {
      await _createGamificationTables(db);
      await _insertQuizQuestions(db);
      await _insertExercises(db);
    }
    if (oldVersion < 6) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS lesson_materials (
          lessonId INTEGER NOT NULL,
          materialId INTEGER NOT NULL,
          PRIMARY KEY (lessonId, materialId)
        )
      ''');
      await _insertLessonMaterials(db);
    }
    if (oldVersion < 7) {
      await db.execute('DROP TABLE IF EXISTS quiz_questions');
      await db.execute('DROP TABLE IF EXISTS exercises');
      await db.execute('''
        CREATE TABLE quiz_questions (
          id INTEGER PRIMARY KEY,
          lessonTitle TEXT NOT NULL,
          question TEXT NOT NULL,
          type TEXT NOT NULL,
          options TEXT NOT NULL,
          answer TEXT NOT NULL
        )
      ''');
      await db.execute('''
        CREATE TABLE exercises (
          id INTEGER PRIMARY KEY,
          lessonTitle TEXT NOT NULL,
          type TEXT NOT NULL,
          title TEXT NOT NULL,
          data TEXT NOT NULL
        )
      ''');
      await _insertQuizQuestions(db);
      await _insertExercises(db);
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // SEED DATA
  // ═══════════════════════════════════════════════════════════════════════════

  Future<void> _insertDummyData(Database db) async {
    final existing = await db.query('grades', limit: 1);
    if (existing.isNotEmpty) return;

    final grades = [
      {'id': 1, 'name': '1-sinf', 'number': 1},
      {'id': 2, 'name': '2-sinf', 'number': 2},
      {'id': 3, 'name': '3-sinf', 'number': 3},
      {'id': 4, 'name': '4-sinf', 'number': 4},
    ];
    for (var g in grades) { await db.insert('grades', g); }

    final lessons = [
      {'id': 1, 'gradeId': 1, 'title': 'Baliq', 'imageUrl': 'https://origamiok.com/wp-content/uploads/2024/06/Easy-Origami-Fish-2x3-Featured.webp', 'videoUrl': 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4'},
      {'id': 2, 'gradeId': 1, 'title': 'Uy', 'imageUrl': 'https://origamiok.com/wp-content/uploads/2024/06/Easy-Origami-House-2x3-Featured.webp', 'videoUrl': 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4'},
      {'id': 3, 'gradeId': 1, 'title': 'Qush', 'imageUrl': 'https://origamiok.com/wp-content/uploads/2024/06/Easy-Origami-Bird-2x3-Featured.webp', 'videoUrl': 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4'},
      {'id': 4, 'gradeId': 2, 'title': 'Tovuq', 'imageUrl': 'https://origamiok.com/wp-content/uploads/2024/06/Easy-Origami-Chicken-2x3-Featured.webp', 'videoUrl': 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4'},
      {'id': 5, 'gradeId': 2, 'title': 'Mushuk', 'imageUrl': 'https://origamiok.com/wp-content/uploads/2024/06/Easy-Origami-Cat-2x3-Featured.webp', 'videoUrl': 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4'},
      {'id': 6, 'gradeId': 2, 'title': 'Kema', 'imageUrl': 'https://origamiok.com/wp-content/uploads/2024/06/Easy-Origami-Boat-2x3-Featured.webp', 'videoUrl': 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4'},
      {'id': 7, 'gradeId': 3, 'title': 'Tulki', 'imageUrl': 'https://origamiok.com/wp-content/uploads/2024/06/Easy-Origami-Fox-2x3-Featured.webp', 'videoUrl': 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4'},
      {'id': 8, 'gradeId': 3, 'title': 'Yulduz', 'imageUrl': 'https://origamiok.com/wp-content/uploads/2024/06/Easy-Origami-Star-2x3-Featured.webp', 'videoUrl': 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4'},
      {'id': 9, 'gradeId': 3, 'title': 'Kapalak', 'imageUrl': 'https://origamiok.com/wp-content/uploads/2024/06/Easy-Origami-Butterfly-2x3-Featured.webp', 'videoUrl': 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4'},
      {'id': 10, 'gradeId': 4, 'title': 'Tavus', 'imageUrl': 'https://easyfoldablecreations.com/wp-content/uploads/2024/12/feature-2-water-lily-origami-flower.jpg', 'videoUrl': 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4'},
      {'id': 11, 'gradeId': 4, 'title': 'Gul', 'imageUrl': 'https://easyfoldablecreations.com/wp-content/uploads/2024/12/feature-2-water-lily-origami-flower.jpg', 'videoUrl': 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4'},
      {'id': 12, 'gradeId': 4, 'title': 'Ayiq', 'imageUrl': 'https://origamiok.com/wp-content/uploads/2024/06/Easy-Origami-Bear-2x3-Featured.webp', 'videoUrl': 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4'},
    ];
    for (var l in lessons) { await db.insert('lessons', l); }

    final stageDescByGrade = {
      1: ["Qog'ozni kvadrat shaklida kesib oling. O'lchami 15x15 sm.", "Qog'ozni diagonal bo'ylab yarmiga buking.", "Yuqori burchakni pastga buking va tekislang.", "Yon tomonlarni ichkariga buking va shaklni tuzing."],
      2: ["Qog'ozni kvadrat shaklida kesib oling va tekis qiling.", "Qog'ozni yarmiga buking va chiziq chizing.", "Burchaklarni ichkariga buking va tekislang.", "Yakuniy shaklni tuzing va bezang."],
      3: ["Qog'ozni kvadrat shaklida tayyorlang.", "Qog'ozni diagonal bo'ylab buking.", "Burchaklarni moslashtiring va tekislang.", "Yakuniy shaklni tuzing."],
      4: ["Qog'ozni kvadrat shaklida kesib oling.", "Qog'ozni yarmiga buking va chiziq chizing.", "Burchaklarni ichkariga buking.", "Yakuniy shaklni tuzing va bezang."],
    };

    for (var lesson in lessons) {
      final lessonId = lesson['id'] as int;
      final gradeId = lesson['gradeId'] as int;
      final descs = stageDescByGrade[gradeId]!;
      for (int i = 0; i < 4; i++) {
        await db.insert('lesson_stages', {
          'id': lessonId * 10 + i + 1,
          'lessonId': lessonId,
          'stageNumber': i + 1,
          'description': descs[i],
          'imageUrl': lesson['imageUrl'],
        });
      }
    }

    await _insertDummySharedProducts(db);
    await _insertDummyMaterials(db);
    await _insertQuizQuestions(db);
    await _insertExercises(db);
    await _insertLessonMaterials(db);

    await db.insert('user_points', {'id': 1, 'totalPoints': 0, 'currentLevel': 1});
  }

  Future<void> _insertDummySharedProducts(Database db) async {
    final ex = await db.query('shared_products', limit: 1);
    if (ex.isNotEmpty) return;
    final products = [
      {'uploaderName': 'Ali', 'gradeId': 1, 'gradeName': '1-sinf', 'title': 'Baliq', 'description': "Men birinchi marta baliq yasadim!", 'imageUrl': 'https://origamiok.com/wp-content/uploads/2024/06/Easy-Origami-Fish-2x3-Featured.webp', 'createdAt': DateTime.now().subtract(const Duration(days: 2)).toIso8601String()},
      {'uploaderName': 'Zarina', 'gradeId': 1, 'gradeName': '1-sinf', 'title': 'Uy', 'description': "Mening uyim juda chiroyli!", 'imageUrl': 'https://origamiok.com/wp-content/uploads/2024/06/Easy-Origami-House-2x3-Featured.webp', 'createdAt': DateTime.now().subtract(const Duration(days: 1)).toIso8601String()},
      {'uploaderName': 'Bobur', 'gradeId': 2, 'gradeName': '2-sinf', 'title': 'Mushuk', 'description': "Mushuk yasash oson edi!", 'imageUrl': 'https://origamiok.com/wp-content/uploads/2024/06/Easy-Origami-Cat-2x3-Featured.webp', 'createdAt': DateTime.now().subtract(const Duration(hours: 5)).toIso8601String()},
      {'uploaderName': 'Dilshoda', 'gradeId': 3, 'gradeName': '3-sinf', 'title': 'Kapalak', 'description': "Rang-barang qog'oz ishlatdim.", 'imageUrl': 'https://origamiok.com/wp-content/uploads/2024/06/Easy-Origami-Butterfly-2x3-Featured.webp', 'createdAt': DateTime.now().subtract(const Duration(hours: 2)).toIso8601String()},
    ];
    for (var p in products) { await db.insert('shared_products', p); }
  }

  Future<void> _insertDummyMaterials(Database db) async {
    final ex = await db.query('materials', limit: 1);
    if (ex.isNotEmpty) return;
    final mats = [
      {'id': 1, 'name': "Rangli qog'oz", 'imageUrl': 'https://images.unsplash.com/photo-1586075010923-2dd4570fb338?w=400', 'description': "Rang-barang qog'oz", 'suitableGrades': jsonEncode([1, 2, 3, 4])},
      {'id': 2, 'name': "Oq qog'oz", 'imageUrl': 'https://images.unsplash.com/photo-1586075010923-2dd4570fb338?w=400', 'description': "Oddiy oq qog'oz", 'suitableGrades': jsonEncode([1, 2, 3, 4])},
      {'id': 3, 'name': 'Qaychi', 'imageUrl': 'https://images.unsplash.com/photo-1586075010923-2dd4570fb338?w=400', 'description': 'Xavfsiz qaychi', 'suitableGrades': jsonEncode([2, 3, 4])},
      {'id': 4, 'name': 'Yelim', 'imageUrl': 'https://images.unsplash.com/photo-1586075010923-2dd4570fb338?w=400', 'description': "Qog'oz yelimi", 'suitableGrades': jsonEncode([3, 4])},
      {'id': 5, 'name': 'Rangli qalamlar', 'imageUrl': 'https://images.unsplash.com/photo-1586075010923-2dd4570fb338?w=400', 'description': 'Bezash uchun rangli qalamlar', 'suitableGrades': jsonEncode([1, 2, 3, 4])},
      {'id': 6, 'name': "Qalin qog'oz", 'imageUrl': 'https://images.unsplash.com/photo-1586075010923-2dd4570fb338?w=400', 'description': "Qalin qog'oz", 'suitableGrades': jsonEncode([3, 4])},
    ];
    for (var m in mats) { await db.insert('materials', m); }
  }

  // materialId corresponds to LocalMaterialsService folder order:
  // 1=qogoz, 2=rangli_qogoz, 3=qaychi, 4=yelim, 5=qalam, 6=flomaster, 7=lineyka, 8=ochirgich
  Future<void> _insertLessonMaterials(Database db) async {
    final ex = await db.query('lesson_materials', limit: 1);
    if (ex.isNotEmpty) return;
    final rows = [
      // Lesson 1: Baliq (Fish) — paper, colored paper, pencils
      {'lessonId': 1, 'materialId': 1},
      {'lessonId': 1, 'materialId': 2},
      {'lessonId': 1, 'materialId': 5},
      // Lesson 2: Uy (House) — paper, colored paper, pencils
      {'lessonId': 2, 'materialId': 1},
      {'lessonId': 2, 'materialId': 2},
      {'lessonId': 2, 'materialId': 5},
      // Lesson 3: Qush (Bird) — colored paper, scissors, pencils
      {'lessonId': 3, 'materialId': 2},
      {'lessonId': 3, 'materialId': 3},
      {'lessonId': 3, 'materialId': 5},
      // Lesson 4: Tovuq (Chicken) — colored paper, scissors, glue
      {'lessonId': 4, 'materialId': 2},
      {'lessonId': 4, 'materialId': 3},
      {'lessonId': 4, 'materialId': 4},
      // Lesson 5: Mushuk (Cat) — colored paper, pencils, markers
      {'lessonId': 5, 'materialId': 2},
      {'lessonId': 5, 'materialId': 5},
      {'lessonId': 5, 'materialId': 6},
      // Lesson 6: Kema (Boat) — paper, colored paper, scissors
      {'lessonId': 6, 'materialId': 1},
      {'lessonId': 6, 'materialId': 2},
      {'lessonId': 6, 'materialId': 3},
      // Lesson 7: Tulki (Fox) — colored paper, scissors, glue
      {'lessonId': 7, 'materialId': 2},
      {'lessonId': 7, 'materialId': 3},
      {'lessonId': 7, 'materialId': 4},
      // Lesson 8: Yulduz (Star) — colored paper, scissors, glue
      {'lessonId': 8, 'materialId': 2},
      {'lessonId': 8, 'materialId': 3},
      {'lessonId': 8, 'materialId': 4},
      // Lesson 9: Kapalak (Butterfly) — colored paper, glue, pencils
      {'lessonId': 9, 'materialId': 2},
      {'lessonId': 9, 'materialId': 4},
      {'lessonId': 9, 'materialId': 5},
      // Lesson 10: Tavus (Peacock) — colored paper, scissors, glue, markers
      {'lessonId': 10, 'materialId': 2},
      {'lessonId': 10, 'materialId': 3},
      {'lessonId': 10, 'materialId': 4},
      {'lessonId': 10, 'materialId': 6},
      // Lesson 11: Gul (Flower) — colored paper, scissors, glue
      {'lessonId': 11, 'materialId': 2},
      {'lessonId': 11, 'materialId': 3},
      {'lessonId': 11, 'materialId': 4},
      // Lesson 12: Ayiq (Bear) — colored paper, scissors, glue, pencils
      {'lessonId': 12, 'materialId': 2},
      {'lessonId': 12, 'materialId': 3},
      {'lessonId': 12, 'materialId': 4},
      {'lessonId': 12, 'materialId': 5},
    ];
    for (final row in rows) {
      await db.insert('lesson_materials', row, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
  }

  Future<void> _insertQuizQuestions(Database db) async {
    final ex = await db.query('quiz_questions', limit: 1);
    if (ex.isNotEmpty) return;

    // Each entry: [id, lessonTitle, question, type, optionsJson, answerJson]
    final questions = [
      // ── Archa yasash ──
      [101, 'Archa yasash', "Archa yasash uchun qog'oz qanday shaklda kesiladi?", 'singleChoice', '["Kvadrat","Doira","Uchburchak","Oval"]', '0'],
      [102, 'Archa yasash', "Archa qanday rangda bo'ladi?", 'singleChoice', '["Yashil","Qizil","Ko\'k","Sariq"]', '0'],
      [103, 'Archa yasash', "Archa yasashda qaysi materiallar kerak? (Ikki javob)", 'multipleChoice', '["Yashil qog\'oz","Qaychi","Suv","Kompyuter"]', '[0,1]'],
      // ── Qushcha ──
      [201, 'Qushcha', "Qushcha yasashda qog'oz qanday buklash kerak?", 'singleChoice', '["Diagonal","Gorizontal","Vertikal","Dumaloq"]', '0'],
      [202, 'Qushcha', "Qushning asosiy qismi qaysi?", 'singleChoice', '["Qanotlar","Dum","Ko\'z","Tumshug\'"]', '0'],
      [203, 'Qushcha', "Qushcha yasashda muhim qadamlar? (Ikki javob)", 'multipleChoice', '["Diagonal buklash","Qanotlarni shakllantirish","Suv qo\'shish","Kesish"]', '[0,1]'],
      // ── Tipratikan ──
      [301, 'Tipratikan', "Tipratikan tanasini nima o'raydi?", 'singleChoice', '["Tikanlar","Patlar","Tangachalar","Jun"]', '0'],
      [302, 'Tipratikan', "Tipratikan xavf tug'ilganda nima qiladi?", 'singleChoice', '["O\'ralib oladi","Qochadi","Hujum qiladi","Uxlab qoladi"]', '0'],
      [303, 'Tipratikan', "Tipratikan yasashda zarur materiallar? (Ikki javob)", 'multipleChoice', '["Qog\'oz","Qaychi","Suv","Televizor"]', '[0,1]'],
      // ── Uy ──
      [401, 'Uy', "Uy yasashda tom qanday shaklda hosil qilinadi?", 'singleChoice', '["Uchburchak","Kvadrat","Doira","Oval"]', '0'],
      [402, 'Uy', "Uy yasashda birinchi qadam nima?", 'singleChoice', '["Qog\'ozni buklash","Rasm chizish","Qaychi ishlatish","Yelim qo\'yish"]', '0'],
      [403, 'Uy', "Uy yasashda zarur narsalar? (Ikki javob)", 'multipleChoice', '["Kvadrat qog\'oz","Buklash","Suv","Stol"]', '[0,1]'],
      // ── Afsonaviy Qahramonlar ──
      [501, 'Afsonaviy Qahramonlar', "Afsonaviy qahramonlar nima bilan qurollangan?", 'singleChoice', '["Qilich va qalqon","Kitob","Kalit","Qaychi"]', '0'],
      [502, 'Afsonaviy Qahramonlar', "Qog'ozdan qahramon yasashda asosiy qism nima?", 'singleChoice', '["Tana shakli","Oyoq","Soch","Qo\'lqop"]', '0'],
      [503, 'Afsonaviy Qahramonlar', "Qahramon yasashda muhim qadamlar? (Ikki javob)", 'multipleChoice', '["Asosiy shakl yaratish","Bezash","Suv qo\'shish","Qizitish"]', '[0,1]'],
      // ── Doiralardan Jonivorlar Yasash ──
      [601, 'Doiralardan Jonivorlar Yasash', "Doiralardan jonivor yasashda asosiy shakl nima?", 'singleChoice', '["Doira","Kvadrat","Uchburchak","Yulduz"]', '0'],
      [602, 'Doiralardan Jonivorlar Yasash', "Turli o'lchamdagi doiralar nima uchun kerak?", 'singleChoice', '["Tana va bosh uchun","Faqat bezash uchun","Ranglash uchun","Kesish uchun"]', '0'],
      [603, 'Doiralardan Jonivorlar Yasash', "Bu darsda qaysi materiallar ishlatiladi? (Ikki javob)", 'multipleChoice', '["Rangli qog\'oz","Qaychi","Suv","Kompyuter"]', '[0,1]'],
      // ── Frog ──
      [701, 'Frog', "Baqa yasashda qaysi rang qog'oz ishlatiladi?", 'singleChoice', '["Yashil","Sariq","Qizil","Ko\'k"]', '0'],
      [702, 'Frog', "Baqa qanday harakat qiladi?", 'singleChoice', '["Sakraydi","Uchadi","Suzadi","Yuguradi"]', '0'],
      [703, 'Frog', "Baqa yasashda muhim qadamlar? (Ikki javob)", 'multipleChoice', '["Orqa oyoqlarni shakllantirish","Diagonal buklash","Suv qo\'shish","Qizitish"]', '[0,1]'],
      // ── Garoyib Sakkizoyoq ──
      [801, 'Garoyib Sakkizoyoq', "Sakkizoyoqning nechta oyog'i bor?", 'singleChoice', '["8","6","4","10"]', '0'],
      [802, 'Garoyib Sakkizoyoq', "Sakkizoyoq qanday hayvon?", 'singleChoice', '["Dengiz hayvoni","O\'rmon hayvoni","Cho\'l hayvoni","Tog\' hayvoni"]', '0'],
      [803, 'Garoyib Sakkizoyoq', "Sakkizoyoq yasashda muhim qismlar? (Ikki javob)", 'multipleChoice', '["Dumaloq tana","Sakkizta oyoq","Qanotlar","Tikanlar"]', '[0,1]'],
      // ── Kuz Mavsumi ──
      [901, 'Kuz Mavsumi', "Kuz faslida daraxt barglari qanday rangga kiradi?", 'singleChoice', '["Sariq va qizil","Yashil","Ko\'k","Oq"]', '0'],
      [902, 'Kuz Mavsumi', "Kuz mavsumida qanday hodisa sodir bo'ladi?", 'singleChoice', '["Barglar to\'kiladi","Gul ochadi","Qor yog\'adi","Uy quriladi"]', '0'],
      [903, 'Kuz Mavsumi', "Kuz manzarasi uchun qaysi ranglar kerak? (Ikki javob)", 'multipleChoice', '["Sariq qog\'oz","Qizil qog\'oz","Ko\'k qog\'oz","Oq qog\'oz"]', '[0,1]'],
      // ── Tipratikon ──
      [1001, 'Tipratikon', "Tipratikon tanasi qanday rang?", 'singleChoice', '["Jigarrang","Yashil","Qizil","Ko\'k"]', '0'],
      [1002, 'Tipratikon', "Tipratikon tikanlarining vazifasi nima?", 'singleChoice', '["Himoya qilish","Uchish","Suzish","Ovqatlanish"]', '0'],
      [1003, 'Tipratikon', "Tipratikon yasashda zarur qadamlar? (Ikki javob)", 'multipleChoice', '["Oval shakl kesish","Tikanlar qo\'shish","Suv qo\'shish","Pishirish"]', '[0,1]'],
      // ── Toshbaqa ──
      [1101, 'Toshbaqa', "Toshbaqaning asosiy himoya vositasi nima?", 'singleChoice', '["Qobig\'i","Tikanlar","Siyoh","Tez yugurish"]', '0'],
      [1102, 'Toshbaqa', "Toshbaqa qanday yuradi?", 'singleChoice', '["Sekin","Tez","Sakrab","Uchib"]', '0'],
      [1103, 'Toshbaqa', "Toshbaqa yasashda muhim qismlar? (Ikki javob)", 'multipleChoice', '["Yumaloq qobiq","Oyoqlar","Qanotlar","Tikanlar"]', '[0,1]'],
      // ── Tovus ──
      [1201, 'Tovus', "Tovus qanday rang patlariga ega?", 'singleChoice', '["Ko\'k va yashil","Qizil","Sariq","Oq"]', '0'],
      [1202, 'Tovus', "Tovus qanday xususiyati bilan mashhur?", 'singleChoice', '["Chiroyli patlari","Tez uchishi","Qo\'shiq aytishi","Kuchli bo\'lishi"]', '0'],
      [1203, 'Tovus', "Tovus yasashda muhim qismlar? (Ikki javob)", 'multipleChoice', '["Dum patlarini shakllantirish","Ko\'k qog\'oz","Suv","Qizitish"]', '[0,1]'],
      // ── Asalari Mushukcha ──
      [1301, 'Asalari Mushukcha', "Asalari qanday rang bo'ladi?", 'singleChoice', '["Sariq-qora","Ko\'k-oq","Qizil-yashil","Jigarrang"]', '0'],
      [1302, 'Asalari Mushukcha', "Asalari nima ishlab chiqaradi?", 'singleChoice', '["Asal","Suv","Meva","O\'t"]', '0'],
      [1303, 'Asalari Mushukcha', "Asalari mushukcha yasashda zarur ranglar? (Ikki javob)", 'multipleChoice', '["Sariq qog\'oz","Qora qog\'oz","Ko\'k qog\'oz","Qizil qog\'oz"]', '[0,1]'],
      // ── Xonqizi ──
      [1401, 'Xonqizi', "Xonqizi qanday rang?", 'singleChoice', '["Qizil nuqtali","Yashil","Ko\'k","Sariq"]', '0'],
      [1402, 'Xonqizi', "Xonqizining tanasidagi qora nuqtalar qanday vazifa o'taydi?", 'singleChoice', '["Bezak va himoya","Uchish uchun","Oziqlanish uchun","Yurish uchun"]', '0'],
      [1403, 'Xonqizi', "Xonqizi yasashda zarur ranglar? (Ikki javob)", 'multipleChoice', '["Qizil qog\'oz","Qora qog\'oz","Ko\'k qog\'oz","Yashil qog\'oz"]', '[0,1]'],
    ];

    for (final q in questions) {
      await db.insert('quiz_questions', {
        'id': q[0],
        'lessonTitle': q[1],
        'question': q[2],
        'type': q[3],
        'options': q[4],
        'answer': q[5],
      });
    }
  }

  Future<void> _insertExercises(Database db) async {
    final ex = await db.query('exercises', limit: 1);
    if (ex.isNotEmpty) return;

    String enc(Map<String, dynamic> m) => jsonEncode(m);

    final exercises = [
      // ── Archa yasash ──
      {'id': 11, 'lessonTitle': 'Archa yasash', 'type': 'ordering', 'title': "Archa yasash tartibini joylashtiring", 'data': enc({'prompt': "Archa yasash qadamlarini to'g'ri tartibda joylashtiring:", 'items': ["Yashil qog'oz tayyorlang", "Diagonal bo'ylab buklang", "Uchburchak shaklidan shoxlarni hosil qiling", "Archa shaklini tuzing va bezang"]})},
      {'id': 12, 'lessonTitle': 'Archa yasash', 'type': 'matching', 'title': "Archa qismlarini moslashtiring", 'data': enc({'prompt': "Archa qismlari va ularning tavsifini moslashtiring:", 'pairs': [{'left': "Tanasi", 'right': "Pastki keng qism"}, {'left': "Shoxlar", 'right': "Yonga chiqgan qismlar"}, {'left': "Uchi", 'right': "Eng yuqori nuqta"}, {'left': "Bezaklar", 'right': "Yulduzcha va shamdanlar"}]})},
      // ── Qushcha ──
      {'id': 21, 'lessonTitle': 'Qushcha', 'type': 'ordering', 'title': "Qushcha yasash tartibini joylashtiring", 'data': enc({'prompt': "Qushcha yasash qadamlarini to'g'ri tartibda joylashtiring:", 'items': ["Kvadrat qog'oz tayyorlang", "Diagonal bo'ylab ikkiga buklang", "Qanotlarni shakllantiring", "Tumshug' va quyruqni bering"]})},
      {'id': 22, 'lessonTitle': 'Qushcha', 'type': 'matching', 'title': "Qush qismlarini moslashtiring", 'data': enc({'prompt': "Qush qismlari va ularning vazifasini moslashtiring:", 'pairs': [{'left': "Qanotlar", 'right': "Uchish uchun"}, {'left': "Tumshug'", 'right': "Oziqlanish uchun"}, {'left': "Quyruq", 'right': "Muvozanat uchun"}, {'left': "Ko'zlari", 'right': "Ko'rish uchun"}]})},
      // ── Tipratikan ──
      {'id': 31, 'lessonTitle': 'Tipratikan', 'type': 'ordering', 'title': "Tipratikan yasash tartibini joylashtiring", 'data': enc({'prompt': "Tipratikan yasash qadamlarini to'g'ri tartibda joylashtiring:", 'items': ["Kvadrat qog'oz tayyorlang", "Yarmiga buklang va burchaklarni shakllantiring", "Tikanlarni kesib qo'shing", "Tipratikan shaklini tuzing"]})},
      {'id': 32, 'lessonTitle': 'Tipratikan', 'type': 'matching', 'title': "Tipratikan qismlarini moslashtiring", 'data': enc({'prompt': "Tipratikan qismlari va ularning vazifasini moslashtiring:", 'pairs': [{'left': "Tikanlar", 'right': "Himoya qilish uchun"}, {'left': "Burni", 'right': "Hid bilish uchun"}, {'left': "Ko'zlari", 'right': "Ko'rish uchun"}, {'left': "Oyoqlari", 'right': "Yurish uchun"}]})},
      // ── Uy ──
      {'id': 41, 'lessonTitle': 'Uy', 'type': 'ordering', 'title': "Uy yasash tartibini joylashtiring", 'data': enc({'prompt': "Uy yasash qadamlarini to'g'ri tartibda joylashtiring:", 'items': ["Kvadrat qog'oz tayyorlang", "Yarmiga buklang", "Tom qismini uchburchak shaklida shakllantiring", "Devor va tomi ajrating"]})},
      {'id': 42, 'lessonTitle': 'Uy', 'type': 'matching', 'title': "Uy qismlarini moslashtiring", 'data': enc({'prompt': "Uy qismlari va ularning o'rnini moslashtiring:", 'pairs': [{'left': "Tom", 'right': "Yuqori qism"}, {'left': "Devor", 'right': "Yon tomonlar"}, {'left': "Eshik", 'right': "Kirish joyi"}, {'left': "Deraza", 'right': "Yorug'lik kiradi"}]})},
      // ── Afsonaviy Qahramonlar ──
      {'id': 51, 'lessonTitle': 'Afsonaviy Qahramonlar', 'type': 'ordering', 'title': "Qahramon yasash tartibini joylashtiring", 'data': enc({'prompt': "Qog'ozdan qahramon yasash qadamlarini to'g'ri tartibda joylashtiring:", 'items': ["Qog'ozdan asosiy shakl belgilang", "Tanani buklang va shakllantiring", "Bosh va qo'llarni qo'shing", "Qahramonni bezang va ranglashtiring"]})},
      {'id': 52, 'lessonTitle': 'Afsonaviy Qahramonlar', 'type': 'matching', 'title': "Qahramon anjomlarini moslashtiring", 'data': enc({'prompt': "Qahramon anjomlarini ularning vazifasi bilan moslashtiring:", 'pairs': [{'left': "Qilich", 'right': "Qurol"}, {'left': "Qalqon", 'right': "Himoya vositasi"}, {'left': "Kiyim", 'right': "Libos"}, {'left': "Toj", 'right': "Bosh kiyimi"}]})},
      // ── Doiralardan Jonivorlar Yasash ──
      {'id': 61, 'lessonTitle': 'Doiralardan Jonivorlar Yasash', 'type': 'ordering', 'title': "Jonivor yasash tartibini joylashtiring", 'data': enc({'prompt': "Doiralardan jonivor yasash qadamlarini to'g'ri tartibda joylashtiring:", 'items': ["Turli o'lchamdagi doiralar kesib oling", "Doiralarni bir-biriga joylashtiring", "Bosh, tana va qo'shimcha qismlarni biriktiring", "Jonivorni bezang"]})},
      {'id': 62, 'lessonTitle': 'Doiralardan Jonivorlar Yasash', 'type': 'matching', 'title': "Doira qismlarini moslashtiring", 'data': enc({'prompt': "Doira shakllari va ularning vazifasini moslashtiring:", 'pairs': [{'left': "Katta doira", 'right': "Tana"}, {'left': "Kichik doira", 'right': "Bosh"}, {'left': "Oval", 'right': "Quloq yoki oyoq"}, {'left': "Chiziq", 'right': "Mo'ylov yoki dum"}]})},
      // ── Frog ──
      {'id': 71, 'lessonTitle': 'Frog', 'type': 'ordering', 'title': "Baqa yasash tartibini joylashtiring", 'data': enc({'prompt': "Baqa yasash qadamlarini to'g'ri tartibda joylashtiring:", 'items': ["Yashil kvadrat qog'oz tayyorlang", "Diagonal va gorizontal chiziqlar buklang", "Baqaning orqa oyoqlarini shakllantiring", "Ko'z va og'izni qo'shing"]})},
      {'id': 72, 'lessonTitle': 'Frog', 'type': 'matching', 'title': "Baqa qismlarini moslashtiring", 'data': enc({'prompt': "Baqa qismlari va ularning vazifasini moslashtiring:", 'pairs': [{'left': "Orqa oyoqlar", 'right': "Sakrash uchun"}, {'left': "Ko'zlari", 'right': "Ko'rish uchun"}, {'left': "Tili", 'right': "Ov qilish uchun"}, {'left': "Terisi", 'right': "Himoya qilish uchun"}]})},
      // ── Garoyib Sakkizoyoq ──
      {'id': 81, 'lessonTitle': 'Garoyib Sakkizoyoq', 'type': 'ordering', 'title': "Sakkizoyoq yasash tartibini joylashtiring", 'data': enc({'prompt': "Sakkizoyoq yasash qadamlarini to'g'ri tartibda joylashtiring:", 'items': ["Kvadrat qog'oz tayyorlang", "Asosiy dumaloq shaklni shakllantiring", "Sakkizta oyoqni kesib qo'shing", "Ko'z va yuzni bezang"]})},
      {'id': 82, 'lessonTitle': 'Garoyib Sakkizoyoq', 'type': 'matching', 'title': "Sakkizoyoq qismlarini moslashtiring", 'data': enc({'prompt': "Sakkizoyoq qismlari va ularning vazifasini moslashtiring:", 'pairs': [{'left': "Sakkizta oyoq", 'right': "Harakat qilish uchun"}, {'left': "Ko'zlari", 'right': "Ko'rish uchun"}, {'left': "Tanasi", 'right': "Asosiy qism"}, {'left': "Siyoh", 'right': "Himoya suyuqligi"}]})},
      // ── Kuz Mavsumi ──
      {'id': 91, 'lessonTitle': 'Kuz Mavsumi', 'type': 'ordering', 'title': "Kuz manzarasini yasash tartibini joylashtiring", 'data': enc({'prompt': "Kuz manzarasini yasash qadamlarini to'g'ri tartibda joylashtiring:", 'items': ["Sariq, qizil va to'q sariq qog'ozlar tayyorlang", "Barglarni turli shaklda kesib oling", "Kuz manzarasini tuzib, barglarni joylashtiring", "Daraxt va barg rasmini bezang"]})},
      {'id': 92, 'lessonTitle': 'Kuz Mavsumi', 'type': 'matching', 'title': "Kuz barglarini moslashtiring", 'data': enc({'prompt': "Barg ranglari va ularning ma'nosini moslashtiring:", 'pairs': [{'left': "Sariq barg", 'right': "Oltin kuz"}, {'left': "Qizil barg", 'right': "Atirgul rangidek"}, {'left': "Jigarrang barg", 'right': "To'kilgan barg"}, {'left': "Yashil barg", 'right': "Hali to'kilmagan"}]})},
      // ── Tipratikon ──
      {'id': 101, 'lessonTitle': 'Tipratikon', 'type': 'ordering', 'title': "Tipratikon yasash tartibini joylashtiring", 'data': enc({'prompt': "Tipratikon yasash qadamlarini to'g'ri tartibda joylashtiring:", 'items': ["Jigarrang qog'oz tayyorlang", "Oval shaklida kesib oling", "Tikanlarni alohida kesib qo'shing", "Ko'z, burun va og'izni bezang"]})},
      {'id': 102, 'lessonTitle': 'Tipratikon', 'type': 'matching', 'title': "Tipratikon qismlarini moslashtiring", 'data': enc({'prompt': "Tipratikon qismlari va ularning vazifasini moslashtiring:", 'pairs': [{'left': "Jigarrang tana", 'right': "Asosiy rang"}, {'left': "O'tkir tikanlar", 'right': "Himoya qilish"}, {'left': "Kichik ko'zlar", 'right': "Ko'rish"}, {'left': "Uzoq burun", 'right': "Hid bilish"}]})},
      // ── Toshbaqa ──
      {'id': 111, 'lessonTitle': 'Toshbaqa', 'type': 'ordering', 'title': "Toshbaqa yasash tartibini joylashtiring", 'data': enc({'prompt': "Toshbaqa yasash qadamlarini to'g'ri tartibda joylashtiring:", 'items': ["Yashil qog'oz tayyorlang", "Yumaloq qobiq shaklini kesib oling", "Bosh va to'rtta oyoqni qo'shing", "Qobiq naqshini chizing va bezang"]})},
      {'id': 112, 'lessonTitle': 'Toshbaqa', 'type': 'matching', 'title': "Toshbaqa qismlarini moslashtiring", 'data': enc({'prompt': "Toshbaqa qismlari va ularning vazifasini moslashtiring:", 'pairs': [{'left': "Qobiq", 'right': "Himoya qiluvchi"}, {'left': "Oyoqlar", 'right': "Sekin yurish uchun"}, {'left': "Bosh", 'right': "Yo'nalish beradi"}, {'left': "Dum", 'right': "Muvozanat uchun"}]})},
      // ── Tovus ──
      {'id': 121, 'lessonTitle': 'Tovus', 'type': 'ordering', 'title': "Tovus yasash tartibini joylashtiring", 'data': enc({'prompt': "Tovus yasash qadamlarini to'g'ri tartibda joylashtiring:", 'items': ["Ko'k va yashil rangli qog'oz tayyorlang", "Tana va boshni shakllantiring", "Dum patlarini yelpig'ich shaklida buklang", "Patlar ustiga naqsh chizing va bezang"]})},
      {'id': 122, 'lessonTitle': 'Tovus', 'type': 'matching', 'title': "Tovus qismlarini moslashtiring", 'data': enc({'prompt': "Tovus xususiyatlari va ularning tavsifini moslashtiring:", 'pairs': [{'left': "Ko'k patlar", 'right': "Asosiy rang"}, {'left': "Xalqa naqshi", 'right': "Pat bezagi"}, {'left': "Uzun dum", 'right': "Chiroyli ko'rinish"}, {'left': "Boshidagi toj", 'right': "Qush bezagi"}]})},
      // ── Asalari Mushukcha ──
      {'id': 131, 'lessonTitle': 'Asalari Mushukcha', 'type': 'ordering', 'title': "Asalari mushukcha yasash tartibini joylashtiring", 'data': enc({'prompt': "Asalari mushukcha yasash qadamlarini to'g'ri tartibda joylashtiring:", 'items': ["Sariq va qora rangli qog'oz tayyorlang", "Mushukcha shaklini buklang", "Asalari chizgilarini qo'shing", "Mo'ylov va qanotlarni bezang"]})},
      {'id': 132, 'lessonTitle': 'Asalari Mushukcha', 'type': 'matching', 'title': "Asalari mushukcha qismlarini moslashtiring", 'data': enc({'prompt': "Asalari mushukcha qismlari va ularning tavsifini moslashtiring:", 'pairs': [{'left': "Sariq rang", 'right': "Asalari rangi"}, {'left': "Qora chiziqlar", 'right': "Asalari naqshi"}, {'left': "Mushuk quloqlari", 'right': "Uchburchak shakl"}, {'left': "Qanotlar", 'right': "Uchish uchun"}]})},
      // ── Xonqizi ──
      {'id': 141, 'lessonTitle': 'Xonqizi', 'type': 'ordering', 'title': "Xonqizi yasash tartibini joylashtiring", 'data': enc({'prompt': "Xonqizi yasash qadamlarini to'g'ri tartibda joylashtiring:", 'items': ["Qizil va qora rangli qog'oz tayyorlang", "Yumaloq qizil tana shakli kesib oling", "Qora nuqtalarni qo'shing", "Bosh, ko'z va oyoqlarni bezang"]})},
      {'id': 142, 'lessonTitle': 'Xonqizi', 'type': 'matching', 'title': "Xonqizi qismlarini moslashtiring", 'data': enc({'prompt': "Xonqizi qismlari va ularning vazifasini moslashtiring:", 'pairs': [{'left': "Qizil tana", 'right': "Asosiy rang"}, {'left': "Qora nuqtalar", 'right': "Tana bezagi"}, {'left': "Kichik oyoqlar", 'right': "Yurish uchun"}, {'left': "Antenalar", 'right': "Sezish uchun"}]})},
    ];

    for (final e in exercises) {
      await db.insert('exercises', e);
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // CORE QUERIES (existing)
  // ═══════════════════════════════════════════════════════════════════════════

  Future<List<GradeModel>> getAllGrades() async {
    final db = await database;
    final maps = await db.query('grades', orderBy: 'number');
    return maps.map((m) => GradeModel.fromJson(m)).toList();
  }

  Future<List<LessonModel>> getLessonsByGrade(int gradeId) async {
    final db = await database;
    final lessonMaps = await db.query('lessons', where: 'gradeId = ?', whereArgs: [gradeId]);
    final lessons = <LessonModel>[];
    for (final lm in lessonMaps) {
      final lessonId = lm['id'] as int;
      final stageMaps = await db.query('lesson_stages', where: 'lessonId = ?', whereArgs: [lessonId], orderBy: 'stageNumber');
      final stages = stageMaps.map((s) => LessonStage.fromJson(s)).toList();
      lessons.add(LessonModel.fromJson({...lm, 'stages': stages.map((s) => s.toJson()).toList()}));
    }
    return lessons;
  }

  Future<LessonModel?> getLessonById(int lessonId) async {
    final db = await database;
    final lessonMaps = await db.query('lessons', where: 'id = ?', whereArgs: [lessonId], limit: 1);
    if (lessonMaps.isEmpty) return null;
    final stageMaps = await db.query('lesson_stages', where: 'lessonId = ?', whereArgs: [lessonId], orderBy: 'stageNumber');
    final stages = stageMaps.map((s) => LessonStage.fromJson(s)).toList();
    return LessonModel.fromJson({...lessonMaps.first, 'stages': stages.map((s) => s.toJson()).toList()});
  }

  Future<int> insertSharedProduct(SharedProductModel product) async {
    final db = await database;
    return await db.insert('shared_products', {
      'uploaderName': product.uploaderName, 'gradeId': product.gradeId,
      'gradeName': product.gradeName, 'title': product.title,
      'description': product.description, 'imageUrl': product.imageUrl,
      'createdAt': product.createdAt.toIso8601String(),
    });
  }

  Future<List<SharedProductModel>> getAllSharedProducts() async {
    final db = await database;
    final maps = await db.query('shared_products', orderBy: 'createdAt DESC');
    return maps.map((m) => SharedProductModel.fromJson({...m})).toList();
  }

  Future<List<SharedProductModel>> getSharedProductsByGrade(int gradeId) async {
    final db = await database;
    final maps = await db.query('shared_products', where: 'gradeId = ?', whereArgs: [gradeId], orderBy: 'createdAt DESC');
    return maps.map((m) => SharedProductModel.fromJson({...m})).toList();
  }

  Future<List<MaterialModel>> getAllMaterials() async {
    final db = await database;
    final maps = await db.query('materials');
    return maps.map((m) {
      final grades = (jsonDecode(m['suitableGrades'] as String) as List).cast<int>();
      return MaterialModel.fromJson({...m, 'suitableGrades': grades});
    }).toList();
  }

  Future<List<MaterialModel>> getMaterialsByGrade(int gradeId) async {
    final all = await getAllMaterials();
    return all.where((m) => m.suitableGrades.contains(gradeId)).toList();
  }

  Future<List<MaterialModel>> getCommonMaterials() async {
    final all = await getAllMaterials();
    return all.where((m) => m.suitableGrades.length >= 3).toList();
  }

  Future<void> markLessonAsCompleted(int lessonId) async {
    final db = await database;
    await db.insert('completed_lessons', {'lessonId': lessonId, 'completedAt': DateTime.now().toIso8601String()}, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<bool> isLessonCompleted(int lessonId) async {
    final db = await database;
    final r = await db.query('completed_lessons', where: 'lessonId = ?', whereArgs: [lessonId], limit: 1);
    return r.isNotEmpty;
  }

  Future<int> getCompletedLessonsCount() async {
    final db = await database;
    final r = await db.rawQuery('SELECT COUNT(*) as c FROM completed_lessons');
    return r.first['c'] as int;
  }

  Future<int> getTotalLessonsCount() async {
    final db = await database;
    final r = await db.rawQuery('SELECT COUNT(*) as c FROM lessons');
    return r.first['c'] as int;
  }

  Future<Set<int>> getAllCompletedLessonIds() async {
    final db = await database;
    final r = await db.query('completed_lessons', columns: ['lessonId']);
    return r.map((row) => row['lessonId'] as int).toSet();
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // QUIZ QUERIES
  // ═══════════════════════════════════════════════════════════════════════════

  Future<List<QuizQuestion>> getQuizForLesson(String lessonTitle) async {
    final db = await database;
    final maps = await db.query('quiz_questions', where: 'lessonTitle = ?', whereArgs: [lessonTitle]);
    return maps.map((m) => QuizQuestion.fromJson(m)).toList();
  }

  Future<void> insertQuizResult(int lessonId, int score, int totalQ, int pointsEarned) async {
    final db = await database;
    await db.insert('quiz_results', {
      'lessonId': lessonId, 'score': score, 'totalQ': totalQ,
      'pointsEarned': pointsEarned, 'takenAt': DateTime.now().toIso8601String(),
    });
  }

  Future<List<QuizResult>> getRecentQuizResults({int limit = 5}) async {
    final db = await database;
    final maps = await db.query('quiz_results', orderBy: 'takenAt DESC', limit: limit);
    return maps.map((m) => QuizResult.fromJson(m)).toList();
  }

  Future<bool> hasCompletedQuiz(int lessonId) async {
    final db = await database;
    final r = await db.query('quiz_results', where: 'lessonId = ?', whereArgs: [lessonId], limit: 1);
    return r.isNotEmpty;
  }

  Future<bool> hasPerfectQuiz() async {
    final db = await database;
    final r = await db.rawQuery('SELECT id FROM quiz_results WHERE score = totalQ AND totalQ > 0 LIMIT 1');
    return r.isNotEmpty;
  }

  Future<int> getCompletedQuizzesCount() async {
    final db = await database;
    final r = await db.rawQuery('SELECT COUNT(*) as c FROM quiz_results');
    return r.first['c'] as int;
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // EXERCISE QUERIES
  // ═══════════════════════════════════════════════════════════════════════════

  Future<List<Exercise>> getExercisesForLesson(String lessonTitle) async {
    final db = await database;
    final maps = await db.query('exercises', where: 'lessonTitle = ?', whereArgs: [lessonTitle]);
    return maps.map((m) => Exercise.fromJson(m)).toList();
  }

  Future<void> insertExerciseResult(int exerciseId, int lessonId, bool passed, int pointsEarned) async {
    final db = await database;
    await db.insert('exercise_results', {
      'exerciseId': exerciseId, 'lessonId': lessonId,
      'passed': passed ? 1 : 0, 'pointsEarned': pointsEarned,
      'completedAt': DateTime.now().toIso8601String(),
    });
  }

  Future<bool> hasPassedExercise(int exerciseId) async {
    final db = await database;
    final r = await db.query('exercise_results', where: 'exerciseId = ? AND passed = 1', whereArgs: [exerciseId], limit: 1);
    return r.isNotEmpty;
  }

  Future<int> getPassedExercisesCount() async {
    final db = await database;
    final r = await db.rawQuery('SELECT COUNT(DISTINCT exerciseId) as c FROM exercise_results WHERE passed = 1');
    return r.first['c'] as int;
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // GAMIFICATION QUERIES
  // ═══════════════════════════════════════════════════════════════════════════

  Future<int> getTotalPoints() async {
    final db = await database;
    final rows = await db.query('user_points', where: 'id = 1', limit: 1);
    if (rows.isEmpty) {
      await db.insert('user_points', {'id': 1, 'totalPoints': 0, 'currentLevel': 1});
      return 0;
    }
    return rows.first['totalPoints'] as int;
  }

  Future<void> upsertUserPoints(int totalPoints, int level) async {
    final db = await database;
    await db.insert('user_points', {'id': 1, 'totalPoints': totalPoints, 'currentLevel': level}, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<Set<String>> getEarnedBadgeIds() async {
    final db = await database;
    final rows = await db.query('earned_badges', columns: ['badgeId']);
    return rows.map((r) => r['badgeId'] as String).toSet();
  }

  Future<void> insertEarnedBadge(String badgeId) async {
    final db = await database;
    await db.insert('earned_badges', {'badgeId': badgeId, 'earnedAt': DateTime.now().toIso8601String()}, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // LESSON-MATERIAL QUERIES
  // ═══════════════════════════════════════════════════════════════════════════

  /// Returns full LessonModels that use the given materialId.
  Future<List<LessonModel>> getLessonsForMaterial(int materialId) async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT l.id, l.gradeId, l.title, l.imageUrl, l.videoUrl
      FROM lesson_materials lm
      JOIN lessons l ON l.id = lm.lessonId
      WHERE lm.materialId = ?
      ORDER BY l.id
    ''', [materialId]);
    final lessons = <LessonModel>[];
    for (final row in rows) {
      final stages = await db.query('lesson_stages', where: 'lessonId = ?', whereArgs: [row['id']], orderBy: 'stageNumber ASC');
      lessons.add(LessonModel(
        id: row['id'] as int,
        gradeId: row['gradeId'] as int,
        title: row['title'] as String,
        imageUrl: row['imageUrl'] as String,
        videoUrl: row['videoUrl'] as String,
        stages: stages.map((s) => LessonStage.fromJson(s)).toList(),
      ));
    }
    return lessons;
  }

  /// Returns the materialIds (matching LocalMaterialsService folder order) for a lesson.
  Future<List<int>> getMaterialIdsForLesson(int lessonId) async {
    final db = await database;
    final rows = await db.query('lesson_materials', columns: ['materialId'], where: 'lessonId = ?', whereArgs: [lessonId]);
    return rows.map((r) => r['materialId'] as int).toList();
  }

  /// Returns a map of materialId → list of lesson titles that use it.
  Future<Map<int, List<String>>> getLessonTitlesByMaterialId() async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT lm.materialId, l.title
      FROM lesson_materials lm
      JOIN lessons l ON l.id = lm.lessonId
      ORDER BY lm.materialId, l.id
    ''');
    final result = <int, List<String>>{};
    for (final row in rows) {
      final mid = row['materialId'] as int;
      final title = row['title'] as String;
      result.putIfAbsent(mid, () => []).add(title);
    }
    return result;
  }
}
