import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revon_fit/app.dart';
import 'package:revon_fit/core/models.dart';
import 'package:revon_fit/screens/chat.dart';

import '../support/fakes.dart';

void main() {
  for (final language in ['en', 'es']) {
    testWidgets('all assistant routes stay offline with the legacy enabled fixture ($language)', (tester) async {
      final server = (await tester.runAsync(() => startSession(language: language)))!;
      final off = language == 'es'
          ? 'El asistente no está disponible en este momento.'
          : 'The assistant is not available right now.';
      final before = server.calls.length;
      for (final page in [
        const ChatScreen(),
        ChatScreen(exercise: Exercise({'id': 7})),
        const ChatScreen(conversationId: 42),
        const ConversationsScreen(),
      ]) {
        await tester.pumpWidget(RevonApp(key: UniqueKey(), home: page));
        await tester.pumpAndSettle();
        expect(find.text(off), findsOneWidget);
        expect(find.byType(TextField), findsNothing);
        expect(find.byType(ActionChip), findsNothing);
      }
      expect(server.calls.skip(before), isEmpty);
    });
  }
}
