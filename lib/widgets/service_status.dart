import 'package:flutter/material.dart';

const List<String> statuses = [
  'diterima',
  'dikerjakan',
  'selesai',
  'diambil',
];

Color statusColor(String status) => switch (status) {
      'diterima' => Colors.blue,
      'dikerjakan' => Colors.orange,
      'selesai' => Colors.green,
      'diambil' => Colors.grey,
      _ => Colors.white54,
    };

String statusLabel(String status) =>
    status[0].toUpperCase() + status.substring(1);

bool isNextStatus(String current, String next) =>
    statuses.indexOf(next) == statuses.indexOf(current) + 1 &&
    statuses.contains(current);
