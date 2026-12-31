import 'package:flutter/material.dart';

class _LearningQuestion {
  const _LearningQuestion({
    required this.prompt,
    required this.options,
    required this.correctIndex,
  });

  final String prompt;
  final List<String> options;
  final int correctIndex;
}

const List<_LearningQuestion> _questions = [
  _LearningQuestion(
    prompt: '前 3 次触发雷区约定时，会发生什么？',
    options: [
      '直接扣分，没有商量的机会',
      '先提醒对方，对方可以学习免除或接受扣分',
      '什么都不发生',
    ],
    correctIndex: 1,
  ),
  _LearningQuestion(
    prompt: '触发后被扣掉的家分会去哪里？',
    options: [
      '被系统收走',
      '转给写下这条约定的家人',
      '自动捐出去',
    ],
    correctIndex: 1,
  ),
  _LearningQuestion(
    prompt: '第 4 次起再触发同一条雷区约定，会怎样？',
    options: [
      '仍然可以学习免除',
      '必定扣除约定家分，不能学习免除',
      '约定自动停用',
    ],
    correctIndex: 1,
  ),
];

class RuleLearningDialog extends StatefulWidget {
  const RuleLearningDialog({super.key});

  @override
  State<RuleLearningDialog> createState() => _RuleLearningDialogState();
}

class _RuleLearningDialogState extends State<RuleLearningDialog> {
  final Map<int, int> _answers = {};
  String? _error;

  void _submit() {
    if (_answers.length != _questions.length) {
      setState(() => _error = '请先完成所有题目');
      return;
    }
    final allCorrect = _questions.asMap().entries.every(
          (entry) => _answers[entry.key] == entry.value.correctIndex,
        );
    if (!allCorrect) {
      setState(() => _error = '还有答错的题，再想一想');
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: const Text('雷区小课堂'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '答对下面 ${_questions.length} 道题，即可学习免除本次扣分。',
              style: theme.textTheme.bodySmall,
            ),
            for (var i = 0; i < _questions.length; i++) ...[
              const SizedBox(height: 14),
              Text(
                '${i + 1}. ${_questions[i].prompt}',
                style: theme.textTheme.titleSmall,
              ),
              for (var j = 0; j < _questions[i].options.length; j++)
                RadioListTile<int>(
                  key: ValueKey<String>('learningOption-$i-$j'),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  value: j,
                  groupValue: _answers[i],
                  title: Text(_questions[i].options[j]),
                  onChanged: (value) {
                    setState(() {
                      _answers[i] = value ?? j;
                      _error = null;
                    });
                  },
                ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('取消'),
        ),
        FilledButton(
          key: const ValueKey<String>('submitLearningButton'),
          onPressed: _submit,
          child: const Text('提交学习'),
        ),
      ],
    );
  }
}
