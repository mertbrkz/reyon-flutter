import 'package:flutter/material.dart';
import '../models/product.dart';

class StudioFinish {
  const StudioFinish(this.file, this.accent, this.surface, this.angle);
  final String file;
  final Color accent;
  final Color surface;
  final double angle;

  String get poster => 'assets/studio/posters/$file.webp';
  String get atlas => 'assets/studio/turns/$file.webp';
}

const finishes = <int, StudioFinish>{
  1: StudioFinish('phone-pro', Color(0xffe6b992), Color(0xff55493f), -28),
  2: StudioFinish('phone-pink', Color(0xffedbbcb), Color(0xff5e414e), 154),
  8: StudioFinish('laptop', Color(0xffa2d2dd), Color(0xff304d59), 28),
  12: StudioFinish('tablet', Color(0xffc2b7f0), Color(0xff474360), -25),
  14: StudioFinish('watch', Color(0xffffb379), Color(0xff604333), -24),
  17: StudioFinish('buds', Color(0xffc3d6ad), Color(0xff424e43), -18),
  21: StudioFinish('boombox', Color(0xffc1d5f9), Color(0xff383e48), 24),
  22: StudioFinish('camera', Color(0xffe5bba6), Color(0xff423630), 24),
  23: StudioFinish('chair', Color(0xffb4cbb6), Color(0xff343b35), 32),
  24: StudioFinish('barn-lamp', Color(0xffdeb771), Color(0xff403521), 32),
  25: StudioFinish('sofa', Color(0xffd7adbd), Color(0xff3e3237), 25),
  26: StudioFinish('prism', Color(0xffc1aacf), Color(0xff38313c), 22),
  27: StudioFinish('shoe', Color(0xffbbd2da), Color(0xff363d3f), -35),
  28: StudioFinish('chrono', Color(0xffcfb590), Color(0xff3c342a), 15),
};

extension StudioProduct on Product {
  StudioFinish? get finish => finishes[id];
  String get poster => finish?.poster ?? image;
}
