import 'package:flutter_bloc/flutter_bloc.dart';

part 'subscription_state.dart';

class SubscriptionCubit extends Cubit<SubscriptionState> {
  SubscriptionCubit() : super(const SubscriptionState());

  void selectPlan(String plan) {
    emit(state.copyWith(selectedPlan: plan));
  }
}
