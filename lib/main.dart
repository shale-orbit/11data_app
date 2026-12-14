import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'pages/book_list_page.dart';

void main() {
  runApp(const DataApp());
}

/// 桌面端默认不接受鼠标拖拽滚动，放开后下拉刷新和列表拖动都能用。
class _AppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
  };
}

class DataApp extends StatelessWidget {
  const DataApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'data_app',
      debugShowCheckedModeBanner: false,
      scrollBehavior: _AppScrollBehavior(),
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      home: const BookListPage(),
    );
  }
}
