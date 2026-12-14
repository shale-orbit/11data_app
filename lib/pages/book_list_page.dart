import 'package:flutter/material.dart';

import '../data/book_cache.dart';
import '../data/books_api.dart';
import '../models/book.dart';
import '../widgets/status_views.dart';
import 'about_page.dart';
import 'book_detail_page.dart';
import 'net_probe_page.dart';

/// 图书列表页：三态（加载 / 错误+重试 / 空）+ 下拉刷新 + 上拉分页 + 本地缓存。
/// 请求全部在事件里触发（initState / 刷新 / 重试 / 滚动到底），build 不发请求。
class BookListPage extends StatefulWidget {
  const BookListPage({super.key});

  @override
  State<BookListPage> createState() => _BookListPageState();
}

class _BookListPageState extends State<BookListPage> {
  /// 数据集共两页，每页 18 条，合计 36 条。
  static const int _lastPage = 2;

  final ScrollController _scroll = ScrollController();

  /// null = 首次加载中；[] = 空态。
  List<Book>? _books;
  Object? _error;

  /// 已加载到第几页（0 表示还没成功加载过）。
  int _page = 0;
  bool _hasMore = false;
  bool _loadingMore = false;

  /// 当前列表是否来自本地缓存（先旧后新）。
  bool _fromCache = false;
  bool _refreshFailed = false;

  /// 非空表示正在演示空态/错误态，不走分页与缓存。
  String? _demoFile;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _bootstrap();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// 冷启动：先读本地缓存立刻渲染，再请求网络覆盖（先旧后新）。
  Future<void> _bootstrap() async {
    final snap = await BookCache.instance.read();
    if (!mounted) return;
    if (snap != null) {
      setState(() {
        _books = snap.books;
        _page = snap.page;
        _hasMore = snap.page < _lastPage;
        _fromCache = true;
      });
    }
    await _refresh(snap?.page ?? 1);
  }

  /// 拉取第 1 页到第 upTo 页（成功才写缓存）。
  Future<List<Book>> _fetchPages(int upTo) async {
    final books = <Book>[];
    for (var p = 1; p <= upTo; p++) {
      books.addAll(await fetchBooks(file: 'books_page$p.json'));
    }
    return books;
  }

  /// 写缓存失败（目录无权限、磁盘满等）不影响界面展示，只记日志。
  Future<void> _saveCache(List<Book> books, int page) async {
    try {
      await BookCache.instance.write(books, page);
    } catch (e) {
      debugPrint('缓存写入失败：$e');
    }
  }

  Future<void> _refresh(int upTo) async {
    try {
      final books = await _fetchPages(upTo);
      await _saveCache(books, upTo);
      if (!mounted) return;
      setState(() {
        _books = books;
        _error = null;
        _fromCache = false;
        _refreshFailed = false;
        _page = upTo;
        _hasMore = upTo < _lastPage;
      });
    } catch (e) {
      if (!mounted) return;
      if (_books == null) {
        setState(() => _error = e);
      } else {
        setState(() => _refreshFailed = true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('刷新失败：${errText(e)}（继续显示本地缓存）')),
        );
      }
    }
  }

  Future<void> _onRefresh() => _refresh(1);

  /// 列表滚到底自动加载下一页；失败只提示，不清空已有数据。
  Future<void> _loadMore() async {
    if (_loadingMore || !_hasMore || _demoFile != null) return;
    setState(() => _loadingMore = true);
    final next = _page + 1;
    try {
      final more = await fetchBooks(file: 'books_page$next.json');
      final books = [...?_books, ...more];
      await _saveCache(books, next);
      if (!mounted) return;
      setState(() {
        _books = books;
        _page = next;
        _hasMore = next < _lastPage;
        _loadingMore = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingMore = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('加载更多失败：${errText(e)}')),
      );
    }
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 160) {
      _loadMore();
    }
  }

  /// 重试 / 右上角刷新：演示模式重新拉演示文件，正常模式回到第 1 页。
  Future<void> _reload() async {
    if (_demoFile != null) {
      try {
        final books = await fetchBooks(file: _demoFile!);
        if (!mounted) return;
        setState(() {
          _books = books;
          _error = null;
        });
      } catch (e) {
        if (!mounted) return;
        setState(() {
          _error = e;
          _books = null;
        });
      }
      return;
    }
    await _refresh(1);
  }

  /// 现场演示三态；传 null 回到正常分页模式。
  void _switchDemo(String? file) {
    setState(() {
      _demoFile = file;
      _books = null;
      _error = null;
      _fromCache = false;
      _refreshFailed = false;
      _loadingMore = false;
      _page = 0;
      _hasMore = false;
    });
    _reload();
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
              switch (value) {
                case 'net1':
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const NetProbePage(),
                    ),
                  );
                case 'about':
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const AboutPage()),
                  );
                case 'normal':
                  _switchDemo(null);
                default:
                  _switchDemo(value);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'normal', child: Text('正常数据（分页 36 条）')),
              PopupMenuItem(
                value: 'empty.json',
                child: Text('三态演示：空态（empty.json）'),
              ),
              PopupMenuItem(
                value: 'no_such_file.json',
                child: Text('三态演示：错误态（404）'),
              ),
              PopupMenuDivider(),
              PopupMenuItem(value: 'net1', child: Text('数据链路验证（NET1）')),
              PopupMenuItem(value: 'about', child: Text('关于本应用')),
            ],
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_error != null && _books == null) {
      return ErrorView(msg: errText(_error!), onRetry: _reload);
    }
    final books = _books;
    if (books == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (books.isEmpty) {
      return const EmptyView();
    }
    return Column(
      children: [
        _StatusBar(
          text: _demoFile == null
              ? '已加载 ${books.length} 条 · 第 $_page/$_lastPage 页'
              : '演示数据：${books.length} 条（${_demoFile!}）',
        ),
        if (_fromCache)
          Container(
            width: double.infinity,
            color: Colors.brown.shade50,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Text(
              _refreshFailed
                  ? '网络刷新失败，当前为本地缓存数据（下拉重试）'
                  : '先旧后新：正在显示本地缓存，后台刷新中…',
              style: TextStyle(fontSize: 12, color: Colors.brown.shade700),
            ),
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _onRefresh,
            child: ListView.builder(
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
              itemCount: books.length + (_hasMore ? 1 : 0),
              itemBuilder: (context, i) {
                if (i >= books.length) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      ),
                    ),
                  );
                }
                return _BookCard(
                  book: books[i],
                  onTap: () => _openDetail(books[i]),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Text(text, style: const TextStyle(fontSize: 12)),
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
