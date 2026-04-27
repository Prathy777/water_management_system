import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/models/alert_model.dart';
import '../../domain/models/wing_model.dart';
import '../providers/alert_provider.dart';
import '../providers/theme_provider.dart';
import '../../core/constants.dart';
import '../components/custom_button.dart';

class RaiseAlertView extends StatefulWidget {
  final WingModel wing;

  const RaiseAlertView({Key? key, required this.wing}) : super(key: key);

  @override
  _RaiseAlertViewState createState() => _RaiseAlertViewState();
}

class _RaiseAlertViewState extends State<RaiseAlertView> {
  final _formKey = GlobalKey<FormState>();
  String _selectedIssue = 'Low Water';
  String _selectedUrgency = 'Medium';
  final _descriptionController = TextEditingController();

  final List<String> _issueTypes = ['Low Water', 'No Water', 'Motor Not Working', 'Leakage Issue', 'Emergency', 'Other'];
  final List<String> _urgencyLevels = ['Low', 'Medium', 'High'];

  void _submitAlert() {
    if (_formKey.currentState!.validate()) {
      if (_selectedIssue == 'Emergency') _selectedUrgency = 'High';

      final newAlert = AlertModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        societyId: widget.wing.societyId,
        wing: widget.wing.name,
        issueType: _selectedIssue,
        description: _descriptionController.text.trim(),
        urgency: _selectedUrgency,
        timestamp: DateTime.now().toIso8601String(),
      );

      Provider.of<AlertProvider>(context, listen: false).addAlert(newAlert);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Alert submitted successfully!'), backgroundColor: AppColors.secondary));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProv = Provider.of<ThemeProvider>(context);
    final isDark = themeProv.isDarkMode;
    final bgColor = isDark ? AppColors.backgroundDark : AppColors.background;
    final textColor = isDark ? Colors.white : AppColors.textDark;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(title: const Text('Raise Alert'), backgroundColor: AppColors.alert, foregroundColor: Colors.white),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Reporting issue for ${widget.wing.name}', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
              const SizedBox(height: 24),
              DropdownButtonFormField<String>(
                value: _selectedIssue,
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  labelText: 'Issue Type',
                  labelStyle: TextStyle(color: isDark ? Colors.white54 : Colors.grey),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: isDark ? Colors.white24 : Colors.grey)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primary)),
                ),
                dropdownColor: isDark ? const Color(0xFF2A2A40) : Colors.white,
                items: _issueTypes.map((issue) => DropdownMenuItem(value: issue, child: Text(issue))).toList(),
                onChanged: (val) { if (val != null) setState(() => _selectedIssue = val); },
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: _selectedUrgency,
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  labelText: 'Urgency Level',
                  labelStyle: TextStyle(color: isDark ? Colors.white54 : Colors.grey),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: isDark ? Colors.white24 : Colors.grey)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primary)),
                ),
                dropdownColor: isDark ? const Color(0xFF2A2A40) : Colors.white,
                items: _urgencyLevels.map((urg) => DropdownMenuItem(value: urg, child: Text(urg))).toList(),
                onChanged: (val) { if (val != null) setState(() => _selectedUrgency = val); },
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  labelText: 'Description',
                  alignLabelWithHint: true,
                  labelStyle: TextStyle(color: isDark ? Colors.white54 : Colors.grey),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: isDark ? Colors.white24 : Colors.grey)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primary)),
                ),
                validator: (v) => v!.isEmpty ? 'Please enter a description' : null,
              ),
              const SizedBox(height: 32),
              CustomButton(text: 'Submit Alert', onPressed: _submitAlert, isPrimary: true),
            ],
          ),
        ),
      ),
    );
  }
}
