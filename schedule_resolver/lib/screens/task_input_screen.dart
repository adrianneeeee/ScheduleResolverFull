import 'dart:ui'; // Required for Glassmorphism
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/schedule_provider.dart';
import '../models/task_model.dart';

class TaskInputScreen extends StatefulWidget {
  const TaskInputScreen({super.key});
  @override
  State<TaskInputScreen> createState() => _TaskInputScreenState();
}

class _TaskInputScreenState extends State<TaskInputScreen> {
  final _formKey = GlobalKey<FormState>();

  // Aesthetic Constants
  static const vintageCream = Color(0xFFF4F1EA);
  static const vintageGold = Color(0xFFB89E67);
  static const deepCharcoal = Color(0xFF2C2C2C);

  // Existing logic/variables preserved
  String _title = '';
  String _category = 'Class';
  DateTime _date = DateTime.now();
  TimeOfDay _startTime = TimeOfDay.now();
  TimeOfDay _endTime = TimeOfDay.now().replacing(hour: TimeOfDay.now().hour + 1);
  double _urgency = 3, _importance = 3, _effort = 1.0;
  String _energy = 'Medium';

  final List<String> _cats = ['Class', 'Org Work', 'Study', 'Rest', 'Other'];
  final List<String> _energies = ['Low', 'Medium', 'High'];

  Future<void> _pickTime(bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _startTime : _endTime,
      builder: (context, child) => Theme(
        data: ThemeData.light().copyWith(
          colorScheme: const ColorScheme.light(primary: vintageGold, onPrimary: Colors.white, surface: vintageCream),
          textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: deepCharcoal)),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => isStart ? _startTime = picked : _endTime = picked);
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      Provider.of<ScheduleProvider>(context, listen: false).addTask(
        title: _title, category: _category, date: _date,
        startTime: _startTime, endTime: _endTime,
        urgency: _urgency.toInt(), importance: _importance.toInt(),
        estimatedEffortHours: _effort, energyLevel: _energy,
      );
      Navigator.pop(context);
    }
  }

  // Glassmorphic Wrapper matching Dashboard
  Widget _buildGlassContainer({required Widget child, EdgeInsetsGeometry? padding}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.3),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.4), width: 1.2),
          ),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: vintageCream,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text('NEW ENTRY',
            style: GoogleFonts.cinzel(letterSpacing: 4, fontWeight: FontWeight.bold, color: deepCharcoal)),
        backgroundColor: Colors.white.withOpacity(0.2),
        elevation: 0,
        centerTitle: true,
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
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Section: Title
                Text('TASK IDENTIFIER', style: GoogleFonts.montserrat(fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.bold, color: deepCharcoal.withOpacity(0.6))),
                const SizedBox(height: 8),
                _buildGlassContainer(
                  child: TextFormField(
                    style: GoogleFonts.inter(fontWeight: FontWeight.w500),
                    decoration: const InputDecoration(hintText: 'e.g. Research Session', border: InputBorder.none, hintStyle: TextStyle(color: Colors.black26)),
                    onSaved: (value) => _title = value!,
                    validator: (v) => v!.isEmpty ? 'Field required' : null,
                  ),
                ),
                const SizedBox(height: 24),

                // Section: Category & Energy
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('CATEGORY', style: GoogleFonts.montserrat(fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.bold, color: deepCharcoal.withOpacity(0.6))),
                          const SizedBox(height: 8),
                          _buildGlassContainer(
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _category,
                                isExpanded: true,
                                icon: const Icon(Icons.arrow_drop_down, color: vintageGold),
                                items: _cats.map((c) => DropdownMenuItem(value: c, child: Text(c, style: GoogleFonts.inter(fontSize: 14)))).toList(),
                                onChanged: (val) => setState(() => _category = val!),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ENERGY', style: GoogleFonts.montserrat(fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.bold, color: deepCharcoal.withOpacity(0.6))),
                          const SizedBox(height: 8),
                          _buildGlassContainer(
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _energy,
                                isExpanded: true,
                                icon: const Icon(Icons.bolt, color: vintageGold, size: 18),
                                items: _energies.map((e) => DropdownMenuItem(value: e, child: Text(e, style: GoogleFonts.inter(fontSize: 14)))).toList(),
                                onChanged: (val) => setState(() => _energy = val!),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Section: Timeline
                Text('TIMELINE', style: GoogleFonts.montserrat(fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.bold, color: deepCharcoal.withOpacity(0.6))),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => _pickTime(true),
                        child: _buildGlassContainer(
                          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                          child: Row(
                            children: [
                              const Icon(Icons.access_time, size: 16, color: vintageGold),
                              const SizedBox(width: 8),
                              Text(_startTime.format(context), style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: InkWell(
                        onTap: () => _pickTime(false),
                        child: _buildGlassContainer(
                          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                          child: Row(
                            children: [
                              const Icon(Icons.login_rounded, size: 16, color: vintageGold),
                              const SizedBox(width: 8),
                              Text(_endTime.format(context), style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),

                // Section: Priorities
                _buildGlassContainer(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text('URGENCY', style: GoogleFonts.montserrat(fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.bold)),
                      Slider(
                          value: _urgency, min: 1, max: 5, divisions: 4,
                          activeColor: vintageGold, inactiveColor: Colors.black12,
                          onChanged: (val) => setState(() => _urgency = val)
                      ),
                      const SizedBox(height: 12),
                      Text('IMPORTANCE', style: GoogleFonts.montserrat(fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.bold)),
                      Slider(
                          value: _importance, min: 1, max: 5, divisions: 4,
                          activeColor: deepCharcoal, inactiveColor: Colors.black12,
                          onChanged: (val) => setState(() => _importance = val)
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // Action Button
                SizedBox(
                  height: 60,
                  child: ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: deepCharcoal,
                      foregroundColor: vintageCream,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text('SAVE TO CANVAS', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, letterSpacing: 3, fontSize: 13)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}