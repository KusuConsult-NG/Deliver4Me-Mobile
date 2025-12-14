import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:deliver4me_mobile/core/providers/auth_provider.dart';
import 'package:deliver4me_mobile/core/providers/job_provider.dart';
import 'package:deliver4me_mobile/core/theme/colors.dart';
import '../../auth/login_screen.dart';
import '../../chat/chat_screen.dart';
import '../../profile/profile_screen.dart';
import '../../jobs/job_history_screen.dart';
import '../../jobs/rating_dialog.dart';

class CarrierDashboardScreen extends StatefulWidget {
  const CarrierDashboardScreen({super.key});

  @override
  State<CarrierDashboardScreen> createState() => _CarrierDashboardScreenState();
}

class _CarrierDashboardScreenState extends State<CarrierDashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch jobs when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<JobProvider>(context, listen: false);
      provider.fetchJobs();
      provider.fetchActiveJobs();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Carrier Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              final provider = Provider.of<JobProvider>(context, listen: false);
              provider.fetchJobs();
              provider.fetchActiveJobs();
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
      body: Consumer<JobProvider>(
        builder: (context, jobProvider, child) {
          if (jobProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final activeJobs = jobProvider.activeJobs;
          final availableJobs = jobProvider.jobs;

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Status Card (Simplified for space)
                Card(
                  child: Consumer<AuthProvider>(
                    builder: (context, auth, child) {
                      final isOnline = auth.user?['isOnline'] ?? false;
                      return SwitchListTile(
                        title: Text(
                          isOnline ? 'You are Online' : 'You are Offline',
                        ),
                        subtitle: Text(
                          isOnline
                              ? 'Receiving requests'
                              : 'Go online to start',
                        ),
                        value: isOnline,
                        onChanged: (val) async {
                          try {
                            await auth.toggleDriverStatus(val);
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Error: $e')),
                              );
                            }
                          }
                        },
                        secondary: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isOnline
                                ? AppColors.success.withValues(alpha: 0.1)
                                : Colors.grey.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: auth.isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Icon(
                                  Icons.power_settings_new,
                                  color: isOnline
                                      ? AppColors.success
                                      : Colors.grey,
                                ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 16),

                // Active Delivery
                if (activeJobs.isNotEmpty) ...[
                  Text(
                    'Current Delivery',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.brandGreen500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildActiveJobCard(context, activeJobs.first),
                  const SizedBox(height: 16),
                ],

                // Available Jobs
                Text(
                  'Available Requests',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),

                Expanded(
                  child: availableJobs.isEmpty
                      ? const Center(child: Text('No new requests'))
                      : ListView.builder(
                          itemCount: availableJobs.length,
                          itemBuilder: (context, index) {
                            return _buildJobItem(context, availableJobs[index]);
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildActiveJobCard(BuildContext context, dynamic job) {
    final status = job['status'] ?? 'ACCEPTED';
    final pickup = job['pickupAddress'] ?? 'Unknown';
    final dropoff = job['dropoffAddress'] ?? 'Unknown';

    return Card(
      elevation: 4,
      color: AppColors.brandGreen50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                '$pickup -> $dropoff',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text('Status: $status'),
              trailing: IconButton(
                icon: const Icon(
                  Icons.chat_bubble_outline,
                  color: AppColors.brandGreen500,
                ),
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
                            auth.user?['id']?.toString() ?? 'carrier',
                        senderName: auth.user?['name'] ?? 'Driver',
                        peerName: 'Shipper',
                        peerId: (job['shipperId'] ?? job['userId'] ?? 'shipper')
                            .toString(),
                      ),
                    ),
                  );
                },
              ),
            ),
            const Divider(),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: status == 'ACCEPTED'
                        ? () => _updateStatus(
                            context,
                            job['id'].toString(),
                            'IN_PROGRESS',
                          )
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                    ),
                    child: const Text('Picked Up'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed:
                        (status == 'IN_PROGRESS' || status == 'PICKED_UP')
                        ? () => _updateStatus(
                            context,
                            job['id'].toString(),
                            'COMPLETED',
                          )
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                    ),
                    child: const Text('Delivered'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJobItem(BuildContext context, dynamic job) {
    final pickup = job['pickupAddress'] ?? 'Unknown';
    final dropoff = job['dropoffAddress'] ?? 'Unknown';
    final price = job['offerAmount'] != null
        ? '\$${job['offerAmount']}'
        : 'Negotiable';

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.local_shipping)),
        title: Text('$pickup -> $dropoff'),
        subtitle: Text(price),
        trailing: ElevatedButton(
          onPressed: () async {
            try {
              await Provider.of<JobProvider>(
                context,
                listen: false,
              ).acceptJob(job['id'].toString());
              if (context.mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Accepted!')));
              }
            } catch (e) {
              // handle error
            }
          },
          child: const Text('Accept'),
        ),
      ),
    );
  }

  Future<void> _updateStatus(
    BuildContext context,
    String jobId,
    String status,
  ) async {
    try {
      await Provider.of<JobProvider>(
        context,
        listen: false,
      ).updateJobStatus(jobId, status);

      if (status == 'COMPLETED' && context.mounted) {
        showDialog(
          context: context,
          builder: (_) => RatingDialog(jobId: jobId),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }
}
