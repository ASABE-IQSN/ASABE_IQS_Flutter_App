import 'package:flutter_test/flutter_test.dart';
import 'package:iqs_flutter_app/data/photo.dart';
import 'package:iqs_flutter_app/core/theme.dart';
import 'package:iqs_flutter_app/widgets/photos.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const photo = Photo(thumb: 'https://x/t.jpg', large: 'https://x/l.jpg', full: 'https://x/f.jpg');

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: iqsTheme(Brightness.light),
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => openPhotos(context, const [photo, photo, photo], 0),
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await settle(tester);
    expect(find.text('1 of 3'), findsOneWidget);
  }

  testWidgets('swipes to the next photo', (tester) async {
    await open(tester);
    await tester.fling(find.byType(PageView), const Offset(-500, 0), 1500);
    await settle(tester);
    expect(find.text('2 of 3'), findsOneWidget);
  });

  testWidgets('swiping down closes it', (tester) async {
    await open(tester);
    await tester.timedDrag(find.byType(PageView), const Offset(0, 250), const Duration(milliseconds: 400));
    await settle(tester);
    expect(find.byType(PhotoViewer), findsNothing);
  });

  testWidgets('double tap zooms, and a zoomed photo does not close', (tester) async {
    await open(tester);
    Future<void> doubleTap() async {
      await tester.tap(find.byType(PageView));
      await tester.pump(const Duration(milliseconds: 80));
      await tester.tap(find.byType(PageView));
      await settle(tester);
    }

    await doubleTap();
    await tester.timedDrag(find.byType(PageView), const Offset(0, 250), const Duration(milliseconds: 400));
    await settle(tester);
    expect(find.byType(PhotoViewer), findsOneWidget);
    await doubleTap();
    await tester.timedDrag(find.byType(PageView), const Offset(0, 250), const Duration(milliseconds: 400));
    await settle(tester);
    expect(find.byType(PhotoViewer), findsNothing);
  });
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
