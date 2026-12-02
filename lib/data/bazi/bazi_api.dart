import '../calendar/calendar_api.dart';
import '../chenggu/chenggu_api.dart';
import '../shensha/shensha_api.dart';

/// 八字、五行、纳音、藏干。界面通过 [BaziApi.analyze] 一次取齐。
class Pillar {
  const Pillar({required this.name, required this.ganZhi});

  final String name;
  final String ganZhi;

  String get gan => ganZhi[0];
  String get zhi => ganZhi[1];
}

class WuXingPillar {
  const WuXingPillar({
    required this.name,
    required this.ganZhi,
    required this.gan,
    required this.zhi,
    required this.ganWuXing,
    required this.zhiWuXing,
  });

  final String name;
  final String ganZhi;
  final String gan;
  final String zhi;
  final String ganWuXing;
  final String zhiWuXing;
}

class CangGanItem {
  const CangGanItem({required this.gan, required this.wuXing, required this.shiShen});

  final String gan;
  final String wuXing;
  final String shiShen;
}

class CangGanPillar {
  const CangGanPillar({required this.name, required this.zhi, required this.ganZhi, required this.cangGan});

  final String name;
  final String zhi;
  final String ganZhi;
  final List<CangGanItem> cangGan;
}

class NaYinItem {
  const NaYinItem({required this.name, required this.ganZhi, required this.naYin});

  final String name;
  final String ganZhi;
  final String naYin;
}

class BaziChart {
  const BaziChart({
    required this.solarText,
    required this.lunar,
    required this.year,
    required this.month,
    required this.day,
    required this.hour,
    required this.wuXing,
    required this.naYin,
    required this.cangGan,
    required this.shenSha,
    required this.shenShaJieDu,
    required this.chengGu,
  });

  final String solarText;
  final LunarDate lunar;
  final String year;
  final String month;
  final String day;
  final String hour;
  final List<WuXingPillar> wuXing;
  final List<NaYinItem> naYin;
  final List<CangGanPillar> cangGan;
  final ShenShaResult shenSha;
  final List<ShenShaItem> shenShaJieDu;
  final ChengGuResult chengGu;

  String get text => '$year $month $day $hour';
}

class BaziApi {
  const BaziApi._();

  static const tianGan = ['甲', '乙', '丙', '丁', '戊', '己', '庚', '辛', '壬', '癸'];
  static const diZhi = ['子', '丑', '寅', '卯', '辰', '巳', '午', '未', '申', '酉', '戌', '亥'];

  static const ganWuXing = {
    '甲': '木', '乙': '木', '丙': '火', '丁': '火', '戊': '土',
    '己': '土', '庚': '金', '辛': '金', '壬': '水', '癸': '水',
  };
  static const zhiWuXing = {
    '子': '水', '丑': '土', '寅': '木', '卯': '木', '辰': '土', '巳': '火',
    '午': '火', '未': '土', '申': '金', '酉': '金', '戌': '土', '亥': '水',
  };
  static const zhiCangGan = {
    '子': ['癸'],
    '丑': ['己', '癸', '辛'],
    '寅': ['甲', '丙', '戊'],
    '卯': ['乙'],
    '辰': ['戊', '乙', '癸'],
    '巳': ['丙', '庚', '戊'],
    '午': ['丁', '己'],
    '未': ['己', '丁', '乙'],
    '申': ['庚', '壬', '戊'],
    '酉': ['辛'],
    '戌': ['戊', '辛', '丁'],
    '亥': ['壬', '甲'],
  };
  static const naYinTable = [
    '海中金', '海中金', '炉中火', '炉中火', '大林木', '大林木',
    '路旁土', '路旁土', '剑锋金', '剑锋金', '山头火', '山头火',
    '涧下水', '涧下水', '城头土', '城头土', '白蜡金', '白蜡金',
    '杨柳木', '杨柳木', '泉中水', '泉中水', '屋上土', '屋上土',
    '霹雳火', '霹雳火', '松柏木', '松柏木', '长流水', '长流水',
    '沙中金', '沙中金', '山下火', '山下火', '平地木', '平地木',
    '壁上土', '壁上土', '金箔金', '金箔金', '覆灯火', '覆灯火',
    '天河水', '天河水', '大驿土', '大驿土', '钗钏金', '钗钏金',
    '桑柘木', '桑柘木', '大溪水', '大溪水', '沙中土', '沙中土',
    '天上火', '天上火', '石榴木', '石榴木', '大海水', '大海水',
  ];

  static const _sheng = {'木': '火', '火': '土', '土': '金', '金': '水', '水': '木'};
  static const _ke = {'木': '土', '土': '水', '水': '火', '火': '金', '金': '木'};
  static const _jieQiMonth = [1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 8, 9, 9, 10, 10, 11, 11, 12, 12];
  static const _jieQiOffset = [
    6.11, 20.84, 4.6295, 19.4599, 6.3826, 21.4155,
    5.59, 20.888, 6.318, 21.86, 6.5, 22.2,
    7.928, 23.65, 8.35, 23.95, 8.44, 23.822,
    9.098, 24.218, 8.218, 23.08, 7.9, 22.6,
  ];
  static const _monthJieQi = [2, 4, 6, 8, 10, 12, 14, 16, 18, 20, 22, 0];

  static int mod(int n, int m) => ((n % m) + m) % m;

  static DateTime jieQi(int year, int index) {
    final y = year >= 2000 ? year - 2000 : year - 1900;
    var day = y * 0.2422 + _jieQiOffset[index] - (y / 4).floor();
    if (index == 0) {
      day = y * 0.2422 + 6.11 - ((y - 1) / 4).floor();
    }
    final month = _jieQiMonth[index];
    var d = day.floor();
    var h = ((day - d) * 24).floor();
    var min = (((day - d) * 24 - h) * 60).floor();
    if (min >= 60) {
      h++;
      min -= 60;
    }
    if (h >= 24) {
      d++;
      h -= 24;
    }
    return DateTime(year, month, d, h, min);
  }

