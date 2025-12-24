import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../controllers/admin_controller.dart';

/// Create Match Screen
/// Admin-only screen for creating cricket matches
class CreateMatchScreen extends StatefulWidget {
  const CreateMatchScreen({super.key});

  @override
  State<CreateMatchScreen> createState() => _CreateMatchScreenState();
}

class _CreateMatchScreenState extends State<CreateMatchScreen> {
  final AdminController _adminController = Get.find<AdminController>();
  final _formKey = GlobalKey<FormState>();
  
  final TextEditingController _matchNameController = TextEditingController();
  final TextEditingController _team1Controller = TextEditingController();
  final TextEditingController _team2Controller = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  DateTime _selectedStopDate = DateTime.now();
  TimeOfDay _selectedStopTime = TimeOfDay.now();
  String _selectedStatus = 'upcoming';

  @override
  void dispose() {
    _matchNameController.dispose();
    _team1Controller.dispose();
    _team2Controller.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  Future<void> _selectStopDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedStopDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _selectedStopDate) {
      setState(() {
        _selectedStopDate = picked;
      });
    }
  }

  Future<void> _selectStopTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedStopTime,
    );
    if (picked != null && picked != _selectedStopTime) {
      setState(() {
        _selectedStopTime = picked;
      });
    }
  }

  void _createMatch() {
    if (_formKey.currentState!.validate()) {
      // Combine date and time
      final matchDateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      final stopDateTime = DateTime(
        _selectedStopDate.year,
        _selectedStopDate.month,
        _selectedStopDate.day,
        _selectedStopTime.hour,
        _selectedStopTime.minute,
      );

      _adminController.createMatch(
        matchName: _matchNameController.text.trim(),
        team1: _team1Controller.text.trim(),
        team2: _team2Controller.text.trim(),
        matchDate: matchDateTime,
        stopTime: stopDateTime,
        status: _selectedStatus,
      ).then((_) async {
        // Success snackbar already shown in controller
        // Wait a bit for snackbar to appear, then navigate back
        // Tab navigation will happen automatically via AdminController
        await Future.delayed(const Duration(milliseconds: 800));
        if (mounted) {
          Get.back();
        }
      }).catchError((error) {
        // Error snackbar already shown in controller
        // Don't navigate back on error
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Match'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Match Name Input
              TextFormField(
                controller: _matchNameController,
                decoration: InputDecoration(
                  labelText: 'Match Name',
                  hintText: 'e.g., IPL 2024 - Match 1',
                  prefixIcon: const Icon(Icons.title),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter match name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Team 1 Input
              TextFormField(
                controller: _team1Controller,
                decoration: InputDecoration(
                  labelText: 'Team 1',
                  hintText: 'e.g., India',
                  prefixIcon: const Icon(Icons.flag),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter team 1 name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Team 2 Input
              TextFormField(
                controller: _team2Controller,
                decoration: InputDecoration(
                  labelText: 'Team 2',
                  hintText: 'e.g., Australia',
                  prefixIcon: const Icon(Icons.flag),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter team 2 name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Date Selection
              Card(
                child: ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: const Text('Match Date'),
                  subtitle: Text(DateFormat('MMM dd, yyyy').format(_selectedDate)),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: _selectDate,
                ),
              ),
              const SizedBox(height: 8),

              // Time Selection
              Card(
                child: ListTile(
                  leading: const Icon(Icons.access_time),
                  title: const Text('Match Time'),
                  subtitle: Text(_selectedTime.format(context)),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: _selectTime,
                ),
              ),
              const SizedBox(height: 16),

              // Stop Time Section
              const Text(
                'Stop Time (No contest entry after this time)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              // Stop Date Selection
              Card(
                child: ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: const Text('Stop Date'),
                  subtitle: Text(DateFormat('MMM dd, yyyy').format(_selectedStopDate)),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: _selectStopDate,
                ),
              ),
              const SizedBox(height: 8),
              // Stop Time Selection
              Card(
                child: ListTile(
                  leading: const Icon(Icons.access_time),
                  title: const Text('Stop Time'),
                  subtitle: Text(_selectedStopTime.format(context)),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: _selectStopTime,
                ),
              ),
              const SizedBox(height: 16),

              // Status Selection
              const Text(
                'Match Status',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: 'upcoming',
                    label: Text('Upcoming'),
                    icon: Icon(Icons.schedule),
                  ),
                  ButtonSegment(
                    value: 'live',
                    label: Text('Live'),
                    icon: Icon(Icons.live_tv),
                  ),
                  ButtonSegment(
                    value: 'completed',
                    label: Text('Completed'),
                    icon: Icon(Icons.check_circle),
                  ),
                ],
                selected: {_selectedStatus},
                onSelectionChanged: (Set<String> newSelection) {
                  setState(() {
                    _selectedStatus = newSelection.first;
                  });
                },
              ),
              const SizedBox(height: 24),

              // Preview
              Card(
                color: Colors.blue[50],
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Preview',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('Match: ${_matchNameController.text.isEmpty ? "Match Name" : _matchNameController.text}'),
                      const SizedBox(height: 4),
                      Text('${_team1Controller.text.isEmpty ? "Team 1" : _team1Controller.text} vs ${_team2Controller.text.isEmpty ? "Team 2" : _team2Controller.text}'),
                      const SizedBox(height: 4),
                      Text(
                        'Date: ${DateFormat('MMM dd, yyyy').format(_selectedDate)} at ${_selectedTime.format(context)}',
                        style: TextStyle(color: Colors.grey[700]),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Stop Time: ${DateFormat('MMM dd, yyyy').format(_selectedStopDate)} at ${_selectedStopTime.format(context)}',
                        style: TextStyle(color: Colors.orange[700]),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Status: ${_selectedStatus.toUpperCase()}',
                        style: TextStyle(
                          color: _selectedStatus == 'live'
                              ? Colors.red
                              : _selectedStatus == 'completed'
                                  ? Colors.green
                                  : Colors.blue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Create Button
              Obx(() => ElevatedButton(
                    onPressed: _adminController.isLoading.value
                        ? null
                        : _createMatch,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      backgroundColor: Colors.green,
                    ),
                    child: _adminController.isLoading.value
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Create Match',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                  )),
            ],
          ),
        ),
      ),
    );
  }
}

