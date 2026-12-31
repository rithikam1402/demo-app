import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/utils/colouring_history_controller.dart';

void main() {
  group('ColouringHistoryController', () {
    test('starts empty with undo, redo, and reset disabled', () {
      final controller = ColouringHistoryController();

      expect(controller.currentColors, isEmpty);
      expect(controller.canUndo, isFalse);
      expect(controller.canRedo, isFalse);
      expect(controller.canReset, isFalse);
    });

    test('undo and redo restore colour states and clear redo on new action', () {
      final controller = ColouringHistoryController();

      controller.applyColor('petal_0', Colors.purple);
      controller.applyColor('center', Colors.green);

      expect(controller.canUndo, isTrue);
      expect(controller.canRedo, isFalse);
      expect(controller.currentColors['center'], Colors.green);

      controller.undo();
      expect(controller.currentColors['center'], isNull);
      expect(controller.currentColors['petal_0'], Colors.purple);
      expect(controller.canRedo, isTrue);

      controller.redo();
      expect(controller.currentColors['center'], Colors.green);
      expect(controller.canRedo, isFalse);

      controller.undo();
      expect(controller.canRedo, isTrue);
      controller.applyColor('petal_1', Colors.pink);
      expect(controller.canRedo, isFalse);
    });

    test('reset clears all colours', () {
      final controller = ColouringHistoryController();
      controller.applyColor('petal_0', Colors.purple);

      controller.reset();
      expect(controller.currentColors, isEmpty);
      expect(controller.canReset, isFalse);
      expect(controller.canUndo, isTrue);
    });
  });
}
