import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../data/repositories/raid_repository_impl.dart';
import '../../main.dart'; // for appFirestore
import '../../presentation/providers/auth_provider.dart';
import '../../presentation/providers/raid_provider.dart';

class AppProviders {
  static List<SingleChildWidget> get providers => <SingleChildWidget>[
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(),
        ),
        ChangeNotifierProvider<RaidProvider>(
          create: (_) => RaidProvider(RaidRepositoryImpl(firestore: appFirestore)),
        ),
      ];
}
