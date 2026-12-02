import '../calendar/calendar_api.dart';
import 'geju.dart';

/// 紫微斗数排盘。安星规则在本文件，格局在 [geju.dart]，界面只调用 [ZiweiApi]。
class ZiweiStar {
  const ZiweiStar({required this.name, this.brightness = '', this.mutagen = ''});

  final String name;
  final String brightness;
  final String mutagen;
}

class ZiweiDecadal {
  const ZiweiDecadal({required this.range, required this.heavenlyStem, required this.earthlyBranch});

  final List<int> range;
  final String heavenlyStem;
  final String earthlyBranch;
}

class ZiweiPalace {
  const ZiweiPalace({
    required this.index,
    required this.name,
    required this.heavenlyStem,
    required this.earthlyBranch,
    required this.isBodyPalace,
    required this.isOriginalPalace,
    required this.majorStars,
    required this.minorStars,
    required this.adjectiveStars,
    required this.changsheng12,
    required this.boshi12,
    required this.decadal,
  });

  final int index;
  final String name;
  final String heavenlyStem;
  final String earthlyBranch;
  final bool isBodyPalace;
  final bool isOriginalPalace;
  final List<ZiweiStar> majorStars;
  final List<ZiweiStar> minorStars;
  final List<ZiweiStar> adjectiveStars;
  final String changsheng12;
  final String boshi12;
  final ZiweiDecadal decadal;
}

class SurroundedPalaces {
  const SurroundedPalaces({required this.self, required this.wealth, required this.career, required this.opposite});

  final String self;
  final String wealth;
  final String career;
  final String opposite;
}

class ZiweiChart {
  const ZiweiChart({
    required this.solarText,
    required this.lunarText,
    required this.baziText,
    required this.time,
    required this.timeRange,
    required this.gender,
    required this.fiveElementsClass,
    required this.soul,
    required this.body,
    required this.zodiac,
    required this.sign,
    required this.earthlyBranchOfSoulPalace,
    required this.earthlyBranchOfBodyPalace,
    required this.palaces,
    required this.geju,
  });

  final String solarText;
  final String lunarText;
  final String baziText;
  final String time;
  final String timeRange;
  final String gender;
  final String fiveElementsClass;
  final String soul;
  final String body;
  final String zodiac;
  final String sign;
  final String earthlyBranchOfSoulPalace;
  final String earthlyBranchOfBodyPalace;
  final List<ZiweiPalace> palaces;
  final GejuResult geju;

  ZiweiPalace? palaceOf(String branch) {
    for (final palace in palaces) {
      if (palace.earthlyBranch == branch) return palace;
    }
    return null;
  }
}

class ZiweiApi {
  const ZiweiApi._();

