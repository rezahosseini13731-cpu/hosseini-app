import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/hosseini_theme.dart';
import '../../core/widgets/hosseini_orb.dart';
import '../assistant/hosseini_offline_assistant.dart';
import '../assistant/backend_lab_health_check.dart';

class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});
  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _assistant = HosseiniOfflineAssistant();
  final _backendHealthCheck = BackendLabHealthCheck();
  bool _checkingBackend = false;
  String _backendHealthMessage = 'بدون اتصال شبکه';

  Future<void> _checkBackendLab() async {
    if (_checkingBackend) return;
    setState(() => _checkingBackend = true);
    final result = await _backendHealthCheck.check();
    if (!mounted) return;
    setState(() {
      _checkingBackend = false;
      _backendHealthMessage = result.message;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.message)),
    );
  }
  final List<_ChatEntry> _messages = [
    const _ChatEntry(
      fromUser: false,
      text: 'سلام. من دستیار آزمایشی HOSSEINI هستم. می‌توانم چند جست‌وجو، محاسبه و تطبیق محدود را روی داده‌های کاملاً ساختگی انجام بدهم.',
    ),
  ];

  static const _suggestions = [
    'ملک ۱۰۱ رو نشون بده',
    'قیمت هر متر ملک ۱۰۱ چقدره؟',
    'برای نیاز نیما ملک مناسب پیدا کن',
    'اجرای تست گیتهاب',
  ];

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _selectSuggestion(String value) {
    setState(() {
      _controller.text = value;
      _controller.selection = TextSelection.collapsed(offset: value.length);
    });
  }

  void _send() {
    final message = _controller.text.trim();
    if (message.isEmpty) return;
    final reply = _assistant.respond(message);
    setState(() {
      _messages.add(_ChatEntry(fromUser: true, text: message));
      _messages.add(_ChatEntry(
        fromUser: false,
        text: reply.text,
        tool: reply.tool,
        isGithubHandoff: reply.isGithubHandoff,
      ));
      _controller.clear();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _copyGithubLink() async {
    await Clipboard.setData(
      const ClipboardData(text: HosseiniOfflineAssistant.githubActionsUrl),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('لینک GitHub Actions کپی شد.')),
    );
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
                Expanded(child: Text('دستیار محلی · داده‌های ساختگی',
                  style: TextStyle(color: HColors.ink, fontSize: 12, fontWeight: FontWeight.w600))),
                TextButton(
                  key: const Key('backend-lab-health-check'),
                  onPressed: _checkingBackend ? null : _checkBackendLab,
                  child: _checkingBackend
                      ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                      : Text('بررسی اتصال', style: TextStyle(color: HColors.primary, fontSize: 10)),
                ),
              ]),
            ),
          ),
          Expanded(child: ListView(
            key: const Key('assistant-conversation'),
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
            children: [
              Center(child: HosseiniOrb(size: 76)),
              const SizedBox(height: 10),
              Text(_backendHealthMessage, key: const Key('backend-lab-health-message'), textAlign: TextAlign.center,
                style: TextStyle(color: HColors.muted, fontSize: 10)),
              const SizedBox(height: 8),
              Text('دستیار هوشمند HOSSEINI', textAlign: TextAlign.center,
                style: TextStyle(color: HColors.ink, fontSize: 17, fontWeight: FontWeight.w700)),
              const SizedBox(height: 5),
              Text('نسخهٔ آزمایشی آفلاین · فقط عملیات محدود و خواندنی',
                textAlign: TextAlign.center,
                style: TextStyle(color: HColors.muted, fontSize: 11, height: 1.8)),
              const SizedBox(height: 20),
              for (var i = 0; i < _messages.length; i++)
                _MessageBubble(entry: _messages[i], onCopyGithub: _copyGithubLink),
              const SizedBox(height: 12),
              Text('برای شروع', style: TextStyle(color: HColors.muted, fontSize: 12, fontWeight: FontWeight.w600)),
              const SizedBox(height: 9),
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
            child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Expanded(child: TextField(
                key: const Key('assistant-message-input'),
                controller: _controller,
                minLines: 1, maxLines: 4,
                textDirection: TextDirection.rtl,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                decoration: InputDecoration(
                  hintText: 'پیامت را بنویس...',
                  hintStyle: TextStyle(color: HColors.placeholder, fontSize: 12),
                  filled: true, fillColor: HColors.canvas,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide(color: HColors.outline)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide(color: HColors.outline)),
                ),
              )),
              const SizedBox(width: 8),
              IconButton.filled(
                key: const Key('assistant-send-button'),
                onPressed: _send,
                tooltip: 'ارسال پیام',
                icon: const Icon(Icons.send_rounded),
              ),
            ]),
          )),
        ]),
      ),
    ),
  );
}

