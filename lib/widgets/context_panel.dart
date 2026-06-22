import 'package:flutter/material.dart';
import '../models/chat_state.dart';
import '../theme.dart';

class ContextPanel extends StatelessWidget {
  final ChatState state;
  final VoidCallback onClose;

  const ContextPanel({
    super.key,
    required this.state,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      decoration: const BoxDecoration(
        color: DexTheme.secondaryDark,
        border: Border(
          left: BorderSide(color: DexTheme.borderDark, width: 1.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.tune_rounded, color: DexTheme.accentCyan, size: 20),
                    SizedBox(width: 10),
                    Text(
                      'ENGINE CONFIG',
                      style: TextStyle(
                        color: DexTheme.textHigh,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: DexTheme.textMedium),
                  iconSize: 20,
                  onPressed: onClose,
                ),
              ],
            ),
          ),

          // Divider
          Container(
            height: 1,
            color: DexTheme.borderDark.withValues(alpha: 0.5),
            margin: const EdgeInsets.symmetric(horizontal: 16),
          ),

          Expanded(
            child: ListenableBuilder(
              listenable: state,
              builder: (context, child) {
                return ListView(
                  padding: const EdgeInsets.all(20.0),
                  children: [
                    // 1. Model Selector
                    const Text(
                      'AI ENGINE MODEL',
                      style: TextStyle(
                        color: DexTheme.textLow,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: DexTheme.surfaceDark,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: DexTheme.borderDark, width: 1.5),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: state.selectedModel,
                          dropdownColor: DexTheme.surfaceDark,
                          isExpanded: true,
                          icon: const Icon(Icons.arrow_drop_down, color: DexTheme.accentCyan),
                          style: const TextStyle(
                            color: DexTheme.textHigh,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                          items: state.availableModels.map((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                          onChanged: (newVal) {
                            if (newVal != null) state.setModel(newVal);
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 28),

                    // 2. Temperature Slider
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'TEMPERATURE',
                          style: TextStyle(
                            color: DexTheme.textLow,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                          ),
                        ),
                        Text(
                          state.temperature.toStringAsFixed(1),
                          style: const TextStyle(
                            color: DexTheme.accentCyan,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Slider(
                      value: state.temperature,
                      min: 0.0,
                      max: 1.0,
                      onChanged: (val) => state.setTemperature(val),
                    ),
                    const Text(
                      'Controls randomness: lower values are more deterministic and focused.',
                      style: TextStyle(color: DexTheme.textLow, fontSize: 10.5, height: 1.3),
                    ),

                    const SizedBox(height: 28),

                    // 3. Top P Slider
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'TOP P',
                          style: TextStyle(
                            color: DexTheme.textLow,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                          ),
                        ),
                        Text(
                          state.topP.toStringAsFixed(1),
                          style: const TextStyle(
                            color: DexTheme.accentCyan,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Slider(
                      value: state.topP,
                      min: 0.0,
                      max: 1.0,
                      onChanged: (val) => state.setTopP(val),
                    ),
                    const Text(
                      'Controls diversity: lower limits the selection to only high-probability words.',
                      style: TextStyle(color: DexTheme.textLow, fontSize: 10.5, height: 1.3),
                    ),

                    const SizedBox(height: 32),

                    // 4. Token Usage
                    const Text(
                      'TOKEN CONTEXT USAGE',
                      style: TextStyle(
                        color: DexTheme.textLow,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildTokenUsageMeter(
                      used: _getSimulatedTokens(state.currentMessages),
                      total: 8192,
                    ),

                    const SizedBox(height: 32),

                    // 5. App Specific Settings
                    _buildAppSpecificSettings(state.selectedApp),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  int _getSimulatedTokens(List<ChatMessage> messages) {
    int count = 150; // System instructions
    for (var m in messages) {
      count += m.text.length ~/ 4;
      if (m.codeSnippet != null) {
        count += m.codeSnippet!.length ~/ 4;
      }
    }
    return count;
  }

  Widget _buildTokenUsageMeter({required int used, required int total}) {
    final double percent = (used / total).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: percent,
            minHeight: 6,
            backgroundColor: DexTheme.borderDark,
            valueColor: const AlwaysStoppedAnimation<Color>(DexTheme.accentCyan),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '$used / $total tokens',
              style: const TextStyle(
                color: DexTheme.textMedium,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              '${(percent * 100).toStringAsFixed(0)}%',
              style: const TextStyle(
                color: DexTheme.accentCyan,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        )
      ],
    );
  }

  Widget _buildAppSpecificSettings(String appId) {
    String title = '';
    List<Widget> items = [];

    switch (appId) {
      case 'analytics':
        title = 'ANALYTICS METADATA';
        items = [
          _buildMetaRow('Database', 'dex_prod_replica'),
          _buildMetaRow('Latency', '14 ms'),
          _buildMetaRow('Query Timeout', '30s'),
        ];
        break;
      case 'developer':
        title = 'PLAYGROUND CONFIG';
        items = [
          _buildMetaRow('Compiler', 'Dart 3.11 / V8'),
          _buildMetaRow('Sandbox Mode', 'Isolated JIT'),
          _buildMetaRow('Auto-Format', 'Enabled'),
        ];
        break;
      case 'search':
        title = 'VECTOR STORE';
        items = [
          _buildMetaRow('Index Size', '1.24 GB'),
          _buildMetaRow('Documents', '142 PDFs'),
          _buildMetaRow('Embeddings', 'text-embedding-004'),
        ];
        break;
      case 'flow':
        title = 'AUTOMATION TRIGGER';
        items = [
          _buildMetaRow('Active Flows', '3 pipelines'),
          _buildMetaRow('Rate Limit', '100 / min'),
          _buildMetaRow('Error Action', 'Auto-Retry'),
        ];
        break;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: DexTheme.textLow,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: DexTheme.surfaceDark.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: DexTheme.borderDark, width: 1.0),
          ),
          child: Column(
            children: items.map((w) {
              final isLast = items.indexOf(w) == items.length - 1;
              return Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0.0 : 8.0),
                child: w,
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildMetaRow(String label, String val) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: DexTheme.textMedium, fontSize: 11),
        ),
        Text(
          val,
          style: const TextStyle(
            color: DexTheme.textHigh,
            fontWeight: FontWeight.w600,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}
