import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../data/bazi/bazi_api.dart';
import '../data/shensha/shensha_api.dart';
import '../data/ziwei/ziwei_api.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  DateTime _when = DateTime(2024, 1, 1);
  bool _male = true;
  int _tab = 0;
  String? _error;
  BaziChart? _bazi;
  ZiweiChart? _ziwei;
  String? _selectedBranch;

  @override
  void initState() {
    super.initState();
    _calc();
  }

  void _calc() {
    try {
      final bazi = BaziApi.analyze(_when, isMale: _male);
      final ziwei = ZiweiApi.analyze(_when, gender: _male ? '男' : '女');
      setState(() {
        _bazi = bazi;
        _ziwei = ziwei;
        _error = null;
        _selectedBranch = null;
      });
    } catch (error) {
      setState(() => _error = error.toString());
    }
  }

  Future<void> _pickDate() async {
    final picked = await showModalBottomSheet<DateTime>(
      context: context,
      backgroundColor: const Color(0xFFF7F1E6),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (context) => _ChineseDateTimeSheet(initial: _when),
    );
    if (picked == null || !mounted) return;
    setState(() => _when = picked);
    _calc();
  }

  @override
  Widget build(BuildContext context) {
    String two(int n) => n.toString().padLeft(2, '0');
    final label = '${_when.year}年${_when.month}月${_when.day}日 ${two(_when.hour)}时${two(_when.minute)}分';
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text('农历 · 八字 · 紫微', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 10),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Wrap(
                            spacing: 12,
                            runSpacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              OutlinedButton.icon(onPressed: _pickDate, icon: const Icon(Icons.calendar_today, size: 18), label: Text(label)),
                              SegmentedButton<bool>(
                                segments: const [
                                  ButtonSegment(value: true, label: Text('男')),
                                  ButtonSegment(value: false, label: Text('女')),
                                ],
                                selected: {_male},
                                onSelectionChanged: (value) {
                                  _male = value.first;
                                  _calc();
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (_error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_error!, style: const TextStyle(color: Colors.red))),
                      const SizedBox(height: 8),
                      SegmentedButton<int>(
                        segments: const [
                          ButtonSegment(value: 0, label: Text('八字排盘')),
                          ButtonSegment(value: 1, label: Text('紫微斗数')),
                        ],
                        selected: {_tab},
                        onSelectionChanged: (value) => setState(() => _tab = value.first),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _tab == 0
                      ? _BaziView(chart: _bazi, male: _male)
                      : _ZiweiView(
                          chart: _ziwei,
                          baziText: _bazi?.text ?? '',
                          selected: _selectedBranch,
                          onSelect: (branch) => setState(() => _selectedBranch = _selectedBranch == branch ? null : branch),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChineseDateTimeSheet extends StatefulWidget {
  const _ChineseDateTimeSheet({required this.initial});

  final DateTime initial;

  @override
  State<_ChineseDateTimeSheet> createState() => _ChineseDateTimeSheetState();
}

class _ChineseDateTimeSheetState extends State<_ChineseDateTimeSheet> {
  static const _yearStart = 1900;
  static const _yearEnd = 2100;
  static const _months = ['1月', '2月', '3月', '4月', '5月', '6月', '7月', '8月', '9月', '10月', '11月', '12月'];

  late int _year;
  late int _month;
  late int _day;
  late int _hour;
  late int _minute;
  late final FixedExtentScrollController _yearController;
  late final FixedExtentScrollController _monthController;
  late final FixedExtentScrollController _hourController;
  late final FixedExtentScrollController _minuteController;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _year = initial.year;
    _month = initial.month;
    _day = initial.day;
    _hour = initial.hour;
    _minute = initial.minute;
    _yearController = FixedExtentScrollController(initialItem: _year - _yearStart);
    _monthController = FixedExtentScrollController(initialItem: _month - 1);
    _hourController = FixedExtentScrollController(initialItem: _hour);
    _minuteController = FixedExtentScrollController(initialItem: _minute);
  }

  @override
  void dispose() {
    _yearController.dispose();
    _monthController.dispose();
    _hourController.dispose();
    _minuteController.dispose();
    super.dispose();
  }

  static int _dayCount(int year, int month) => DateTime(year, month + 1, 0).day;

  static int _minDay(int year, int month) => year == _yearStart && month == 1 ? 31 : 1;

  static int _clampDay(int year, int month, int day) => day.clamp(_minDay(year, month), _dayCount(year, month));

  void _changeYear(int index) {
    final year = _yearStart + index;
    setState(() {
      _year = year;
      _day = _clampDay(year, _month, _day);
    });
  }

  void _changeMonth(int index) {
    final month = index + 1;
    setState(() {
      _month = month;
      _day = _clampDay(_year, month, _day);
    });
  }

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(fontSize: 18, color: Color(0xFF3E2C1C));
    return SafeArea(
      child: SizedBox(
        height: 320,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消')),
                  const Expanded(child: Text('选择日期时辰', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
                  TextButton(
                    onPressed: () => Navigator.pop(context, DateTime(_year, _month, _clampDay(_year, _month, _day), _hour, _minute)),
                    child: const Text('确定'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: Row(
                children: [
                  _Wheel(
                    flex: 5,
                    controller: _yearController,
                    onSelected: _changeYear,
                    children: [for (var year = _yearStart; year <= _yearEnd; year++) Text('$year年', style: style)],
                  ),
                  _Wheel(
                    flex: 4,
                    controller: _monthController,
                    onSelected: _changeMonth,
                    children: [for (final name in _months) Text(name, style: style)],
                  ),
                  _DayWheel(
                    year: _year,
                    month: _month,
                    day: _day,
                    style: style,
                    onSelected: (day) => setState(() => _day = day),
                  ),
                  _Wheel(
                    flex: 3,
                    controller: _hourController,
                    onSelected: (index) => _hour = index,
                    children: [for (var hour = 0; hour < 24; hour++) Text('$hour时', style: style)],
                  ),
                  _Wheel(
                    flex: 3,
                    controller: _minuteController,
                    onSelected: (index) => _minute = index,
                    children: [for (var minute = 0; minute < 60; minute++) Text('$minute分', style: style)],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Wheel extends StatelessWidget {
  const _Wheel({required this.controller, required this.onSelected, required this.children, this.flex = 1});

  final FixedExtentScrollController controller;
  final ValueChanged<int> onSelected;
  final List<Widget> children;
  final int flex;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: CupertinoPicker(
        scrollController: controller,
        itemExtent: 36,
        magnification: 1.08,
        useMagnifier: true,
        onSelectedItemChanged: onSelected,
        children: children,
      ),
    );
  }
}

class _DayWheel extends StatefulWidget {
  const _DayWheel({required this.year, required this.month, required this.day, required this.style, required this.onSelected});

  final int year;
  final int month;
  final int day;
  final TextStyle style;
  final ValueChanged<int> onSelected;

  @override
  State<_DayWheel> createState() => _DayWheelState();
}

class _DayWheelState extends State<_DayWheel> {
  late FixedExtentScrollController _controller;
  FixedExtentScrollController? _retired;

  int get _min => _ChineseDateTimeSheetState._minDay(widget.year, widget.month);

  int get _max => _ChineseDateTimeSheetState._dayCount(widget.year, widget.month);

  @override
  void initState() {
    super.initState();
    _controller = FixedExtentScrollController(initialItem: widget.day - _min);
  }

  @override
  void didUpdateWidget(covariant _DayWheel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final monthChanged = widget.year != oldWidget.year || widget.month != oldWidget.month;
    if (!monthChanged) return;
    final index = (widget.day.clamp(_min, _max)) - _min;
    final previous = _controller;
    _controller = FixedExtentScrollController(initialItem: index);
    _retired?.dispose();
    _retired = previous;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _retired?.dispose();
      _retired = null;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _retired?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final min = _min;
    return _Wheel(
      flex: 3,
      controller: _controller,
      onSelected: (index) => widget.onSelected(min + index),
      children: [for (var day = min; day <= _max; day++) Text('$day日', style: widget.style)],
    );
  }
}

class _BaziView extends StatelessWidget {
  const _BaziView({required this.chart, required this.male});

  final BaziChart? chart;
  final bool male;

  @override
  Widget build(BuildContext context) {
    final data = chart;
    if (data == null) return const SizedBox.shrink();
    final fortune = male ? data.chengGu.male : data.chengGu.female;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        Text('公历：${data.solarText}'),
        Text(data.lunar.text),
        const SizedBox(height: 12),
        const Text('八字四柱', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < 4; i++) Expanded(child: _PillarCard(wu: data.wuXing[i], naYin: data.naYin[i].naYin, cang: data.cangGan[i], shen: data.shenSha.pillars[i])),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text('神煞解读', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        if (data.shenShaJieDu.isEmpty) const Text('本命局未匹配到神煞'),
        for (final item in data.shenShaJieDu)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text('${item.name}：${item.interpretation.isEmpty ? '暂无解读' : item.interpretation}', style: TextStyle(color: _tone(item.type), height: 1.45)),
          ),
        const SizedBox(height: 8),
        Text('袁天罡称骨　总骨重：${data.chengGu.totalWeightText}（${data.chengGu.totalWeight}）　${male ? '男命歌诀' : '女命歌诀'}', style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Text(fortune.geJue, style: const TextStyle(height: 1.5)),
        if (fortune.explanation.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(fortune.explanation, style: const TextStyle(height: 1.5, color: Color(0xFF5A4A32)))),
      ],
    );
  }
}

class _PillarCard extends StatelessWidget {
  const _PillarCard({required this.wu, required this.naYin, required this.cang, required this.shen});

  final WuXingPillar wu;
  final String naYin;
  final CangGanPillar cang;
  final ShenShaPillar shen;

  @override
  Widget build(BuildContext context) {
    return Card(
      key: ValueKey('pillar-${wu.name}'),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 10, 4, 10),
        child: Column(
          children: [
            SizedBox(height: 18, child: Text(wu.name, style: const TextStyle(fontSize: 12, color: Color(0xFF7A6A52)))),
            _Char(wu.gan, wu.ganWuXing),
            _Char(wu.zhi, wu.zhiWuXing),
            const SizedBox(height: 16, child: Text('纳音', style: TextStyle(fontSize: 10, color: Color(0xFF7A6A52)))),
            SizedBox(height: 18, child: Text(naYin, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12))),
            const SizedBox(height: 16, child: Text('藏干', style: TextStyle(fontSize: 10, color: Color(0xFF7A6A52)))),
            for (var i = 0; i < 3; i++)
              SizedBox(
                height: 18,
                child: i < cang.cangGan.length
                    ? Text('${cang.cangGan[i].gan} ${cang.cangGan[i].shiShen}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12))
                    : const SizedBox.shrink(),
              ),
            const Divider(height: 16),
            const SizedBox(height: 16, child: Text('神煞', style: TextStyle(fontSize: 10, color: Color(0xFF7A6A52)))),
            if (shen.items.isEmpty) const SizedBox(height: 18, child: Text('—', style: TextStyle(fontSize: 12, color: Colors.grey))),
            for (final item in shen.items)
              SizedBox(height: 18, child: Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: _tone(item.type)))),
          ],
        ),
      ),
    );
  }
}

class _Char extends StatelessWidget {
  const _Char(this.char, this.wuXing);

  final String char;
  final String wuXing;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 30,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(char, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
          const SizedBox(width: 4),
          Text(wuXing, style: TextStyle(fontSize: 12, color: _wuXingColor(wuXing))),
        ],
      ),
    );
  }
}

class _ZiweiView extends StatelessWidget {
  const _ZiweiView({required this.chart, required this.baziText, required this.selected, required this.onSelect});

  final ZiweiChart? chart;
  final String baziText;
  final String? selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final data = chart;
    if (data == null) return const SizedBox.shrink();
    final surrounded = selected == null ? null : ZiweiApi.surrounded(data.palaceOf(selected!)!.index);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        Text('公历：${data.solarText}'),
        Text('农历：${data.lunarText}'),
        Text('四柱：$baziText'),
        Text('时辰：${data.time}（${data.timeRange}）　${data.gender}命'),
        const SizedBox(height: 12),
        _Board(chart: data, surrounded: surrounded, selected: selected, onSelect: onSelect),
        const SizedBox(height: 16),
        const Text('格局推断', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        if (data.geju.patterns.isEmpty) const Text('未识别到典型格局，可结合星曜亮度与大限进一步分析。'),
        for (final pattern in data.geju.patterns)
          Card(
            color: pattern.level == '吉' ? const Color(0xFFE8F5E9) : pattern.level == '凶' ? const Color(0xFFFFEBEE) : const Color(0xFFFFF8E1),
            child: ListTile(
              title: Text('${pattern.name}　${pattern.level}'),
              subtitle: Text('${pattern.summary}\n${pattern.basis}'),
            ),
          ),
      ],
    );
  }
}

class _Board extends StatelessWidget {
  const _Board({required this.chart, required this.surrounded, required this.selected, required this.onSelect});

  final ZiweiChart chart;
  final SurroundedPalaces? surrounded;
  final String? selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cellWidth = constraints.maxWidth / 4;
        final cellHeight = cellWidth < 160 ? 176.0 : 164.0;
        return SizedBox(
          height: cellHeight * 4,
          child: Column(
            children: [
              Expanded(child: _line(['巳', '午', '未', '申'])),
              Expanded(
                flex: 2,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: _stack(['辰', '卯'])),
                    Expanded(flex: 2, child: _CenterCard(chart: chart)),
                    Expanded(child: _stack(['酉', '戌'])),
                  ],
                ),
              ),
              Expanded(child: _line(['寅', '丑', '子', '亥'])),
            ],
          ),
        );
      },
    );
  }

  Widget _line(List<String> branches) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final branch in branches) Expanded(child: _cell(branch))],
    );
  }

  Widget _stack(List<String> branches) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final branch in branches) Expanded(child: _cell(branch))],
    );
  }

  Widget _cell(String branch) {
    final palace = chart.palaceOf(branch)!;
    final mark = surrounded;
    Color? tint;
    if (mark != null) {
      if (branch == mark.self) tint = const Color(0xFFFFF3CD);
      if (branch == mark.wealth || branch == mark.career) tint = const Color(0xFFE3F2FD);
      if (branch == mark.opposite) tint = const Color(0xFFF3E5F5);
    }
    return Card(
      key: ValueKey('palace-$branch'),
      color: tint,
      margin: const EdgeInsets.all(3),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: palace.name == '命宫' ? const Color(0xFF8B4513) : palace.isBodyPalace ? const Color(0xFF1565C0) : const Color(0xFFE6DCC8)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: InkWell(
        onTap: () => onSelect(branch),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${palace.name} ${palace.heavenlyStem}${palace.earthlyBranch}${palace.isBodyPalace ? ' 身' : ''}${palace.isOriginalPalace ? ' 来因' : ''}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final star in palace.majorStars) _star(star, true),
                      for (final star in palace.minorStars) _star(star, false),
                      Text(palace.adjectiveStars.map((s) => s.name).join(' '), style: const TextStyle(fontSize: 10, color: Color(0xFF7A6A52), height: 1.3)),
                    ],
                  ),
                ),
              ),
              Text('${palace.changsheng12} · ${palace.boshi12}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10)),
              Text('${palace.decadal.heavenlyStem}${palace.decadal.earthlyBranch} ${palace.decadal.range[0]}-${palace.decadal.range[1]}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _star(ZiweiStar star, bool major) {
    const evil = {'擎羊', '陀罗', '火星', '铃星'};
    return Text(
      '${star.name}${star.brightness}${star.mutagen.isEmpty ? '' : star.mutagen}',
      style: TextStyle(fontSize: major ? 13 : 12, fontWeight: major ? FontWeight.w600 : FontWeight.w400, color: evil.contains(star.name) ? Colors.red.shade800 : null),
    );
  }
}

