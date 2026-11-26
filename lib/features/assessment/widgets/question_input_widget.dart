import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../models/question_model.dart';
import '../../../shared/widgets/selection_card.dart';

class IsaaQuestionInput extends StatelessWidget {
  final AssessmentQuestion question;
  final String? selectedOptionId;
  final ValueChanged<ResponseOption> onSelected;

  const IsaaQuestionInput({
    super.key,
    required this.question,
    required this.selectedOptionId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: question.options.map((opt) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: SelectionCard(
            title: opt.label,
            subtitle: opt.description,
            isSelected: selectedOptionId == opt.id,
            onTap: () => onSelected(opt),
          ),
        );
      }).toList(),
    );
  }
}

class SupplementaryQuestionInput extends StatefulWidget {
  final SupplementaryQuestion question;
  final AssessmentResponse? currentResponse;
  final void Function(List<String> selectedIds, String? textValue) onChanged;

  const SupplementaryQuestionInput({
    super.key,
    required this.question,
    required this.currentResponse,
    required this.onChanged,
  });

  @override
  State<SupplementaryQuestionInput> createState() =>
      _SupplementaryQuestionInputState();
}

class _SupplementaryQuestionInputState
    extends State<SupplementaryQuestionInput> {
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(
      text: widget.currentResponse?.textValue ?? '',
    );
  }

  @override
  void didUpdateWidget(covariant SupplementaryQuestionInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.question.id != widget.question.id) {
      _textController.text = widget.currentResponse?.textValue ?? '';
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
    final selectedIds =
        List<String>.from(widget.currentResponse?.selectedOptionIds ?? const []);

    switch (q.type) {
      case QuestionType.singleSelection:
      case QuestionType.yesNo:
      case QuestionType.dropdown:
        final currentId = selectedIds.isNotEmpty ? selectedIds.first : null;
        return Column(
          children: q.options
              .map(
                (opt) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SelectionCard(
                    title: opt.label,
                    subtitle: opt.description,
                    isSelected: currentId == opt.id,
                    onTap: () => widget.onChanged(
                      [opt.id],
                      widget.currentResponse?.textValue,
                    ),
                  ),
                ),
              )
              .toList(),
        );

      case QuestionType.multipleSelection:
      case QuestionType.multipleSelectionWithText:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...q.options.map(
              (opt) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SelectionCard(
                  title: opt.label,
                  subtitle: opt.description,
                  isMultiSelect: true,
                  isSelected: selectedIds.contains(opt.id),
                  onTap: () {
                    final updated = List<String>.from(selectedIds);
                    if (updated.contains(opt.id)) {
                      updated.remove(opt.id);
                    } else {
                      updated.add(opt.id);
                    }
                    widget.onChanged(updated, _textController.text);
                  },
                ),
              ),
            ),
            if (q.type == QuestionType.multipleSelectionWithText) ...[
              const SizedBox(height: 8),
              TextFormField(
                controller: _textController,
                maxLines: 3,
                onChanged: (val) => widget.onChanged(selectedIds, val),
                style: AppTypography.bodyLarge,
                decoration: InputDecoration(
                  hintText:
                      q.placeholderHint ?? 'Optional additional details...',
                  fillColor: AppColors.white,
                ),
              ),
            ],
          ],
        );

      case QuestionType.freeText:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _textController,
              maxLines: 5,
              onChanged: (val) => widget.onChanged(const [], val),
              style: AppTypography.bodyLarge,
              decoration: InputDecoration(
                hintText:
                    q.placeholderHint ?? 'Write your observations here...',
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
