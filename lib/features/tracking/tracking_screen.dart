import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:deliver4me_mobile/core/services/live_location_service.dart';
import 'package:provider/provider.dart';
import 'package:deliver4me_mobile/core/providers/auth_provider.dart';
import '../chat/chat_screen.dart';
import 'package:deliver4me_mobile/core/theme/colors.dart';
import '../../core/providers/job_provider.dart';

class TrackingScreen extends StatefulWidget {
  final LatLng pickup;
  final LatLng dropoff;
  final String orderId;

  const TrackingScreen({
    super.key,
    required this.pickup,
    required this.dropoff,
    required this.orderId,
  });

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  late LiveLocationService _locationService;
  Stream<LatLng>? _driverStream;
  LatLng? _driverLocation;
  late MapController _mapController;

  @override
  void initState() {
    super.initState();
    _locationService = LiveLocationService();
    _mapController = MapController();

    // Start location tracking
    _driverLocation = widget.pickup;
    _driverStream = _locationService.getLocationStream();

    // Listen to stream to update local state for marker
    _driverStream!.listen((loc) {
      if (mounted) {
        setState(() {
          _driverLocation = loc;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Tracking Order #${widget.orderId}')),
      body: FlutterMap(
        mapController: _mapController,
        options: MapOptions(
          initialCenter: widget.pickup,
          initialZoom: 13.0,
          interactionOptions: const InteractionOptions(
            flags: InteractiveFlag.all,
          ),
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'ng.deliverme.deliver4me_mobile',
          ),
          PolylineLayer(
            polylines: [
              Polyline(
                points: [widget.pickup, widget.dropoff],
                strokeWidth: 4.0,
                color: Colors.blueAccent,
              ),
            ],
          ),
          MarkerLayer(
            markers: [
              // Pickup
              Marker(
                point: widget.pickup,
                width: 80,
                height: 80,
                child: const Column(
                  children: [
                    Icon(
                      Icons.location_on,
                      color: AppColors.brandGreen500,
                      size: 40,
                    ),
                    Text(
                      'Pickup',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              // Dropoff
              Marker(
                point: widget.dropoff,
                width: 80,
                height: 80,
                child: const Column(
                  children: [
                    Icon(Icons.location_on, color: Colors.blue, size: 40),
                    Text(
                      'Dropoff',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              // Driver
              if (_driverLocation != null)
                Marker(
                  point: _driverLocation!,
                  width: 60,
                  height: 60,
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(blurRadius: 5, color: Colors.black26),
                      ],
                    ),
                    child: const Icon(
                      Icons.local_shipping,
                      color: Colors.black,
                      size: 30,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(blurRadius: 10, color: Colors.black12)],
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Driver is on the way',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const LinearProgressIndicator(),
            const SizedBox(height: 8),
            Text(
              'Estimated Arrival: 15 mins',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  final auth = Provider.of<AuthProvider>(
                    context,
                    listen: false,
                  );
                  final jobProvider = Provider.of<JobProvider>(
                    context,
                    listen: false,
                  );
                  final job = jobProvider.jobs.firstWhere(
                    (j) => j['id'].toString() == widget.orderId,
                    orElse: () => {},
                  );
                  final driverId =
                      (job['carrierId'] ?? job['driverId'] ?? 'driver')
                          .toString();

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(
                        jobId: widget.orderId,
                        currentUserId:
                            auth.user?['id']?.toString() ?? 'shipper',
                        senderName: auth.user?['name'] ?? 'Customer',
                        peerName: 'Driver',
                        peerId: driverId,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.chat),
                label: const Text('Contact Driver'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandGreen500,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