class _ChatEntry {
  const _ChatEntry({
    required this.fromUser,
    required this.text,
    this.tool,
    this.isGithubHandoff = false,
  });
  final bool fromUser;
  final String text;
  final String? tool;
  final bool isGithubHandoff;
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.entry, required this.onCopyGithub});
  final _ChatEntry entry;
  final VoidCallback onCopyGithub;

  @override
  Widget build(BuildContext context) {
    final color = entry.fromUser ? HColors.primary.withValues(alpha: .10) : HColors.surface;
    return Align(
      alignment: entry.fromUser ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 330),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: HColors.outline),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (!entry.fromUser && entry.tool != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(_toolLabel(entry.tool!), style: TextStyle(color: HColors.primary, fontSize: 10, fontWeight: FontWeight.w700)),
              ),
            SelectableText(entry.text, style: TextStyle(color: HColors.ink, fontSize: 12, height: 1.9)),
            if (entry.isGithubHandoff) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: onCopyGithub,
                  icon: const Icon(Icons.copy_rounded, size: 16),
                  label: const Text('کپی لینک GitHub Actions'),
                ),
              ),
            ],
          ]),
        ),
      ),
    );
  }

  String _toolLabel(String tool) => switch (tool) {
    'search_properties' => 'جست‌وجوی فایل آزمایشی',
    'search_people' => 'جست‌وجوی شخص آزمایشی',
    'calculate_price' => 'محاسبهٔ آزمایشی',
    'evaluate_match' => 'ارزیابی تطبیق آزمایشی',
    'github_actions' => 'ارجاع امن به GitHub',
    'blocked' => 'درخواست مسدود شد',
    _ => 'پاسخ دستیار آزمایشی',
  };
}

class _EnvironmentInfoSheet extends StatelessWidget {
  const _EnvironmentInfoSheet();
  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('وضعیت دستیار آزمایشی', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        const SizedBox(height: 14),
        const _InfoRow(label: 'گفت‌وگو و ابزارهای محدود', value: 'فعال · آفلاین'),
        const _InfoRow(label: 'نوع موتور', value: 'قواعد قطعی؛ نه مدل زبانی'),
        const _InfoRow(label: 'داده‌ها', value: 'ساختگی و آزمایشی'),
        const _InfoRow(label: 'اتصال به دیتابیس واقعی', value: 'ندارد'),
        const _InfoRow(label: 'ارسال خودکار دستور به GitHub', value: 'ندارد'),
        const _InfoRow(label: 'GitHub Actions', value: 'ارجاع دستی با ورود Owner'),
        const _InfoRow(label: 'ویرایش و حذف اطلاعات', value: 'مسدود'),
        const SizedBox(height: 10),
        Text('GitHub فقط برای اجرای Workflowهای مشخص در مرورگر استفاده می‌شود. هیچ توکن یا کلید محرمانه‌ای داخل APK قرار نمی‌گیرد. این نسخه هنوز به مدل زبانی زنده یا داده‌های دفتر متصل نیست.',
          style: TextStyle(color: HColors.muted, fontSize: 12, height: 1.8)),
        ]),
      ),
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
      Flexible(child: Text(value, textAlign: TextAlign.end,
        style: TextStyle(color: HColors.ink, fontSize: 11, fontWeight: FontWeight.w600))),
    ]),
  );
}
