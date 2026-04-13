class ScheduleAnalysis {
  final String conflicts;
  final String rankTasks;
  final String recommendedSchedule;
  final String explanation;

  ScheduleAnalysis ({
   required this.conflicts, required this.rankTasks,
   required this.recommendedSchedule,
    required this.explanation
  });
}

