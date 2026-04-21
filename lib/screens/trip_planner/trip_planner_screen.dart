import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/trip_provider.dart';
import '../../data/models/trip_model.dart';
import '../../widgets/custom/trip_card_widget.dart';
import '../../widgets/shared/empty_state_widget.dart';
import '../../widgets/shared/loading_overlay.dart';
import 'add_trip_bottom_sheet.dart';

class TripPlannerScreen extends StatefulWidget {
  const TripPlannerScreen({super.key});

  @override
  State<TripPlannerScreen> createState() => _TripPlannerScreenState();
}

class _TripPlannerScreenState extends State<TripPlannerScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<String> _tabs = ['All', 'Planned', 'Ongoing', 'Completed'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<TripModel> _getFilteredTrips(TripProvider provider, int tabIndex) {
    switch (tabIndex) {
      case 0:
        return provider.trips;
      case 1:
        return provider.upcomingTrips;
      case 2:
        return provider.ongoingTrips;
      case 3:
        return provider.completedTrips;
      default:
        return provider.trips;
    }
  }

  void _showAddTripSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddTripBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tripProvider = context.watch<TripProvider>();

    return LoadingOverlay(
      isLoading: tripProvider.isLoading,
      loadingMessage: 'Saving your trip...',
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FA),
        appBar: AppBar(
          title: const Text('My Trips'),
          actions: [
            IconButton(
              icon: const Icon(Icons.search_rounded),
              onPressed: () {
                // Show search
              },
            ),
          ],
          bottom: TabBar(
            controller: _tabController,
            isScrollable: true,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            tabs: _tabs.map((tab) => Tab(text: tab)).toList(),
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: List.generate(
            _tabs.length,
            (index) => AnimatedBuilder(
              animation: _tabController,
              builder: (context, child) {
                final trips = _getFilteredTrips(tripProvider, index);
                return _buildTripsList(trips);
              },
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _showAddTripSheet,
          backgroundColor: const Color(0xFF2196F3),
          icon: const Icon(Icons.add_rounded, color: Colors.white),
          label: const Text(
            'New Trip',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }

  Widget _buildTripsList(List<TripModel> trips) {
    if (trips.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.flight_outlined,
        title: 'No Trips Found',
        subtitle: 'Tap the button below to plan your first trip!',
        buttonText: 'Plan a Trip',
        onButtonPressed: _showAddTripSheet,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: trips.length,
      itemBuilder: (context, index) {
        final trip = trips[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: TripCardWidget(
            title: trip.title,
            destination: trip.destination,
            startDate: trip.startDate,
            endDate: trip.endDate,
            coverImageUrl: trip.coverImageUrl,
            budget: trip.budget,
            rating: trip.rating,
            status: TripCardStatus.values.firstWhere(
              (e) => e.name == trip.status.name,
              orElse: () => TripCardStatus.planned,
            ),
            showDeleteButton: true,
            onTap: () => context.go('/trips/${trip.id}'),
            onDelete: () => _confirmDelete(trip),
          ),
        );
      },
    );
  }

  void _confirmDelete(TripModel trip) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Delete Trip'),
        content: Text('Are you sure you want to delete "${trip.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<TripProvider>().deleteTrip(trip.id);
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}