  static int ganZhiIndex(String ganZhi) {
    final g = tianGan.indexOf(ganZhi[0]);
    final z = diZhi.indexOf(ganZhi[1]);
    for (var i = 0; i < 60; i++) {
      if (i % 10 == g && i % 12 == z) return i;
    }
    throw ArgumentError('无效干支: $ganZhi');
  }

  static String naYinOf(String ganZhi) => naYinTable[ganZhiIndex(ganZhi)];

  static int baziYear(DateTime date) {
    var year = date.year;
    if (date.isBefore(jieQi(year, 2))) year -= 1;
    return year;
  }

  static String yearPillar(DateTime date) {
    final year = baziYear(date);
    return tianGan[mod(year - 4, 10)] + diZhi[mod(year - 4, 12)];
  }

  static int monthIndex(DateTime date) {
    var index = 11;
    DateTime? latest;
    for (var offset = -1; offset <= 1; offset++) {
      final year = date.year + offset;
      for (var i = 0; i < 12; i++) {
        final jq = jieQi(year, _monthJieQi[i]);
        if (!date.isBefore(jq) && (latest == null || jq.isAfter(latest))) {
          latest = jq;
          index = i;
        }
      }
    }
    return index;
  }

  static String monthPillar(DateTime date) {
    final index = monthIndex(date);
    final zhi = diZhi[mod(index + 2, 12)];
    final yearGan = yearPillar(date)[0];
    const starts = [2, 4, 6, 8, 0];
    final gan = tianGan[mod(starts[mod(tianGan.indexOf(yearGan), 5)] + index, 10)];
    return gan + zhi;
  }

  static String dayPillar(DateTime date) {
    final days = DateTime.utc(date.year, date.month, date.day).difference(DateTime.utc(2000, 1, 1)).inDays;
    return tianGan[mod(4 + days, 10)] + diZhi[mod(6 + days, 12)];
  }

  static String hourPillar(DateTime date) {
    final hour = date.hour;
    final zhiIndex = (hour >= 23 || hour < 1) ? 0 : ((hour + 1) / 2).floor();
    const starts = [0, 2, 4, 6, 8];
    final dayGan = dayPillar(date)[0];
    final gan = tianGan[mod(starts[mod(tianGan.indexOf(dayGan), 5)] + zhiIndex, 10)];
    return gan + diZhi[zhiIndex];
  }

  static String shiShen(String dayGan, String targetGan) {
    final dayWx = ganWuXing[dayGan]!;
    final targetWx = ganWuXing[targetGan]!;
    final same = tianGan.indexOf(dayGan).isEven == tianGan.indexOf(targetGan).isEven;
    if (dayWx == targetWx) return same ? '比肩' : '劫财';
    if (_sheng[dayWx] == targetWx) return same ? '食神' : '伤官';
    if (_ke[dayWx] == targetWx) return same ? '偏财' : '正财';
    if (_ke[targetWx] == dayWx) return same ? '七杀' : '正官';
    if (_sheng[targetWx] == dayWx) return same ? '偏印' : '正印';
    return '';
  }

  static BaziChart analyze(DateTime date, {bool isMale = true}) {
    final lunar = CalendarApi.solarToLunar(date);
    final year = yearPillar(date);
    final month = monthPillar(date);
    final day = dayPillar(date);
    final hour = hourPillar(date);
    final pillars = [year, month, day, hour];
    const names = ['年柱', '月柱', '日柱', '时柱'];
    final wuXing = [
      for (var i = 0; i < 4; i++)
        WuXingPillar(
          name: names[i],
          ganZhi: pillars[i],
          gan: pillars[i][0],
          zhi: pillars[i][1],
          ganWuXing: ganWuXing[pillars[i][0]]!,
          zhiWuXing: zhiWuXing[pillars[i][1]]!,
        ),
    ];
    final naYin = [
      for (var i = 0; i < 4; i++) NaYinItem(name: names[i], ganZhi: pillars[i], naYin: naYinOf(pillars[i])),
    ];
    final cang = [
      for (var i = 0; i < 4; i++)
        CangGanPillar(
          name: names[i],
          zhi: pillars[i][1],
          ganZhi: pillars[i],
          cangGan: [
            for (final gan in zhiCangGan[pillars[i][1]]!)
              CangGanItem(gan: gan, wuXing: ganWuXing[gan]!, shiShen: shiShen(day[0], gan)),
          ],
        ),
    ];
    final chars = [year[0], year[1], month[0], month[1], day[0], day[1], hour[0], hour[1]];
    final shenSha = ShenShaApi.query(pillars, chars, isMale: isMale, yearNaYin: naYin.first.naYin);
    final seen = <String>{};
    final jiedu = <ShenShaItem>[];
    for (final pillar in shenSha.pillars) {
      for (final item in pillar.items) {
        if (seen.add(item.name)) jiedu.add(item);
      }
    }
    final pad = (int n) => n.toString().padLeft(2, '0');
    return BaziChart(
      solarText: '${date.year}-${pad(date.month)}-${pad(date.day)} ${pad(date.hour)}:${pad(date.minute)}:${pad(date.second)}',
      lunar: lunar,
      year: year,
      month: month,
      day: day,
      hour: hour,
      wuXing: wuXing,
      naYin: naYin,
      cangGan: cang,
      shenSha: shenSha,
      shenShaJieDu: jiedu,
      chengGu: ChengGuApi.weigh(year: year, hourZhi: hour[1], lunar: lunar),
    );
  }
}
