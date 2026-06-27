import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers.dart';
import 'macro.dart';

final macroRepositoryProvider = Provider<MacroRepository>(
  (ref) => MacroRepository(ref.read(keychainServiceProvider)),
);

final macrosProvider = FutureProvider<List<Macro>>(
  (ref) => ref.read(macroRepositoryProvider).getAll(),
);

final keybarLayoutProvider = FutureProvider<List<String>>(
  (ref) => ref.read(macroRepositoryProvider).getLayout(),
);
