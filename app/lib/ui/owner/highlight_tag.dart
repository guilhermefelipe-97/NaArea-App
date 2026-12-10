import 'package:flutter/material.dart';

/// Selo discreto "Destaque" dos locais pagos (feed, Perto, painel).
class HighlightTag extends StatelessWidget {
  const HighlightTag({super.key, this.onDark = false});

  /// Sobre foto: fundo escuro translúcido e texto branco.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = onDark ? Colors.white : scheme.onSurfaceVariant;
    return Semantics(
      label: 'Destaque pago',
      excludeSemantics: true,
      child: Container(
        key: const Key('highlight-tag'),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: onDark ? Colors.black.withValues(alpha: 0.55) : null,
          border: onDark ? null : Border.all(color: scheme.outlineVariant),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_awesome, size: 12, color: fg),
            const SizedBox(width: 4),
            Text(
              'Destaque',
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: fg),
            ),
          ],
        ),
      ),
    );
  }
}
