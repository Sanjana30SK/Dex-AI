import 'package:flutter/material.dart';
import '../models/chat_state.dart';
import 'chat_viewport.dart';
import 'history_drawer.dart';

class ResponsiveLayout extends StatefulWidget {
  final ChatState state;

  const ResponsiveLayout({
    super.key,
    required this.state,
  });

  @override
  State<ResponsiveLayout> createState() => _ResponsiveLayoutState();
}

class _ResponsiveLayoutState extends State<ResponsiveLayout> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: HistoryDrawer(state: widget.state),
      body: Row(
        children: [
          ChatViewport(
            state: widget.state,
            isContextPanelOpen: false,
            onToggleContextPanel: () {},
          ),
        ],
      ),
    );
  }
}
