import 'package:flutter/material.dart';
import '../utils/constants.dart';

class WaterLevelIndicator extends StatelessWidget {
  final double percentage;

  const WaterLevelIndicator({Key? key, required this.percentage}) : super(key: key);

  Color _getColor() {
    if (percentage > 50) return AppColors.secondary;
    if (percentage > 20) return AppColors.alertMedium;
    return AppColors.alert;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _getColor().withOpacity(0.1),
        border: Border.all(color: _getColor(), width: 2),
      ),
      child: Center(
        child: Text(
          '${percentage.toInt()}%',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: _getColor(),
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}
