import 'package:flutter/material.dart';

class TimerDialog extends StatefulWidget {
  const TimerDialog({Key? key}) : super(key: key);

  @override
  State<TimerDialog> createState() => _TimerDialogState();
}

class _TimerDialogState extends State<TimerDialog> {
  final TextEditingController _secondsCtrl = TextEditingController(text: '10');

  @override
  void dispose() {
    _secondsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Create a timer'),
      content: TextField(
        controller: _secondsCtrl,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(labelText: 'Seconds'),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: () {
            final sec = int.tryParse(_secondsCtrl.text.trim()) ?? 10;
            Navigator.pop<int>(context, sec);
          },
          child: const Text('OK'),
        )
      ],
    );
  }
}
