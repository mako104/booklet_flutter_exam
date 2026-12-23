import 'package:booklet_exam/cubit/goals/goals_cubit.dart';
import 'package:booklet_exam/cubit/library/library_state.dart';
import 'package:booklet_exam/cubit/settings/settings_cubit.dart';
import 'package:booklet_exam/models/book.dart';
import 'package:booklet_exam/models/reading_goal.dart';
import 'package:booklet_exam/services/preferences_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fakes.dart';

void main() {
  group('SettingsCubit', () {
    test('defaults', () async {
      SharedPreferences.setMockInitialValues({});
      final c = SettingsCubit(PreferencesService(await SharedPreferences.getInstance()));
      expect(c.state.locale.languageCode, 'ru');
      expect(c.state.isDark, isFalse);
      await c.close();
    });

    test('language and theme are persisted and restored', () async {
      SharedPreferences.setMockInitialValues({});
      final sp = await SharedPreferences.getInstance();
      final c = SettingsCubit(PreferencesService(sp));
      await c.setLanguage('kk');
      await c.setDark(true);
      expect(c.state.locale.languageCode, 'kk');
      await c.close();

      final restored = SettingsCubit(PreferencesService(sp));
      expect(restored.state.locale.languageCode, 'kk');
      expect(restored.state.isDark, isTrue);
      await restored.close();
    });
  });

  group('GoalsCubit', () {
    test('combines goals with finished books of the current year', () async {
      final goals = FakeGoalsRepository();
      final books = FakeBooksRepository();
      final c = GoalsCubit(goals, books, clock: () => DateTime(2026, 6, 1));
      c.bind('u1');
      goals.controller.add([
        ReadingGoal(id: 'g', title: '2 books', type: GoalType.books, target: 2, year: 2026, createdAt: DateTime(2026, 1, 1)),
      ]);
      books.controller.add([
        makeBook('1', 'A', status: ReadingStatus.completed, total: 100, finishedAt: DateTime(2026, 3, 1)),
        makeBook('2', 'B', status: ReadingStatus.completed, total: 150, finishedAt: DateTime(2026, 4, 1)),
      ]);
      await Future<void>.delayed(Duration.zero);
      expect(c.state.status, LoadStatus.success);
      expect(c.state.booksThisYear, 2);
      expect(c.state.pagesThisYear, 250);
      expect(c.state.goals.single.achieved, isTrue);
      await c.close();
    });

    test('addGoal sends trimmed goal to repository', () async {
      final goals = FakeGoalsRepository();
      final c = GoalsCubit(goals, FakeBooksRepository(), clock: () => DateTime(2026, 6, 1));
      c.bind('u1');
      await c.addGoal(title: '  Read  ', type: GoalType.pages, target: 1000, year: 2026);
      expect(goals.added.single.title, 'Read');
      await c.close();
    });
  });
}
