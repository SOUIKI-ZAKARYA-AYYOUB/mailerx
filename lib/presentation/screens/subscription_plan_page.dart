import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:mailerx/logic/cubits/subscription/subscription_cubit.dart';
import 'package:mailerx/presentation/widgets/header/header_widget.dart';
import 'package:mailerx/presentation/widgets/profile/subscription_plan_card.dart';

class SubscriptionPlanPage extends StatelessWidget {
  const SubscriptionPlanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SubscriptionCubit(),
      child: const _SubscriptionView(),
    );
  }
}

class _SubscriptionView extends StatelessWidget {
  const _SubscriptionView();

  @override
  Widget build(BuildContext context) {
    const plans = [
      {
        'name': 'Free',
        'price': '0 DZD',
        'features': [
          '10 generating automatic reply',
          '10 email summarizing',
          '10 email translating',
        ],
      },
      {
        'name': 'Standard',
        'price': '500 DZD',
        'features': [
          '200 generating automatic reply',
          '200 email translating',
          '200 email summarizing',
        ],
      },
      {
        'name': 'Premium',
        'price': '1000 DZD',
        'features': [
          '500 generating automatic reply',
          '500 email translating',
          '500 email summarizing',
        ],
      },
    ];

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    const goldColor = Color(0xFFFBBF24);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            buildHeader(context: context, showBackArrow: true),
            Expanded(
              child: BlocBuilder<SubscriptionCubit, SubscriptionState>(
                builder: (context, state) {
                  return ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      Text(
                        'Subscription plan',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? Colors.white
                              : const Color(0xFF1E2A36),
                        ),
                      ),
                      const SizedBox(height: 24),
                      ...plans.map((plan) {
                        final name = plan['name'] as String;
                        final price = plan['price'] as String;
                        final features = (plan['features'] as List<String>);

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: SubscriptionPlanCard(
                            planName: name,
                            price: price,
                            features: features,
                            isSelected: state.selectedPlan == name,
                            onTap: () => context
                                .read<SubscriptionCubit>()
                                .selectPlan(name),
                          ),
                        );
                      }),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            final plan = state.selectedPlan;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("Upgrading to $plan plan"),
                                backgroundColor: const Color(
                                  0xFF22C55E,
                                ), // green
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isDark
                                ? goldColor
                                : const Color(0xFF1E2A36),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            'Upgrade your plan',
                            style: TextStyle(
                              color: isDark ? Colors.black : Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
