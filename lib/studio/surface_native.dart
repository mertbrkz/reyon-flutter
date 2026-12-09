import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/product.dart';
import 'collection.dart';
import 'turntable.dart';

Widget modelSurface(Product product, bool dark) {
  if (defaultTargetPlatform == TargetPlatform.android) {
    return AndroidView(
      viewType: 'mola/studio',
      creationParams: {
        'id': product.finish!.file,
        'theme': dark ? 'dark' : 'light',
      },
      creationParamsCodec: const StandardMessageCodec(),
      layoutDirection: TextDirection.ltr,
    );
  }
  return StudioStage(product: product);
}
