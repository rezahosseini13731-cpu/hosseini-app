import 'package:flutter/material.dart';
import '../theme/hosseini_theme.dart';
class SectionHeading extends StatelessWidget {
  const SectionHeading({super.key, required this.title, this.subtitle});
  final String title; final String? subtitle;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 13),
    child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        if (subtitle != null) ...[const SizedBox(height: 4), Text(subtitle!, style: const TextStyle(color: HColors.muted, fontSize: 11))],
      ])),
      Container(width: 22, height: 2, decoration: BoxDecoration(color: HColors.primary, borderRadius: BorderRadius.circular(5))),
    ]),
  );
}
