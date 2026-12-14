import 'package:flutter_test/flutter_test.dart';

import 'package:data_app/main.dart';

void main() {
  testWidgets('数据链路验证页可渲染', (WidgetTester tester) async {
    await tester.pumpWidget(const DataApp());

    expect(find.text('NET1 真请求入门'), findsOneWidget);
    expect(find.text('GET books.json'), findsOneWidget);
  });
}
