import 'dart:async';

class SmartSuggestion {
  final _counts = <String, int>{};
  final _emitted = <String>{};
  final _controller = StreamController<String>.broadcast();

  Stream<String> get suggestions => _controller.stream;

  void track(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return;
    final count = (_counts[trimmed] ?? 0) + 1;
    _counts[trimmed] = count;
    if (count == 3 && !_emitted.contains(trimmed)) {
      _emitted.add(trimmed);
      _controller.add(trimmed);
    }
  }

  void dispose() => _controller.close();
}
