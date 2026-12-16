import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'main.dart' as app;
import 'router/go_router.dart';
import 'router/routes.dart';
import 'utils/locator.dart';
import 'utils/platform/app_appearance.dart';
import 'views/components/period/cycle_wheel_tracker.dart';
import 'views/components/timeline/month_calendar.dart';
import 'views/components/period/cycle_strips.dart';
import 'views/components/kit/kit.dart';

const dir = String.fromEnvironment('SHOT_DIR');
Future<void> wait(int ms) => Future.delayed(Duration(milliseconds: ms));
Element? find(bool Function(Widget) t) {
  Element? hit;
  void walk(Element e) { if (hit != null) return; if (t(e.widget)) { hit = e; return; } e.visitChildren(walk); }
  walk(WidgetsBinding.instance.rootElement!);
  return hit;
}
Rect rect(Element e) { final b = e.findRenderObject()! as RenderBox; return b.localToGlobal(Offset.zero) & b.size; }
int id = 900;
Future<void> tap(Offset p) async {
  final n = id++;
  final b = GestureBinding.instance;
  b.handlePointerEvent(PointerAddedEvent(pointer: n, position: p));
  b.handlePointerEvent(PointerDownEvent(pointer: n, position: p));
  await wait(60);
  b.handlePointerEvent(PointerUpEvent(pointer: n, position: p));
  b.handlePointerEvent(PointerRemovedEvent(pointer: n, position: p));
  await wait(1200);
}
Future<void> shot(String name) async {
  final f = File('$dir/request')..writeAsStringSync(name);
  while (f.existsSync()) { await wait(100); }
}
Future<void> day(int d, int total) async {
  final w = rect(find((w) => w is CycleWheelTracker)!);
  final size = math.min(w.width, 320.0);
  final a = -math.pi / 2 + (d - .5) / total * 2 * math.pi;
  await tap(Offset(w.center.dx, w.top + size / 2) + Offset(math.cos(a), math.sin(a)) * (size / 2 - 23 * size / 320));
}
Future<void> show(bool Function(Widget) t) async {
  await Scrollable.ensureVisible(find(t)!, alignment: .12, duration: const Duration(milliseconds: 400));
  await wait(700);
}
Future<void> main() async {
  await app.main();
  await wait(6000);
  AppAppearance.instance.setMode(File('$dir/mode').readAsStringSync().trim() == 'dark' ? AppearanceMode.dark : AppearanceMode.light);
  stdout.writeln('brightness ${WidgetsBinding.instance.platformDispatcher.platformBrightness} mode ${AppAppearance.instance.mode.value}');
  File('$dir/info').writeAsStringSync('${WidgetsBinding.instance.platformDispatcher.platformBrightness} ${AppAppearance.instance.mode.value}');
  locator<GoRouterProvider>().router.goNamed(RouteNames.periodTracker);
  await wait(3500);
  await shot('1 today');
  await day(2, 28);
  await shot('2 chosen day');
  final chip = find((w) => w is ZChip && w.label == 'Pain');
  if (chip != null) { await tap(rect(chip).center); await shot('3 pain only'); }
  await show((w) => w is MonthCalendar);
  await shot('4 calendar');
  await show((w) => w is CycleStrips);
  await shot('5 cycle by cycle');
  await shot('done');
}
