import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app_flutter_assignment/core/constants/enums.dart';

/// Which bottom-navigation tab is showing. App-wide, so any screen (e.g. an
/// empty state or an order confirmation) can send the user to another tab.
class HomeCubit extends Cubit<HomeTab> {
  HomeCubit() : super(HomeTab.market);

  void select(HomeTab tab) => emit(tab);
}
