import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../models/question_model.dart';
import '../../../shared/widgets/app_dropdown.dart';
import '../../../shared/widgets/selection_card.dart';

class QuestionInputWidget extends StatefulWidget {
  final QuestionModel question;
  final dynamic currentValue;
  final ValueChanged<dynamic> onChanged;

  const QuestionInputWidget({
    super.key,
    required this.question,
    required this.currentValue,
    required this.onChanged,
  });

  @override
  State<QuestionInputWidget> createState() => _QuestionInputWidgetState();
}

class _QuestionInputWidgetState extends State<QuestionInputWidget> {
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(
      text: widget.question.type == QuestionType.freeText
          ? (widget.currentValue?.toString() ?? '')
          : '',
    );
  }

  @override
  void didUpdateWidget(covariant QuestionInputWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.question.id != widget.question.id) {
      _textController.text = widget.question.type == QuestionType.freeText
          ? (widget.currentValue?.toString() ?? '')
          : '';
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.question;

    switch (q.type) {
      case QuestionType.singleSelection:
      case QuestionType.yesNo:
        return Column(
          children: [
            ...q.options.map(
              (opt) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SelectionCard(
                  title: opt.label,
                  subtitle: opt.subtitle,
                  isSelected: widget.currentValue == opt.id,
                  onTap: () => widget.onChanged(opt.id),
                ),
              ),
            ),
            if (q.allowNotSure)
              SelectionCard(
                title: 'Not sure / Not observed',
                subtitle: 'Select if you have not had a chance to observe this',
                isSelected: widget.currentValue == 'not_sure',
                onTap: () => widget.onChanged('not_sure'),
              ),
          ],
        );

      case QuestionType.multipleSelection:
        final selectedList = (widget.currentValue is List)
            ? List<String>.from(widget.currentValue as List)
            : <String>[];

        void toggle(String id) {
          final updated = List<String>.from(selectedList);
          if (id == 'not_sure' || id == 'none') {
            if (updated.contains(id)) {
              updated.remove(id);
            } else {
              updated
                ..clear()
                ..add(id);
            }
          } else {
            updated.remove('not_sure');
            updated.remove('none');
            if (updated.contains(id)) {
              updated.remove(id);
            } else {
              updated.add(id);
            }
          }
          widget.onChanged(updated);
        }

        return Column(
          children: [
            ...q.options.map(
              (opt) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SelectionCard(
                  title: opt.label,
                  subtitle: opt.subtitle,
                  isMultiSelect: true,
                  isSelected: selectedList.contains(opt.id),
                  onTap: () => toggle(opt.id),
                ),
              ),
            ),
            if (q.allowNotSure)
              SelectionCard(
                title: 'Not sure / Not observed',
                isMultiSelect: true,
                isSelected: selectedList.contains('not_sure'),
                onTap: () => toggle('not_sure'),
              ),
          ],
        );

      case QuestionType.dropdown:
        final items = [
          ...q.options.map(
            (o) => DropdownMenuItem<String>(
              value: o.id,
              child: Text(o.label),
            ),
          ),
          if (q.allowNotSure)
            const DropdownMenuItem<String>(
              value: 'not_sure',
              child: Text('Not sure / Not observed'),
            ),
        ];
        final current = items.any((i) => i.value == widget.currentValue)
            ? widget.currentValue as String?
            : null;
        return AppDropdown<String>(
          label: 'Select the closest observation',
          hint: 'Choose an option',
          value: current,
          items: items,
          onChanged: (val) => widget.onChanged(val),
        );

      case QuestionType.freeText:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _textController,
              maxLines: 5,
              onChanged: widget.onChanged,
              style: AppTypography.bodyLarge,
              decoration: InputDecoration(
                hintText: q.placeholderHint ?? 'Write your observations here...',
                fillColor: AppColors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Optional • Saved automatically as you type',
              style: AppTypography.caption,
            ),
          ],
        );
    }
  }
}
