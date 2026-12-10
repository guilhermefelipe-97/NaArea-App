import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/sponsorship_repository.dart';
import '../../domain/highlight.dart';
import '../../domain/models/day_period.dart';
import '../../domain/models/place.dart';
import '../core/app_clock.dart';
import '../feed/widgets/place_photo.dart';
import 'highlight_tag.dart';

/// Linha de cada local do titular no cartão "Destacar": status do Destaque e
/// botão que leva ao pagamento.
class HighlightStatusTile extends StatefulWidget {
  const HighlightStatusTile({super.key, required this.place});
  final Place place;
  @override
  State<HighlightStatusTile> createState() => _HighlightStatusTileState();
}

class _HighlightStatusTileState extends State<HighlightStatusTile> {
  Future<SponsoredSlot?>? read;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final repo = context.read<HighlightCheckoutRepository?>();
    read = repo?.highlightOf(widget.place.id);
  }

  Future<void> _checkout() async {
    final activated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => HighlightCheckoutView(place: widget.place),
      ),
    );
    if (activated == true && mounted) setState(_load);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = context.read<AppClock?>()?.now() ?? DateTime.now();
    return FutureBuilder<SponsoredSlot?>(
      future: read,
      builder: (context, snap) {
        final slot = snap.data;
        final active = slot != null && slot.active(now);
        final String status;
        if (read == null || snap.hasError) {
          status = 'Status indisponível';
        } else if (snap.connectionState != ConnectionState.done) {
          status = 'Consultando…';
        } else if (active) {
          status = 'Destaque ativo até ${formatDayMonth(slot.endsAt)}';
        } else {
          status = 'Sem destaque';
        }
        return Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.place.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    Text(
                      status,
                      key: ValueKey('highlight-status-${widget.place.id}'),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (active)
                const HighlightTag()
              else
                FilledButton.tonalIcon(
                  key: ValueKey('highlight-buy-${widget.place.id}'),
                  onPressed:
                      snap.connectionState == ConnectionState.done &&
                          read != null
                      ? _checkout
                      : null,
                  icon: const Icon(Icons.auto_awesome_outlined, size: 18),
                  label: const Text('Destacar'),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Tela de pagamento do Destaque. O pagamento ainda não existe: o botão com
/// o valor ativa o Destaque direto (simulação).
class HighlightCheckoutView extends StatefulWidget {
  const HighlightCheckoutView({super.key, required this.place});
  final Place place;
  @override
  State<HighlightCheckoutView> createState() => _HighlightCheckoutViewState();
}

class _HighlightCheckoutViewState extends State<HighlightCheckoutView> {
  bool paying = false;

  Future<void> _pay() async {
    final uid = context.read<AuthRepository>().currentUserId;
    final repo = context.read<HighlightCheckoutRepository>();
    if (uid == null || paying) return;
    setState(() => paying = true);
    try {
      await repo.activate(widget.place.id, ownerId: uid);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Destaque ativado para ${widget.place.name}.')),
      );
      Navigator.of(context).pop(true);
    } on Object {
      if (!mounted) return;
      setState(() => paying = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível ativar o destaque. Tente novamente.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final place = widget.place;
    final days = Highlight.duration.inDays;
    return Scaffold(
      appBar: AppBar(title: const Text('Destacar estabelecimento')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: 2,
                child: PlacePhoto(place: place),
              ),
            ),
            const SizedBox(height: 16),
            Text(place.name, style: theme.textTheme.titleLarge),
            const SizedBox(height: 16),
            Text('O que o destaque faz', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            const _Benefit(
              icon: Icons.near_me_outlined,
              text:
                  'Aparece primeiro no Perto para quem está nas proximidades.',
            ),
            const _Benefit(
              icon: Icons.dynamic_feed_outlined,
              text: 'Aparece no feed de amigos, com o selo Destaque.',
            ),
            _Benefit(
              icon: Icons.event_available_outlined,
              text: 'Fica ativo por $days dias a partir do pagamento.',
            ),
            const SizedBox(height: 16),
            Card(
              color: theme.colorScheme.surfaceContainerLow,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Destaque · $days dias',
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    Text(
                      Highlight.priceLabel,
                      style: theme.textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Pagamento simulado: nenhuma cobrança é feita.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 20),
            FilledButton(
              key: const Key('highlight-pay'),
              onPressed: paying ? null : _pay,
              style: FilledButton.styleFrom(padding: const EdgeInsets.all(16)),
              child: Text(
                paying ? 'Ativando…' : 'Pagar ${Highlight.priceLabel}',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Benefit extends StatelessWidget {
  const _Benefit({required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.secondary),
        const SizedBox(width: 10),
        Expanded(child: Text(text)),
      ],
    ),
  );
}
