import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import 'package:core/core.dart';

/// Opens the database for products and orders, which only this app can read.
SavedDataStore openSavedData() => SavedDatabase(
  driftDatabase(
    name: 'saved_data',
    native: const DriftNativeOptions(
      databaseDirectory: getApplicationSupportDirectory,
    ),
  ),
);
