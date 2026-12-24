import 'package:flutter/material.dart';
import '../../core/theme/hosseini_theme.dart';
import '../../core/widgets/hosseini_orb.dart';

/// Offline UI preview only. No network, agent execution, file access or persistence.
class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});
  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final _controller = TextEditingController();
  static const _suggestions = ['بررسی وضعیت پروژه', 'نوشتن تست برای یک صفحه', 'تحلیل خطاهای احتمالی'];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _selectSuggestion(String value) {
    setState(() {
      _controller.text = value;
      _controller.selection = TextSelection.collapsed(offset: value.length);
    });
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('HOSSEINI AI'),
        actions: [
          IconButton(
            key: const Key('assistant-info-button'),
            tooltip: 'وضعیت محیط آزمایشی',
            icon: const Icon(Icons.info_outline_rounded),
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              showDragHandle: true,
              builder: (_) => const _EnvironmentInfoSheet(),
            ),
          ),
        ],
      ),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: HColors.canvasGradient),
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: Container(
              key: const Key('assistant-environment-status'),
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
              decoration: BoxDecoration(
                color: HColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: HColors.outline),
              ),
              child: Row(children: [
                const Icon(Icons.circle, size: 9, color: Color(0xFFD49A45)),
                const SizedBox(width: 8),
                Expanded(child: Text('محیط آزمایشی · آفلاین',
                  style: TextStyle(color: HColors.ink, fontSize: 12, fontWeight: FontWeight.w600))),
                Text('اتصال غیرفعال', style: TextStyle(color: HColors.muted, fontSize: 10)),
              ]),
            ),
          ),
          Expanded(child: ListView(
            key: const Key('assistant-conversation'),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
            children: [
              Center(child: HosseiniOrb(size: 76)),
              const SizedBox(height: 12),
              Text('دستیار هوشمند HOSSEINI', textAlign: TextAlign.center,
                style: TextStyle(color: HColors.ink, fontSize: 17, fontWeight: FontWeight.w700)),
              const SizedBox(height: 5),
              Text('رابط آماده است؛ اتصال ایجنت در مرحله بعد انجام می‌شود.',
                textAlign: TextAlign.center,
                style: TextStyle(color: HColors.muted, fontSize: 12, height: 1.8)),
              const SizedBox(height: 24),
              Align(alignment: AlignmentDirectional.centerStart,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 310),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: HColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: HColors.outline),
                    ),
                    child: Text(
                      'سلام. من دستیار HOSSEINI هستم. در این نسخه می‌توانی محیط گفت‌وگو را ببینی و درخواستت را به‌صورت پیش‌نویس بنویسی.',
                      style: TextStyle(color: HColors.ink, fontSize: 12, height: 1.9)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(color: HColors.surface,
                  borderRadius: BorderRadius.circular(16), border: Border.all(color: HColors.outline)),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(Icons.lock_outline_rounded, size: 18, color: HColors.primary),
                  const SizedBox(width: 9),
                  Expanded(child: Text(
                    'این صفحه فعلاً به هیچ سرویس یا پروژه‌ای متصل نیست. هیچ پیامی ارسال و هیچ کدی اجرا نمی‌شود.',
                    style: TextStyle(color: HColors.muted, fontSize: 11, height: 1.8))),
                ]),
              ),
              const SizedBox(height: 22),
              Text('درخواست‌های پیشنهادی',
                style: TextStyle(color: HColors.muted, fontSize: 12, fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final suggestion in _suggestions)
                  ActionChip(
                    key: Key('assistant-suggestion-$suggestion'),
                    avatar: Icon(Icons.auto_awesome_outlined, size: 15, color: HColors.primary),
                    label: Text(suggestion),
                    onPressed: () => _selectSuggestion(suggestion),
                    backgroundColor: HColors.surface,
                    side: BorderSide(color: HColors.outline),
                    labelStyle: TextStyle(color: HColors.ink, fontSize: 11),
                  ),
              ]),
            ],
          )),
          SafeArea(top: false, child: Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            decoration: BoxDecoration(color: HColors.surface,
              border: Border(top: BorderSide(color: HColors.outline))),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(
                key: const Key('assistant-message-input'),
                controller: _controller,
                minLines: 1, maxLines: 3,
                textDirection: TextDirection.rtl,
                decoration: InputDecoration(
                  hintText: 'نوشتن درخواست (فقط پیش‌نویس)...',
                  hintStyle: TextStyle(color: HColors.placeholder, fontSize: 12),
                  filled: true, fillColor: HColors.canvas,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide(color: HColors.outline)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide(color: HColors.outline)),
                ),
              ),
              const SizedBox(height: 7),
              Row(children: [
                Expanded(child: Text('ارسال و اجرای درخواست پس از اتصال فعال می‌شود.',
                  style: TextStyle(color: HColors.muted, fontSize: 10))),
                IconButton(
                  key: const Key('assistant-send-disabled'),
                  onPressed: null,
                  tooltip: 'ارسال در این نسخه غیرفعال است',
                  icon: const Icon(Icons.send_rounded),
                ),
              ]),
            ]),
          )),
        ]),
      ),
    ),
  );
}

class _EnvironmentInfoSheet extends StatelessWidget {
  const _EnvironmentInfoSheet();
  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('وضعیت محیط آزمایشی', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        const SizedBox(height: 14),
        const _InfoRow(label: 'رابط کاربری', value: 'فعال'),
        const _InfoRow(label: 'اتصال به ایجنت', value: 'فعلاً غیرفعال'),
        const _InfoRow(label: 'محیط اجرای ایزوله', value: 'هنوز متصل نشده'),
        const _InfoRow(label: 'دسترسی به دیتابیس واقعی', value: 'ندارد'),
        const _InfoRow(label: 'Merge و Deploy', value: 'غیرفعال'),
        const SizedBox(height: 10),
        Text('پس از فراهم شدن اعتبار، اتصال محیط ایزوله در یک تغییر جداگانه و با تست امنیتی انجام می‌شود.',
          style: TextStyle(color: HColors.muted, fontSize: 12, height: 1.8)),
      ]),
    ),
  );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(children: [
      Expanded(child: Text(label, style: TextStyle(color: HColors.muted, fontSize: 12))),
      Text(value, style: TextStyle(color: HColors.ink, fontSize: 12, fontWeight: FontWeight.w600)),
    ]),
  );
}
