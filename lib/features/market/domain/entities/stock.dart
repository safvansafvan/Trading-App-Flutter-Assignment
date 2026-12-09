import 'package:equatable/equatable.dart';
import 'package:trading_app_flutter_assignment/core/utils/money.dart';

/// A tradable instrument. [previousClose] is the reference price that the
/// day's change and change % are measured against.
class Stock extends Equatable {
  const Stock({
    required this.symbol,
    required this.name,
    required this.previousClose,
  });

  final String symbol;
  final String name;
  final Money previousClose;

  @override
  List<Object?> get props => [symbol, name, previousClose];
}
