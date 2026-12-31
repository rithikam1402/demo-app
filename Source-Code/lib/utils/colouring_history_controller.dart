import 'package:flutter/material.dart';

class ColouringHistoryController {
  Map<String, Color> _currentColors = {};
  final List<Map<String, Color>> _undoStack = [];
  final List<Map<String, Color>> _redoStack = [];

  Map<String, Color> get currentColors => Map<String, Color>.unmodifiable(_currentColors);
  bool get canUndo => _undoStack.isNotEmpty;
  bool get canRedo => _redoStack.isNotEmpty;
  bool get canReset => _currentColors.isNotEmpty;

  void loadInitial(Map<String, Color> initialColors) {
    _currentColors = Map<String, Color>.from(initialColors);
    _undoStack.clear();
    _redoStack.clear();
  }

  void applyColor(String regionId, Color color) {
    _undoStack.add(Map<String, Color>.from(_currentColors));
    _currentColors = Map<String, Color>.from(_currentColors)..[regionId] = color;
    _redoStack.clear();
  }

  void undo() {
    if (!canUndo) return;
    _redoStack.add(Map<String, Color>.from(_currentColors));
    _currentColors = _undoStack.removeLast();
  }

  void redo() {
    if (!canRedo) return;
    _undoStack.add(Map<String, Color>.from(_currentColors));
    _currentColors = _redoStack.removeLast();
  }

  void reset() {
    if (!canReset) return;
    _undoStack.add(Map<String, Color>.from(_currentColors));
    _currentColors = {};
    _redoStack.clear();
  }
}
