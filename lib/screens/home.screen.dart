// screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:residence_front/providers/auth_provider.dart';
import 'package:residence_front/providers/resident_provider.dart';
import 'package:residence_front/providers/appartement_provider.dart';
import 'package:residence_front/screens/auth/login_screen.dart';
import 'package:residence_front/screens/residents/residents_list_screen.dart';
import 'package:residence_front/screens/appartements/appartements_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final residentProvider = Provider.of<ResidentProvider>(context, listen: false);
    final appartementProvider = Provider.of<AppartementProvider>(context, listen: false);

    await Future.wait([
      residentProvider.loadResidents(),
      appartementProvider.loadAppartements(),
    ]);
  }

  Future<void> _handleLogout() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.logout();

    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    final List<Widget> screens = [
      _DashboardScreen(),
      const ResidentsListScreen(),
      const AppartementsListScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion Résidence'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
          PopupMenuButton<void>(
            icon: const Icon(Icons.account_circle),
            itemBuilder: (context) {
              final entries = <PopupMenuEntry<void>>[
                PopupMenuItem<void>(
                  enabled: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user?.fullName ?? 'Utilisateur',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text(user?.email ?? '', style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                PopupMenuItem<void>(
                  child: const Row(
                    children: [
                      Icon(Icons.logout, size: 20),
                      SizedBox(width: 8),
                      Text('Déconnexion'),
                    ],
                  ),
                  onTap: _handleLogout,
                ),
              ];
              return entries;
            },
          ),
        ],
      ),
      body: screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard), label: 'Accueil'),
          NavigationDestination(icon: Icon(Icons.people), label: 'Résidents'),
          NavigationDestination(icon: Icon(Icons.apartment), label: 'Appartements'),
        ],
      ),
    );
  }
}

class _DashboardScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer2<ResidentProvider, AppartementProvider>(
      builder: (context, residentProvider, appartementProvider, child) {
        final totalResidents = residentProvider.residents.length;
        final totalAppartements = appartementProvider.appartements.length;
        final appartementsLibres = appartementProvider.availableAppartements.length;
        final appartementsOccupes = appartementProvider.occupiedAppartements.length;

        return RefreshIndicator(
          onRefresh: () async {
            await Future.wait([
              residentProvider.loadResidents(),
              appartementProvider.loadAppartements(),
            ]);
          },
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Tableau de bord',
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 16),

              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  _StatCard(
                    title: 'Résidents',
                    value: '$totalResidents',
                    icon: Icons.people,
                    color: Colors.blue,
                  ),
                  _StatCard(
                    title: 'Appartements',
                    value: '$totalAppartements',
                    icon: Icons.apartment,
                    color: Colors.purple,
                  ),
                  _StatCard(
                    title: 'Libres',
                    value: '$appartementsLibres',
                    icon: Icons.check_circle,
                    color: Colors.green,
                  ),
                  _StatCard(
                    title: 'Occupés',
                    value: '$appartementsOccupes',
                    icon: Icons.home,
                    color: Colors.orange,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 8),
            Text(value,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Text(title, style: TextStyle(color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }
}