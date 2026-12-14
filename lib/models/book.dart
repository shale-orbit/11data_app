/// 图书记录，对应统一数据集 books.json 的一行。
/// 字段冻结：id、title、category、author、rating、borrowCount、month。
/// JSON 转换按第 4 课模式手写，不依赖代码生成。
class Book {
  const Book({
    required this.id,
    required this.title,
    required this.category,
    required this.author,
    required this.rating,
    required this.borrowCount,
    required this.month,
  });

  final String id;
  final String title;
  final String category;
  final String author;
  final int rating;
  final int borrowCount;
  final String month;

  /// 严格版：字段缺失或类型不对当场抛错，用于暴露脏数据。
  factory Book.fromJson(Map<String, dynamic> j) {
    return Book(
      id: j['id'] as String,
      title: j['title'] as String,
      category: j['category'] as String,
      author: j['author'] as String,
      rating: (j['rating'] as num).toInt(),
      borrowCount: (j['borrowCount'] as num).toInt(),
      month: j['month'] as String,
    );
  }

  /// 兜底版：缺字段给默认值，空数据/裁剪数据不崩。
  factory Book.fromJsonSafe(Map<String, dynamic> j) {
    return Book(
      id: (j['id'] as String?) ?? '未知',
      title: (j['title'] as String?) ?? '（无书名）',
      category: (j['category'] as String?) ?? '未分类',
      author: (j['author'] as String?) ?? '佚名',
      rating: (j['rating'] as num?)?.toInt() ?? 0,
      borrowCount: (j['borrowCount'] as num?)?.toInt() ?? 0,
      month: (j['month'] as String?) ?? '—',
    );
  }

  /// 写本地缓存时用，字段与数据集保持一致。
  Map<String, Object?> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'author': author,
      'rating': rating,
      'borrowCount': borrowCount,
      'month': month,
    };
  }
}
