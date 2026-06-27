import 'package:flutter/material.dart';

// ponytail: stub — full implementation in Task 7
class KeyboardBar extends StatelessWidget {
  final void Function(String key) onKeyTap;
  const KeyboardBar({super.key, required this.onKeyTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      color: const Color(0xFF21252B),
      child: const Center(
        child: Text('KB bar — Task 7',
            style: TextStyle(color: Colors.grey, fontSize: 10)),
      ),
    );
  }
}
