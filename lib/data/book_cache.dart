import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/book.dart';

/// 一份缓存快照：书本列表 + 已加载到第几页 + 写入时间。
class CacheSnapshot {
  const CacheSnapshot({
    required this.books,
    required this.page,
    required this.savedAt,
  });

  final List<Book> books;
  final int page;
  final DateTime savedAt;
}

/// 最近一次成功结果的本地缓存，写应用文档目录下的 books_cache.json。
/// 只在 fetchBooks 成功后写（非 200 会抛异常，进不了写缓存这一步）。
class BookCache {
  BookCache._();

  static final BookCache instance = BookCache._();

  static const fileName = 'books_cache.json';

  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}${Platform.pathSeparator}$fileName');
  }

  /// 读缓存：文件不存在、内容损坏、插件不可用都当"没有缓存"返回 null。
  Future<CacheSnapshot?> read() async {
    try {
      final file = await _file();
      if (!await file.exists()) return null;
      final map = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      final raw = map['books'] as List<dynamic>;
      final books = [
        for (final item in raw) Book.fromJsonSafe(item as Map<String, dynamic>),
      ];
      if (books.isEmpty) return null;
      return CacheSnapshot(
        books: books,
        page: (map['page'] as num?)?.toInt() ?? 1,
        savedAt: DateTime.tryParse(map['savedAt'] as String? ?? '') ??
            DateTime.now(),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> write(List<Book> books, int page) async {
    final file = await _file();
    await file.writeAsString(
      jsonEncode({
        'savedAt': DateTime.now().toIso8601String(),
        'page': page,
        'books': [for (final b in books) b.toJson()],
      }),
    );
  }

  Future<void> clear() async {
    final file = await _file();
    if (await file.exists()) await file.delete();
  }

  /// 缓存文件的完整路径，关于页展示用。
  Future<String> path() async => (await _file()).path;
}
