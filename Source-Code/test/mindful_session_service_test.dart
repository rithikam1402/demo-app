import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/models/mindful_session.dart';
import 'package:rainwater_calculator/services/mindful_session_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MindfulSessionService', () {
    test('calculates today and all-time mindful minutes', () async {
      final now = DateTime.now();
      final yesterday = now.subtract(const Duration(days: 1));

      SharedPreferences.setMockInitialValues({
        'colourcalm_mindful_sessions':
            '[{"artworkId":"mandala_lotus","date":"${now.toIso8601String()}","durationSeconds":180},'
            '{"artworkId":"floral_meadow","date":"${yesterday.toIso8601String()}","durationSeconds":240}]',
      });

      final service = MindfulSessionService();
      final totals = await service.getTotals();

      expect(totals.todayMinutes, 3);
      expect(totals.allTimeMinutes, 7);
      expect(totals.sessionCount, 2);
    });

    test('handles invalid stored JSON gracefully', () async {
      SharedPreferences.setMockInitialValues({
        'colourcalm_mindful_sessions': 'not-valid-json',
      });

      final service = MindfulSessionService();
      final totals = await service.getTotals();

      expect(totals.todayMinutes, 0);
      expect(totals.allTimeMinutes, 0);
      expect(totals.sessionCount, 0);
    });
  });

  group('MindfulSession', () {
    test('returns null on missing fields', () {
      expect(MindfulSession.fromJson({'artworkId': 'a'}), isNull);
    });
  });
}