  static const gan = ['甲', '乙', '丙', '丁', '戊', '己', '庚', '辛', '壬', '癸'];
  static const zhi = ['子', '丑', '寅', '卯', '辰', '巳', '午', '未', '申', '酉', '戌', '亥'];
  static const palaceNames = ['命宫', '父母', '福德', '田宅', '官禄', '仆役', '迁移', '疾厄', '财帛', '子女', '夫妻', '兄弟'];
  static const gridBranches = ['巳', '午', '未', '申', '辰', '酉', '卯', '戌', '寅', '丑', '子', '亥'];
  static const times = ['早子时', '丑时', '寅时', '卯时', '辰时', '巳时', '午时', '未时', '申时', '酉时', '戌时', '亥时', '晚子时'];
  static const timeRanges = [
    '00:00~01:00', '01:00~03:00', '03:00~05:00', '05:00~07:00', '07:00~09:00', '09:00~11:00',
    '11:00~13:00', '13:00~15:00', '15:00~17:00', '17:00~19:00', '19:00~21:00', '21:00~23:00', '23:00~00:00',
  ];
  static const _tiger = {'甲': '丙', '己': '丙', '乙': '戊', '庚': '戊', '丙': '庚', '辛': '庚', '丁': '壬', '壬': '壬', '戊': '甲', '癸': '甲'};
  static const _soulStar = {'子': '贪狼', '丑': '巨门', '寅': '禄存', '卯': '文曲', '辰': '廉贞', '巳': '武曲', '午': '破军', '未': '武曲', '申': '廉贞', '酉': '文曲', '戌': '禄存', '亥': '巨门'};
  static const _bodyStar = {'子': '火星', '丑': '天相', '寅': '天梁', '卯': '天同', '辰': '文昌', '巳': '天机', '午': '火星', '未': '天相', '申': '天梁', '酉': '天同', '戌': '文昌', '亥': '天机'};
  static const _zodiac = {'子': '鼠', '丑': '牛', '寅': '虎', '卯': '兔', '辰': '龙', '巳': '蛇', '午': '马', '未': '羊', '申': '猴', '酉': '鸡', '戌': '狗', '亥': '猪'};
  static const _brightnessLabel = {'miao': '庙', 'wang': '旺', 'de': '得', 'li': '利', 'ping': '平', 'bu': '不', 'xian': '陷', '': ''};
  static const _brightness = {
    '紫微': ['wang', 'wang', 'de', 'wang', 'miao', 'miao', 'wang', 'wang', 'de', 'wang', 'ping', 'miao'],
    '天机': ['de', 'wang', 'li', 'ping', 'miao', 'xian', 'de', 'wang', 'li', 'ping', 'miao', 'xian'],
    '太阳': ['wang', 'miao', 'wang', 'wang', 'wang', 'de', 'de', 'ping', 'bu', 'xian', 'xian', 'bu'],
    '武曲': ['de', 'li', 'miao', 'ping', 'wang', 'miao', 'de', 'li', 'miao', 'ping', 'wang', 'miao'],
    '天同': ['li', 'ping', 'ping', 'miao', 'xian', 'bu', 'wang', 'ping', 'ping', 'miao', 'wang', 'bu'],
    '廉贞': ['miao', 'ping', 'li', 'xian', 'ping', 'li', 'miao', 'ping', 'li', 'xian', 'ping', 'li'],
    '天府': ['miao', 'de', 'miao', 'de', 'wang', 'miao', 'de', 'wang', 'miao', 'de', 'miao', 'miao'],
    '太阴': ['wang', 'xian', 'xian', 'xian', 'bu', 'bu', 'li', 'wang', 'wang', 'miao', 'miao', 'miao'],
    '贪狼': ['ping', 'li', 'miao', 'xian', 'wang', 'miao', 'ping', 'li', 'miao', 'xian', 'wang', 'miao'],
    '巨门': ['miao', 'miao', 'xian', 'wang', 'wang', 'bu', 'miao', 'miao', 'xian', 'wang', 'wang', 'bu'],
    '天相': ['miao', 'xian', 'de', 'de', 'miao', 'de', 'miao', 'xian', 'de', 'de', 'miao', 'miao'],
    '天梁': ['miao', 'miao', 'miao', 'xian', 'miao', 'wang', 'xian', 'de', 'miao', 'xian', 'miao', 'wang'],
    '七杀': ['miao', 'wang', 'miao', 'ping', 'wang', 'miao', 'miao', 'wang', 'miao', 'ping', 'wang', 'miao'],
    '破军': ['de', 'xian', 'wang', 'ping', 'miao', 'wang', 'de', 'xian', 'wang', 'ping', 'miao', 'wang'],
    '文昌': ['xian', 'li', 'de', 'miao', 'xian', 'li', 'de', 'miao', 'xian', 'li', 'de', 'miao'],
    '文曲': ['ping', 'wang', 'de', 'miao', 'xian', 'wang', 'de', 'miao', 'xian', 'wang', 'de', 'miao'],
    '火星': ['miao', 'li', 'xian', 'de', 'miao', 'li', 'xian', 'de', 'miao', 'li', 'xian', 'de'],
    '铃星': ['miao', 'li', 'xian', 'de', 'miao', 'li', 'xian', 'de', 'miao', 'li', 'xian', 'de'],
    '擎羊': ['', 'xian', 'miao', '', 'xian', 'miao', '', 'xian', 'miao', '', 'xian', 'miao'],
    '陀罗': ['xian', '', 'miao', 'xian', '', 'miao', 'xian', '', 'miao', 'xian', '', 'miao'],
  };
  static const _mutagen = {
    '甲': ['廉贞', '破军', '武曲', '太阳'],
    '乙': ['天机', '天梁', '紫微', '太阴'],
    '丙': ['天同', '天机', '文昌', '廉贞'],
    '丁': ['太阴', '天同', '天机', '巨门'],
    '戊': ['贪狼', '太阴', '右弼', '天机'],
    '己': ['武曲', '贪狼', '天梁', '文曲'],
    '庚': ['太阳', '武曲', '太阴', '天同'],
    '辛': ['巨门', '太阳', '文曲', '文昌'],
    '壬': ['天梁', '紫微', '左辅', '武曲'],
    '癸': ['破军', '巨门', '太阴', '贪狼'],
  };
  static const _mutagenLabel = ['禄', '权', '科', '忌'];

