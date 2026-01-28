import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/widgets/primary_button.dart';
import '../../drill/drill_screen.dart';

class DrillCard extends StatelessWidget {
  final bool drillCompleted;
  final String? drillId;

  const DrillCard({
    super.key,
    required this.drillCompleted,
    required this.drillId,
  });

  @override
  Widget build(BuildContext context) {
    if (drillCompleted) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(10),
          boxShadow: AppShadows.card,
        ),
        child: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.green),
            const SizedBox(width: 8),
            Text("Today's Drill Completed", style: AppText.h3),
          ],
        ),
      );
    }

    return PrimaryButton(
      text: "Start Daily Drill",
      onTap: drillId == null
          ? null
          : () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DrillScreen(drillId: drillId!),
                ),
              );
            },
    );
  }
}
