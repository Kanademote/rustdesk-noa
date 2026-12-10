import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/common/widgets/dialog.dart';
import 'package:flutter_hbb/common/widgets/liquid_glass_ui.dart';
import 'package:flutter_hbb/generated_bridge.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

class _TestBinding extends Fake implements RustdeskImpl {
  @override
  String translate(
          {required String name, required String locale, dynamic hint}) =>
      name;
}

void main() {
  setUpAll(() {
    isTest = true;
    platformFFI.setBindingForTesting(_TestBinding());
  });

  testWidgets('Liquid Glass primitives render in light and dark themes',
      (tester) async {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      await tester.pumpWidget(
        LiquidGlassAppWrapper(
          child: MaterialApp(
            theme: MyTheme.lightTheme,
            darkTheme: MyTheme.darkTheme,
            themeMode: mode,
            home: const Scaffold(
              backgroundColor: Colors.transparent,
              body: LiquidGlassBackdrop(
                child: Column(
                  children: [
                    LiquidGlassChromePlatter(
                      child: Padding(
                        padding: EdgeInsets.all(12),
                        child: Text('Chrome'),
                      ),
                    ),
                    LiquidGlassSurfaceCard(
                      child: Text('Card'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Chrome'), findsOneWidget);
      expect(find.text('Card'), findsOneWidget);
    }
  });

  testWidgets('CustomAlertDialog supports keyboard submit and cancel',
      (tester) async {
    var submitted = 0;
    var canceled = 0;
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      LiquidGlassAppWrapper(
        child: MaterialApp(
          theme: MyTheme.lightTheme,
          home: Scaffold(
            body: CustomAlertDialog(
              title: const Text('Auth'),
              content: DialogTextField(
                title: 'Code',
                controller: controller,
              ),
              actions: [
                dialogButton('Cancel', onPressed: () => canceled++, isOutline: true),
                dialogButton('OK', onPressed: () => submitted++),
              ],
              onSubmit: () => submitted++,
              onCancel: () => canceled++,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Auth'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(submitted, 1);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(canceled, 1);
  });

  testWidgets('GlassScaffold and GlassTabBar switch tabs cleanly',
      (tester) async {
    var selected = 0;
    await tester.pumpWidget(
      LiquidGlassAppWrapper(
        child: GetMaterialApp(
          theme: MyTheme.lightTheme,
          home: StatefulBuilder(
            builder: (context, setState) {
              return GlassScaffold(
                background: const LiquidGlassBackdrop(),
                backgroundColor: LiquidGlassPalette.backdropBase(context),
                appBar: const GlassAppBar(title: Text('RustDesk')),
                bottomBar: GlassTabBar.bottom(
                  selectedIndex: selected,
                  onTabSelected: (index) => setState(() => selected = index),
                  tabs: const [
                    GlassTab(
                      icon: Icon(CupertinoIcons.desktopcomputer),
                      label: 'Connection',
                    ),
                    GlassTab(
                      icon: Icon(CupertinoIcons.gear_alt_fill),
                      label: 'Settings',
                    ),
                  ],
                ),
                body: Material(
                  type: MaterialType.transparency,
                  child: Center(
                    child: Text(selected == 0 ? 'Tab0' : 'Tab1'),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Tab0'), findsOneWidget);

    await tester.tap(find.text('Settings').first);
    await tester.pumpAndSettle();
    expect(find.text('Tab1'), findsOneWidget);
  });
}
