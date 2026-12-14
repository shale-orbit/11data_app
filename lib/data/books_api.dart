import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/book.dart';

/// 三分类错误的统一载体：kind = socket / timeout / http / parse。
/// 分类的意义：给用户的提示不同，也便于按类别上报（第 9 课异常通道）。
class AppException implements Exception {
  final String kind;
  final String userMsg;
  const AppException(this.kind, this.userMsg);

  @override
  String toString() => '[$kind] $userMsg';
}

/// http 包版 fetchBooks：get + 8 秒超时 + 三分类（讲义二）。
Future<List<Book>> fetchBooks({String file = 'books.json', String? base}) async {
  final raw = await fetchJsonList(file: file, base: base);
  try {
    return booksFromJson(raw);
  } catch (e) {
    throw AppException('parse', '数据解析失败：$e');
  }
}

/// 只负责“拿到 JSON 数组”，把网络层的三类错误翻译成 AppException。
/// base 为空时用 [apiBase]；脚本验证时可传本地服务地址。
Future<List<dynamic>> fetchJsonList({
  String file = 'books.json',
  String? base,
}) async {
  final uri = Uri.parse('${base ?? apiBase}/$file');
  try {
    final resp = await http.get(uri).timeout(const Duration(seconds: 8));
    if (resp.statusCode != 200) {
      throw AppException('http', '服务异常：HTTP ${resp.statusCode}');
    }
    // 响应头没带 charset 时 http 的 body 会按 latin1 解出乱码，统一手动 UTF-8 解码。
    final data = jsonDecode(utf8.decode(resp.bodyBytes));
    if (data is! List) {
      throw AppException('parse', '数据格式异常：顶层不是 JSON 数组');
    }
    return data;
  } on AppException {
    rethrow;
  } on TimeoutException {
    throw const AppException('timeout', '请求超时，请稍后再试');
  } on SocketException {
    throw const AppException('socket', '网络不可用，请检查网络连接');
  } on http.ClientException {
    throw const AppException('socket', '网络不可用，请检查网络连接');
  } on FormatException catch (e) {
    throw AppException('parse', '数据格式异常：${e.message}');
  }
}

/// 把原始 JSON 列表转成 Book。
/// safe=true 走缺字段兜底版，空数据/裁剪数据不崩（缓存读取时也用兜底版）。
List<Book> booksFromJson(List<dynamic> raw, {bool safe = false}) {
  return [
    for (final j in raw)
      safe
          ? Book.fromJsonSafe(j as Map<String, dynamic>)
          : Book.fromJson(j as Map<String, dynamic>),
  ];
}

/// 三分类错误 → 用户可读提示（题 35 考点）。
String errText(Object e) {
  if (e is AppException) return e.userMsg;
  final s = e.toString();
  if (s.contains('Socket') ||
      s.contains('Failed to fetch') ||
      s.contains('Network') ||
      s.contains('XMLHttpRequest')) {
    return '请检查网络连接';
  }
  if (s.contains('Timeout')) return '请求超时，请稍后再试';
  return '服务异常，请稍后再试';
}
