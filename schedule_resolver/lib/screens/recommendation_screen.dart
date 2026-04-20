import 'dart:ui'; // Required for Glassmorphism
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/ai_schedule_service.dart';

class RecommendationScreen extends StatelessWidget {
  const RecommendationScreen({super.key});

  // Aesthetic Constants matching Dashboard
  static const vintageCream = Color(0xFFF4F1EA);
  static const vintageGold = Color(0xFFB89E67);
  static const deepCharcoal = Color(0xFF2C2C2C);

  @override
  Widget build(BuildContext context) {
    final aiService = Provider.of<AiScheduleService>(context);
    final analysis = aiService.currentAnalysis;

    // Aesthetic "No Data" Screen
    if (analysis == null) {
      return Scaffold(
        backgroundColor: vintageCream,
        body: Center(
          child: Text(
            'NO STRATEGY GENERATED',
            style: GoogleFonts.cinzel(letterSpacing: 2, color: Colors.grey),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: vintageCream,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          'AI RESOLUTION',
          style: GoogleFonts.cinzel(
            letterSpacing: 4,
            fontWeight: FontWeight.bold,
            color: deepCharcoal,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white.withOpacity(0.2),
        elevation: 0,
        foregroundColor: deepCharcoal,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(color: Colors.transparent),
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            colors: [vintageCream, Color(0xFFE8E2D2)],
            radius: 1.5,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(left: 20, right: 20, top: 120, bottom: 40),
          child: Column(
            children: [
              _buildSection(
                context,
                'DETECTED CONFLICTS',
                analysis.conflicts,
                Icons.warning_amber_rounded,
              ),
              const SizedBox(height: 20),
              _buildSection(
                context,
                'RANKED PRIORITIES',
                analysis.rankTasks,
                Icons.format_list_numbered,
              ),
              const SizedBox(height: 20),
              _buildSection(
                context,
                'OPTIMIZED SCHEDULE',
                analysis.recommendedSchedule,
                Icons.calendar_today,
              ),
              const SizedBox(height: 20),
              _buildSection(
                context,
                'STRATEGIC EXPLANATION',
                analysis.explanation,
                Icons.lightbulb_outline,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Glassmorphic Section Builder
  Widget _buildSection(BuildContext context, String title, String content, IconData icon) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.3),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.4), width: 1.2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 20, color: vintageGold),
                  const SizedBox(width: 10),
                  Text(
                    title,
                    style: GoogleFonts.montserrat(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                      color: deepCharcoal,
                    ),
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12.0),
                child: Divider(color: Colors.black12, thickness: 1),
              ),
              Text(
                content,
                style: GoogleFonts.inter(
                  fontSize: 15,
                  height: 1.6,
                  color: deepCharcoal.withOpacity(0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}