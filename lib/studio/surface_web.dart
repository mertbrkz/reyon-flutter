import 'dart:js_interop';
import 'package:flutter/widgets.dart';
import '../models/product.dart';
import 'collection.dart';

extension type _Frame(JSObject _) implements JSObject {
  external void setAttribute(String name, String value);
}

Widget modelSurface(Product product, bool dark) => HtmlElementView.fromTagName(
  tagName: 'iframe',
  onElementCreated: (element) {
    final iframe = _Frame(element as JSObject);
    iframe.setAttribute(
      'style',
      'width:100%;height:100%;display:block;border:0',
    );
    iframe.setAttribute('title', '${product.name} · 3B stüdyo');
    iframe.setAttribute(
      'src',
      Uri.base
          .resolve('assets/assets/studio/viewer.html')
          .replace(
            queryParameters: {
              'id': product.finish!.file,
              'theme': dark ? 'dark' : 'light',
            },
          )
          .toString(),
    );
  },
);