  static int fix(int index, [int max = 12]) => ((index % max) + max) % max;

  static int palaceOf(String branch) => fix(zhi.indexOf(branch) - 2);

  static int timeIndexOf(int hour) {
    if (hour == 23) return 12;
    if (hour == 0) return 0;
    return ((hour + 1) / 2).floor();
  }

  static SurroundedPalaces surrounded(int palaceIndex) {
    String branch(int index) => zhi[fix(index + 2)];
    return SurroundedPalaces(
      self: branch(palaceIndex),
      wealth: branch(palaceIndex + 4),
      career: branch(palaceIndex + 8),
      opposite: branch(palaceIndex + 6),
    );
  }

  static String _bright(String name, int index) => _brightnessLabel[_brightness[name]?[fix(index)] ?? ''] ?? '';

  static String _mutate(String name, String yearGan) {
    final index = _mutagen[yearGan]!.indexOf(name);
    return index < 0 ? '' : _mutagenLabel[index];
  }

  static ZiweiStar _star(String name, int index, String yearGan, {bool withMutagen = true}) {
    return ZiweiStar(name: name, brightness: _bright(name, index), mutagen: withMutagen ? _mutate(name, yearGan) : '');
  }

  static String _fiveElements(String stem, String branch) {
    final stemNumber = gan.indexOf(stem) ~/ 2 + 1;
    final branchNumber = fix(zhi.indexOf(branch), 6) ~/ 2 + 1;
    var index = stemNumber + branchNumber;
    while (index > 5) {
      index -= 5;
    }
    return const ['木三局', '金四局', '水二局', '火六局', '土五局'][index - 1];
  }

  static int _bureau(String name) => const {'水二局': 2, '木三局': 3, '金四局': 4, '土五局': 5, '火六局': 6}[name]!;

  static String _sign(DateTime date) {
    final md = date.month * 100 + date.day;
    const edges = [120, 219, 321, 420, 521, 622, 723, 823, 923, 1024, 1123, 1222];
    const names = ['摩羯座', '水瓶座', '双鱼座', '白羊座', '金牛座', '双子座', '巨蟹座', '狮子座', '处女座', '天秤座', '天蝎座', '射手座', '摩羯座'];
    for (var i = 0; i < edges.length; i++) {
      if (md < edges[i]) return names[i];
    }
    return names.last;
  }

