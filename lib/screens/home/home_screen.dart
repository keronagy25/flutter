import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/trip_provider.dart';
import '../../data/services/weather_api_service.dart';
import '../../widgets/custom/trip_card_widget.dart';
import '../../widgets/custom/weather_card.dart';
import '../../widgets/shared/bottom_nav_bar.dart';
import '../../widgets/shared/app_drawer.dart';
import '../../widgets/shared/empty_state_widget.dart';
import '../../data/models/trip_model.dart';

// ─── Shell with Bottom Nav ────────────
class HomeScreen extends StatefulWidget {
  final Widget child;
  const HomeScreen({super.key, required this.child});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<String> _routes = [
    '/home',
    '/trips',
    '/journal',
    '/profile',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
          context.go(_routes[index]);
        },
      ),
    );
  }
}

// ─── Home Content ─────────────────────
class HomeContent extends StatefulWidget {
  const HomeContent({super.key});

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  final WeatherApiService _weatherService = WeatherApiService();
  WeatherModel? _weatherData;
  bool _isWeatherLoading = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final authProvider = context.read<AuthProvider>();
    final tripProvider = context.read<TripProvider>();

    if (authProvider.user != null) {
      await tripProvider.loadTrips(authProvider.user!.uid);
    }

    await _loadWeather('Paris');
  }

  Future<void> _loadWeather(String city) async {
    setState(() => _isWeatherLoading = true);
    final weather = await _weatherService.getWeather(city);
    if (mounted) {
      setState(() {
        _weatherData = weather;
        _isWeatherLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final tripProvider = context.watch<TripProvider>();
    final user = authProvider.user;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      drawer: const AppDrawer(),
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(context, user?.displayName ?? 'Traveler'),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats
                  _buildStatsRow(tripProvider),
                  const SizedBox(height: 24),

                  // Weather
                  _buildWeatherSection(),
                  const SizedBox(height: 24),

                  // Ongoing Trips
                  if (tripProvider.ongoingTrips.isNotEmpty) ...[
                    _buildSectionHeader(
                      'Ongoing Trips ✈️',
                      onSeeAll: () => context.go('/trips'),
                    ),
                    const SizedBox(height: 12),
                    _buildTripsList(tripProvider.ongoingTrips),
                    const SizedBox(height: 24),
                  ],

                  // Upcoming
                  _buildSectionHeader(
                    'Upcoming Trips 📅',
                    onSeeAll: () => context.go('/trips'),
                  ),
                  const SizedBox(height: 12),

                  tripProvider.upcomingTrips.isEmpty
                      ? EmptyStateWidget(
                          icon: Icons.map_outlined,
                          title: 'No Upcoming Trips',
                          subtitle: 'Start planning your next adventure!',
                          buttonText: 'Plan a Trip',
                          onButtonPressed: () => context.go('/trips'),
                        )
                      : _buildTripsList(tripProvider.upcomingTrips),

                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context, String userName) {
    return SliverAppBar(
      expandedHeight: 160,
      floating: false,
      pinned: true,
      backgroundColor: const Color(0xFF2196F3),
      leading: Builder(
        builder: (ctx) => IconButton(
          icon: const Icon(Icons.menu_rounded, color: Colors.white),
          onPressed: () => Scaffold.of(ctx).openDrawer(),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(
            Icons.notifications_outlined,
            color: Colors.white,
          ),
          onPressed: () {},
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1565C0), Color(0xFF2196F3)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _greeting(),
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    userName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Ready for your next adventure?',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatsRow(TripProvider provider) {
    return Row(
      children: [
        _statCard(
          Icons.flight_takeoff_rounded,
          provider.trips.length,
          'Total',
          const Color(0xFF2196F3),
        ),
        const SizedBox(width: 12),
        _statCard(
          Icons.check_circle_rounded,
          provider.completedTrips.length,
          'Done',
          const Color(0xFF4CAF50),
        ),
        const SizedBox(width: 12),
        _statCard(
          Icons.schedule_rounded,
          provider.upcomingTrips.length,
          'Planned',
          const Color(0xFFFF9800),
        ),
      ],
    );
  }

  Widget _statCard(
    IconData icon,
    int count,
    String label,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 8),
            Text(
              '$count',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF9095A0),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherSection() {
    if (_isWeatherLoading) {
      return Container(
        height: 80,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_weatherData == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Destination Weather 🌤️'),
        const SizedBox(height: 12),
        WeatherCard(weatherData: _weatherData!, isCompact: true),
      ],
    );
  }

  Widget _buildSectionHeader(String title, {VoidCallback? onSeeAll}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2D3142),
          ),
        ),
        if (onSeeAll != null)
          TextButton(
            onPressed: onSeeAll,
            child: const Text('See All'),
          ),
      ],
    );
  }

  Widget _buildTripsList(List<TripModel> trips) {
    final display = trips.length > 3 ? trips.sublist(0, 3) : trips;
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: display.length,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final trip = display[index];
        return TripCardWidget(
          title: trip.title,
          destination: trip.destination,
          startDate: trip.startDate,
          endDate: trip.endDate,
          budget: trip.budget,
          rating: trip.rating,
          status: TripCardStatus.values.firstWhere(
            (e) => e.name == trip.status.name,
            orElse: () => TripCardStatus.planned,
          ),
          onTap: () => context.go('/trips/${trip.id}'),
        );
      },
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good Morning,';
    if (h < 17) return 'Good Afternoon,';
    return 'Good Evening,';
  }
}