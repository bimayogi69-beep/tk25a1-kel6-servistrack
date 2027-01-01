import 'package:flutter/material.dart';

class StatusStep extends StatelessWidget {
  final String number;
  final String label;

  const StatusStep(this.number, this.label, {super.key});

  @override
  Widget build(BuildContext context) => Chip(
        avatar: CircleAvatar(child: Text(number)),
        label: Text(label),
      );
}
