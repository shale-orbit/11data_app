import 'package:flutter/material.dart';

import '../config.dart';
import '../data/books_api.dart';
import '../models/book.dart';

/// 步骤一的验证页，对照演示站 ?d=NET1 与 ?d=11.7：
/// 四个真实端点 + 错误三分类 + 严格/兜底 fromJson 实验。
class NetProbePage extends StatefulWidget {
  const NetProbePage({super.key});

  @override
  State<NetProbePage> createState() => _NetProbePageState();
}

class _NetProbePageState extends State<NetProbePage> {
  String _log = '点下面的按钮，发出这个应用的第一个真网络请求';
  String _parseLog = '（点按钮验证）';
  bool _busy = false;
  bool _useSafe = false;

  Future<void> _go(String file, String label) async {
    setState(() {
      _busy = true;
      _log = '$label 请求中…（最多等 8 秒）';
    });
    final sw = Stopwatch()..start();
    try {
      final books = await fetchBooks(file: file);
      debugPrint(
        '[NET1] $file -> 200，${books.length} 条，${sw.elapsedMilliseconds}ms',
      );
      setState(() {
        _busy = false;
        _log = books.isEmpty
            ? '$label 成功：HTTP 200，${sw.elapsedMilliseconds}ms，'
                  '返回空数组 []（成功但空 → 界面要给空态）'
            : '$label 成功：HTTP 200，耗时 ${sw.elapsedMilliseconds}ms，'
                  '解析出 ${books.length} 本《${books.first.title}》等';
      });
    } catch (e) {
      debugPrint('[NET1] $file -> 失败：$e');
      setState(() {
        _busy = false;
        _log = '$label 失败 → ${errText(e)}（${e.runtimeType}）';
      });
    }
  }

  /// 3.1 复现点：缺 5 个字段的数据，严格版崩 / 兜底版给默认值。
  void _parse({required bool broken}) {
    const good = <String, dynamic>{
      'id': 'b01',
      'title': '跨平台之路',
      'category': '计算机技术',
      'author': '张承志',
      'rating': 5,
      'borrowCount': 9,
      'month': '1月',
    };
    const miss = <String, dynamic>{
      'id': 'b02',
      'title': '山河故人',
      // 故意缺 category/author/rating/borrowCount/month（服务端字段裁剪）
    };
    final j = broken ? miss : good;
    final mode = _useSafe ? 'fromJsonSafe' : 'fromJson';
    try {
      final b = _useSafe ? Book.fromJsonSafe(j) : Book.fromJson(j);
      debugPrint('[11.7] $mode 解析成功：${b.id}《${b.title}》');
      setState(() {
        _parseLog = '$mode 解析成功：\n'
            '${b.id}《${b.title}》 ${b.author} ${b.category} '
            '${'★' * b.rating} 借 ${b.borrowCount} 次 ${b.month}';
      });
    } catch (e) {
      debugPrint('[11.7] $mode 崩溃：$e');
      setState(() {
        _parseLog = '$mode 崩溃：${e.runtimeType}\n'
            '类型断言 as String 遇到 null 直接炸（题 41：字段 null 必须兜底默认值）';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('NET1 真请求入门'),
        actions: [
          IconButton(
            tooltip: '清空日志',
            icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: () => setState(() {
              _log = '（日志已清空）';
              _parseLog = '（点按钮验证）';
            }),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Text(
            '数据源：$apiBase',
            style: const TextStyle(fontSize: 11, color: Colors.black45),
          ),
          _sec('① 请求五要素（讲义二）'),
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.indigo.shade50,
            child: const Text(
              'http.get(Uri.parse(url))\n'
              '  .timeout(Duration(seconds: 8))   ← 超时\n'
              'if (resp.statusCode != 200)        ← 判状态码\n'
              '  throw AppException(...)          ← 业务层错误\n'
              'jsonDecode(resp.body) as List      ← 解析\n'
              'Book.fromJson(j)                   ← 手工模型化',
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 12.5,
                height: 1.9,
              ),
            ),
          ),
          _sec('② 四个真实端点（课程统一数据集）'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ElevatedButton(
                onPressed: _busy
                    ? null
                    : () => _go('books.json', 'books.json（36条）'),
                child: const Text('GET books.json'),
              ),
              ElevatedButton(
                onPressed: _busy
                    ? null
                    : () => _go('books_page1.json', 'page1（18条）'),
                child: const Text('GET page1'),
              ),
              OutlinedButton(
                onPressed: _busy
                    ? null
                    : () => _go('empty.json', 'empty.json（空[]）'),
                child: const Text('GET empty.json'),
              ),
              OutlinedButton(
                onPressed: _busy
                    ? null
                    : () => _go('no_such_file.json', '不存在的文件'),
                child: const Text('GET 404'),
              ),
            ],
          ),
          _sec('③ 错误三分类（题库 2/3/4/25 题）'),
          const _RowOf3(),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            color: Colors.amber.shade50,
            child: Text(
              _log,
              style: const TextStyle(fontSize: 13, height: 1.7),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            color: Colors.green.shade50,
            child: const Text(
              '注意 404 那个按钮：请求“成功到达”但状态码非 200 → 走业务层分类。'
              'statusCode==200 才碰 body（题 40），这就是错误分界的第一道闸门。\n'
              'empty.json 返回 [] 是“成功但空”——不是错误，是空态。',
              style: TextStyle(fontSize: 12.5, height: 1.8),
            ),
          ),
          _sec('④ fromJson 严格 vs 兜底（?d=11.7）'),
          SwitchListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(_useSafe ? '用 fromJsonSafe（兜底版）' : '用 fromJson（严格版）'),
            value: _useSafe,
            onChanged: (v) => setState(() => _useSafe = v),
          ),
          Wrap(
            spacing: 8,
            children: [
              ElevatedButton(
                onPressed: () => _parse(broken: false),
                child: const Text('完整数据'),
              ),
              OutlinedButton(
                onPressed: () => _parse(broken: true),
                child: const Text('缺 5 个字段的数据'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            color: Colors.amber.shade50,
            child: Text(
              _parseLog,
              style: const TextStyle(fontSize: 12.5, height: 1.8),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

Widget _sec(String title) => Padding(
  padding: const EdgeInsets.only(top: 16, bottom: 8),
  child: Text(
    title,
    style: const TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.bold,
      color: Colors.indigo,
    ),
  ),
);

class _RowOf3 extends StatelessWidget {
  const _RowOf3();

  @override
  Widget build(BuildContext context) {
    Widget cell(String t, String d, Color c) => Expanded(
      child: Card(
        color: c,
        margin: const EdgeInsets.symmetric(horizontal: 3),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Text(
            '$t\n$d',
            style: const TextStyle(fontSize: 11.5, height: 1.6),
          ),
        ),
      ),
    );
    return Row(
      children: [
        cell('网络层', 'SocketException\n→「检查网络」', Colors.red.shade50),
        cell('超时', 'TimeoutException\n→「稍后再试」', Colors.orange.shade50),
        cell('业务层', '非200状态码\n→「服务异常」', Colors.blue.shade50),
      ],
    );
  }
}
