import 'package:flutter/material.dart';

import '../models/book.dart';

/// 图书详情页：显示数据集全部 7 个字段（第 7 课路由复用）。
class BookDetailPage extends StatelessWidget {
  const BookDetailPage({super.key, required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('图书详情')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: Text(
                      book.id,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          book.title,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Chip(
                          label: Text(book.category),
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                _FieldRow(label: '编号 id', value: book.id),
                _FieldRow(label: '书名 title', value: book.title),
                _FieldRow(label: '分类 category', value: book.category),
                _FieldRow(label: '作者 author', value: book.author),
                _FieldRow(
                  label: '评分 rating',
                  value: '${'★' * book.rating}${'☆' * (5 - book.rating)}'
                      '（${book.rating}/5）',
                ),
                _FieldRow(
                  label: '借阅次数 borrowCount',
                  value: '${book.borrowCount} 次',
                ),
                _FieldRow(label: '月份 month', value: book.month),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '数据来源：课程统一数据集（教学演示虚构数据，非真实统计）',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _FieldRow extends StatelessWidget {
  const _FieldRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      title: Text(label, style: const TextStyle(fontSize: 13)),
      trailing: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 200),
        child: Text(
          value,
          textAlign: TextAlign.right,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
