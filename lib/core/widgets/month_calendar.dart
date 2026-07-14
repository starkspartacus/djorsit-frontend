import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/neo.dart';

/// Calendrier mensuel néomorphique compact.
class MonthCalendar extends StatelessWidget {
  const MonthCalendar({
    super.key,
    required this.monthLabel,
    required this.daysInMonth,
    required this.leadingBlanks,
    required this.selectedDay,
    required this.onSelect,
    this.weekDays = const ['L', 'M', 'M', 'J', 'V', 'S', 'D'],
    this.eventDays = const {},
    this.onPrev,
    this.onNext,
  });

  final String monthLabel;
  final int daysInMonth;
  final int leadingBlanks;
  final int selectedDay;
  final ValueChanged<int> onSelect;
  final List<String> weekDays;
  final Map<int, Color> eventDays;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final cells = <Widget>[];
    for (int i = 0; i < leadingBlanks; i++) {
      cells.add(const SizedBox.shrink());
    }
    for (int d = 1; d <= daysInMonth; d++) {
      cells.add(_DayCell(
        day: d,
        selected: d == selectedDay,
        eventColor: eventDays[d],
        onTap: () => onSelect(d),
      ));
    }

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _navBtn(Symbols.chevron_left, onPrev),
            Text(
              monthLabel,
              style: const TextStyle(
                color: AppColors.onSurface,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            _navBtn(Symbols.chevron_right, onNext),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: weekDays
              .map((d) => Expanded(
                    child: Center(
                      child: Text(
                        d,
                        style: const TextStyle(
                          color: AppColors.onSurfaceVariant,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ))
              .toList(),
        ),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 6,
          crossAxisSpacing: 6,
          children: cells,
        ),
      ],
    );
  }

  Widget _navBtn(IconData icon, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: Neo.raised(radius: 12, intensity: 0.7),
        alignment: Alignment.center,
        child: Icon(icon, size: 20, color: AppColors.onSurfaceVariant),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.selected,
    required this.onTap,
    this.eventColor,
  });

  final int day;
  final bool selected;
  final VoidCallback onTap;
  final Color? eventColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: selected ? Neo.pressed(radius: 12) : null,
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$day',
              style: TextStyle(
                color: selected ? AppColors.primary : AppColors.onSurface,
                fontSize: 14,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
            if (eventColor != null)
              Container(
                margin: const EdgeInsets.only(top: 2),
                width: 4,
                height: 4,
                decoration: BoxDecoration(color: eventColor, shape: BoxShape.circle),
              ),
          ],
        ),
      ),
    );
  }
}
