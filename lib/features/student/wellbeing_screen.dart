import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import 'package:flutter_animate/flutter_animate.dart';

class WellbeingScreen extends ConsumerStatefulWidget {
  const WellbeingScreen({super.key});

  @override
  ConsumerState<WellbeingScreen> createState() => _WellbeingScreenState();
}

class _WellbeingScreenState extends ConsumerState<WellbeingScreen> {
  bool _isFocusMode = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Digital Wellbeing')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Focus Mode Toggle
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _isFocusMode
                      ? [const Color(0xFF1B5E20), const Color(0xFF4CAF50)]
                      : [const Color(0xFFFFFFFF), const Color(0xFFF5F5F5)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Icon(
                    _isFocusMode ? Icons.do_not_disturb_on : Icons.notifications_active,
                    size: 64,
                    color: _isFocusMode ? Colors.white : Colors.grey,
                  ).animate(target: _isFocusMode ? 1 : 0).scale(begin: const Offset(1, 1), end: const Offset(1.2, 1.2)),
                  const SizedBox(height: 16),
                  Text(
                    _isFocusMode ? 'Focus Mode Active' : 'Focus Mode Off',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: _isFocusMode ? Colors.white : Colors.black87,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _isFocusMode
                        ? 'Notifications silenced. Academic apps prioritized.'
                        : 'You will receive all notifications.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _isFocusMode ? Colors.white70 : Colors.black54),
                  ),
                  const SizedBox(height: 24),
                  Switch(
                    value: _isFocusMode,
                    onChanged: (val) => setState(() => _isFocusMode = val),
                    activeThumbColor: Colors.white,
                    activeTrackColor: Colors.green.shade200,
                  ),
                ],
              ),
            ).animate().fadeIn().slideY(begin: -0.1),
            
            const SizedBox(height: 32),
            
            // Stats
            Text(
              'Your Productivity',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
             Row(
               children: [
                 Expanded(child: _buildStatCard('Study Time', '4h 30m', Icons.timer)),
                 const SizedBox(width: 16),
                 Expanded(child: _buildStatCard('Distractions', '12', Icons.phonelink_erase)),
               ],
             ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 32, color: AppTheme.primaryBlue),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Text(title, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
