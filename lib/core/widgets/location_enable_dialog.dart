import 'package:flutter/material.dart';

class LocationEnableDialog extends StatelessWidget {
  final bool isFirstTime;
  final Function() onTurnOn;
  final Function() onCancel;

  const LocationEnableDialog({
    Key? key,
    required this.isFirstTime,
    required this.onTurnOn,
    required this.onCancel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        "For a better experience, your device will need to use Location Accuracy",
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Always show both checkboxes with the detailed description
          _buildCheckboxRow("Device location", false), // First checkbox unchecked
          _buildCheckboxRow(
            "Location Accuracy, which provides more accurate location for apps and services. To do this, Google periodically processes information about device sensors and wireless signals from your device to crowdsource wireless signal locations. These are used without identifying you to improve location accuracy and location-based services and to improve, provide and maintain Google's services based on Google's and third parties' legitimate interests to serve users' needs.",
            true, // Second checkbox checked
          ),
          SizedBox(height: 16),
          Text(
            "You can change this at any time in location settings. Manage settings or learn more",
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: onCancel,
          child: Text("No, thanks"),
        ),
        ElevatedButton(
          onPressed: onTurnOn,
          child: Text("Turn on"),
        ),
      ],
    );
  }

  Widget _buildCheckboxRow(String text, bool isChecked) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Checkbox(
          value: isChecked,
          onChanged: null, // Disabled - for display only
        ),
        Expanded(
          child: Text(
            text,
            style: TextStyle(fontSize: 14),
          ),
        ),
      ],
    );
  }
}