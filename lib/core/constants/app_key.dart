/// Keys used for local persistence. Suffixes carry the schema version so an
/// incompatible change can migrate (or reset) cleanly.
class AppKey {
  AppKey._();

  static const String watchlists = 'watchlists_v1';
  static const String ledger = 'ledger_v1';
  static const String feedTickRate = 'feed_tick_rate_v1';
}
