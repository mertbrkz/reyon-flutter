import 'dart:js_interop';

@JS('localStorage')
external _Storage get _storage;
extension type _Storage(JSObject _) implements JSObject {
  external String? getItem(String key);
  external void setItem(String key, String value);
}
Future<String?> readSettings() async => _storage.getItem('kesit.settings.v1');
Future<void> writeSettings(String value) async =>
    _storage.setItem('kesit.settings.v1', value);
