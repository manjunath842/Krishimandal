import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../l10n/app_localizations.dart';
import '../../config/app_config.dart';
import '../../view_models/home_view_model.dart';

extension LocalizationContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

class ContentWidth extends StatelessWidget {
  const ContentWidth({super.key, required this.child, this.maxWidth = 720});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

class AppMark extends StatelessWidget {
  const AppMark({super.key, this.size = 72});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: context.l10n.appName,
      image: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: colors.primaryContainer,
          borderRadius: BorderRadius.circular(size * 0.3),
        ),
        child: Icon(
          Icons.spa_rounded,
          size: size * 0.54,
          color: colors.primary,
        ),
      ),
    );
  }
}

class ModeBadge extends StatelessWidget {
  const ModeBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final isDemo = context.read<AppConfig>().isDemo;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: isDemo
            ? Theme.of(context).colorScheme.tertiaryContainer
            : Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        isDemo ? context.l10n.demoMode : context.l10n.productionMode,
        style: Theme.of(
          context,
        ).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.action,
    this.onAction,
  });

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        if (action != null)
          TextButton(onPressed: onAction, child: Text(action!)),
      ],
    );
  }
}

class MetricCard extends StatelessWidget {
  const MetricCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.accent,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final color = accent ?? Theme.of(context).colorScheme.primary;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 16),
            Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class MessagePanel extends StatelessWidget {
  const MessagePanel({
    super.key,
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 42, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            if (actionLabel != null) ...[
              const SizedBox(height: 16),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

class HomeDataGate extends StatefulWidget {
  const HomeDataGate({super.key, required this.builder});

  final Widget Function(BuildContext context, HomeViewModel model) builder;

  @override
  State<HomeDataGate> createState() => _HomeDataGateState();
}

class _HomeDataGateState extends State<HomeDataGate> {
  @override
  void initState() {
    super.initState();
    final model = context.read<HomeViewModel>();
    if (model.profile == null && !model.loading) {
      WidgetsBinding.instance.addPostFrameCallback((_) => model.load());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeViewModel>(
      builder: (context, model, _) {
        if (model.loading && model.profile == null) {
          return const Center(child: CircularProgressIndicator());
        }
        if (model.error != null && model.profile == null) {
          return MessagePanel(
            icon: Icons.cloud_off_rounded,
            message: context.l10n.somethingWentWrong,
            actionLabel: context.l10n.retry,
            onAction: model.load,
          );
        }
        return widget.builder(context, model);
      },
    );
  }
}

class HealthRing extends StatelessWidget {
  const HealthRing({
    super.key,
    required this.score,
    this.size = 112,
    this.foregroundColor,
    this.trackColor,
  });

  final int score;
  final double size;
  final Color? foregroundColor;
  final Color? trackColor;

  @override
  Widget build(BuildContext context) {
    final foreground = foregroundColor ?? Theme.of(context).colorScheme.primary;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: score / 100,
              strokeWidth: 10,
              strokeCap: StrokeCap.round,
              color: foreground,
              backgroundColor:
                  trackColor ?? Theme.of(context).colorScheme.primaryContainer,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$score',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text('/100', style: TextStyle(color: foreground)),
            ],
          ),
        ],
      ),
    );
  }
}

class NdviMap extends StatelessWidget {
  const NdviMap({super.key, this.height = 180});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.satelliteView,
      image: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          width: double.infinity,
          height: height,
          child: CustomPaint(painter: _NdviPainter()),
        ),
      ),
    );
  }
}

class _NdviPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final background = Paint()..color = const Color(0xFFE6E0C7);
    canvas.drawRect(Offset.zero & size, background);
    final rows = 7;
    final columns = 10;
    final cellWidth = size.width / columns;
    final cellHeight = size.height / rows;
    for (var row = 0; row < rows; row++) {
      for (var column = 0; column < columns; column++) {
        final distance = math.sqrt(
          math.pow(column - 7.2, 2) + math.pow(row - 2.0, 2),
        );
        final color = distance < 1.7
            ? const Color(0xFFE5B740)
            : Color.lerp(
                const Color(0xFF2D7B45),
                const Color(0xFF82B85A),
                ((row + column) % 5) / 7,
              )!;
        final rect = Rect.fromLTWH(
          column * cellWidth + 1,
          row * cellHeight + 1,
          cellWidth - 2,
          cellHeight - 2,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(4)),
          Paint()..color = color,
        );
      }
    }
    final border = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = Colors.white.withAlpha(170);
    canvas.drawPath(
      Path()
        ..moveTo(size.width * .08, size.height * .15)
        ..lineTo(size.width * .91, size.height * .08)
        ..lineTo(size.width * .95, size.height * .86)
        ..lineTo(size.width * .12, size.height * .92)
        ..close(),
      border,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
