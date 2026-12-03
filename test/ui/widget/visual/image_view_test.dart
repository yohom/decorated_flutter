import 'package:cached_network_image/cached_network_image.dart';
import 'package:decorated_flutter/src/ui/widget/visual/preferred/image_view.widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('网络图片默认淡入和淡出时长为200毫秒', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ImageView('https://example.com/image.jpg')),
    );

    final image = tester.widget<CachedNetworkImage>(
      find.byType(CachedNetworkImage),
    );
    expect(image.fadeInDuration, const Duration(milliseconds: 200));
    expect(image.fadeOutDuration, const Duration(milliseconds: 200));
  });
}
