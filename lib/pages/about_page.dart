import 'package:flutter/material.dart';

import '../config.dart';
import '../data/book_cache.dart';

/// 关于页：数据来源、虚构声明、AI 使用标注、缓存管理与清理。
class AboutPage extends StatefulWidget {
  const AboutPage({super.key});

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  String _cachePath = '读取中…';
  int _cacheCount = 0;
  String _savedAt = '—';

  @override
  void initState() {
    super.initState();
    _loadCacheInfo();
  }

  Future<void> _loadCacheInfo() async {
    try {
      final path = await BookCache.instance.path();
      final snap = await BookCache.instance.read();
      if (!mounted) return;
      setState(() {
        _cachePath = path;
        _cacheCount = snap?.books.length ?? 0;
        _savedAt = snap == null
            ? '—'
            : '${snap.savedAt.hour.toString().padLeft(2, '0')}:'
                '${snap.savedAt.minute.toString().padLeft(2, '0')}:'
                '${snap.savedAt.second.toString().padLeft(2, '0')}';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _cachePath = '当前平台不可用');
    }
  }

  Future<void> _clearCache() async {
    await BookCache.instance.clear();
    await _loadCacheInfo();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('本地缓存已清空，下次启动重新拉取')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('关于本应用')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          const _Header(),
          const SizedBox(height: 16),
          _Section(
            icon: Icons.cloud_outlined,
            title: '数据来源',
            lines: [
              '课程统一数据集，托管在本仓库 dataset/ 目录：',
              apiBase,
              'books.json 共 36 条；分页文件 books_page1/2.json 各 18 条，合计 36 条。',
              '请求带 8 秒超时，非 200 状态码归为业务层错误。',
            ],
          ),
          const SizedBox(height: 12),
          const _Section(
            icon: Icons.info_outline,
            title: '数据声明',
            lines: [
              '本应用中的书名、作者、分类、评分、借阅次数等全部为教学演示虚构数据，'
                  '不对应真实馆藏或真实统计，请勿引用为事实。',
              '数据集为课程练习构造，随本仓库一同版本管理。',
            ],
          ),
          const SizedBox(height: 12),
          const _Section(
            icon: Icons.smart_toy_outlined,
            title: 'AI 使用标注',
            lines: [
              '本应用在《移动软件应用开发》实践十一中，使用 AI 编程助手（TraeCode）'
                  '辅助生成与修改代码。',
              '所有功能均由作者按步骤逐一运行、验收后提交，AI 产出已人工检查。',
            ],
          ),
          const SizedBox(height: 12),
          _Section(
            icon: Icons.sd_storage_outlined,
            title: '本地缓存',
            lines: [
              '缓存文件：$_cachePath',
              '当前缓存 $_cacheCount 条，写入时间 $_savedAt。',
              '仅在一次成功请求后写入；冷启动先显示缓存，再用网络结果覆盖（先旧后新）。',
            ],
            trailing: TextButton.icon(
              onPressed: _clearCache,
              icon: const Icon(Icons.delete_outline, size: 18),
              label: const Text('清空缓存'),
            ),
          ),
          const SizedBox(height: 12),
          const _Section(
            icon: Icons.menu_book_outlined,
            title: '版本信息',
            lines: [
              'data_app 1.0.0',
              '《移动软件应用开发》第十一课 · 实践作业十一',
            ],
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        CircleAvatar(
          radius: 26,
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Icon(
            Icons.menu_book,
            color: theme.colorScheme.onPrimaryContainer,
          ),
        ),
        const SizedBox(width: 14),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'data_app',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 2),
            Text('网络数据 + 三态列表 + 分页缓存', style: TextStyle(fontSize: 12)),
          ],
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.icon,
    required this.title,
    required this.lines,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final List<String> lines;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ?trailing,
              ],
            ),
            const SizedBox(height: 8),
            for (final line in lines)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  line,
                  style: const TextStyle(fontSize: 12.5, height: 1.5),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