  static ZiweiChart analyze(DateTime input, {String gender = '男'}) {
    final genderName = gender == '女' ? '女' : '男';
    final rawTimeIndex = timeIndexOf(input.hour);
    final shifted = rawTimeIndex == 12;
    final date = shifted ? input.add(const Duration(days: 1)) : input;
    final timeIndex = shifted ? 0 : rawTimeIndex;
    final lunar = CalendarApi.solarToLunar(date);
    final yearGan = gan[fix(lunar.lunarYear - 4, 10)];
    final yearZhi = zhi[fix(lunar.lunarYear - 4, 12)];
    final needAdd = lunar.isLeapMonth && lunar.lunarDay > 15;
    final monthIndex = fix(lunar.lunarMonth + 1 - 2 + (needAdd ? 1 : 0));
    final soulIndex = fix(monthIndex - timeIndex);
    final bodyIndex = fix(monthIndex + timeIndex);
    final yinStem = _tiger[yearGan]!;
    final soulStem = gan[fix(gan.indexOf(yinStem) + soulIndex, 10)];
    final soulBranch = zhi[fix(soulIndex + 2)];
    final bodyBranch = zhi[fix(bodyIndex + 2)];
    final five = _fiveElements(soulStem, soulBranch);
    final bureau = _bureau(five);
    final stars = List.generate(12, (_) => <String, List<ZiweiStar>>{'major': [], 'minor': [], 'adj': []});

    var offset = 0;
    int quotient;
    int remainder;
    do {
      final divisor = lunar.lunarDay + offset;
      quotient = divisor ~/ bureau;
      remainder = divisor % bureau;
      offset++;
    } while (remainder != 0);
    offset--;
    quotient %= 12;
    var ziweiIndex = quotient - 1;
    if (offset.isEven) {
      ziweiIndex += offset;
    } else {
      ziweiIndex -= offset;
    }
    ziweiIndex = fix(ziweiIndex);
    final tianfuIndex = fix(12 - ziweiIndex);
    const ziweiGroup = ['紫微', '天机', '', '太阳', '武曲', '天同', '', '', '廉贞'];
    const tianfuGroup = ['天府', '太阴', '贪狼', '巨门', '天相', '天梁', '七杀', '', '', '', '破军'];
    for (var i = 0; i < ziweiGroup.length; i++) {
      if (ziweiGroup[i].isEmpty) continue;
      final index = fix(ziweiIndex - i);
      stars[index]['major']!.add(_star(ziweiGroup[i], index, yearGan));
    }
    for (var i = 0; i < tianfuGroup.length; i++) {
      if (tianfuGroup[i].isEmpty) continue;
      final index = fix(tianfuIndex + i);
      stars[index]['major']!.add(_star(tianfuGroup[i], index, yearGan));
    }

    void putMinor(int index, String name, {bool mutate = true}) {
      stars[fix(index)]['minor']!.add(_star(name, fix(index), yearGan, withMutagen: mutate));
    }

    final lunarMonth = monthIndex + 1;
    putMinor(palaceOf('辰') + (lunarMonth - 1), '左辅');
    putMinor(palaceOf('戌') - (lunarMonth - 1), '右弼');
    putMinor(palaceOf('戌') - timeIndex, '文昌');
    putMinor(palaceOf('辰') + timeIndex, '文曲');
    final kuiYue = {
      '甲': ['丑', '未'], '戊': ['丑', '未'], '庚': ['丑', '未'],
      '乙': ['子', '申'], '己': ['子', '申'],
      '辛': ['午', '寅'],
      '丙': ['亥', '酉'], '丁': ['亥', '酉'],
      '壬': ['卯', '巳'], '癸': ['卯', '巳'],
    }[yearGan]!;
    putMinor(palaceOf(kuiYue[0]), '天魁', mutate: false);
    putMinor(palaceOf(kuiYue[1]), '天钺', mutate: false);
    final luBranch = {'甲': '寅', '乙': '卯', '丙': '巳', '戊': '巳', '丁': '午', '己': '午', '庚': '申', '辛': '酉', '壬': '亥', '癸': '子'}[yearGan]!;
    final luIndex = palaceOf(luBranch);
    putMinor(luIndex, '禄存', mutate: false);
    putMinor(luIndex + 1, '擎羊', mutate: false);
    putMinor(luIndex - 1, '陀罗', mutate: false);
    final maBranch = {
      '寅': '申', '午': '申', '戌': '申',
      '申': '寅', '子': '寅', '辰': '寅',
      '巳': '亥', '酉': '亥', '丑': '亥',
      '亥': '巳', '卯': '巳', '未': '巳',
    }[yearZhi]!;
    putMinor(palaceOf(maBranch), '天马', mutate: false);
    putMinor(palaceOf('亥') - timeIndex, '地空', mutate: false);
    putMinor(palaceOf('亥') + timeIndex, '地劫', mutate: false);
    final huoLing = {
      '寅': ['丑', '卯'], '午': ['丑', '卯'], '戌': ['丑', '卯'],
      '申': ['寅', '戌'], '子': ['寅', '戌'], '辰': ['寅', '戌'],
      '巳': ['卯', '戌'], '酉': ['卯', '戌'], '丑': ['卯', '戌'],
      '亥': ['酉', '戌'], '卯': ['酉', '戌'], '未': ['酉', '戌'],
    }[yearZhi]!;
    putMinor(palaceOf(huoLing[0]) + timeIndex, '火星', mutate: false);
    putMinor(palaceOf(huoLing[1]) + timeIndex, '铃星', mutate: false);

    void putAdj(int index, String name) => stars[fix(index)]['adj']!.add(ZiweiStar(name: name));
    final dayIndex = lunar.lunarDay - 1;
    final zuo = fix(palaceOf('辰') + lunarMonth - 1);
    final you = fix(palaceOf('戌') - (lunarMonth - 1));
    final chang = fix(palaceOf('戌') - timeIndex);
    final qu = fix(palaceOf('辰') + timeIndex);
    putAdj(zuo + dayIndex, '三台');
    putAdj(you - dayIndex, '八座');
    putAdj((chang + dayIndex) - 1, '恩光');
    putAdj((qu + dayIndex) - 1, '天贵');
    putAdj(palaceOf('午') + timeIndex, '台辅');
    putAdj(palaceOf('寅') + timeIndex, '封诰');
    final yearBranchIndex = zhi.indexOf(yearZhi);
    final hong = fix(palaceOf('卯') - yearBranchIndex);
    putAdj(hong, '红鸾');
    putAdj(hong + 6, '天喜');
    const hua = {'寅': '戌', '午': '戌', '戌': '戌', '申': '辰', '子': '辰', '辰': '辰', '巳': '丑', '酉': '丑', '丑': '丑', '亥': '未', '卯': '未', '未': '未'};
    const xian = {'寅': '卯', '午': '卯', '戌': '卯', '申': '酉', '子': '酉', '辰': '酉', '巳': '午', '酉': '午', '丑': '午', '亥': '子', '卯': '子', '未': '子'};
    putAdj(palaceOf(hua[yearZhi]!), '华盖');
    putAdj(palaceOf(xian[yearZhi]!), '咸池');
    const gu = {'寅': '巳', '卯': '巳', '辰': '巳', '巳': '申', '午': '申', '未': '申', '申': '亥', '酉': '亥', '戌': '亥', '亥': '寅', '子': '寅', '丑': '寅'};
    const gua = {'寅': '丑', '卯': '丑', '辰': '丑', '巳': '辰', '午': '辰', '未': '辰', '申': '未', '酉': '未', '戌': '未', '亥': '戌', '子': '戌', '丑': '戌'};
    putAdj(palaceOf(gu[yearZhi]!), '孤辰');
    putAdj(palaceOf(gua[yearZhi]!), '寡宿');
    putAdj(soulIndex + yearBranchIndex, '天才');
    putAdj(bodyIndex + yearBranchIndex, '天寿');
    const chu = ['巳', '午', '子', '巳', '午', '申', '寅', '午', '酉', '亥'];
    putAdj(palaceOf(chu[gan.indexOf(yearGan)]), '天厨');
    const sui = ['巳', '丑', '酉'];
    putAdj(palaceOf(sui[yearBranchIndex % 3]), '破碎');
    const fei = ['申', '酉', '戌', '巳', '午', '未', '寅', '卯', '辰', '亥', '子', '丑'];
    putAdj(palaceOf(fei[yearBranchIndex]), '蜚廉');
    putAdj(palaceOf('辰') + yearBranchIndex, '龙池');
    putAdj(palaceOf('戌') - yearBranchIndex, '凤阁');
    putAdj(palaceOf('午') - yearBranchIndex, '天哭');
    putAdj(palaceOf('午') + yearBranchIndex, '天虚');
    const guan = ['未', '辰', '巳', '寅', '卯', '酉', '亥', '酉', '戌', '午'];
    const fu = ['酉', '申', '子', '亥', '卯', '寅', '午', '巳', '午', '巳'];
    putAdj(palaceOf(guan[gan.indexOf(yearGan)]), '天官');
    putAdj(palaceOf(fu[gan.indexOf(yearGan)]), '天福');
    putAdj(palaceOf('酉') + yearBranchIndex, '天德');
    putAdj(palaceOf('巳') + yearBranchIndex, '月德');
    putAdj(palaceOf(yearZhi) + 1, '天空');
    final jie = ['申', '午', '辰', '寅', '子'][gan.indexOf(yearGan) % 5];
    final kong = ['酉', '未', '巳', '卯', '丑'][gan.indexOf(yearGan) % 5];
    putAdj(palaceOf(jie), '截路');
    putAdj(palaceOf(kong), '空亡');
    var xun = fix(palaceOf(yearZhi) + gan.indexOf('癸') - gan.indexOf(yearGan) + 1);
    if (yearBranchIndex.isEven != xun.isEven) xun = fix(xun + 1);
    putAdj(xun, '旬空');
    const nianjie = ['戌', '酉', '申', '未', '午', '巳', '辰', '卯', '寅', '丑', '子', '亥'];
    putAdj(palaceOf(nianjie[yearBranchIndex]), '年解');
    const yuejie = ['申', '戌', '子', '寅', '辰', '午'];
    putAdj(palaceOf(yuejie[monthIndex ~/ 2]), '解神');
    putAdj(palaceOf('丑') + monthIndex, '天姚');
    putAdj(palaceOf('酉') + monthIndex, '天刑');
    const yinsha = ['寅', '子', '戌', '申', '午', '辰'];
    putAdj(palaceOf(yinsha[monthIndex % 6]), '阴煞');
    const tianyue = ['戌', '巳', '辰', '寅', '未', '卯', '亥', '未', '寅', '午', '戌', '寅'];
    putAdj(palaceOf(tianyue[monthIndex]), '天月');
    const tianwu = ['巳', '申', '寅', '亥'];
    putAdj(palaceOf(tianwu[monthIndex % 4]), '天巫');
    putAdj(fix(palaceNames.indexOf('仆役') + soulIndex), '天伤');
    putAdj(fix(palaceNames.indexOf('疾厄') + soulIndex), '天使');

    final maleYang = genderName == '男';
    final yearYang = yearBranchIndex.isEven;
    final forward = maleYang == yearYang;
    final changshengStart = {'水二局': palaceOf('申'), '木三局': palaceOf('亥'), '金四局': palaceOf('巳'), '土五局': palaceOf('申'), '火六局': palaceOf('寅')}[five]!;
    const changshengNames = ['长生', '沐浴', '冠带', '临官', '帝旺', '衰', '病', '死', '墓', '绝', '胎', '养'];
    final changsheng = List<String>.filled(12, '');
    for (var i = 0; i < 12; i++) {
      changsheng[fix(forward ? changshengStart + i : changshengStart - i)] = changshengNames[i];
    }
    const boshiNames = ['博士', '力士', '青龙', '小耗', '将军', '奏书', '飞廉', '喜神', '病符', '大耗', '伏兵', '官府'];
    final boshi = List<String>.filled(12, '');
    for (var i = 0; i < 12; i++) {
      boshi[fix(forward ? luIndex + i : luIndex - i)] = boshiNames[i];
    }

    final decadals = List<ZiweiDecadal?>.filled(12, null);
    for (var i = 0; i < 12; i++) {
      final idx = fix(forward ? soulIndex + i : soulIndex - i);
      final start = bureau + 10 * i;
      decadals[idx] = ZiweiDecadal(
        range: [start, start + 9],
        heavenlyStem: gan[fix(gan.indexOf(yinStem) + idx, 10)],
        earthlyBranch: zhi[fix(2 + idx)],
      );
    }

    final palaces = <ZiweiPalace>[];
    for (var i = 0; i < 12; i++) {
      final stem = gan[fix(gan.indexOf(yinStem) + i, 10)];
      final branch = zhi[fix(2 + i)];
      palaces.add(ZiweiPalace(
        index: i,
        name: palaceNames[fix(i - soulIndex)],
        heavenlyStem: stem,
        earthlyBranch: branch,
        isBodyPalace: bodyIndex == i,
        isOriginalPalace: branch != '子' && branch != '丑' && stem == yearGan,
        majorStars: stars[i]['major']!,
        minorStars: stars[i]['minor']!,
        adjectiveStars: stars[i]['adj']!,
        changsheng12: changsheng[i],
        boshi12: boshi[i],
        decadal: decadals[i]!,
      ));
    }
    final soulPalace = palaces.firstWhere((p) => p.name == '命宫');
    final pad = (int n) => n.toString().padLeft(2, '0');
    final chart = ZiweiChart(
      solarText: '${input.year}-${pad(input.month)}-${pad(input.day)} ${pad(input.hour)}:${pad(input.minute)}',
      lunarText: lunar.text,
      baziText: '$yearGan$yearZhi',
      time: times[rawTimeIndex],
      timeRange: timeRanges[rawTimeIndex],
      gender: genderName,
      fiveElementsClass: five,
      soul: _soulStar[soulBranch]!,
      body: _bodyStar[yearZhi]!,
      zodiac: _zodiac[yearZhi]!,
      sign: _sign(input),
      earthlyBranchOfSoulPalace: soulBranch,
      earthlyBranchOfBodyPalace: bodyBranch,
      palaces: palaces,
      geju: GejuApi.infer(palaces: palaces, soulPalace: soulPalace),
    );
    return chart;
  }
}
