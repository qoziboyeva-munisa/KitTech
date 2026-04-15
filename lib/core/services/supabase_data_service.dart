import 'dart:io';
import 'package:boilerplate/features/exercises/data/models/exercise_models.dart';
import 'package:boilerplate/features/home/data/models/grade_model.dart';
import 'package:boilerplate/features/home/data/models/lesson_model.dart';
import 'package:boilerplate/features/home/data/models/material_model.dart';
import 'package:boilerplate/features/home/data/models/shared_product_model.dart';
import 'package:boilerplate/features/quiz/data/models/quiz_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Reads content data from Supabase (grades, lessons, stages, materials).
/// Completed-lesson tracking still lives in local SQLite via DatabaseService.
class SupabaseDataService {
  SupabaseDataService._();
  static final SupabaseDataService instance = SupabaseDataService._();

  SupabaseClient get _db => Supabase.instance.client;

  // ── Grades ───────────────────────────────────────────────────────────────

  Future<List<GradeModel>> getAllGrades() async {
    final rows = await _db.from('grades').select().order('id');
    return rows
        .map(
          (r) => GradeModel(
            id: r['id'] as int,
            name: r['name'] as String,
            number: r['id'] as int,
          ),
        )
        .toList();
  }

  // ── Lessons ──────────────────────────────────────────────────────────────

  /// Fetches all lessons for [gradeId] with their stages embedded.
  Future<List<LessonModel>> getLessonsByGrade(int gradeId) async {
    final lessonRows = await _db
        .from('lessons')
        .select()
        .eq('grade_id', gradeId)
        .order('id');

    final lessons = <LessonModel>[];
    for (final row in lessonRows) {
      final stages = await _getStages(row['id'] as int);
      lessons.add(_lessonFromRow(row, stages));
    }
    return lessons;
  }

  /// Fetches a single lesson with stages by its id.
  Future<LessonModel?> getLessonById(int id) async {
    final rows =
        await _db.from('lessons').select().eq('id', id).limit(1);
    if (rows.isEmpty) return null;
    final stages = await _getStages(id);
    return _lessonFromRow(rows.first, stages);
  }

  Future<List<LessonStage>> _getStages(int lessonId) async {
    final rows = await _db
        .from('lesson_stages')
        .select()
        .eq('lesson_id', lessonId)
        .order('stage_order', ascending: true);
    return rows.map(_stageFromRow).toList();
  }

  LessonModel _lessonFromRow(
    Map<String, dynamic> r,
    List<LessonStage> stages,
  ) {
    return LessonModel(
      id: r['id'] as int,
      gradeId: r['grade_id'] as int,
      title: r['title'] as String,
      imageUrl: (r['image_url'] as String?) ?? '',
      videoUrl: (r['video_url'] as String?) ?? '',
      stages: stages,
    );
  }

  LessonStage _stageFromRow(Map<String, dynamic> r) {
    return LessonStage(
      id: r['id'] as int,
      lessonId: r['lesson_id'] as int,
      stageNumber: r['stage_order'] as int,
      description: (r['description'] as String?) ?? '',
      imageUrl: (r['image_url'] as String?) ?? '',
    );
  }

  // ── Materials ─────────────────────────────────────────────────────────────

  Future<List<MaterialModel>> getAllMaterials() async {
    final rows = await _db.from('materials').select().order('id');
    return rows
        .map(
          (r) => MaterialModel(
            id: r['id'] as int,
            name: r['name'] as String,
            description: (r['description'] as String?) ?? '',
            imageUrl: (r['image_url'] as String?) ?? '',
            suitableGrades: const [],
          ),
        )
        .toList();
  }

  // ── Shared Products ───────────────────────────────────────────────────────

  Future<List<SharedProductModel>> getAllSharedProducts() async {
    final rows = await _db
        .from('shared_products')
        .select()
        .order('created_at', ascending: false);
    return rows.map(_productFromRow).toList();
  }

  Future<List<SharedProductModel>> getSharedProductsByGrade(
    int gradeId,
  ) async {
    final rows = await _db
        .from('shared_products')
        .select()
        .eq('grade_id', gradeId)
        .order('created_at', ascending: false);
    return rows.map(_productFromRow).toList();
  }

  /// Uploads [imageFile] to the product-images bucket and returns the public URL.
  Future<String> uploadProductImage(File imageFile) async {
    final bytes = await imageFile.readAsBytes();
    final ext = imageFile.path.split('.').last.toLowerCase();
    final path = 'products/${DateTime.now().millisecondsSinceEpoch}.$ext';
    final mime = ext == 'png' ? 'image/png' : 'image/jpeg';
    await _db.storage.from('product-images').uploadBinary(
      path,
      bytes,
      fileOptions: FileOptions(contentType: mime, upsert: false),
    );
    return _db.storage.from('product-images').getPublicUrl(path);
  }

  /// Inserts a shared product and returns the created row with its real id.
  Future<SharedProductModel> insertSharedProduct(
    SharedProductModel product,
  ) async {
    final row = await _db
        .from('shared_products')
        .insert({
          'uploader_name': product.uploaderName,
          'grade_id': product.gradeId,
          'grade_name': product.gradeName,
          'title': product.title,
          'description': product.description,
          'image_url': product.imageUrl,
          'likes': 0,
        })
        .select()
        .single();
    return _productFromRow(row);
  }

  /// Increments the like count by 1 for [productId].
  Future<void> incrementLike(int productId) async {
    await _db.rpc('increment_likes', params: {'product_id': productId});
  }

  /// Decrements the like count by 1 for [productId] (min 0).
  Future<void> decrementLike(int productId) async {
    await _db.rpc('decrement_likes', params: {'product_id': productId});
  }

  SharedProductModel _productFromRow(Map<String, dynamic> r) {
    return SharedProductModel(
      id: r['id'] as int,
      uploaderName: r['uploader_name'] as String,
      gradeId: r['grade_id'] as int,
      gradeName: r['grade_name'] as String,
      title: r['title'] as String,
      description: (r['description'] as String?) ?? '',
      imageUrl: (r['image_url'] as String?) ?? '',
      createdAt: DateTime.parse(r['created_at'] as String),
      likes: (r['likes'] as int?) ?? 0,
    );
  }

  // ── Quiz Questions ────────────────────────────────────────────────────────

  Future<List<QuizQuestion>> getQuizForLesson(String lessonTitle) async {
    final rows = await _db
        .from('quiz_questions')
        .select()
        .eq('lesson_title', lessonTitle);
    return rows.map((r) => QuizQuestion.fromSupabase(r)).toList();
  }

  // ── Exercises ─────────────────────────────────────────────────────────────

  Future<List<Exercise>> getExercisesForLesson(String lessonTitle) async {
    final rows = await _db
        .from('exercises')
        .select()
        .eq('lesson_title', lessonTitle);
    return rows.map((r) => Exercise.fromSupabase(r)).toList();
  }
}
