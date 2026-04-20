import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/task_model.dart';
import '../models/schedule_analysis.dart';

class AiScheduleService extends ChangeNotifier {

  ScheduleAnalysis? _currentAnalysis;
  bool _isLoading = false;
  String? _errrorMessage;

  final String _apiKey = 'AIzaSyANbLP5JACwnmprm3Mb9_QkcehIbkXIAJc';

  ScheduleAnalysis? get currentAnalysis => _currentAnalysis;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errrorMessage;

  Future<void> analyzeSchedule(List<TaskModel> tasks) async {
    if (_apiKey.isEmpty || tasks.isEmpty) return;
    _isLoading = true;
    _errrorMessage = null;
    notifyListeners();

    try {
      final model = GenerativeModel(model: 'gemini-2.5-flash', apiKey: _apiKey);

      final tasksJson = jsonEncode(tasks.map((t) => t.toJson()).toList());

      final prompt =
      '''
        You are an expert student scheduling assistant. The user has provided the following
        tasks for their day in JSON format: $tasksJson

        Please provide four plain text sections only. Do not use '#' characters or markdown
        syntax. Keep the answer friendly, simple, and easy to understand.

        Use section labels like:
        Detected Conflicts:
        Ranked Tasks:
        Recommended Schedule:
        Explanation:

        In Detected Conflicts, list any scheduling overlaps in plain language.
        In Ranked Tasks, show which tasks need attention first.
        In Recommended Schedule, provide a revised timeline with start and end times.
        In Explanation, explain why this recommendation was made.
      ''';

      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);

      _currentAnalysis = _parseResponse(response.text ?? '');


    } catch (e) {
      _errrorMessage = 'Failed $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  ScheduleAnalysis _parseResponse(String fullText) {
    final text = fullText.replaceAll('#', '').trim();
    final labels = [
      'Detected Conflicts:',
      'Ranked Tasks:',
      'Recommended Schedule:',
      'Explanation:',
    ];

    String extract(String label) {
      final start = text.indexOf(label);
      if (start == -1) return '';
      final begin = start + label.length;
      var end = text.length;
      for (final nextLabel in labels) {
        if (nextLabel == label) continue;
        final nextIndex = text.indexOf(nextLabel, begin);
        if (nextIndex != -1 && nextIndex < end) end = nextIndex;
      }
      return text.substring(begin, end).trim();
    }

    final conflicts = extract('Detected Conflicts:');
    final rankedTasks = extract('Ranked Tasks:');
    final recommendedSchedule = extract('Recommended Schedule:');
    final explanation = extract('Explanation:');

    return ScheduleAnalysis(
      conflicts: conflicts,
      rankTasks: rankedTasks,
      recommendedSchedule: recommendedSchedule,
      explanation: explanation,
    );
  }
}