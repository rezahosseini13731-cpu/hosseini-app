import 'package:flutter/material.dart';

import '../../core/theme/hosseini_theme.dart';

class AppearanceScreen extends StatelessWidget {
  const AppearanceScreen({super.key});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: HosseiniThemeController.instance,
    builder: (context, _) {
      final selected = HosseiniThemeController.instance.palette;
      return Scaffold(
        appBar: AppBar(title: const Text('ظاهر برنامه')),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          children: [
            const Text('انتخاب تم', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text('تغییر رنگ‌ها در تمام بخش‌های برنامه اعمال می‌شود و انتخابت ذخیره خواهد شد.',
              style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 16),
            for (final palette in HosseiniPalette.values)
              _PaletteChoice(palette: palette, selected: selected == palette),
          ],
        ),
      );
    },
  );
}

class _PaletteChoice extends StatelessWidget {
  const _PaletteChoice({required this.palette, required this.selected});
  final HosseiniPalette palette;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = HosseiniPaletteColors.forPalette(palette);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('appearance-${palette.name}'),
        onTap: () async {
          try {
            await HosseiniThemeController.instance.select(palette);
          } catch (_) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم تغییر کرد، اما ذخیره انتخاب ممکن نشد.')),
              );
            }
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 66, height: 54,
                decoration: BoxDecoration(
                  color: colors.canvas,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: colors.outline),
                ),
                child: Center(
                  child: Container(
                    width: 42, height: 30,
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: colors.outline),
                    ),
                    child: Center(child: Container(
                      width: 20, height: 5,
                      decoration: BoxDecoration(color: colors.primary, borderRadius: BorderRadius.circular(8)),
                    )),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(palette.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 3),
                  Text(palette.description, style: Theme.of(context).textTheme.bodySmall),
                ],
              )),
              if (selected) Icon(Icons.check_circle_rounded, color: colors.primary)
              else Icon(Icons.circle_outlined, color: Theme.of(context).colorScheme.outline),
            ],
          ),
        ),
      ),
    );
  }
}
