import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/theme/app_theme.dart';
import 'package:talbytk/core/widgets/app_widgets.dart';

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(320, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetViewInsets);
}

Widget _app(Widget child) => MaterialApp(
  theme: AppTheme.light,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(2)),
    child: Directionality(textDirection: TextDirection.rtl, child: child!),
  ),
  home: Scaffold(body: child),
);

void main() {
  testWidgets('shared field accepts RTL text and allows multiline validation', (
    tester,
  ) async {
    _phone(tester);
    final key = GlobalKey<FormState>();
    String? entered;
    await tester.pumpWidget(
      _app(
        SingleChildScrollView(
          child: Form(
            key: key,
            child: AppTextField(
              labelText: 'اسم الصنف',
              validator: (_) => 'يرجى إدخال اسم واضح للصنف المطلوب',
              onChanged: (value) => entered = value,
            ),
          ),
        ),
      ),
    );
    final field = find.byType(TextFormField);
    await tester.enterText(field, 'منتج تجريبي');
    expect(entered, 'منتج تجريبي');
    expect(Directionality.of(tester.element(field)), TextDirection.rtl);
    expect(key.currentState!.validate(), isFalse);
    await tester.pumpAndSettle();
    final decoration = tester
        .widget<InputDecorator>(find.byType(InputDecorator))
        .decoration;
    expect(decoration.errorMaxLines, 3);
    expect(decoration.helperMaxLines, 3);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shared dialog scrolls with a simulated keyboard in RTL', (
    tester,
  ) async {
    _phone(tester);
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => AppDialog.show<void>(
              context: context,
              builder: (dialogContext) => AppDialog(
                title: const Text('بيانات الصنف'),
                content: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppTextField(labelText: 'الاسم'),
                    SizedBox(height: 350),
                    Text('نهاية المحتوى'),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    child: const Text('إغلاق'),
                  ),
                ],
              ),
            ),
            child: const Text('فتح'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('فتح'));
    await tester.pumpAndSettle();
    final field = find.byType(TextFormField);
    await tester.enterText(field, 'صنف');
    tester.view.viewInsets = const FakeViewPadding(bottom: 200);
    await tester.pumpAndSettle();
    expect(Directionality.of(tester.element(field)), TextDirection.rtl);
    expect(
      tester.widget<AlertDialog>(find.byType(AlertDialog)).scrollable,
      isTrue,
    );
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('نهاية المحتوى'));
    await tester.pumpAndSettle();
    expect(
      tester.getBottomRight(find.text('نهاية المحتوى')).dy,
      lessThanOrEqualTo(440),
    );
    await tester.tap(find.text('إغلاق'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('keyboard-aware sheet keeps RTL field above keyboard', (
    tester,
  ) async {
    _phone(tester);
    String? result;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await AppBottomSheet.show<String>(
                context: context,
                isScrollControlled: true,
                resizeForKeyboard: true,
                builder: (sheetContext) => SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AppTextField(labelText: 'اسم السلة'),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () =>
                            Navigator.of(sheetContext).pop('saved'),
                        child: const Text('حفظ'),
                      ),
                    ],
                  ),
                ),
              );
            },
            child: const Text('فتح القائمة'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('فتح القائمة'));
    await tester.pumpAndSettle();
    final field = find.byType(TextFormField);
    await tester.enterText(field, 'سلة تجريبية');
    tester.view.viewInsets = const FakeViewPadding(bottom: 240);
    await tester.pumpAndSettle();
    expect(Directionality.of(tester.element(field)), TextDirection.rtl);
    expect(tester.getBottomRight(field).dy, lessThanOrEqualTo(400));
    expect(tester.getBottomRight(find.text('حفظ')).dy, lessThanOrEqualTo(400));
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();
    expect(result, 'saved');
    expect(tester.takeException(), isNull);
  });
}
