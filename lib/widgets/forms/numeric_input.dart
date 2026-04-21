// lib/widgets/forms/numeric_input.dart
import 'package:flutter/material.dart';

class NumericInput extends StatelessWidget {
  final String label;
  final double initialValue;
  final double min;
  final double max;
  final double step;
  final ValueChanged<double> onChanged;
  final String? unit;

  const NumericInput({
    super.key,
    required this.label,
    this.initialValue = 0,
    this.min = 0,
    this.max = double.infinity,
    this.step = 1,
    required this.onChanged,
    this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade600,
              ),
            ),
          ),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: initialValue > min
                    ? () => onChanged(initialValue - step)
                    : null,
                icon: const Icon(Icons.remove),
              ),
              Expanded(
                child: TextField(
                  controller: TextEditingController(
                    text: initialValue.toStringAsFixed(step == 1 ? 0 : 2),
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    suffixText: unit,
                    alignLabelWithHint: true,
                  ),
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    final parsed = double.tryParse(value);
                    if (parsed != null) {
                      if (parsed >= min && parsed <= max) {
                        onChanged(parsed);
                      }
                    }
                  },
                ),
              ),
              IconButton(
                onPressed: initialValue < max
                    ? () => onChanged(initialValue + step)
                    : null,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        ),
      ],
    );
  }
}