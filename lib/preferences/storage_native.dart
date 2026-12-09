import 'package:flutter/services.dart';

const channel = MethodChannel('kesit/preferences');
Future<String?> readSettings() async => channel.invokeMethod<String>('read');
Future<void> writeSettings(String value) =>
    channel.invokeMethod<void>('write', value);
