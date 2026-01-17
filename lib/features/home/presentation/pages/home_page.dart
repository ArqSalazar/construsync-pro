import 'package:flutter/material.dart';

/// Main application home page
///
/// TODO Phase 6:
/// - Implement AdaptiveScaffold (NavigationRail for desktop, BottomNav for mobile)
/// - Add navigation to different modules
/// - Display workspace name in AppBar
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ConstrusyncPro'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.sync),
            onPressed: () {
              // TODO: Trigger manual sync
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Sync triggered (Phase 4)')),
              );
            },
            tooltip: 'Sync',
          ),
          IconButton(
            icon: const Icon(Icons.account_circle),
            onPressed: () {
              // TODO: Open user profile
            },
            tooltip: 'Profile',
          ),
        ],
      ),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        children: [
          _buildModuleCard(
            context,
            'Work Orders',
            Icons.assignment,
            Colors.blue,
            () => _showComingSoon(context, 'Work Orders'),
          ),
          _buildModuleCard(
            context,
            'Activos',
            Icons.domain,
            Colors.green,
            () => _showComingSoon(context, 'Activos'),
          ),
          _buildModuleCard(
            context,
            'Finanzas',
            Icons.attach_money,
            Colors.orange,
            () => _showComingSoon(context, 'Finanzas'),
          ),
          _buildModuleCard(
            context,
            'Calidad',
            Icons.checklist,
            Colors.purple,
            () => _showComingSoon(context, 'Calidad'),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Tasks'),
          BottomNavigationBarItem(icon: Icon(Icons.topic), label: 'Feed'),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  Widget _buildModuleCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: color),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  void _showComingSoon(BuildContext context, String module) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('$module - Coming in Phase 5+')));
  }
}
