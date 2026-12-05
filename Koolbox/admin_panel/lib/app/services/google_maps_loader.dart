import 'dart:async';
import 'dart:html' as html;
import 'package:cloud_functions/cloud_functions.dart';

class GoogleMapsLoader {
  static bool _loaded = false;
  static bool _loading = false;
  static Completer<void>? _completer;

  /// Whether the Google Maps JS API (with Places library) is ready to use.
  static bool get isReady => _loaded;

  /// Returns the current load attempt, or a future completed by the next one.
  /// A failed attempt's future remains failed for existing callers; a subsequent
  /// [load] creates a fresh completer so retrying does not complete it twice.
  static Future<void> get ready =>
      _loaded ? Future<void>.value() : (_completer ??= Completer<void>()).future;

  static Future<void> load() async {
    if (_loaded) return;
    if (_loading) return ready;

    if (_completer?.isCompleted == true) {
      _completer = Completer<void>();
    }
    final completer = _completer ??= Completer<void>();
    html.ScriptElement? script;
    _loading = true;

    try {
      final response = await FirebaseFunctions.instanceFor(region: 'us-central1')
          .httpsCallable('getPublicPartnerSettings')
          .call();
      final data = Map<String, dynamic>.from(response.data as Map);
      final mapSettings = Map<String, dynamic>.from(data['mapSettings'] as Map? ?? {});
      final mapType = mapSettings['mapType'] as String? ?? 'Google Map';

      // OSM needs no Google script or API key. Resolve concurrent callers,
      // but leave `_loaded` false so a later switch to Google Maps can retry.
      if (mapType != 'Google Map') {
        if (!completer.isCompleted) completer.complete();
        return;
      }

      final apiKey = mapSettings['googleMapKey'] as String?;
      if (apiKey == null || apiKey.isEmpty) {
        throw StateError('Google Maps API key is empty');
      }

      script = html.ScriptElement()
        ..src = Uri.https('maps.googleapis.com', '/maps/api/js', {
          'key': apiKey,
          'libraries': 'places',
        }).toString()
        ..type = 'application/javascript';

      final loadCompleter = Completer<void>();
      script.onLoad.listen((_) {
        if (!loadCompleter.isCompleted) loadCompleter.complete();
      });
      script.onError.listen((_) {
        if (!loadCompleter.isCompleted) {
          loadCompleter.completeError(StateError('Failed to load Google Maps JS'));
        }
      });

      html.document.head!.append(script);
      await loadCompleter.future;

      _loaded = true;
      if (!completer.isCompleted) completer.complete();
    } catch (error, stack) {
      script?.remove();
      if (!completer.isCompleted) {
        completer.completeError(error, stack);
        // The startup auth listener does not await `ready`; register a handler
        // immediately so failures do not become unhandled asynchronous errors.
        completer.future.catchError((Object _) {});
      }
      rethrow;
    } finally {
      _loading = false;
    }
  }
}
