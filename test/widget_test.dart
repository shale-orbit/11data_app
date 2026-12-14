import 'package:flutter_test/flutter_test.dart';

import 'package:data_app/main.dart';

void main() {
  testWidgets('首页是图书列表', (WidgetTester tester) async {
    await tester.pumpWidget(const DataApp());

    expect(find.text('图书列表'), findsOneWidget);
  });
}
