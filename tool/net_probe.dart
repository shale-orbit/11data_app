// 控制台验证脚本：不启动界面，直接跑数据链路。
// 用法（本地数据集服务）：
//   dart run tool/net_probe.dart http://127.0.0.1:8765
// 不带参数时按 lib/config.dart 的默认地址请求。
import 'dart:io';

import 'package:data_app/config.dart';
import 'package:data_app/data/books_api.dart';

Future<void> main(List<String> args) async {
  final base = args.isNotEmpty ? args.first : apiBase;
  stdout.writeln('数据源：$base');

  for (final file in [
    'books.json',
    'books_page1.json',
    'empty.json',
    'no_such_file.json',
  ]) {
    final watch = Stopwatch()..start();
    try {
      final books = await fetchBooks(file: file, base: base);
      watch.stop();
      stdout.writeln(
        '$file -> 200，${books.length} 条，${watch.elapsedMilliseconds}ms'
        '${books.isEmpty ? '（空数组）' : '，首条《${books.first.title}》'}',
      );
    } catch (e) {
      watch.stop();
      stdout.writeln(
        '$file -> 失败：${errText(e)}（${watch.elapsedMilliseconds}ms）',
      );
    }
  }

  // 3.1 复现：裁掉 5 个字段，严格版 vs 兜底版。
  final raw = await fetchJsonList(file: 'books.json', base: base);
  final broken = [
    for (final j in raw.take(5))
      (Map<String, dynamic>.from(j as Map)..removeWhere(
        (k, _) => const {
          'category',
          'author',
          'rating',
          'borrowCount',
          'month',
        }.contains(k),
      )),
  ];
  try {
    booksFromJson(broken);
    stdout.writeln('严格版：没崩（不符合预期）');
  } catch (e) {
    stdout.writeln('严格版：解析崩溃 -> ${e.runtimeType}');
  }
  final safe = booksFromJson(broken, safe: true);
  final first = safe.first;
  stdout.writeln(
    '兜底版：${safe.length} 条，首条《${first.title}》 '
    '作者=${first.author} 评分=${first.rating} 借阅=${first.borrowCount} 月份=${first.month}',
  );
}
