import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_3/main.dart';

void main() {
  testWidgets('Note gestures: view, importance, edit, both swipes', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: NotesScreen()));
    await tester.enterText(find.byType(TextField), 'Первая заметка');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    final card = find.byType(Card);

    await tester.tap(find.text('Первая заметка'));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.byType(SelectableText), findsOneWidget);
    await tester.tap(find.text('Закрыть'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Первая заметка'));
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tap(find.text('Первая заметка'));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.star), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);

    await tester.drag(card, const Offset(600, 0));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.star), findsNothing);
    expect(card, findsOneWidget);

    await tester.longPress(find.text('Первая заметка'));
    await tester.pumpAndSettle();
    expect(find.text('Редактирование заметки'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Изменённый текст');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.text('Изменённый текст'), findsOneWidget);
    expect(find.text('Первая заметка'), findsNothing);

    await tester.drag(card, const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(card, findsNothing);
    expect(find.text('Пока нет заметок. Добавьте первую!'), findsOneWidget);
  });

  testWidgets('Deleting another note preserves the note being edited', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: NotesScreen()));
    for (final text in ['Первая', 'Вторая']) {
      await tester.enterText(find.byType(TextField), text);
      await tester.tap(find.text('Сохранить'));
      await tester.pumpAndSettle();
    }
    await tester.longPress(find.text('Вторая'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.delete).first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Обновлённая вторая');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.byType(Card), findsOneWidget);
    expect(find.text('Обновлённая вторая'), findsOneWidget);
  });
}
