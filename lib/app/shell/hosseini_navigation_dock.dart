import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../core/theme/hosseini_theme.dart';

/// Floating five-position navigation capsule.
///
/// The four destinations and the central create action are deliberately
/// owned by this widget; the assistant entry point remains outside the dock.
class HosseiniNavigationDock extends StatelessWidget {
  const HosseiniNavigationDock({
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.onCreatePressed,
    super.key,
  }) : assert(selectedIndex >= 0 && selectedIndex < 4);

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final VoidCallback onCreatePressed;

  static const _items = <_DockItemData>[
    _DockItemData(
      label: 'خانه',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
    ),
    _DockItemData(
      label: 'فایل‌ها',
      icon: Icons.domain_outlined,
      selectedIcon: Icons.domain_rounded,
    ),
    _DockItemData(
      label: 'اشخاص',
      icon: Icons.people_outline_rounded,
      selectedIcon: Icons.people_rounded,
    ),
    _DockItemData(
      label: 'پیگیری‌ها',
      icon: Icons.event_note_outlined,
      selectedIcon: Icons.event_note_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final motionDuration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 240);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SizedBox(
          height: 78,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(42),
              boxShadow: [
                BoxShadow(
                  color: HColors.ink.withValues(alpha: .10),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
                BoxShadow(
                  color: HColors.primary.withValues(alpha: .16),
                  blurRadius: 18,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(42),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: HColors.surface.withValues(alpha: .94),
                    borderRadius: BorderRadius.circular(42),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: .96),
                      width: 1.1,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 7,
                    ),
                    child: Row(
                      children: [
                        for (var index = 0; index < _items.length; index++)
                          if (index == 2) ...[
                            _CreateDockAction(
                              duration: motionDuration,
                              onPressed: onCreatePressed,
                            ),
                            Expanded(
                              child: _DockDestination(
                                key: const Key('nav-destination-people'),
                                data: _items[index],
                                selected: selectedIndex == index,
                                duration: motionDuration,
                                onTap: () => onDestinationSelected(index),
                              ),
                            ),
                          ] else
                            Expanded(
                              child: _DockDestination(
                                key: Key('nav-destination-${_destinationKey(index)}'),
                                data: _items[index],
                                selected: selectedIndex == index,
                                duration: motionDuration,
                                onTap: () => onDestinationSelected(index),
                              ),
                            ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String _destinationKey(int index) {
    switch (index) {
      case 0:
        return 'home';
      case 1:
        return 'files';
      case 2:
        return 'people';
      case 3:
        return 'followups';
      default:
        throw RangeError.index(index, _items);
    }
  }
}

class _DockItemData {
  const _DockItemData({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class _DockDestination extends StatelessWidget {
  const _DockDestination({
    required this.data,
    required this.selected,
    required this.duration,
    required this.onTap,
    super.key,
  });

  final _DockItemData data;
  final bool selected;
  final Duration duration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? HColors.ink : HColors.muted;

    return Semantics(
      button: true,
      selected: selected,
      label: data.label,
      child: Tooltip(
        message: data.label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(28),
            child: SizedBox(
              height: 62,
              child: AnimatedContainer(
                duration: duration,
                curve: Curves.easeOutCubic,
                margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
                decoration: BoxDecoration(
                  color: selected
                      ? Colors.white.withValues(alpha: .78)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(28),
                  border: selected
                      ? Border.all(
                          color: HColors.primary.withValues(alpha: .42),
                        )
                      : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedSwitcher(
                      duration: duration,
                      switchInCurve: Curves.easeOut,
                      switchOutCurve: Curves.easeIn,
                      child: Icon(
                        selected ? data.selectedIcon : data.icon,
                        key: ValueKey(selected),
                        color: foreground,
                        size: 23,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      data.label,
                      maxLines: 1,
                      overflow: TextOverflow.fade,
                      softWrap: false,
                      style: TextStyle(
                        color: foreground,
                        fontSize: 10.5,
                        height: 1.1,
                        fontWeight:
                            selected ? FontWeight.w800 : FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CreateDockAction extends StatelessWidget {
  const _CreateDockAction({
    required this.duration,
    required this.onPressed,
  });

  final Duration duration;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 58,
      child: Center(
        child: Semantics(
          button: true,
          label: 'ثبت مورد جدید',
          child: Tooltip(
            message: 'ثبت مورد جدید',
            child: Material(
              color: HColors.primary,
              elevation: 3,
              shape: const CircleBorder(),
              shadowColor: HColors.primary.withValues(alpha: .32),
              child: InkWell(
                key: const Key('nav-create-action'),
                onTap: onPressed,
                customBorder: const CircleBorder(),
                child: SizedBox(
                  width: 50,
                  height: 50,
                  child: Center(
                    child: AnimatedRotation(
                      duration: duration,
                      turns: 0,
                      child: const Icon(
                        Icons.add_rounded,
                        color: HColors.ink,
                        size: 30,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
