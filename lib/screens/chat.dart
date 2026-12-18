import 'package:material_ui/material_ui.dart';

import '../core/models.dart';
import '../widgets/common.dart';

/// Keep existing navigation contracts while the P4 release gate is closed.
/// A legacy availability flag cannot authorize sending prompts or loading history.
class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key, this.conversationId, this.exercise});

  final int? conversationId;
  final Exercise? exercise;

  @override
  Widget build(BuildContext context) => _AssistantUnavailable(title: context.t.aiAssistant);
}

class ConversationsScreen extends StatelessWidget {
  const ConversationsScreen({super.key});

  @override
  Widget build(BuildContext context) => _AssistantUnavailable(title: context.t.conversations);
}

class _AssistantUnavailable extends StatelessWidget {
  const _AssistantUnavailable({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          child: EmptyView(icon: Icons.auto_awesome, title: context.t.aiOff),
        ),
      ),
    ),
  );
}
