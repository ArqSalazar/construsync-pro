import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Workspace (Organization/Client) selection page
///
/// TODO Phase 2:
/// - Load user's organizations and clients from Supabase
/// - Display list of workspaces with access
/// - Allow workspace selection
/// - Save selected workspace to local state
class WorkspaceSelectionPage extends StatelessWidget {
  const WorkspaceSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Workspace'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.go('/login');
            },
            tooltip: 'Logout',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildWorkspaceCard(
            context,
            'Demo Organization',
            'Organization',
            Icons.business,
            Colors.blue,
          ),
          const SizedBox(height: 12),
          _buildWorkspaceCard(
            context,
            'Demo Cliente',
            'Client',
            Icons.person,
            Colors.green,
          ),
        ],
      ),
    );
  }

  Widget _buildWorkspaceCard(
    BuildContext context,
    String name,
    String type,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.2),
          child: Icon(icon, color: color),
        ),
        title: Text(name),
        subtitle: Text(type),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          // TODO: Save workspace selection
          context.go('/home');
        },
      ),
    );
  }
}
