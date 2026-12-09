enum StateStatus { initial, loading, completed, errors }

enum ApiStatus { loading, success, error }

enum OrderSide {
  buy,
  sell;

  String get label => this == OrderSide.buy ? 'Buy' : 'Sell';
  String get verb => this == OrderSide.buy ? 'BUY' : 'SELL';
}

enum HoldingSortField {
  pnl,
  symbol,
  currentValue;

  String get label => switch (this) {
    HoldingSortField.pnl => 'P&L',
    HoldingSortField.symbol => 'Symbol',
    HoldingSortField.currentValue => 'Value',
  };
}

enum HomeTab { market, watchlist, holdings, orders }
