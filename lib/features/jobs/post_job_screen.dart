import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/providers/job_provider.dart';
import '../../core/theme/colors.dart';
import '../maps/location_picker_screen.dart';

class PostJobScreen extends StatefulWidget {
  const PostJobScreen({super.key});

  @override
  State<PostJobScreen> createState() => _PostJobScreenState();
}

class _PostJobScreenState extends State<PostJobScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pickupController = TextEditingController();
  final _dropoffController = TextEditingController();
  final _weightController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _offerController = TextEditingController();

  double? _pickupLat;
  double? _pickupLng;
  double? _dropoffLat;
  double? _dropoffLng;

  String _cargoType = 'DOCUMENTS';
  final String _pricingMode = 'INSTANT_PRICE'; // Fixed to Instant

  final List<String> _cargoTypes = [
    'DOCUMENTS',
    'PARCEL',
    'FURNITURE',
    'ELECTRONICS',
    'FOOD',
    'OTHER',
  ];

  @override
  void dispose() {
    _pickupController.dispose();
    _dropoffController.dispose();
    _weightController.dispose();
    _descriptionController.dispose();
    _offerController.dispose();
    super.dispose();
  }

  Future<void> _pickLocation(bool isPickup) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const LocationPickerScreen()),
    );

    if (result != null && result is Map) {
      setState(() {
        if (isPickup) {
          _pickupLat = result['lat'];
          _pickupLng = result['lng'];
          _pickupController.text = result['address'];
        } else {
          _dropoffLat = result['lat'];
          _dropoffLng = result['lng'];
          _dropoffController.text = result['address'];
        }
      });
    }
  }

  Future<void> _submitJob() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      await Provider.of<JobProvider>(context, listen: false).createJob(
        pickupAddress: _pickupController.text,
        dropoffAddress: _dropoffController.text,
        cargoType: _cargoType,
        cargoWeight: double.parse(_weightController.text),
        cargoDescription: _descriptionController.text,
        pricingMode: _pricingMode,
        pickupLat: _pickupLat,
        pickupLng: _pickupLng,
        dropoffLat: _dropoffLat,
        dropoffLng: _dropoffLng,
        offerAmount: _pricingMode == 'INSTANT_PRICE'
            ? double.tryParse(_offerController.text)
            : null,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Job posted successfully!')));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = Provider.of<JobProvider>(context).isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Post New Job')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Job Details',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),

              // Pickup Address
              TextFormField(
                controller: _pickupController,
                readOnly: true,
                onTap: () => _pickLocation(true),
                decoration: const InputDecoration(
                  labelText: 'Pickup Address',
                  prefixIcon: Icon(Icons.location_on_outlined),
                  suffixIcon: Icon(Icons.map),
                ),
                validator: (value) =>
                    value!.isEmpty ? 'Please select pickup address' : null,
              ),
              const SizedBox(height: 16),

              // Dropoff Address
              TextFormField(
                controller: _dropoffController,
                readOnly: true,
                onTap: () => _pickLocation(false),
                decoration: const InputDecoration(
                  labelText: 'Dropoff Address',
                  prefixIcon: Icon(Icons.location_on),
                  suffixIcon: Icon(Icons.map),
                ),
                validator: (value) =>
                    value!.isEmpty ? 'Please select dropoff address' : null,
              ),
              const SizedBox(height: 16),

              // Cargo Type Dropdown
              DropdownButtonFormField<String>(
                // value: _cargoType, // Deprecated in favor of initialValue for FormFields? warning said so.
                // Using value implies we want to control it. If we use initialValue, the form field manages it.
                // Since we update _cargoType in onChanged, we can use value if we want strict control,
                // but if the warning is annoying, let's trust the form field or use initialValue.
                // Actually, standard pattern is `value`. The warning is specific to this possibly beta version.
                // Converting to initialValue:
                initialValue: _cargoType,
                decoration: const InputDecoration(
                  labelText: 'Cargo Type',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: _cargoTypes.map((type) {
                  return DropdownMenuItem(value: type, child: Text(type));
                }).toList(),
                onChanged: (value) => setState(() => _cargoType = value!),
              ),
              const SizedBox(height: 16),

              // Weight
              TextFormField(
                controller: _weightController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Weight (kg)',
                  prefixIcon: Icon(Icons.fitness_center),
                  suffixText: 'kg',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Enter weight';
                  if (double.tryParse(value) == null) return 'Invalid number';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Description
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.description_outlined),
                ),
                validator: (value) =>
                    value!.isEmpty ? 'Please enter description' : null,
              ),

              const SizedBox(height: 24),
              Text('Pricing', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),

              // Price Input
              TextFormField(
                controller: _offerController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Your Offer Price',
                  prefixIcon: Icon(Icons.attach_money),
                  prefixText: '\$',
                  helperText: 'Enter the amount you are willing to pay',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Enter price';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 32),

              // Submit Button
              ElevatedButton(
                onPressed: isLoading ? null : _submitJob,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: AppColors.brandGreen500,
                  foregroundColor: Colors.white,
                ),
                child: isLoading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(color: Colors.white),
                      )
                    : const Text(
                        'Request Delivery',
                        style: TextStyle(fontSize: 16),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
