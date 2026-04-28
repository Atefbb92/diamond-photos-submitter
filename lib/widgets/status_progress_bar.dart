import 'package:flutter/material.dart';
import '../l10n/localization.dart';

class StatusProgressBar extends StatelessWidget {
  final int status;

  const StatusProgressBar({Key? key, required this.status}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    
    // globalStat mapping from PatientCard:
    // 0: Brouillon (or no case)
    // 1: EN_PLANIFICATION
    // 2: EN_ATTENTE_DE_VALIDATION
    // 3: EN_PRODUCTION / EN_LIVRAISON
    // 4: EN_TRAITEMENT
    // 5: TRAITEMENT_TERMINE

    bool node1 = status >= 1; // Cas soumis (Planning and beyond)
    bool node2 = status >= 3; // TP Check approuvé (Production and beyond)
    bool node3 = status >= 4; // En traitement (Traitement and beyond)

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildNode(active: node1, completed: node1),
            _buildLine(active: node2),
            _buildNode(active: node2, completed: node2),
            _buildLine(active: node3),
            _buildNode(active: node3, completed: node3),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel(localization.translate('caseSubmitted')),
            _buildLabel(localization.translate('planApproved')),
            _buildLabel(localization.translate('enTraitement')),
          ],
        ),
      ],
    );
  }

  Widget _buildNode({required bool active, required bool completed}) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: active ? const Color(0xFF00BFA5) : const Color(0xFFDEDEDE),
        border: active ? null : Border.all(color: const Color(0xFFDEDEDE), width: 2),
      ),
      child: active
          ? const Icon(Icons.check, size: 14, color: Colors.white)
          : null,
    );
  }

  Widget _buildLine({required bool active}) {
    return Expanded(
      child: Container(
        height: 2,
        color: active ? const Color(0xFF00BFA5) : const Color(0xFFDEDEDE),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2.0),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10,
              color: Color(0xFF425567),
            ),
          ),
        ),
      ),
    );
  }
}
