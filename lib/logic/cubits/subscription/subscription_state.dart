part of 'subscription_cubit.dart';

class SubscriptionState {
  final String selectedPlan;

  const SubscriptionState({this.selectedPlan = 'Free'});

  SubscriptionState copyWith({String? selectedPlan}) {
    return SubscriptionState(
      selectedPlan: selectedPlan ?? this.selectedPlan,
    );
  }
}
