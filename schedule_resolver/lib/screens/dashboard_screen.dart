import 'dart:ui'; // Required for ImageFilter (Glassmorphism)
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart'; // Ensure you fixed the 'F' typo in main
import '../providers/schedule_provider.dart';
import '../services/ai_schedule_service.dart';
import '../models/task_model.dart';
import 'task_input_screen.dart';
import 'recommendation_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheduleProvider = Provider.of<ScheduleProvider>(context);
    final aiService = Provider.of<AiScheduleService>(context);

    final sortedTasks = List<TaskModel>.from(scheduleProvider.tasks);
    sortedTasks.sort((a, b) => a.startTime.hour.compareTo(b.startTime.hour));

    // Vintage Palette
    const vintageCream = Color(0xFFF4F1EA);
    const vintageGold = Color(0xFFB89E67);
    const deepCharcoal = Color(0xFF2C2C2C);

    return Scaffold(
      backgroundColor: vintageCream,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          'THE RESOLVER',
          style: GoogleFonts.cinzel(
            letterSpacing: 4,
            fontWeight: FontWeight.bold,
            color: deepCharcoal,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white.withOpacity(0.2),
        elevation: 0,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(color: Colors.transparent),
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          // Subtle gradient to give a vintage paper depth
          gradient: RadialGradient(
            colors: [vintageCream, Color(0xFFE8E2D2)],
            radius: 1.5,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            children: [
              const SizedBox(height: 120), // Spacing for glass appbar

              // AI Recommendation Section (Glassmorphic)
              if (aiService.currentAnalysis != null)
                _buildGlassContainer(
                  child: Column(
                    children: [
                      Text(
                        'STRATEGY READY',
                        style: GoogleFonts.montserrat(
                          fontSize: 12,
                          letterSpacing: 2,
                          fontWeight: FontWeight.w600,
                          color: deepCharcoal,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const RecommendationScreen()),
                        ),
                        child: Text(
                          'REVIEW INSIGHTS →',
                          style: GoogleFonts.montserrat(
                            color: vintageGold,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    ],
                  ),
                ),

              const SizedBox(height: 20),

              // Task List
              Expanded(
                child: sortedTasks.isEmpty
                    ? Center(
                  child: Text(
                    'Your canvas is empty.',
                    style: GoogleFonts.inter(
                      fontStyle: FontStyle.italic,
                      color: Colors.grey,
                    ),
                  ),
                )
                    : ListView.separated(
                  itemCount: sortedTasks.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final task = sortedTasks[index];
                    return _buildGlassContainer(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          task.title.toUpperCase(),
                          style: GoogleFonts.montserrat(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                            color: deepCharcoal,
                          ),
                        ),
                        subtitle: Text(
                          "${task.startTime.hour.toString().padLeft(2, '0')}:${task.startTime.minute.toString().padLeft(2, '0')} | ${task.category}",
                          style: GoogleFonts.inter(fontSize: 12, color: Colors.black54),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.close, size: 20, color: Colors.black38),
                          onPressed: () => scheduleProvider.removeTask(task.id),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Action Button
              if (sortedTasks.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 30.0, top: 10),
                  child: SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: aiService.isLoading
                          ? null
                          : () => aiService.analyzeSchedule(scheduleProvider.tasks),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: deepCharcoal,
                        foregroundColor: vintageCream,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: aiService.isLoading
                          ? const CircularProgressIndicator(color: vintageCream)
                          : Text(
                        'AI RESOLVE',
                        style: GoogleFonts.montserrat(
                          letterSpacing: 2,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: vintageGold,
        elevation: 4,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const TaskInputScreen()),
        ),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  // Helper for Glassmorphism UI
  Widget _buildGlassContainer({required Widget child, EdgeInsetsGeometry? padding}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: padding ?? const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.4),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.5),
          ),
          child: child,
        ),
      ),
    );
  }
}
