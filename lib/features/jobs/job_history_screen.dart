import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:deliver4me_mobile/core/providers/job_provider.dart';
import 'package:deliver4me_mobile/core/theme/colors.dart';

class JobHistoryScreen extends StatefulWidget {
  const JobHistoryScreen({super.key});

  @override
  State<JobHistoryScreen> createState() => _JobHistoryScreenState();
}

class _JobHistoryScreenState extends State<JobHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<JobProvider>(context, listen: false).fetchJobHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Job History')),
      body: Consumer<JobProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.history.isEmpty) {
            return const Center(child: Text('No job history found.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.history.length,
            itemBuilder: (context, index) {
              final job = provider.history[index];
              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.brandGreen50,
                    child: Icon(Icons.history, color: AppColors.brandGreen500),
                  ),
                  title: Text(
                    '${job['pickupAddress']} -> ${job['dropoffAddress']}',
                  ),
                  subtitle: Text(
                    'Status: ${job['status']}\nPrice: \$${job['offerAmount'] ?? 'N/A'}',
                  ),
                  trailing: Text(
                    job['completedAt'] != null
                        ? job['completedAt'].toString().split('T')[0]
                        : '',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
