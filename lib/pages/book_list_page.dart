import 'package:flutter/material.dart';

import '../data/books_api.dart';
import '../models/book.dart';
import '../widgets/status_views.dart';
import 'book_detail_page.dart';
import 'net_probe_page.dart';

/// 图书列表页：FutureBuilder 三态（加载 / 错误+重试 / 空）+ 下拉刷新。
/// future 缓存在成员变量里，build 不重新发请求（防请求风暴，题 31/39）。
class BookListPage extends StatefulWidget {
  const BookListPage({super.key});

  @override
  State<BookListPage> createState() => _BookListPageState();
}

class _BookListPageState extends State<BookListPage> {
  Future<List<Book>>? _future;

  /// 当前数据源文件：正常 / 空态 / 错误态现场演示用。
  String _file = 'books.json';

  @override
  void initState() {
    super.initState();
    _future = fetchBooks(file: _file);
  }

  /// 重新请求：重试/下拉刷新/右上角刷新都走这里，换新 future 触发重建。
  Future<void> _reload() async {
    final future = fetchBooks(file: _file);
    setState(() => _future = future);
    try {
      await future;
    } catch (_) {
      // 错误交给 FutureBuilder 的错误态展示，这里只等本次请求结束。
    }
  }

  /// 切换数据源，用于现场演示加载 / 错误 / 空三态（对照 ?d=FB）。
  void _switchSource(String file) {
    setState(() {
      _file = file;
      _future = fetchBooks(file: file);
    });
  }

  void _openDetail(Book book) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => BookDetailPage(book: book)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('图书列表'),
        actions: [
          IconButton(
            tooltip: '刷新',
            icon: const Icon(Icons.refresh),
            onPressed: _reload,
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'net1') {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const NetProbePage(),
                  ),
                );
              } else {
                _switchSource(value);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'books.json', child: Text('三态演示：36 条（正常）')),
              PopupMenuItem(value: 'empty.json', child: Text('三态演示：空态（empty.json）')),
              PopupMenuItem(
                value: 'no_such_file.json',
                child: Text('三态演示：错误态（404）'),
              ),
              PopupMenuDivider(),
              PopupMenuItem(value: 'net1', child: Text('数据链路验证（NET1）')),
            ],
          ),
        ],
      ),
      body: FutureBuilder<List<Book>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return ErrorView(msg: errText(snap.error!), onRetry: _reload);
          }
          final books = snap.data!;
          if (books.isEmpty) {
            return const EmptyView();
          }
          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
              itemCount: books.length,
              itemBuilder: (context, i) => _BookCard(
                book: books[i],
                onTap: () => _openDetail(books[i]),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BookCard extends StatelessWidget {
  const _BookCard({required this.book, required this.onTap});

  final Book book;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Text(
                  book.id,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${book.author} · ${book.category} · ${book.month}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          '${'★' * book.rating}${'☆' * (5 - book.rating)}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.orange,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '借阅 ${book.borrowCount} 次',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.black45,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.black26),
            ],
          ),
        ),
      ),
    );
  }
}
