import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/sos_provider.dart';
import '../providers/mesh_provider.dart';
import '../widgets/sos_form.dart';
import '../widgets/dashboard_list.dart';
import '../widgets/map_view.dart';
import '../widgets/mesh_visualization.dart';
import '../widgets/charts_widget.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SOSProvider>().refreshBackendStatus();
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final sosProvider = Provider.of<SOSProvider>(context);
    final meshProvider = Provider.of<MeshProvider>(context);
    final isWideScreen = MediaQuery.of(context).size.width >= 980;

    return Scaffold(
      appBar: AppBar(
        title: const Text('RescueLink Control Center'),
        actions: [
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.person_outline),
            onPressed: () => _showProfileDialog(context),
          ),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () => authProvider.logout(),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 980;
          if (isWide) {
            return Row(
              children: [
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: _onItemTapped,
                  labelType: NavigationRailLabelType.all,
                  leading: Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 18),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: const Color(0xFFD94F38),
                          child: Text(
                            (authProvider.currentUser?.name.isNotEmpty ?? false)
                                ? authProvider.currentUser!.name[0]
                                    .toUpperCase()
                                : 'R',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text('RescueLink',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                  destinations: const [
                    NavigationRailDestination(
                        icon: Icon(Icons.list), label: Text('SOS')),
                    NavigationRailDestination(
                        icon: Icon(Icons.map), label: Text('Map')),
                    NavigationRailDestination(
                        icon: Icon(Icons.network_check), label: Text('Mesh')),
                    NavigationRailDestination(
                        icon: Icon(Icons.bar_chart), label: Text('Charts')),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(
                  child: Column(
                    children: [
                      _buildHeader(sosProvider, meshProvider, isWide: true),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                          child: _buildCurrentTab(),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }

          return Column(
            children: [
              _buildHeader(sosProvider, meshProvider, isWide: false),
              Expanded(child: _buildCurrentTab()),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showSOSDialog(context),
        backgroundColor: const Color(0xFFD94F38),
        child: const Icon(Icons.sos),
      ),
      bottomNavigationBar: isWideScreen
          ? null
          : BottomNavigationBar(
              items: const <BottomNavigationBarItem>[
                BottomNavigationBarItem(icon: Icon(Icons.list), label: 'SOS'),
                BottomNavigationBarItem(icon: Icon(Icons.map), label: 'Map'),
                BottomNavigationBarItem(
                    icon: Icon(Icons.network_check), label: 'Mesh'),
                BottomNavigationBarItem(
                    icon: Icon(Icons.bar_chart), label: 'Charts'),
              ],
              currentIndex: _selectedIndex,
              selectedItemColor: const Color(0xFFD94F38),
              onTap: _onItemTapped,
            ),
    );
  }

  Widget _buildCurrentTab() {
    switch (_selectedIndex) {
      case 1:
        return const MapView();
      case 2:
        return const MeshVisualization();
      case 3:
        return const ChartsWidget();
      default:
        return const DashboardList();
    }
  }

  Widget _buildHeader(SOSProvider sosProvider, MeshProvider meshProvider,
      {required bool isWide}) {
    return Container(
      margin: EdgeInsets.fromLTRB(isWide ? 12 : 12, 12, isWide ? 12 : 12, 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF1E2A3B), Color(0xFF13253D), Color(0xFF1D3557)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(
              color: Color(0x33000000), blurRadius: 16, offset: Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _statCard(
                  'Total', '${sosProvider.totalCount}', Icons.sos_outlined),
              _statCard('Critical', '${sosProvider.criticalCount}',
                  Icons.priority_high),
              _statCard('Pending', '${sosProvider.pendingCount}',
                  Icons.pending_actions),
              _statCard('Mesh Links', '${meshProvider.activeLinks}',
                  Icons.hub_outlined),
              _statCard('Avg', sosProvider.avgPriority.toStringAsFixed(2),
                  Icons.show_chart),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _statusChip(
                sosProvider.isBackendAvailable
                    ? 'Backend Online'
                    : 'Backend Offline',
                sosProvider.isBackendAvailable
                    ? const Color(0xFF2A9D8F)
                    : const Color(0xFFE76F51),
                sosProvider.isBackendAvailable
                    ? Icons.cloud_done
                    : Icons.cloud_off,
              ),
              _statusChip(
                sosProvider.isSimulationRunning
                    ? 'Auto Simulation ON'
                    : 'Auto Simulation OFF',
                sosProvider.isSimulationRunning
                    ? const Color(0xFF4CC9F0)
                    : const Color(0xFF8D99AE),
                Icons.bolt_outlined,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              SizedBox(
                width: isWide ? 220 : 260,
                child: OutlinedButton.icon(
                  onPressed: sosProvider.addMockIncident,
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('Simulate Incident'),
                ),
              ),
              SizedBox(
                width: isWide ? 220 : 260,
                child: ElevatedButton.icon(
                  onPressed: () => _showSOSDialog(context),
                  icon: const Icon(Icons.notification_important),
                  label: const Text('Create SOS'),
                ),
              ),
              SizedBox(
                width: isWide ? 220 : 260,
                child: OutlinedButton.icon(
                  onPressed: sosProvider.toggleLiveSimulation,
                  icon: Icon(sosProvider.isSimulationRunning
                      ? Icons.pause
                      : Icons.play_arrow),
                  label: Text(sosProvider.isSimulationRunning
                      ? 'Pause Simulation'
                      : 'Start Simulation'),
                ),
              ),
              SizedBox(
                width: isWide ? 220 : 260,
                child: OutlinedButton.icon(
                  onPressed: () {
                    sosProvider.refreshBackendStatus();
                    meshProvider.discoverNodes();
                  },
                  icon: const Icon(Icons.sync),
                  label: const Text('Refresh Network'),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _statusChip(String label, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(label,
              style: TextStyle(color: color, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _statCard(String label, String value, IconData icon) {
    return Container(
      constraints: const BoxConstraints(minWidth: 118),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0x22FFFFFF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, size: 18, color: const Color(0xFFBFD7EA)),
          const SizedBox(height: 4),
          Text(value,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          Text(label,
              style: const TextStyle(fontSize: 11, color: Colors.white70)),
        ],
      ),
    );
  }

  void _showSOSDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const SOSForm(),
    );
  }

  void _showProfileDialog(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Name: ${authProvider.currentUser?.name}'),
            Text('Phone: ${authProvider.currentUser?.phone}'),
            Text('Location: ${authProvider.currentUser?.location}'),
            Row(
              children: [
                const Text('Rescue Team: '),
                Switch(
                  value: authProvider.currentUser?.isRescueTeam ?? false,
                  onChanged: (value) => authProvider.toggleRescueTeam(),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close')),
        ],
      ),
    );
  }
}
