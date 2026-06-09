import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/guardian/data/models/guardian_models_export.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/guardian_base_widgets.dart';

class GuardianPlanCard extends StatelessWidget {
  const GuardianPlanCard({
    super.key,
    required this.plan,
  });

  final GuardianPlanItem plan;

  @override
  Widget build(BuildContext context) {
    return GuardianSurfaceCard(
      border: Border.all(
          color: plan.highlighted ? AppColor.primaryColor : AppColor.stroke),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (plan.badge != null)
            Align(
              alignment: Alignment.centerRight,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE1F7ED),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(plan.badge!,
                    style: const TextStyle(
                        color: Color(0xFF12B76A), fontSize: 12)),
              ),
            ),
          Text(plan.name,
              style:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 22)),
          const SizedBox(height: 10),
          Text(plan.price,
              style: const TextStyle(
                  color: AppColor.primaryColor,
                  fontSize: 30,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          ...plan.features.map(
            (feature) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  const Icon(Icons.check_rounded,
                      color: Color(0xFF12B76A), size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(feature, textAlign: TextAlign.right)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          if (plan.highlighted)
            GuardianPrimaryButton(label: 'ترقية الآن', onPressed: () {})
          else
            GuardianOutlineButton(label: 'ترقية الآن', onPressed: () {}),
        ],
      ),
    );
  }
}

class GuardianPaymentHistoryCard extends StatelessWidget {
  const GuardianPaymentHistoryCard({
    super.key,
    required this.payment,
  });

  final GuardianPaymentItem payment;

  @override
  Widget build(BuildContext context) {
    return GuardianSurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: const Color(0xFFE7F6EC),
            child: Icon(Icons.payments_outlined, color: payment.statusColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(payment.title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 4),
                Text(payment.date,
                    style: TextStyle(
                        color: context.adaptiveTextSecondary, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(payment.amount,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 20)),
              const SizedBox(height: 4),
              Text(payment.status,
                  style: TextStyle(color: payment.statusColor, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }
}
