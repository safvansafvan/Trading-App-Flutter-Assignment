import 'package:trading_app_flutter_assignment/core/constants/enums.dart';
import 'package:trading_app_flutter_assignment/core/utils/money.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/entities/holding.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/entities/ledger.dart';
import 'package:trading_app_flutter_assignment/features/trading/domain/entities/order.dart';

/// JSON representation of the [Ledger] as stored on disk.
///
/// Money is stored as integer paise, never as a decimal, so a save/load cycle
/// cannot change a single paisa.
class LedgerModel {
  const LedgerModel._(this.ledger);

  factory LedgerModel.fromEntity(Ledger ledger) => LedgerModel._(ledger);

  factory LedgerModel.fromJson(Map<String, dynamic> json) {
    return LedgerModel._(
      Ledger(
        balance: Money(json['balance'] as int),
        orderSeq: json['seq'] as int,
        holdings: (json['holdings'] as List<dynamic>)
            .map((e) => _holdingFromJson(e as Map<String, dynamic>))
            .toList(),
        orders: (json['orders'] as List<dynamic>)
            .map((e) => _orderFromJson(e as Map<String, dynamic>))
            .toList(),
      ),
    );
  }

  static const int schemaVersion = 1;

  final Ledger ledger;

  Map<String, dynamic> toJson() => {
    'v': schemaVersion,
    'balance': ledger.balance.paise,
    'seq': ledger.orderSeq,
    'holdings': ledger.holdings
        .map(
          (h) => {
            'symbol': h.symbol,
            'qty': h.quantity,
            'invested': h.invested.paise,
          },
        )
        .toList(),
    'orders': ledger.orders
        .map(
          (o) => {
            'id': o.id,
            'symbol': o.symbol,
            'side': o.side.name,
            'qty': o.quantity,
            'price': o.price.paise,
            'ts': o.timestamp.millisecondsSinceEpoch,
            'pnl': o.realizedPnl?.paise,
          },
        )
        .toList(),
  };

  static Holding _holdingFromJson(Map<String, dynamic> json) => Holding(
    symbol: json['symbol'] as String,
    quantity: json['qty'] as int,
    invested: Money(json['invested'] as int),
  );

  static Order _orderFromJson(Map<String, dynamic> json) {
    final pnl = json['pnl'] as int?;
    return Order(
      id: json['id'] as String,
      symbol: json['symbol'] as String,
      side: OrderSide.values.byName(json['side'] as String),
      quantity: json['qty'] as int,
      price: Money(json['price'] as int),
      timestamp: DateTime.fromMillisecondsSinceEpoch(json['ts'] as int),
      realizedPnl: pnl == null ? null : Money(pnl),
    );
  }
}
