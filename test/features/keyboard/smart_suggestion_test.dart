import 'package:flutter_test/flutter_test.dart';
import 'package:fishterm/features/keyboard/smart_suggestion.dart';

void main() {
  group('SmartSuggestion', () {
    late SmartSuggestion suggester;
    setUp(() => suggester = SmartSuggestion());
    tearDown(() => suggester.dispose());

    test('emits suggestion after 3 identical inputs', () async {
      final emitted = <String>[];
      final sub = suggester.suggestions.listen(emitted.add);

      suggester.track('sudo systemctl restart nginx');
      suggester.track('sudo systemctl restart nginx');
      expect(emitted, isEmpty);
      suggester.track('sudo systemctl restart nginx');
      await Future.microtask(() {});
      expect(emitted, ['sudo systemctl restart nginx']);

      await sub.cancel();
    });

    test('does not emit for different inputs', () async {
      final emitted = <String>[];
      final sub = suggester.suggestions.listen(emitted.add);

      suggester.track('ls -la');
      suggester.track('pwd');
      suggester.track('whoami');
      await Future.microtask(() {});
      expect(emitted, isEmpty);

      await sub.cancel();
    });

    test('does not emit for empty/whitespace input', () async {
      final emitted = <String>[];
      final sub = suggester.suggestions.listen(emitted.add);

      for (var i = 0; i < 5; i++) { suggester.track('   '); }
      await Future.microtask(() {});
      expect(emitted, isEmpty);

      await sub.cancel();
    });

    test('does not emit again after 4th identical input', () async {
      final emitted = <String>[];
      final sub = suggester.suggestions.listen(emitted.add);

      for (var i = 0; i < 6; i++) { suggester.track('git status'); }
      await Future.microtask(() {});
      expect(emitted.length, 1);

      await sub.cancel();
    });
  });
}
