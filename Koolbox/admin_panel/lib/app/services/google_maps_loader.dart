import 'dart:async';
import 'dart:html' as html;
import 'package:admin_panel/app/constant/collection_name.dart';
import 'package:admin_panel/app/models/constant_model.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';

class GoogleMapsLoader {
  static bool _loaded = false;
  static bool _loading = false;
  static final Completer<void> _completer = Completer<void>();

  /// Whether the Google Maps JS API (with Places library) is ready to use.
  static bool get isReady => _loaded;

  /// Returns a future that completes when the Google Maps JS API is ready.
  static Future<void> get ready => _completer.future;

  static Future<void> load() async {
    if (_loaded) return;
    if (_loading) return _completer.future;
    _loading = true;

    try {
      final doc = await FireStoreUtils.fireStore.collection(CollectionName.settings).doc('constant').get();
      if (!doc.exists) {
        throw Exception('Google Maps config document not found');
      }
      ConstantModel constantModel = ConstantModel.fromJson(doc.data()!);
      final apiKey = constantModel.mapSettings!.googleMapKey;

      if (constantModel.mapSettings!.mapType == "Google Map") {
        if (apiKey == null || apiKey.isEmpty) {
          throw Exception('Google Maps API key is empty');
        }
      }

      final script = html.ScriptElement()
        ..src = 'https://maps.googleapis.com/maps/api/js?key=$apiKey&libraries=places'
        ..type = 'application/javascript';

      // Wait for the script to actually load before marking as ready
      final loadCompleter = Completer<void>();
      script.onLoad.listen((_) => loadCompleter.complete());
      script.onError.listen((_) => loadCompleter.completeError(Exception('Failed to load Google Maps JS')));

      html.document.head!.append(script);
      await loadCompleter.future;

      _loaded = true;
      _completer.complete();
    } catch (e) {
      _loading = false;
      if (!_completer.isCompleted) {
        _completer.completeError(e);
      }
      rethrow;
    }
  }
}
