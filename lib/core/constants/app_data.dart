const dot = '•';

const arrowRight = '→';

const rupeeSymbol = '₹';

/// Static description of a tradable stock used to seed the mock feed.
/// Prices are integer **paise** (₹1 = 100 paise) and are multiples of the
/// NSE tick size (5 paise).
typedef StockSeed = ({String symbol, String name, int pricePaise});

class AppData {
  AppData._();

  /// The 10 stocks used throughout the app. Order is the display order of the
  /// market overview and of the stock picker.
  static const List<StockSeed> stockSeeds = [
    (symbol: 'RELIANCE', name: 'Reliance Industries', pricePaise: 134260),
    (symbol: 'TCS', name: 'Tata Consultancy Services', pricePaise: 321545),
    (symbol: 'INFY', name: 'Infosys', pricePaise: 157820),
    (symbol: 'HDFCBANK', name: 'HDFC Bank', pricePaise: 194575),
    (symbol: 'ICICIBANK', name: 'ICICI Bank', pricePaise: 140230),
    (symbol: 'SBIN', name: 'State Bank of India', pricePaise: 81255),
    (symbol: 'ITC', name: 'ITC Limited', pricePaise: 42890),
    (symbol: 'LT', name: 'Larsen & Toubro', pricePaise: 361015),
    (symbol: 'BHARTIARTL', name: 'Bharti Airtel', pricePaise: 186540),
    (symbol: 'AXISBANK', name: 'Axis Bank', pricePaise: 112865),
  ];
}
