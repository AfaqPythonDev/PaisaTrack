import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AmountKeypad extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  final VoidCallback? onSubmitted;

  const AmountKeypad({
    super.key,
    required this.value,
    required this.onChanged,
    this.onSubmitted,
  });

  void _handleKeyTap(String key) {
    if (key == 'backspace') {
      if (value.isNotEmpty) {
        onChanged(value.substring(0, value.length - 1));
      }
      return;
    }

    if (key == '.') {
      if (value.contains('.')) return;
      if (value.isEmpty) {
        onChanged('0.');
        return;
      }
    }

    // Limit to 12 digits
    if (value.replaceAll('.', '').length >= 12) return;

    // Decimal precision max 2
    if (value.contains('.')) {
      final parts = value.split('.');
      if (parts.length > 1 && parts[1].length >= 2) return;
    }

    // Prevent multiple leading zeroes
    if (value == '0' && key != '.') {
      onChanged(key);
      return;
    }

    onChanged(value + key);
  }

  @override
  Widget build(BuildContext context) {
    final keys = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['.', '0', 'backspace'],
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: keys.map((row) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: row.map((key) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(6.0),
                  child: SizedBox(
                    height: 60,
                    child: Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      elevation: 1,
                      shadowColor: Colors.black.withOpacity(0.04),
                      child: InkWell(
                        onRadius: 16,
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => _handleKeyTap(key),
                        child: Center(
                          child: key == 'backspace'
                              ? const Icon(
                                  Icons.backspace_outlined,
                                  color: AppColors.textPrimary,
                                  size: 24,
                                )
                              : Text(
                                  key,
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        }).toList(),
      ),
    );
  }
}
