import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:deliver4me_mobile/core/providers/auth_provider.dart';
import 'package:deliver4me_mobile/core/providers/job_provider.dart';
import 'package:deliver4me_mobile/core/theme/colors.dart';
import 'package:latlong2/latlong.dart';
import '../../tracking/tracking_screen.dart';
import '../../chat/chat_screen.dart';
import '../../jobs/post_job_screen.dart';
import '../../auth/login_screen.dart';
import '../../profile/profile_screen.dart';
import '../../jobs/job_history_screen.dart';

class ShipperDashboardScreen extends StatefulWidget {
  const ShipperDashboardScreen({super.key});

  @override
  State<ShipperDashboardScreen> createState() => _ShipperDashboardScreenState();
}

class _ShipperDashboardScreenState extends State<ShipperDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<JobProvider>(context, listen: false).fetchJobs();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Deliveries'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              Provider.of<JobProvider>(context, listen: false).fetchJobs();
            },
          ),
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const JobHistoryScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await Provider.of<AuthProvider>(context, listen: false).logout();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PostJobScreen()),
          );
        },
        label: const Text('New Request'),
        icon: const Icon(Icons.add),
        backgroundColor: AppColors.brandGreen500,
      ),
      body: Consumer<JobProvider>(
        builder: (context, jobProvider, child) {
          if (jobProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (jobProvider.jobs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.local_shipping_outlined,
                    size: 64,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No active requests',
                    style: Theme.of(
                      context,
                    ).textTheme.titleMedium?.copyWith(color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  const Text('Tap "New Request" to start shipping'),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: jobProvider.jobs.length,
            itemBuilder: (context, index) {
              final job = jobProvider.jobs[index];
              final pickup = job['pickupAddress'] ?? 'Unknown';
              final dropoff = job['dropoffAddress'] ?? 'Unknown';
              final status = job['status'] ?? 'POSTED';

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Column(
                  children: [
                    ListTile(
                      leading: CircleAvatar(
                        backgroundColor: status == 'POSTED'
                            ? Colors.orange.withValues(alpha: 0.1)
                            : AppColors.brandGreen50,
                        child: Icon(
                          status == 'POSTED'
                              ? Icons.access_time
                              : Icons.check_circle,
                          color: status == 'POSTED'
                              ? Colors.orange
                              : AppColors.brandGreen500,
                        ),
                      ),
                      title: Text('$pickup -> $dropoff'),
                      subtitle: Text(
                        status == 'POSTED'
                            ? 'Searching for Driver...'
                            : 'Driver Found!',
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8.0,
                        vertical: 4.0,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                final auth = Provider.of<AuthProvider>(
                                  context,
                                  listen: false,
                                );
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ChatScreen(
                                      jobId: job['id'].toString(),
                                      currentUserId:
                                          auth.user?['id']?.toString() ??
                                          'shipper',
                                      senderName:
                                          auth.user?['name'] ?? 'Shipper',
                                      peerName: 'Driver',
                                      peerId:
                                          (job['carrierId'] ??
                                                  job['driverId'] ??
                                                  'driver')
                                              .toString(),
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.chat_bubble_outline),
                              label: const Text('Chat'),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 44),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                // Extract coords
                                final double pLat =
                                    (job['pickupLat'] is int
                                        ? (job['pickupLat'] as int).toDouble()
                                        : job['pickupLat']) ??
                                    0.0;
                                final double pLng =
                                    (job['pickupLng'] is int
                                        ? (job['pickupLng'] as int).toDouble()
                                        : job['pickupLng']) ??
                                    0.0;
                                final double dLat =
                                    (job['dropoffLat'] is int
                                        ? (job['dropoffLat'] as int).toDouble()
                                        : job['dropoffLat']) ??
                                    0.0;
                                final double dLng =
                                    (job['dropoffLng'] is int
                                        ? (job['dropoffLng'] as int).toDouble()
                                        : job['dropoffLng']) ??
                                    0.0;

                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => TrackingScreen(
                                      pickup: LatLng(pLat, pLng),
                                      dropoff: LatLng(dLat, dLng),
                                      orderId:
                                          job['id']?.toString() ?? 'Unknown',
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.map),
                              label: const Text('Track'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.brandGreen500,
                                foregroundColor: Colors.white,
                                minimumSize: const Size(0, 44),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
