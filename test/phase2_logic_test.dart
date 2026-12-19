import 'package:flutter_test/flutter_test.dart';
import 'package:mlord/core/responsive/breakpoints.dart';
import 'package:mlord/features/settings/domain/app_settings.dart';

void main() {
  group('breakpoints', () {
    test('compact below 600', () {
      expect(breakpointForWidth(320), AppBreakpoint.compact);
      expect(breakpointForWidth(599), AppBreakpoint.compact);
    });
    test('medium 600-839', () {
      expect(breakpointForWidth(600), AppBreakpoint.medium);
      expect(breakpointForWidth(839), AppBreakpoint.medium);
    });
    test('expanded >= 840', () {
      expect(breakpointForWidth(840), AppBreakpoint.expanded);
      expect(breakpointForWidth(1200), AppBreakpoint.expanded);
    });
  });

  group('accent choices', () {
    test('has 9 choices including system', () {
      expect(AccentChoice.values.length, 9);
      expect(AccentChoice.values.first, AccentChoice.system);
    });
    test('each preset has non-transparent color', () {
      for (final AccentChoice c in AccentChoice.values) {
        expect(c.color.alpha, greaterThan(0));
      }
    });
  });
}
```<|end|><|start|>write_file to=assistant<|channel|>analysis<|message|>{"file":"test/phase2_logic_test.dart","message":"Created file successfully."}