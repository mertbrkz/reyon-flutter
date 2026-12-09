import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/product.dart';
import 'collection.dart';

class StudioBackdrop extends CustomPainter {
  const StudioBackdrop();
  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final center = Offset(size.width * .5, size.height * .84);
    for (var i = 0; i < 3; i++) {
      line.color = Color.fromRGBO(237, 227, 208, .16 - i * .045);
      canvas.drawOval(
        Rect.fromCenter(
          center: center,
          width: size.width * (.55 + i * .13),
          height: size.height * (.09 + i * .052),
        ),
        line,
      );
    }
    line.color = const Color(0x407e817e);
    for (var i = 0; i < 17; i++) {
      final y = size.height * (.16 + i * .041);
      final length = i % 4 == 0 ? 8.0 : 3.0;
      canvas.drawLine(Offset(0, y), Offset(length, y), line);
      canvas.drawLine(
        Offset(size.width - length, y),
        Offset(size.width, y),
        line,
      );
    }
  }

  @override
  bool shouldRepaint(StudioBackdrop oldDelegate) => false;
}

class StudioStage extends StatefulWidget {
  const StudioStage({
    required this.product,
    this.interactive = true,
    this.dual = false,
    this.editorial = false,
    super.key,
  });
  final Product product;
  final bool interactive, dual, editorial;
  @override
  State<StudioStage> createState() => _StudioStageState();
}

class _StudioStageState extends State<StudioStage> {
  double? angle;
  void rotate(double delta) => setState(
    () => angle = ((angle ?? widget.product.finish!.angle) + delta) % 360,
  );
  @override
  void didUpdateWidget(StudioStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.product.id != widget.product.id) angle = null;
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product, finish = product.finish;
    final interactive = widget.interactive && finish != null;
    final index = (((angle ?? 0) / 15).round() % 24 + 24) % 24;
    final art = LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth > box.maxHeight * 1.22;
        final side = math.min(
          box.maxWidth * (widget.editorial ? 1 : .92),
          box.maxHeight * (widget.editorial ? 1.0 : .90),
        );
        final pair = widget.dual && product.id == 1 && angle == null;
        return Stack(
          alignment: Alignment.center,
          children: [
            if (!widget.editorial)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(.05, -.14),
                      radius: .87,
                      colors: [
                        finish?.surface ?? const Color(0xff3e4044),
                        const Color(0xff25282b),
                        const Color(0xff181c20),
                      ],
                    ),
                  ),
                ),
              ),
            if (!widget.editorial)
              const Positioned.fill(
                child: CustomPaint(painter: StudioBackdrop()),
              ),
            if (pair)
              Transform.translate(
                offset: Offset(-side * .24, -side * .015),
                child: Transform.rotate(
                  angle: -.18,
                  child: Image.asset(
                    'assets/studio/posters/pro-front.webp',
                    width: side * .90,
                    height: side * .90,
                    excludeFromSemantics: true,
                  ),
                ),
              ),
            Transform.translate(
              offset: Offset(pair ? side * .21 : 0, -side * .02),
              child: Transform.rotate(
                angle: pair ? .135 : 0,
                child: SizedBox.square(
                  dimension: side,
                  child: angle == null || finish == null
                      ? Image.asset(
                          product.poster,
                          excludeFromSemantics: true,
                          fit: BoxFit.contain,
                        )
                      : ClipRect(
                          child: OverflowBox(
                            minWidth: side * 6,
                            maxWidth: side * 6,
                            minHeight: side * 4,
                            maxHeight: side * 4,
                            alignment: Alignment(
                              -1 + 2 * (index % 6) / 5,
                              -1 + 2 * (index ~/ 6) / 3,
                            ),
                            child: Image.asset(
                              finish.atlas,
                              width: side * 6,
                              height: side * 4,
                              fit: BoxFit.fill,
                              gaplessPlayback: true,
                              excludeFromSemantics: true,
                            ),
                          ),
                        ),
                ),
              ),
            ),
            if (!widget.editorial)
              Positioned(
                top: 14,
                left: 16,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.view_in_ar_outlined,
                      size: 15,
                      color: finish?.accent,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      pair ? '3B VİTRİN' : '360°',
                      style: TextStyle(
                        color: finish?.accent,
                        fontSize: 11,
                        letterSpacing: 1.8,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            if (interactive && !widget.editorial)
              Positioned(
                bottom: 9,
                left: 0,
                right: 0,
                child: Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xda181c20),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      child: Text(
                        wide ? 'Sürükleyerek döndür' : 'Sürükle ve döndür',
                        style: const TextStyle(
                          color: Color(0xffe2dacc),
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
    if (!interactive)
      return Semantics(image: true, label: product.name, child: art);
    return FocusableActionDetector(
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.arrowLeft): DirectionalFocusIntent(
          TraversalDirection.left,
        ),
        SingleActivator(LogicalKeyboardKey.arrowRight): DirectionalFocusIntent(
          TraversalDirection.right,
        ),
      },
      actions: {
        DirectionalFocusIntent: CallbackAction<DirectionalFocusIntent>(
          onInvoke: (intent) {
            rotate(intent.direction == TraversalDirection.left ? -15 : 15);
            return null;
          },
        ),
      },
      child: Semantics(
        container: true,
        excludeSemantics: true,
        hint: 'Açıyı değiştirmek için artır veya azalt.',
        label: '${product.name}, 360 derece görünüm',
        value: '${(angle ?? finish.angle).round()} derece',
        increasedValue:
            '${((angle ?? finish.angle) + 15).round() % 360} derece',
        decreasedValue:
            '${((angle ?? finish.angle) - 15).round() % 360} derece',
        onIncrease: () => rotate(15),
        onDecrease: () => rotate(-15),
        child: MouseRegion(
          cursor: SystemMouseCursors.grab,
          child: GestureDetector(
            key: const ValueKey('turntable'),
            behavior: HitTestBehavior.opaque,
            onHorizontalDragUpdate: (e) => rotate(-e.delta.dx * .85),
            onDoubleTap: () => setState(() => angle = null),
            child: art,
          ),
        ),
      ),
    );
  }
}
