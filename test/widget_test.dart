import 'package:flutter_test/flutter_test.dart';

import 'package:dreams/main.dart';

void main() {
  testWidgets('Home app bar displays Astral title', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const Box());

    // Verify that the home screen displays the expected title.
    expect(find.text('Astral'), findsOneWidget);
  });
}
