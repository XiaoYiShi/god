import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:god/data/bazi/bazi_api.dart';
import 'package:god/data/ziwei/ziwei_api.dart';
import 'package:god/main.dart';

void main() {
  test('2024-01-01 零点八字与称骨', () {
    final chart = BaziApi.analyze(DateTime(2024, 1, 1));
    expect(chart.text, '癸卯 甲子 甲子 甲子');
    expect(chart.lunar.text, '2023年冬月二十');
    expect(chart.naYin.map((item) => item.naYin), ['金箔金', '海中金', '海中金', '海中金']);
    expect(chart.chengGu.totalWeight, '五两二钱');
    expect(chart.chengGu.totalWeightText, '5.2两');
    expect(chart.shenSha.pillars.map((p) => p.items.map((s) => s.name).join(',')), [
      '天乙,福星,文昌,天赦,羊刃,天厨',
      '太极,福星,将星,天赦,红鸾,桃花,披麻',
      '太极,福星,天赦,红鸾,桃花,披麻',
      '太极,福星,将星,天赦,红鸾,桃花,披麻',
    ]);
  });

  test('紫微命盘能排出十二宫', () {
    final chart = ZiweiApi.analyze(DateTime(2024, 1, 1), gender: '男');
    expect(chart.fiveElementsClass, '金四局');
    expect(chart.soul, '贪狼');
    expect(chart.body, '天同');
    expect(chart.zodiac, '兔');
    expect(chart.sign, '摩羯座');
    expect(chart.earthlyBranchOfSoulPalace, '子');
    expect(chart.earthlyBranchOfBodyPalace, '子');
    final ming = chart.palaces.firstWhere((p) => p.name == '命宫');
    expect('${ming.heavenlyStem}${ming.earthlyBranch}', '甲子');
    expect(ming.majorStars.map((s) => '${s.name}${s.brightness}${s.mutagen}').join(','), '贪狼旺忌');
    expect(ming.minorStars.map((s) => s.name), containsAll(['右弼', '禄存']));
    expect(chart.palaces.map((p) => '${p.earthlyBranch}${p.name}:${p.majorStars.map((s) => s.name).join('/') }').join(' | '),
        '寅福德:武曲/天相 | 卯田宅:太阳/天梁 | 辰官禄:七杀 | 巳仆役:天机 | 午迁移:紫微 | 未疾厄: | 申财帛:破军 | 酉子女: | 戌夫妻:廉贞/天府 | 亥兄弟:太阴 | 子命宫:贪狼 | 丑父母:天同/巨门');
  });

  testWidgets('日期选择器使用中文滚轮', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(const PaiPanApp());
    await tester.pumpAndSettle();

    expect(find.text('2024年1月1日 00时00分'), findsOneWidget);
    await tester.tap(find.text('2024年1月1日 00时00分'));
    await tester.pumpAndSettle();

    expect(find.text('选择日期时辰'), findsOneWidget);
    expect(find.text('取消'), findsOneWidget);
    expect(find.text('确定'), findsOneWidget);
    expect(find.text('2024年'), findsWidgets);
    expect(find.text('1月'), findsOneWidget);
    expect(find.text('一月'), findsNothing);
    expect(find.text('1日'), findsOneWidget);
    expect(find.text('0时'), findsOneWidget);
    expect(find.text('0分'), findsOneWidget);
    expect(find.text('Cancel'), findsNothing);
    expect(find.text('OK'), findsNothing);
    expect(find.text('AM'), findsNothing);
    expect(find.text('PM'), findsNothing);
  });

  testWidgets('八字四柱卡片同高并且栏目对齐', (tester) async {
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(const PaiPanApp());
    await tester.pumpAndSettle();

    final heights = [for (final name in ['年柱', '月柱', '日柱', '时柱']) tester.getSize(find.byKey(ValueKey('pillar-$name'))).height];
    expect(heights.toSet(), hasLength(1));
    final nameTops = [for (final name in ['年柱', '月柱', '日柱', '时柱']) tester.getTopLeft(find.text(name)).dy];
    expect(nameTops.toSet(), hasLength(1));
    final naYinTops = [
      tester.getTopLeft(find.text('金箔金')).dy,
      for (final text in tester.widgetList<Text>(find.text('海中金'))) tester.getTopLeft(find.byWidget(text)).dy,
    ];
    expect(naYinTops.toSet(), hasLength(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('性别只在顶部选择，并同步八字与紫微', (tester) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(const PaiPanApp());
    await tester.pumpAndSettle();

    expect(find.byType(SegmentedButton<bool>), findsOneWidget);
    expect(find.textContaining('男命歌诀'), findsOneWidget);
    expect(find.textContaining('女命歌诀'), findsNothing);

    await tester.tap(find.text('女'));
    await tester.pumpAndSettle();
    expect(find.textContaining('女命歌诀'), findsOneWidget);
    expect(find.textContaining('男命歌诀'), findsNothing);

    await tester.tap(find.text('紫微斗数'));
    await tester.pumpAndSettle();
    expect(find.textContaining('女命'), findsWidgets);
  });

  testWidgets('紫微十二宫同宽同高', (tester) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(const PaiPanApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('紫微斗数'));
    await tester.pumpAndSettle();

    const branches = ['巳', '午', '未', '申', '辰', '卯', '酉', '戌', '寅', '丑', '子', '亥'];
    void expectAligned() {
      final sizes = [for (final branch in branches) tester.getSize(find.byKey(ValueKey('palace-$branch')))];
      expect(sizes.map((size) => size.width).toSet(), hasLength(1));
      expect(sizes.map((size) => size.height).toSet(), hasLength(1));
      expect(tester.takeException(), isNull);
    }

    expectAligned();
    tester.view.physicalSize = const Size(390, 900);
    await tester.pumpWidget(const PaiPanApp());
    await tester.pumpAndSettle();
    expectAligned();
  });
}
