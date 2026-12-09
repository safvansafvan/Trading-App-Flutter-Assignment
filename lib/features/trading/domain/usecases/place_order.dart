import 'package:trading_app_flutter_assignment/core/constants/enums.dart';
import 'package:trading_app_flutter_assignment/core/utils/model/response_model.dart';
import 'package:trading_app_flutter_assignment/features/market/domain/repository/market_repository.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/entities/order.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/repository/trading_repository.dart';

/// Places a market order at the LTP **of the moment of submission**.
///
/// The price is read from the feed's live book (not from whatever the UI last
/// rendered) at the instant this runs, then handed to the ledger together
/// with the order so validation and execution use the same number.
class PlaceOrder {
  PlaceOrder({
    required MarketRepository market,
    required TradingRepository trading,
  }) : _market = market,
       _trading = trading;

  final MarketRepository _market;
  final TradingRepository _trading;

  Future<ResponseModel<Order>> call({
    required String symbol,
    required OrderSide side,
    required int quantity,
  }) {
    final quote = _market.quoteOf(symbol);
    if (quote == null) {
      return Future.value(
        ResponseModel.error(message: 'Live price unavailable for $symbol.'),
      );
    }
    return _trading.placeOrder(
      symbol: symbol,
      side: side,
      quantity: quantity,
      price: quote.ltp,
    );
  }
}
