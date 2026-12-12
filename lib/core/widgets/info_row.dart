import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// Etiket + değer satırı (profil ve maç detayında).
class InfoRow extends StatelessWidget {
  const InfoRow({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.hairline)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: archivo(size: 13, weight: 600, color: AppColors.chalkDim),
            ),
          ),
          Expanded(child: Text(value, style: archivo(size: 15, weight: 500))),
        ],
      ),
    );
  }
}
