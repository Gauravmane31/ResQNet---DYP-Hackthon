import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/sos_provider.dart';

class SOSForm extends StatefulWidget {
  const SOSForm({super.key});

  @override
  State<SOSForm> createState() => _SOSFormState();
}

class _SOSFormState extends State<SOSForm> {
  final _messageController = TextEditingController();
  String _severity = 'Low';
  int _peopleAffected = 0;
  double _latOffset = 0;
  double _lngOffset = 0;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Send SOS'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _messageController,
            decoration: const InputDecoration(
              labelText: 'Message',
              hintText: 'Describe the emergency and immediate needs',
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: ['Low', 'Medium', 'Critical']
                .map(
                  (value) => ChoiceChip(
                    label: Text(value),
                    selected: _severity == value,
                    onSelected: (_) => setState(() => _severity = value),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 10),
          Text('People affected: $_peopleAffected',
              style: const TextStyle(fontWeight: FontWeight.w600)),
          Slider(
            value: _peopleAffected.toDouble(),
            min: 0,
            max: 50,
            divisions: 50,
            label: '$_peopleAffected',
            onChanged: (value) =>
                setState(() => _peopleAffected = value.round()),
          ),
          const SizedBox(height: 4),
          const Text('Approx location offset (for simulation map spread)',
              style: TextStyle(color: Colors.white70, fontSize: 12)),
          Slider(
            value: _latOffset,
            min: -0.03,
            max: 0.03,
            divisions: 24,
            label: 'Lat ${_latOffset.toStringAsFixed(3)}',
            onChanged: (value) => setState(() => _latOffset = value),
          ),
          Slider(
            value: _lngOffset,
            min: -0.03,
            max: 0.03,
            divisions: 24,
            label: 'Lng ${_lngOffset.toStringAsFixed(3)}',
            onChanged: (value) => setState(() => _lngOffset = value),
          ),
        ],
      ),
      actions: [
        TextButton(
            onPressed: _isSubmitting ? null : () => Navigator.pop(context),
            child: const Text('Cancel')),
        ElevatedButton(
          onPressed: _isSubmitting ? null : _sendSOS,
          child: Text(_isSubmitting ? 'Sending...' : 'Send SOS'),
        ),
      ],
    );
  }

  void _sendSOS() async {
    if (_messageController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add an emergency message.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final sosProvider = Provider.of<SOSProvider>(context, listen: false);
    await sosProvider.sendSOS(
      _messageController.text.trim(),
      _severity,
      _peopleAffected,
      37.7749 + _latOffset,
      -122.4194 + _lngOffset,
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    Navigator.pop(context);
  }
}
