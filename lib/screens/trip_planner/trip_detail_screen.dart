import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../../providers/trip_provider.dart';
import '../../data/models/trip_model.dart';
import '../../data/services/weather_api_service.dart';
import '../../widgets/custom/weather_card.dart';
import '../../widgets/custom/gradient_button.dart';

class TripDetailScreen extends StatefulWidget {
  final String tripId;
  const TripDetailScreen({super.key, required this.tripId});

  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen> {
  final WeatherApiService _weatherService = WeatherApiService();
  WeatherModel? _weatherData;
  bool _isWeatherLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadWeather());
  }

  Future<void> _loadWeather() async {
    final tripProvider = context.read<TripProvider>();
    if (tripProvider.trips.isEmpty) return;

    final trip = tripProvider.trips.firstWhere(
      (t) => t.id == widget.tripId,
      orElse: () => tripProvider.trips.first,
    );

    setState(() => _isWeatherLoading = true);
    final weather = await _weatherService.getWeather(
      trip.destination.split(',').first,
    );
    if (mounted) {
      setState(() {
        _weatherData = weather;
        _isWeatherLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tripProvider = context.watch<TripProvider>();

    if (tripProvider.trips.isEmpty) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final trip = tripProvider.trips.firstWhere(
      (t) => t.id == widget.tripId,
      orElse: () => tripProvider.trips.first,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context, trip),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInfoCard(trip),
                  const SizedBox(height: 20),

                  // Weather
                  if (_isWeatherLoading)
                    const Center(child: CircularProgressIndicator())
                  else if (_weatherData != null) ...[
                    const Text(
                      'Current Weather 🌤️',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3142),
                      ),
                    ),
                    const SizedBox(height: 12),
                    WeatherCard(weatherData: _weatherData!),
                    const SizedBox(height: 20),
                  ],

                  // Activities
                  if (trip.activities.isNotEmpty) ...[
                    _buildActivities(trip),
                    const SizedBox(height: 20),
                  ],

                  // Rating
                  if (trip.status == TripStatus.completed) ...[
                    _buildRating(trip),
                    const SizedBox(height: 20),
                  ],

                  // Actions
                  _buildActions(context, trip),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, TripModel trip) {
    return SliverAppBar(
      expandedHeight: 260,
      pinned: true,
      backgroundColor: const Color(0xFF2196F3),
      leading: IconButton(
        onPressed: () => context.go('/trips'),
        icon: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.3),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.arrow_back_ios_rounded,
            color: Colors.white,
            size: 16,
          ),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1565C0), Color(0xFF00B4D8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: const Center(
                child: Icon(
                  Icons.travel_explore_rounded,
                  size: 80,
                  color: Colors.white24,
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(0.7),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    trip.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        color: Colors.white70,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        trip.destination,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(TripModel trip) {
    final duration =
        trip.endDate.difference(trip.startDate).inDays + 1;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _stat(
                Icons.calendar_today_rounded,
                DateFormat('MMM dd').format(trip.startDate),
                'Start',
                const Color(0xFF2196F3),
              ),
              _vDivider(),
              _stat(
                Icons.event_rounded,
                DateFormat('MMM dd').format(trip.endDate),
                'End',
                const Color(0xFFFF6B35),
              ),
              _vDivider(),
              _stat(
                Icons.access_time_rounded,
                '$duration days',
                'Duration',
                const Color(0xFF4CAF50),
              ),
              _vDivider(),
              _stat(
                Icons.attach_money_rounded,
                '\$${trip.budget.toStringAsFixed(0)}',
                'Budget',
                const Color(0xFF9C27B0),
              ),
            ],
          ),
          const Divider(height: 28),
          const Text(
            'About',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            trip.description.isEmpty
                ? 'No description added.'
                : trip.description,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF9095A0),
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _stat(
    IconData icon,
    String value,
    String label,
    Color color,
  ) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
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
    );
  }

  Widget _vDivider() {
    return Container(height: 40, width: 1, color: Colors.grey[200]);
  }

  Widget _buildActivities(TripModel trip) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Activities 🎯',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2D3142),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: trip.activities.map((a) {
            return Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF2196F3).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFF2196F3).withOpacity(0.3),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 14,
                    color: Color(0xFF2196F3),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    a,
                    style: const TextStyle(
                      color: Color(0xFF2196F3),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildRating(TripModel trip) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Rate This Trip ⭐',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: RatingBar.builder(
              initialRating: trip.rating ?? 0,
              minRating: 1,
              direction: Axis.horizontal,
              allowHalfRating: true,
              itemCount: 5,
              itemSize: 40,
              itemPadding:
                  const EdgeInsets.symmetric(horizontal: 4),
              itemBuilder: (context, _) => const Icon(
                Icons.star_rounded,
                color: Color(0xFFFFD700),
              ),
              onRatingUpdate: (rating) {},
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions(BuildContext context, TripModel trip) {
    return Column(
      children: [
        GradientButton(
          text: 'Write Journal Entry',
          icon: Icons.edit_rounded,
          onPressed: () =>
              context.go('/journal/entry?tripId=${trip.id}'),
          gradientColors: const [
            Color(0xFF9C27B0),
            Color(0xFF6A1B9A),
          ],
        ),
        const SizedBox(height: 12),
        if (trip.status == TripStatus.planned)
          GradientButton(
            text: 'Start Trip',
            icon: Icons.flight_takeoff_rounded,
            onPressed: () {
              context.read<TripProvider>().updateTripStatus(
                    trip.id,
                    TripStatus.ongoing,
                  );
            },
            gradientColors: const [
              Color(0xFF4CAF50),
              Color(0xFF2E7D32),
            ],
          ),
        if (trip.status == TripStatus.ongoing)
          GradientButton(
            text: 'Complete Trip',
            icon: Icons.check_circle_rounded,
            onPressed: () {
              context.read<TripProvider>().updateTripStatus(
                    trip.id,
                    TripStatus.completed,
                  );
            },
            gradientColors: const [
              Color(0xFF2196F3),
              Color(0xFF1565C0),
            ],
          ),
      ],
    );
  }
}