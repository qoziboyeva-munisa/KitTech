import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Central Supabase service — call [SupabaseService.initialize] in main()
/// before runApp. All feature code should access Supabase through this class.
class SupabaseService {
  SupabaseService._();

  // ── Replace these with your real project credentials ──────────────────────
  static const String _supabaseUrl = 'https://hpjrnyxiszitoebbtdda.supabase.co';
  static const String _supabaseAnonKey =
      'sb_publishable_-hL43g44gvndZdHlwFc-MA_A93aB-kE';
  // ──────────────────────────────────────────────────────────────────────────

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: _supabaseUrl,
      anonKey: _supabaseAnonKey,
    );
  }

  static SupabaseClient get client => Supabase.instance.client;

  static GoTrueClient get auth => client.auth;

  static User? get currentUser => auth.currentUser;

  static bool get isSignedIn => currentUser != null;

  // ── Auth ──────────────────────────────────────────────────────────────────

  static Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    return client.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': name},
    );
  }

  static Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  static Future<void> signOut() async {
    await client.auth.signOut();
  }

  static Stream<AuthState> get authStateChanges =>
      client.auth.onAuthStateChange;

  // ── Storage ───────────────────────────────────────────────────────────────

  /// Upload a file to Supabase Storage and return the public URL.
  /// [bucket] — e.g. 'lesson-videos' or 'lesson-images'
  /// [storagePath] — path inside the bucket, e.g. 'grade1/lesson_crane/video.mp4'
  static Future<String> uploadFile({
    required String bucket,
    required String storagePath,
    required Uint8List fileBytes,
    String contentType = 'application/octet-stream',
  }) async {
    await client.storage.from(bucket).uploadBinary(
      storagePath,
      fileBytes,
      fileOptions: FileOptions(contentType: contentType, upsert: true),
    );
    return client.storage.from(bucket).getPublicUrl(storagePath);
  }

  // ── Database helpers ──────────────────────────────────────────────────────

  static SupabaseQueryBuilder table(String tableName) =>
      client.from(tableName);
}
