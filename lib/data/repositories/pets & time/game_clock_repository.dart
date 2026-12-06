import 'package:flutter/foundation.dart';

/// Single owner of the game time (NFR-ARS-07). Time only advances through
/// [advanceOneHour] (FR-WKT-01), which the use-cases call.
abstract class GameClockRepository implements Listenable {
  /// Current game hour. Hour 0 is when the game first starts.
  int get hour;

  /// Current game day. Day n covers Hour 24(n-1) to 24n-1, so Hour 0 is Day 1.
  int get day;

  /// Reads the saved hour from storage. Call once at startup.
  Future<void> load();

  /// Moves the clock forward by exactly one hour. Sleep calls it 3 times.
  Future<void> advanceOneHour();
}