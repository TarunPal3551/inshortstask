// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:inshortstask/main.dart';
import 'package:inshortstask/services/search_history_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('App builds without crashing', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final searchHistoryService = await SearchHistoryService.create();

    await tester.pumpWidget(
      MyApp(searchHistoryService: searchHistoryService),
    );

    await tester.pumpAndSettle();
    expect(find.byType(MyApp), findsOneWidget);
  });
}
