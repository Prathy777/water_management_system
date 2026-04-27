import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/alert_provider.dart';
import '../models/alert_model.dart';
import '../utils/constants.dart';
import '../widgets/custom_button.dart';

class RaiseAlertScreen extends StatefulWidget {
  final String wingName;

  const RaiseAlertScreen({Key? key, required this.wingName}) : super(key: key);

  @override
  _RaiseAlertScreenState createState() => _RaiseAlertScreenState();
}

class _RaiseAlertScreenState extends State<RaiseAlertScreen> {
  String _selectedIssue = 'Low Water';
  final _descController = TextEditingController();

  final List<String> _issueOptions = [
    'Low Water',
    'Leakage',
    'Motor Failure',
    'Pipe Damage',
    'Emergency'
  ];

  void _submitAlert() {
    if (_descController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please provide a description')),
      );
      return;
    }

    final newAlert = AlertModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      wing: widget.wingName,
      issueType: _selectedIssue,
      description: _descController.text.trim(),
      urgency: _selectedIssue == 'Emergency' || _selectedIssue == 'Pipe Damage' ? 'High' : 'Medium',
      timestamp: DateTime.now().toIso8601String(),
    );

    context.read<AlertProvider>().addAlert(newAlert);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Alert submitted successfully to Admin'),
        backgroundColor: AppColors.secondary,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Report Issue'),
        backgroundColor: AppColors.alert,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Issue Type',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedIssue,
                  isExpanded: true,
                  items: _issueOptions.map((issue) {
                    return DropdownMenuItem(
                      value: issue,
                      child: Text(issue),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => _selectedIssue = val);
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Description',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _descController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Describe the problem in detail...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 32),
            CustomButton(
              text: 'Submit Alert',
              isPrimary: true,
              onPressed: _submitAlert,
            ),
          ],
        ),
      ),
    );
  }
}
