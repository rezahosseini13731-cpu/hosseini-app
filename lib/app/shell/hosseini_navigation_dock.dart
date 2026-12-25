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
      label: 'املاک',
      icon: Icons.domain_outlined,
      selectedIcon: Icons.domain_rounded,
    ),
    _DockItemData(
      label: 'اشخاص',
      icon: Icons.people_outline_rounded,
      selectedIcon: Icons.people_rounded,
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
        constraints:  BoxConstraints(maxWidth: 520),
        child: SizedBox(
          height: 60,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(42),
              boxShadow: [
                BoxShadow(color: HColors.dockShadow, blurRadius: 26, offset: Offset(0, 10)),
                BoxShadow(color: HColors.glassRing, blurRadius: 0, spreadRadius: .5),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(42),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: HColors.glassFill,
                    borderRadius: BorderRadius.circular(42),
                    border: Border.all(
                      color: HColors.glassBorder,
                      width: 1,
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
                            _CreateDockAction(onPressed: onCreatePressed),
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
    final foreground = selected ? HColors.onPhoto : HColors.dockIconMuted;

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
              height: 48,
              child: AnimatedContainer(
                duration: duration,
                curve: Curves.easeOutCubic,
                margin:  EdgeInsets.symmetric(horizontal: 2, vertical: 1),
                decoration: BoxDecoration(
                  color: selected ? HColors.activePillFill : Colors.transparent,
                  borderRadius: BorderRadius.circular(28),
                  border: selected ? Border.all(color: HColors.activePillBorder) : null,
                  gradient: selected ?  LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [HColors.activePillHighlight, HColors.activePillFill],
                  ) : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedSwitcher(
                      duration: duration,
                      switchInCurve: Curves.easeOut,
                      switchOutCurve: Curves.easeIn,
                      child: Icon(
                        selected ? data.selectedIcon : data.icon,
                        key: ValueKey(selected),
                        color: foreground,
                        size: 18,
                      ),
                    ),
                    AnimatedSize(
                      duration: duration,
                      curve: Curves.easeOutCubic,
                      child: selected
                          ? Padding(
                              padding: const EdgeInsetsDirectional.only(start: 5),
                              child: SizedBox(
                                width: 26,
                                child: Text(
                                  data.label,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: foreground,
                                    fontSize: 8,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            )
                          : const SizedBox(width: 0),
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
  const _CreateDockAction({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 52,
      child: Center(
        child: Semantics(
          button: true,
          label: 'ثبت مورد جدید',
          child: Tooltip(
            message: 'ثبت مورد جدید',
            child: DecoratedBox(
              decoration:  BoxDecoration(
                shape: BoxShape.circle,
                gradient: HColors.primaryGradient,
                boxShadow: [BoxShadow(color: HColors.createShadow, blurRadius: 12, offset: Offset(0, 5))],
              ),
              child: Material(
                color: Colors.transparent,
                shape:  CircleBorder(),
                child: InkWell(
                  key:  Key('nav-create-action'),
                  onTap: onPressed,
                  customBorder:  CircleBorder(),
                  child: SizedBox(
                    width: 44,
                    height: 44,
                    child: Stack(fit: StackFit.expand, children: [
                      Positioned(top: 1, left: 12, right: 12,
                        child: Container(height: 1, color: HColors.createHighlight)),
                       Center(child: Icon(Icons.add_rounded, color: HColors.onPhoto, size: 24)),
                    ]),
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
