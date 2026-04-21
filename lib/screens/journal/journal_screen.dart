import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/trip_provider.dart';
import '../../data/models/trip_model.dart';
import '../../widgets/shared/empty_state_widget.dart';

class JournalScreen extends StatelessWidget {
  const JournalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tripProvider = context.watch<TripProvider>();
    final completedAndOngoing = [
      ...tripProvider.ongoingTrips,
      ...tripProvider.completedTrips,
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Travel Journal'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list_rounded),
            onPressed: () {},
          ),
        ],
      ),
      body: completedAndOngoing.isEmpty
          ? EmptyStateWidget(
              icon: Icons.book_outlined,
              title: 'No Journal Entries',
              subtitle: 'Complete or start a trip to add journal entries.',
              buttonText: 'Plan a Trip',
              onButtonPressed: () => context.go('/trips'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: completedAndOngoing.length,
              itemBuilder: (context, index) {
                final trip = completedAndOngoing[index];
                return _JournalTripCard(trip: trip);
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/journal/entry'),
        backgroundColor: const Color(0xFF2196F3),
        child: const Icon(Icons.edit_rounded, color: Colors.white),
      ),
    );
  }
}

// ─────────────────────────────────────────
// JOURNAL TRIP CARD
// ─────────────────────────────────────────
class _JournalTripCard extends StatelessWidget {
  final TripModel trip;

  const _JournalTripCard({required this.trip});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.go('/journal/entry?tripId=${trip.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Left Color Bar
            Container(
              width: 6,
              height: 110,
              decoration: BoxDecoration(
                color: trip.status == TripStatus.ongoing
                    ? const Color(0xFF4CAF50)
                    : const Color(0xFF9C27B0),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  bottomLeft: Radius.circular(20),
                ),
              ),
            ),

            const SizedBox(width: 16),

            // Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title & Status Row
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            trip.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2D3142),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),

                        // Status Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: trip.status == TripStatus.ongoing
                                ? const Color(0xFF4CAF50).withOpacity(0.1)
                                : const Color(0xFF9C27B0).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            trip.status == TripStatus.ongoing
                                ? 'Ongoing'
                                : 'Completed',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: trip.status == TripStatus.ongoing
                                  ? const Color(0xFF4CAF50)
                                  : const Color(0xFF9C27B0),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 6),

                    // Destination
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          size: 14,
                          color: Color(0xFF9095A0),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          trip.destination,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF9095A0),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 6),

                    // Date Range
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_rounded,
                          size: 13,
                          color: Color(0xFF9095A0),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${DateFormat('MMM dd').format(trip.startDate)}'
                          ' - '
                          '${DateFormat('MMM dd, yyyy').format(trip.endDate)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF9095A0),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Arrow Icon
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFF2196F3).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: Color(0xFF2196F3),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}