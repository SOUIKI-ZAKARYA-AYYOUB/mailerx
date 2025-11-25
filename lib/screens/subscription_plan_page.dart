import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:mailerx/bloc/subscription/subscription_cubit.dart';
import 'package:mailerx/widgets/header_widget.dart';
import 'package:mailerx/widgets/subscription_plan_card.dart';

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

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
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
                      const Text(
                        'Subscription plan',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E2A36),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // plans
                      ...plans.map((plan) {
                        final name = plan['name'] as String;
                        final price = plan['price'] as String;
                        final features =
                            (plan['features'] as List<String>);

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

                      // upgrade button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            final plan = state.selectedPlan;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content:
                                    Text('Upgrading to $plan plan'),
                                backgroundColor: const Color(0xFF1E2A36),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1E2A36),
                            padding:
                                const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Upgrade your plan',
                            style: TextStyle(
                              color: Colors.white,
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
