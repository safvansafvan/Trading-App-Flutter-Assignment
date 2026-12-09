import 'package:get_it/get_it.dart';
import 'package:trading_app_flutter_assignment/core/utils/local_storage/storage.dart';

final GetIt getIt = GetIt.instance;

/// Registers every dependency. Order matters: storage must be initialised
/// before anything reads persisted state.
Future<void> setup() async {
  // Local storage first — repositories read persisted state on creation.
  final storage = LocalStorage();
  await storage.initStorage();
  getIt.registerSingleton<LocalStorage>(storage);
}
