import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

class _ChatMessage {
  final String id;
  final bool isParent;
  final String title;
  final String body;
  final String? badge;
  final DateTime timestamp;

  const _ChatMessage({
    required this.id,
    required this.isParent,
    required this.title,
    required this.body,
    this.badge,
    required this.timestamp,
  });
}

class _SupportTopic {
  final String group;
  final IconData icon;
  final String title;
  final String subtitle;
  final String prompt;
  final String replyTitle;
  final String replyBadge;
  final String replyBody;

  const _SupportTopic({
    required this.group,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.prompt,
    required this.replyTitle,
    required this.replyBadge,
    required this.replyBody,
  });
}

class SupportChatScreen extends StatefulWidget {
  const SupportChatScreen({super.key});

  @override
  State<SupportChatScreen> createState() => _SupportChatScreenState();
}

class _SupportChatScreenState extends State<SupportChatScreen> {
  final TextEditingController _inputCtrl = TextEditingController();
  final TextEditingController _topicSearchCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();

  final List<_ChatMessage> _messages = [];
  bool _isTyping = false;
  bool _userScrolledUp = false;
  String _selectedGroupFilter = 'All Topics';

  static const List<_SupportTopic> _topics = [
    _SupportTopic(
      group: 'Milestones & Screening',
      icon: Icons.child_care_outlined,
      title: 'Developmental milestones',
      subtitle: 'What early signs to observe',
      prompt: 'What developmental milestones should I observe at home?',
      replyTitle: 'Developmental Milestones Guide',
      replyBadge: 'Guidance',
      replyBody:
          'Every child grows at their own pace. Helpful areas to observe include how your child responds to their name, shares enjoyment, uses gestures or words, plays with others, and reacts to everyday sounds or textures.\n\nThis assistant shares general information only and does not diagnose autism. If you notice persistent changes or loss of skills, discuss them with a paediatrician.',
    ),
    _SupportTopic(
      group: 'Milestones & Screening',
      icon: Icons.menu_book_outlined,
      title: 'ISAA terminology',
      subtitle: 'Understanding scores and bands',
      prompt: 'What does the ISAA score and printed band mean?',
      replyTitle: 'Understanding ISAA Terms',
      replyBadge: 'ISAA Info',
      replyBody:
          'The Indian Scale for Assessment of Autism (ISAA) has 40 items across 6 domains: Social Relationship, Emotional Responsiveness, Speech-Language, Behaviour Patterns, Sensory Aspects, and Cognitive Component.\n\nPrinted score bands are reference indicators only. A qualified clinician must interpret results alongside direct observation.',
    ),
    _SupportTopic(
      group: 'Questionnaire Help',
      icon: Icons.assignment_outlined,
      title: 'Assessment instructions',
      subtitle: 'How to answer & save drafts',
      prompt: 'How do I complete and save the screening questionnaire?',
      replyTitle: 'How the Questionnaire Works',
      replyBadge: 'Instructions',
      replyBody:
          'Questions are shown one at a time across 6 ISAA domains plus optional developmental context. Your answers save automatically on this device after every selection, so you can pause and resume anytime from the Home or Assessment Progress screens.',
    ),
    _SupportTopic(
      group: 'Questionnaire Help',
      icon: Icons.help_outline_rounded,
      title: 'Rating options explained',
      subtitle: 'Rarely vs Sometimes vs Frequently',
      prompt: 'How should I choose between Rarely, Sometimes, and Frequently?',
      replyTitle: 'Choosing Response Options',
      replyBadge: 'Tips',
      replyBody:
          'Think about how your child typically behaves over recent weeks rather than on a single day:\n• Rarely: Up to ~20% of the time\n• Sometimes: ~21–40% of the time\n• Frequently: ~41–60% of the time\n• Mostly / Always: Most or all of the time\n\nYou can revisit and edit any answer on the Review screen before submitting.',
    ),
    _SupportTopic(
      group: 'Consultations & Guides',
      icon: Icons.medical_information_outlined,
      title: 'Preparing for a visit',
      subtitle: 'What to bring to a specialist',
      prompt: 'How can I prepare for a consultation with a specialist?',
      replyTitle: 'Consultation Preparation',
      replyBadge: 'Checklist',
      replyBody:
          'Consider bringing:\n1. Your exported Kindred Path summary report.\n2. Any prior hearing, vision, speech, or medical records.\n3. Specific examples of daily routines, strengths, and questions.\n\nYou can explore specialists using the Find Support map.',
    ),
    _SupportTopic(
      group: 'Consultations & Guides',
      icon: Icons.explore_outlined,
      title: 'Platform navigation',
      subtitle: 'Where to find profiles & reports',
      prompt: 'Where do I switch child profiles or view past reports?',
      replyTitle: 'Navigating Kindred Path',
      replyBadge: 'Navigation',
      replyBody:
          '• Home: View your active child, ongoing assessment, and recent activity.\n• Child Profiles: Switch, add, or edit profiles and upload history.\n• Assessments: Track section-by-section progress.\n• Reports: View ISAA scores, domain notes, and Next Steps.',
    ),
    _SupportTopic(
      group: 'Safety & Urgent Care',
      icon: Icons.health_and_safety_outlined,
      title: 'Urgent safety concerns',
      subtitle: 'When to seek immediate care',
      prompt: 'What should I do if there is an urgent medical or safety concern?',
      replyTitle: 'Urgent Medical & Safety Guidance',
      replyBadge: 'Important',
      replyBody:
          'Kindred Path is not an emergency service and cannot provide urgent medical advice.\n\nIf your child is in immediate physical danger, experiencing a medical emergency, or showing severe self-injurious behaviour, please contact your local emergency services or visit the nearest hospital emergency department immediately.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
    _seedWelcomeMessage();
  }

  void _seedWelcomeMessage() {
    _messages.add(
      _ChatMessage(
        id: 'welcome_1',
        isParent: false,
        title: 'Parent Support Assistant',
        badge: 'Demo Guide',
        body:
            'Hello. Ask about developmental milestones, ISAA screening terms, questionnaire steps, or preparing for a specialist visit.\n\nNote: Live AI chat is not connected in this frontend prototype—replies use curated non-diagnostic parent guidance.',
        timestamp: DateTime.now(),
      ),
    );
  }

  void _onScroll() {
    if (!_scrollCtrl.hasClients) return;
    final maxScroll = _scrollCtrl.position.maxScrollExtent;
    final current = _scrollCtrl.position.pixels;
    _userScrolledUp = (maxScroll - current) > 80;
  }

  void _scrollToBottom() {
    if (_userScrolledUp) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _topicSearchCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendMessage(String rawText, {_SupportTopic? matchedTopic}) async {
    final text = rawText.trim();
    if (text.isEmpty || _isTyping) return;

    _inputCtrl.clear();
    _userScrolledUp = false;

    setState(() {
      _messages.add(
        _ChatMessage(
          id: 'p_${DateTime.now().millisecondsSinceEpoch}',
          isParent: true,
          title: 'You',
          body: text,
          timestamp: DateTime.now(),
        ),
      );
      _isTyping = true;
    });
    _scrollToBottom();

    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;

    final reply = _buildLocalResponse(text, matchedTopic: matchedTopic);

    setState(() {
      _isTyping = false;
      _messages.add(
        _ChatMessage(
          id: 'a_${DateTime.now().millisecondsSinceEpoch}',
          isParent: false,
          title: reply.title,
          badge: reply.badge,
          body: reply.body,
          timestamp: DateTime.now(),
        ),
      );
    });
    _scrollToBottom();
  }

  ({String title, String badge, String body}) _buildLocalResponse(
    String input, {
    _SupportTopic? matchedTopic,
  }) {
    if (matchedTopic != null) {
      return (
        title: matchedTopic.replyTitle,
        badge: matchedTopic.replyBadge,
        body: matchedTopic.replyBody,
      );
    }

    final q = input.toLowerCase();
    if (q.contains('emergency') ||
        q.contains('urgent') ||
        q.contains('hurt') ||
        q.contains('danger') ||
        q.contains('bleed') ||
        q.contains('seizure')) {
      final urgent = _topics.last;
      return (
        title: urgent.replyTitle,
        badge: urgent.replyBadge,
        body: urgent.replyBody,
      );
    }

    for (final t in _topics) {
      if (q.contains(t.title.toLowerCase().split(' ').first)) {
        return (title: t.replyTitle, badge: t.replyBadge, body: t.replyBody);
      }
    }

    if (q.contains('diagnos') || q.contains('autistic')) {
      return (
        title: 'Screening Support Notice',
        badge: 'Important',
        body:
            'Kindred Path is an early screening-support platform, not a diagnostic tool. Neither the questionnaire nor this chat can diagnose autism or prescribe treatment. Please share your report with a qualified developmental paediatrician or psychologist.',
      );
    }

    return (
      title: 'Frontend Demo Guidance',
      badge: 'Local Demo',
      body:
          'Live AI chat is not connected in this frontend-only prototype. Please choose one of the support topics (such as Developmental milestones, ISAA terminology, Questionnaire help, or Preparing for a visit) or explore Parent Guides and Find Support.',
    );
  }

  void _clearConversation() {
    setState(() {
      _messages.clear();
      _isTyping = false;
    });
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final m = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $ampm';
  }

  List<_SupportTopic> get _filteredTopics {
    final query = _topicSearchCtrl.text.trim().toLowerCase();
    return _topics.where((t) {
      if (_selectedGroupFilter != 'All Topics' &&
          t.group != _selectedGroupFilter) {
        return false;
      }
      if (query.isEmpty) return true;
      return t.title.toLowerCase().contains(query) ||
          t.subtitle.toLowerCase().contains(query) ||
          t.group.toLowerCase().contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.sizeOf(context).width >= 820;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            // Reference-Matched Top Header Bar
            _ChatHeaderBar(
              onBack: () => context.pop(),
              onClear: _messages.isEmpty ? null : _clearConversation,
            ),
            const Divider(height: 1),
            Expanded(
              child: isDesktop
                  ? Row(
                      children: [
                        // Left Topics Panel (strictly matching reference left node panel)
                        SizedBox(
                          width: 316,
                          child: _LeftTopicsPanel(
                            searchCtrl: _topicSearchCtrl,
                            selectedGroup: _selectedGroupFilter,
                            topics: _filteredTopics,
                            onSearchChanged: (_) => setState(() {}),
                            onGroupChanged: (g) =>
                                setState(() => _selectedGroupFilter = g),
                            onSelectTopic: (topic) => _sendMessage(
                              topic.prompt,
                              matchedTopic: topic,
                            ),
                          ),
                        ),
                        const VerticalDivider(width: 1),
                        Expanded(child: _buildChatCanvas(isDesktop: true)),
                      ],
                    )
                  : _buildChatCanvas(isDesktop: false),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatCanvas({required bool isDesktop}) {
    return Container(
      color: const Color(0xFFFAFBF9),
      child: Column(
        children: [
          // Top floating status pill + Mobile quick-topic strip
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Column(
              children: [
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      '${_topics.length} topics  |  Non-diagnostic  |  Local prototype',
                      style: AppTypography.caption.copyWith(fontSize: 12),
                    ),
                  ),
                ),
                if (!isDesktop) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _topics.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 6),
                      itemBuilder: (context, idx) {
                        final t = _topics[idx];
                        return ActionChip(
                          label: Text(
                            t.title,
                            style: AppTypography.labelMedium.copyWith(
                              color: AppColors.obsidian,
                              fontSize: 12,
                            ),
                          ),
                          backgroundColor: AppColors.white,
                          side: const BorderSide(color: AppColors.border),
                          onPressed: () =>
                              _sendMessage(t.prompt, matchedTopic: t),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Conversation Thread
          Expanded(
            child: _messages.isEmpty && !_isTyping
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () {
                              setState(() => _seedWelcomeMessage());
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.obsidian,
                              foregroundColor: AppColors.white,
                              minimumSize: const Size(180, 44),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(22),
                              ),
                            ),
                            icon: const Icon(Icons.play_arrow_rounded, size: 18),
                            label: const Text('Start conversation'),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Select a topic or type a question below.',
                            style: AppTypography.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    controller: _scrollCtrl,
                    padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
                    itemCount: _messages.length + (_isTyping ? 1 : 0),
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      if (index == _messages.length) {
                        return const _TypingIndicatorCard();
                      }
                      final msg = _messages[index];
                      return _MessageNodeBubble(
                        message: msg,
                        timeText: _formatTime(msg.timestamp),
                      );
                    },
                  ),
          ),

          // Bottom Input Bar (Enter-to-send + Multiline + 48px touch targets)
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
            decoration: const BoxDecoration(
              color: AppColors.white,
              border: Border(top: BorderSide(color: AppColors.divider)),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: CallbackShortcuts(
                        bindings: {
                          const SingleActivator(LogicalKeyboardKey.enter): () {
                            _sendMessage(_inputCtrl.text);
                          },
                        },
                        child: TextField(
                          controller: _inputCtrl,
                          minLines: 1,
                          maxLines: 4,
                          textInputAction: TextInputAction.newline,
                          style: AppTypography.bodyMedium,
                          decoration: InputDecoration(
                            hintText:
                                'Ask about milestones, ISAA terms, or preparation...',
                            filled: true,
                            fillColor: AppColors.surfaceMuted,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide:
                                  const BorderSide(color: AppColors.border),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide:
                                  const BorderSide(color: AppColors.border),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                color: AppColors.forestGreen,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Semantics(
                      button: true,
                      label: 'Send message',
                      child: SizedBox(
                        width: 48,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _isTyping
                              ? null
                              : () => _sendMessage(_inputCtrl.text),
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.zero,
                            backgroundColor: AppColors.obsidian,
                            foregroundColor: AppColors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Icon(
                            Icons.arrow_upward_rounded,
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatHeaderBar extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback? onClear;

  const _ChatHeaderBar({required this.onBack, this.onClear});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          InkWell(
            onTap: onBack,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(
                Icons.chevron_left_rounded,
                size: 22,
                color: AppColors.obsidian,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Support · Parent Guidance',
                  style: AppTypography.caption.copyWith(fontSize: 11.5),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Parent Support Assistant',
                  style: AppTypography.headingMedium.copyWith(fontSize: 17.5),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF0DA),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Color(0xFFB87B14),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'Local demo',
                  style: AppTypography.labelMedium.copyWith(
                    color: const Color(0xFF6B4709),
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          if (onClear != null) ...[
            const SizedBox(width: 8),
            IconButton(
              tooltip: 'Clear conversation',
              onPressed: onClear,
              style: IconButton.styleFrom(
                minimumSize: const Size(42, 42),
                side: const BorderSide(color: AppColors.border),
              ),
              icon: const Icon(
                Icons.delete_sweep_outlined,
                size: 19,
                color: AppColors.obsidian,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LeftTopicsPanel extends StatelessWidget {
  final TextEditingController searchCtrl;
  final String selectedGroup;
  final List<_SupportTopic> topics;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onGroupChanged;
  final ValueChanged<_SupportTopic> onSelectTopic;

  const _LeftTopicsPanel({
    required this.searchCtrl,
    required this.selectedGroup,
    required this.topics,
    required this.onSearchChanged,
    required this.onGroupChanged,
    required this.onSelectTopic,
  });

  @override
  Widget build(BuildContext context) {
    const groups = [
      'All Topics',
      'Milestones & Screening',
      'Questionnaire Help',
      'Consultations & Guides',
      'Safety & Urgent Care',
    ];

    return Container(
      color: AppColors.white,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  initialValue: selectedGroup,
                  isExpanded: true,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    filled: true,
                    fillColor: AppColors.surfaceMuted,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                  items: groups
                      .map(
                        (g) => DropdownMenuItem(
                          value: g,
                          child: Text(g, style: AppTypography.labelLarge),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) onGroupChanged(v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: searchCtrl,
                  onChanged: onSearchChanged,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.obsidian,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Find a topic...',
                    prefixIcon: const Icon(Icons.search_rounded, size: 18),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              itemCount: topics.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final t = topics[index];
                return Material(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: () => onSelectTopic(t),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: AppColors.mintSageSoft,
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: Icon(
                              t.icon,
                              size: 18,
                              color: AppColors.forestGreen,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  t.title,
                                  style: AppTypography.labelLarge.copyWith(
                                    fontSize: 13.5,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  t.subtitle,
                                  style: AppTypography.caption.copyWith(
                                    fontSize: 11.5,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageNodeBubble extends StatelessWidget {
  final _ChatMessage message;
  final String timeText;

  const _MessageNodeBubble({
    required this.message,
    required this.timeText,
  });

  @override
  Widget build(BuildContext context) {
    if (message.isParent) {
      return Semantics(
        label: 'Your message at $timeText: ${message.body}',
        child: Align(
          alignment: Alignment.centerRight,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.obsidian,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    message.body,
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(timeText, style: AppTypography.caption),
              ],
            ),
          ),
        ),
      );
    }

    // Assistant Card Bubble (strictly matching reference green-bordered node card)
    return Semantics(
      label: 'Support assistant at $timeText: ${message.title}. ${message.body}',
      child: Align(
        alignment: Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.forestGreen,
                    width: 1.35,
                  ),
                  boxShadow: AppColors.softCardShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppColors.mintSage,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.support_agent_rounded,
                            size: 18,
                            color: AppColors.forestGreen,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            message.title,
                            style: AppTypography.labelLarge,
                          ),
                        ),
                        if (message.badge != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.mintSage,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              message.badge!,
                              style: AppTypography.labelMedium.copyWith(
                                fontSize: 11,
                                color: AppColors.forestGreen,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      message.body,
                      style: AppTypography.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text(timeText, style: AppTypography.caption),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypingIndicatorCard extends StatelessWidget {
  const _TypingIndicatorCard();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.forestGreen,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Preparing guidance...',
              style: AppTypography.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
