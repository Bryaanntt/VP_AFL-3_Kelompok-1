import 'package:flutter/foundation.dart';

/// Single owner of the game time (NFR-ARS-07). Time only advances through
/// [advanceOneHour] (FR-WKT-01), which the use-cases call.
abstract class GameClockRepository implements Listenable {
  int get hour;

  int get day;

  Future<void> load();

  Future<void> advanceOneHour();
}
