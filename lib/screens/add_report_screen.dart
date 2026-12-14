import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../services/anti_spam.dart';
import '../theme/app_theme.dart';
import '../widgets/ui_utils.dart';
import '../widgets/app_background.dart';
import '../widgets/bus_mark.dart';
import '../widgets/fade_slide_in.dart';
import '../widgets/glass_card.dart';
import 'repository_report_form_gateway.dart';
import 'report_form_gateway.dart';

/// Formulaire de signalement : ligne, arrêt, état du bus et affluence.
///
/// Retourne `true` via `Navigator.pop(context, true)` après un
/// enregistrement réussi, pour que l'écran précédent se rafraîchisse.
class AddReportScreen extends StatefulWidget {
  const AddReportScreen({
    super.key,
    this.lineId,
    this.gateway,
    this.antiSpam = const AntiSpam(),
    this.clock,
  });

  /// Ligne présélectionnée (optionnelle).
  final int? lineId;

  /// Accès aux données (injectable pour les tests et la démo). Par défaut :
  /// le vrai [BusRepository] SQLite, via [RepositoryReportFormGateway].
  final ReportFormGateway? gateway;

  final AntiSpam antiSpam;

  /// Horloge injectable pour les tests ; `DateTime.now` par défaut.
  final DateTime Function()? clock;

  @override
  State<AddReportScreen> createState() => _AddReportScreenState();
}

class _AddReportScreenState extends State<AddReportScreen> {
  static const _crowdLabels = {1: 'Faible', 2: 'Moyenne', 3: 'Élevée'};

  static const _statusIcons = {
    ReportStatus.passage: Icons.directions_bus,
    ReportStatus.complet: Icons.groups,
    ReportStatus.retard: Icons.schedule,
    ReportStatus.panne: Icons.build,
  };

  final _formKey = GlobalKey<FormState>();

  List<LineOption> _lines = const [];
  List<StopOption> _stops = const [];

  int? _lineId;
  int? _stopId;
  ReportStatus? _status;
  int? _crowd;

  bool _loading = true;
  bool _loadingStops = false;
  bool _submitting = false;

  String? _loadError;
  String? _submitError;

  /// Secondes restantes avant de pouvoir renvoyer (anti-spam), sinon null.
  int? _blockedSeconds;
  Timer? _countdown;

  late final ReportFormGateway _gateway =
      widget.gateway ?? RepositoryReportFormGateway();

  DateTime _now() => (widget.clock ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    _loadLines();
  }

  @override
  void dispose() {
    _countdown?.cancel();
    super.dispose();
  }

  /// Affiche le compte à rebours et le met à jour jusqu'à zéro.
  void _startCountdown(DateTime lastReportAt, DateTime now) {
    _countdown?.cancel();
    setState(() {
      _blockedSeconds = widget.antiSpam.remainingSeconds(
        lastReportAt,
        now: now,
      );
    });
    // Vérifié plus d'une fois par seconde pour ne jamais sauter de chiffre.
    _countdown = Timer.periodic(const Duration(milliseconds: 250), (timer) {
      final left = widget.antiSpam.remainingSeconds(lastReportAt, now: _now());
      if (left == 0) timer.cancel();
      final shown = left == 0 ? null : left;
      if (shown != _blockedSeconds) setState(() => _blockedSeconds = shown);
    });
  }

  void _stopCountdown() {
    _countdown?.cancel();
    _blockedSeconds = null;
  }

