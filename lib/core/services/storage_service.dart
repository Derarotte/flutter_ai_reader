import 'package:hive_flutter/hive_flutter.dart';
import '../../features/document/models/document.dart';
import '../../features/theme/models/reader_theme.dart';
import '../../features/ai_analysis/models/analysis_result.dart';
import '../../features/reader/models/bookmark.dart';
import '../../shared/models/document_format.dart';
import '../../features/ai_analysis/models/analysis_request.dart';
import '../constants/app_constants.dart';

class StorageService {
  static late Box<Document> _documentsBox;
  static late Box<ReaderTheme> _themesBox;
  static late Box<AnalysisResult> _analysisBox;
  static late Box<Bookmark> _bookmarksBox;
  static late Box _settingsBox;

  static Future<void> initialize() async {
    await Hive.initFlutter();
    
    // 注册适配器
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(DocumentAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(ReaderThemeAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(AnalysisResultAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(BookmarkAdapter());
    }
    if (!Hive.isAdapterRegistered(10)) {
      Hive.registerAdapter(DocumentFormatAdapter());
    }
    if (!Hive.isAdapterRegistered(11)) {
      Hive.registerAdapter(AnalysisTypeAdapter());
    }
    if (!Hive.isAdapterRegistered(12)) {
      Hive.registerAdapter(PaperTextureAdapter());
    }

    // 打开数据库
    _documentsBox = await Hive.openBox<Document>(AppConstants.hiveBoxDocuments);
    _themesBox = await Hive.openBox<ReaderTheme>(AppConstants.hiveBoxThemes);
    _analysisBox = await Hive.openBox<AnalysisResult>(AppConstants.hiveBoxAnalysis);
    _bookmarksBox = await Hive.openBox<Bookmark>('bookmarks');
    _settingsBox = await Hive.openBox('settings');
  }

  // 文档相关
  static Box<Document> get documentsBox => _documentsBox;
  
  static Future<void> saveDocument(Document document) async {
    await _documentsBox.put(document.id, document);
  }
  
  static Document? getDocument(String id) {
    return _documentsBox.get(id);
  }
  
  static List<Document> getAllDocuments() {
    return _documentsBox.values.toList();
  }
  
  static Future<void> deleteDocument(String id) async {
    await _documentsBox.delete(id);
  }

  // 主题相关
  static Box<ReaderTheme> get themesBox => _themesBox;
  
  static Future<void> saveTheme(ReaderTheme theme) async {
    await _themesBox.put(theme.id, theme);
  }
  
  static ReaderTheme? getTheme(String id) {
    return _themesBox.get(id);
  }
  
  static List<ReaderTheme> getAllThemes() {
    return _themesBox.values.toList();
  }

  // AI分析相关
  static Box<AnalysisResult> get analysisBox => _analysisBox;
  
  static Future<void> saveAnalysisResult(AnalysisResult result) async {
    await _analysisBox.put(result.id, result);
  }
  
  static List<AnalysisResult> getAllAnalysisResults() {
    return _analysisBox.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }
  
  static Future<void> deleteAnalysisResult(String id) async {
    await _analysisBox.delete(id);
  }

  // 书签相关
  static Box<Bookmark> get bookmarksBox => _bookmarksBox;
  
  static Future<void> saveBookmark(Bookmark bookmark) async {
    await _bookmarksBox.put(bookmark.id, bookmark);
  }
  
  static List<Bookmark> getBookmarksForDocument(String documentId) {
    return _bookmarksBox.values
        .where((bookmark) => bookmark.documentId == documentId)
        .toList()
      ..sort((a, b) => a.pageNumber.compareTo(b.pageNumber));
  }
  
  static Future<void> deleteBookmark(String id) async {
    await _bookmarksBox.delete(id);
  }

  // 设置相关
  static Box get settingsBox => _settingsBox;
  
  static Future<void> saveSetting(String key, dynamic value) async {
    await _settingsBox.put(key, value);
  }
  
  static T? getSetting<T>(String key, [T? defaultValue]) {
    return _settingsBox.get(key, defaultValue: defaultValue) as T?;
  }

  static Future<void> close() async {
    await _documentsBox.close();
    await _themesBox.close();
    await _analysisBox.close();
    await _bookmarksBox.close();
    await _settingsBox.close();
  }
}

// 为枚举创建适配器
class DocumentFormatAdapter extends TypeAdapter<DocumentFormat> {
  @override
  final int typeId = 10;

  @override
  DocumentFormat read(BinaryReader reader) {
    return DocumentFormat.values[reader.readByte()];
  }

  @override
  void write(BinaryWriter writer, DocumentFormat obj) {
    writer.writeByte(obj.index);
  }
}

class AnalysisTypeAdapter extends TypeAdapter<AnalysisType> {
  @override
  final int typeId = 11;

  @override
  AnalysisType read(BinaryReader reader) {
    return AnalysisType.values[reader.readByte()];
  }

  @override
  void write(BinaryWriter writer, AnalysisType obj) {
    writer.writeByte(obj.index);
  }
}

class PaperTextureAdapter extends TypeAdapter<PaperTexture> {
  @override
  final int typeId = 12;

  @override
  PaperTexture read(BinaryReader reader) {
    return PaperTexture.values[reader.readByte()];
  }

  @override
  void write(BinaryWriter writer, PaperTexture obj) {
    writer.writeByte(obj.index);
  }
}