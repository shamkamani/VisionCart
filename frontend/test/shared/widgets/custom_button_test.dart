import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:visioncart/shared/widgets/custom_button.dart';

void main() {
  Widget wrap(Widget child) => ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(home: Scaffold(body: child)),
      );

  final bordered = find.byWidgetPredicate((w) =>
      w is Container &&
      w.decoration is BoxDecoration &&
      (w.decoration as BoxDecoration).border != null);

  group('CustomButton', () {
    testWidgets('displays text', (tester) async {
      await tester.pumpWidget(wrap(const CustomButton(text: 'Click Me')));
      expect(find.text('Click Me'), findsOneWidget);
    });

    testWidgets('calls onTap when pressed', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(
          wrap(CustomButton(text: 'Tap', onTap: () => tapped = true)));
      await tester.tap(find.byType(CustomButton));
      await tester.pump();
      expect(tapped, true);
    });

    testWidgets('shows loading indicator when loading is true',
        (tester) async {
      await tester.pumpWidget(
          wrap(const CustomButton(text: 'Load', loading: true)));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('does not call onTap when loading is true', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(wrap(CustomButton(
          text: 'Disabled', onTap: () => tapped = true, loading: true)));
      await tester.tap(find.byType(CustomButton));
      await tester.pump();
      expect(tapped, false);
    });

    testWidgets('renders outlined style', (tester) async {
      await tester.pumpWidget(
          wrap(const CustomButton(text: 'Outlined', outlined: true)));
      expect(bordered, findsOneWidget);
    });

    testWidgets('filled style has no border', (tester) async {
      await tester.pumpWidget(wrap(const CustomButton(text: 'Filled')));
      expect(bordered, findsNothing);
    });
  });
}