class _CenterCard extends StatelessWidget {
  const _CenterCard({required this.chart});

  final ZiweiChart chart;

  @override
  Widget build(BuildContext context) {
    Widget row(String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(children: [SizedBox(width: 52, child: Text(label, style: const TextStyle(color: Color(0xFF7A6A52)))), Text(value)]),
        );
    return SizedBox.expand(
      child: Card(
        margin: const EdgeInsets.all(3),
        color: const Color(0xFFFFFBF5),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('紫微斗数', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Color(0xFF8B4513))),
              row('五行局', chart.fiveElementsClass),
              row('命主', chart.soul),
              row('身主', chart.body),
              row('生肖', chart.zodiac),
              row('星座', chart.sign),
              row('命宫', '${chart.earthlyBranchOfSoulPalace}宫'),
              row('身宫', '${chart.earthlyBranchOfBodyPalace}宫'),
              const SizedBox(height: 6),
              const Text('点击宫位查看三方四正', style: TextStyle(fontSize: 12, color: Color(0xFF7A6A52))),
            ],
          ),
        ),
      ),
    );
  }
}

Color _wuXingColor(String name) {
  return switch (name) {
    '木' => const Color(0xFF2E7D32),
    '火' => const Color(0xFFC62828),
    '土' => const Color(0xFFEF6C00),
    '金' => const Color(0xFF6D4C41),
    '水' => const Color(0xFF1565C0),
    _ => const Color(0xFF5A4A32),
  };
}

Color _tone(String type) {
  return switch (type) {
    'ji' => const Color(0xFF2E7D32),
    'xiong' => const Color(0xFFC62828),
    _ => const Color(0xFF8D6E00),
  };
}
