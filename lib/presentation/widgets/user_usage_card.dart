import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../logic/cubits/user/user_cubit.dart';

class UserUsageCard extends StatelessWidget {
  const UserUsageCard({
    super.key,
    this.upgradePlan = 'pro',
    this.upgradeLimit = 100,
  });

  final String upgradePlan;
  final int upgradeLimit;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserCubit, UserState>(
      builder: (context, state) {
        if (state.status == UserStatus.loading) {
          return _buildContainer(
            child: const Center(child: CircularProgressIndicator()),
          );
        }

        if (state.status == UserStatus.error) {
          return _buildContainer(
            child: Text(
              state.message ?? 'Something went wrong loading usage.',
              style: const TextStyle(color: Colors.redAccent),
            ),
          );
        }

        final user = state.user;
        if (user == null) {
          return _buildContainer(
            child: const Text('No user data found.'),
          );
        }

        final resetDate = user.periodStart.add(const Duration(days: 30));
        final daysLeft = resetDate.difference(DateTime.now()).inDays;
        final progress = user.aiLimit == 0
            ? 0.0
            : (user.aiUsed / user.aiLimit).clamp(0.0, 1.0);

        return _buildContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'AI Usage',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E2A36),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${user.plan.toUpperCase()} plan • resets in ${daysLeft <= 0 ? "today" : "$daysLeft days"}',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: state.isBlocked
                          ? Colors.red.shade50
                          : Colors.green.shade50,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      state.isBlocked ? 'Limit reached' : 'Active',
                      style: TextStyle(
                        color: state.isBlocked
                            ? Colors.red.shade700
                            : Colors.green.shade700,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                borderRadius: BorderRadius.circular(10),
                color: state.isBlocked ? Colors.redAccent : Colors.blueAccent,
                backgroundColor: Colors.grey.shade200,
              ),
              const SizedBox(height: 12),
              Text(
                '${user.aiUsed}/${user.aiLimit} AI calls used',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E2A36),
                ),
              ),
              if (state.message != null && state.isBlocked) ...[
                const SizedBox(height: 8),
                Text(
                  state.message!,
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    await context.read<UserCubit>().upgradePlan(
                          plan: upgradePlan,
                          aiLimit: upgradeLimit,
                        );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Upgraded to $upgradePlan with $upgradeLimit AI calls.',
                          ),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E2A36),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text('Upgrade to ${upgradePlan.toUpperCase()}'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildContainer({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}
