import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:my_tasks/app/router.dart';
import 'package:my_tasks/main.dart';

void main() {
  testWidgets('Todo add, complete, delete with Undo, edit, and wrong id flow', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: MyTasksApp()));
    await tester.pumpAndSettle();

    expect(find.text('My Tasks'), findsOneWidget);
    expect(find.text('No todos yet'), findsOneWidget);
    expect(find.text('Add your first todo'), findsOneWidget);

    await tester.tap(find.text('Add your first todo'));
    await tester.pumpAndSettle();

    expect(find.text('New Todo'), findsOneWidget);
    final disabledSave = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Save'),
    );
    expect(disabledSave.onPressed, isNull);

    await tester.enterText(
      find.widgetWithText(TextField, 'Title'),
      'Buy groceries',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Note (optional)'),
      'Milk and bread',
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tap to select a date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Buy groceries'), findsOneWidget);
    expect(find.text('Milk and bread'), findsOneWidget);
    expect(find.text('0 of 1 done'), findsOneWidget);

    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    expect(find.text('1 of 1 done'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline).first);
    await tester.pumpAndSettle();
    expect(find.text('No todos yet'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Buy groceries'), findsOneWidget);

    await tester.tap(find.text('Buy groceries'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Todo'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Title'),
      'Buy groceries & fruit',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Buy groceries & fruit'), findsOneWidget);

    final element = tester.element(find.byType(MaterialApp));
    final container = ProviderScope.containerOf(element);
    final GoRouter router = container.read(routerProvider);
    router.go('/todo/999');
    await tester.pumpAndSettle();
    expect(find.text('Todo not found'), findsOneWidget);
  });
}