  Future<void> _loadLines() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final lines = await _gateway.getLines();
      if (!mounted) return;
      final preselected = lines.any((l) => l.id == widget.lineId)
          ? widget.lineId
          : null;
      setState(() {
        _lines = lines;
        _lineId = preselected;
        _loading = false;
      });
      if (preselected != null) await _loadStops(preselected);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = 'Impossible de charger les lignes.';
      });
    }
  }

  Future<void> _loadStops(int lineId) async {
    setState(() => _loadingStops = true);
    try {
      final stops = await _gateway.getStopsForLine(lineId);
      // Ignore la réponse si la ligne a changé entre-temps.
      if (!mounted || _lineId != lineId) return;
      setState(() {
        _stops = stops;
        _loadingStops = false;
      });
    } catch (_) {
      if (!mounted || _lineId != lineId) return;
      setState(() {
        _stops = const [];
        _loadingStops = false;
        _submitError = 'Impossible de charger les arrêts.';
      });
    }
  }

  void _onLineChanged(int? lineId) {
    setState(() {
      _lineId = lineId;
      _stopId = null; // l'arrêt appartient à l'ancienne ligne
      _stops = const [];
      _stopCountdown();
      _submitError = null;
    });
    if (lineId != null) _loadStops(lineId);
  }

  Future<void> _submit() async {
    if (_submitting) return;
    if (!_formKey.currentState!.validate()) return;

    // Verrou posé avant tout `await` : empêche les doubles soumissions.
    setState(() {
      _submitting = true;
      _stopCountdown();
      _submitError = null;
    });

    final lineId = _lineId!;
    try {
      final lastReportAt = await _gateway.getLastReportForLine(lineId);
      final now = _now();

      if (!widget.antiSpam.canReport(lastReportAt, now: now)) {
        if (!mounted) return;
        setState(() => _submitting = false);
        _startCountdown(lastReportAt!, now);
        return;
      }

      await _gateway.addReport(
        ReportDraft(
          lineId: lineId,
          stopId: _stopId!,
          status: _status!,
          crowdLevel: _crowd!,
          createdAt: now,
        ),
      );
      if (!mounted) return;

      HapticFeedback.lightImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Signalement enregistré. Merci !')),
      );
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _submitError = 'Échec de l\'enregistrement. Veuillez réessayer.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      appBar: AppBar(title: const Text('Nouveau signalement')),
      body: SafeArea(child: _buildBody(context)),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_loadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_loadError!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: _loadLines,
                child: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      );
    }

    final textTheme = Theme.of(context).textTheme;

    return Form(
      key: _formKey,
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          FadeSlideIn(
            child: GlassCard(
              child: Row(
                children: [
                  const BusLogoTile(size: 52),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'Où est le bus ? Aidez les autres étudiants en partageant '
                      'sa situation en temps réel.',
                      style: textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FadeSlideIn(
            index: 1,
            child: GlassCard(
              child: Column(
                children: [
                  DropdownButtonFormField<int>(
                    key: const ValueKey('line-field'),
                    initialValue: _lineId,
                    isExpanded: true,
                    decoration: _decoration('Ligne', Icons.route),
                    items: [
                      for (final line in _lines)
                        DropdownMenuItem(
                          value: line.id,
                          child: Text(line.name),
                        ),
                    ],
                    onChanged: _submitting ? null : _onLineChanged,
                    validator: (v) => v == null ? 'Choisissez une ligne' : null,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<int>(
                    // Nouvelle clé à chaque ligne : réinitialise le champ arrêt.
                    key: ValueKey('stop-field-$_lineId'),
                    initialValue: _stopId,
                    isExpanded: true,
                    decoration: _decoration(
                      'Arrêt',
                      Icons.location_on_outlined,
                      hint: _lineId == null
                          ? 'Choisissez d\'abord une ligne'
                          : _loadingStops
                          ? 'Chargement…'
                          : null,
                    ),
                    items: [
                      for (final stop in _stops)
                        DropdownMenuItem(
                          value: stop.id,
                          child: Text(stop.name),
                        ),
                    ],
                    onChanged: (_submitting || _lineId == null || _loadingStops)
                        ? null
                        : (v) => setState(() => _stopId = v),
                    validator: (v) => v == null ? 'Choisissez un arrêt' : null,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FadeSlideIn(
            index: 2,
            child: GlassCard(
              child: _choiceField<ReportStatus>(
                title: 'État du bus',
                values: ReportStatus.values,
                labelOf: (s) => s.label,
                iconOf: (s) => _statusIcons[s],
                initial: _status,
                onSelected: (v) => _status = v,
                errorText: 'Choisissez un état',
              ),
            ),
          ),
          const SizedBox(height: 16),
          FadeSlideIn(
            index: 3,
            child: GlassCard(
              child: _choiceField<int>(
                title: 'Affluence',
                values: _crowdLabels.keys.toList(),
                labelOf: (v) => '$v · ${_crowdLabels[v]}',
                initial: _crowd,
                onSelected: (v) => _crowd = v,
                errorText: 'Choisissez une affluence',
              ),
            ),
          ),
          const SizedBox(height: 24),
          if (_blockedSeconds != null)
            _Banner(
              icon: Icons.timer_outlined,
              message: 'Réessayez dans ${formatCountdown(_blockedSeconds!)}',
            ),
          if (_submitError != null)
            _Banner(icon: Icons.error_outline, message: _submitError!),
          FadeSlideIn(
            index: 4,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                boxShadow: _submitting
                    ? null
                    : [
                        BoxShadow(
                          color: AppColors.electric.withValues(alpha: 0.45),
                          blurRadius: 22,
                          offset: const Offset(0, 8),
                        ),
                      ],
              ),
              child: FilledButton.icon(
                onPressed: _submitting ? null : _submit,
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: _submitting
                      ? const SizedBox(
                          key: ValueKey('sending'),
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send_rounded, key: ValueKey('send')),
                ),
                label: const Text('Envoyer le signalement'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _decoration(String label, IconData icon, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon),
    );
  }

  /// Groupe de [ChoiceChip] validable (un choix obligatoire).
  Widget _choiceField<T>({
    required String title,
    required List<T> values,
    required String Function(T) labelOf,
    required T? initial,
    required void Function(T) onSelected,
    required String errorText,
    IconData? Function(T)? iconOf,
  }) {
    return FormField<T>(
      initialValue: initial,
      validator: (v) => v == null ? errorText : null,
      builder: (field) {
        final theme = Theme.of(context);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final value in values)
                  ChoiceChip(
                    avatar: iconOf?.call(value) == null
                        ? null
                        : Icon(
                            iconOf!(value),
                            size: 18,
                            // Blanc sur la puce bleue sélectionnée.
                            color: field.value == value ? Colors.white : null,
                          ),
                    label: Text(labelOf(value)),
                    selected: field.value == value,
                    showCheckmark: iconOf == null,
                    onSelected: _submitting
                        ? null
                        : (selected) {
                            if (!selected) return;
                            onSelected(value);
                            field.didChange(value);
                          },
                  ),
              ],
            ),
            if (field.hasError)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 4),
                child: Text(
                  field.errorText!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Bandeau d'information ou d'erreur au-dessus du bouton d'envoi.
class _Banner extends StatelessWidget {
  const _Banner({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: scheme.onErrorContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: scheme.onErrorContainer),
            ),
          ),
        ],
      ),
    );
  }
}
