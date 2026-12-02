/// 公历与农历换算。数据与换算规则集中在本目录，界面只调用 [CalendarApi]。
library;

const lunarInfo = <int>[
  0x04bd8, 0x04ae0, 0x0a570, 0x054d5, 0x0d260, 0x0d950, 0x16554, 0x056a0, 0x09ad0, 0x055d2,
  0x04ae0, 0x0a5b6, 0x0a4d0, 0x0d250, 0x1d255, 0x0b540, 0x0d6a0, 0x0ada2, 0x095b0, 0x14977,
  0x04970, 0x0a4b0, 0x0b4b5, 0x06a50, 0x06d40, 0x1ab54, 0x02b60, 0x09570, 0x052f2, 0x04970,
  0x06566, 0x0d4a0, 0x0ea50, 0x06e95, 0x05ad0, 0x02b60, 0x186e3, 0x092e0, 0x1c8d7, 0x0c950,
  0x0d4a0, 0x1d8a6, 0x0b550, 0x056a0, 0x1a5b4, 0x025d0, 0x092d0, 0x0d2b2, 0x0a950, 0x0b557,
  0x06ca0, 0x0b550, 0x15355, 0x04da0, 0x0a5b0, 0x14573, 0x052b0, 0x0a9a8, 0x0e950, 0x06aa0,
  0x0aea6, 0x0ab50, 0x04b60, 0x0aae4, 0x0a570, 0x05260, 0x0f263, 0x0d950, 0x05b57, 0x056a0,
  0x096d0, 0x04dd5, 0x04ad0, 0x0a4d0, 0x0d4d4, 0x0d250, 0x0d558, 0x0b540, 0x0b6a0, 0x195a6,
  0x095b0, 0x049b0, 0x0a974, 0x0a4b0, 0x0b27a, 0x06a50, 0x06d40, 0x0af46, 0x0ab60, 0x09570,
  0x04af5, 0x04970, 0x064b0, 0x074a3, 0x0ea50, 0x06b58, 0x05ac0, 0x0ab60, 0x096d5, 0x092e0,
  0x0c960, 0x0d954, 0x0d4a0, 0x0da50, 0x07552, 0x056a0, 0x0abb7, 0x025d0, 0x092d0, 0x0cab5,
  0x0a950, 0x0b4a0, 0x0baa4, 0x0ad50, 0x055d9, 0x04ba0, 0x0a5b0, 0x15176, 0x052b0, 0x0a930,
  0x07954, 0x06aa0, 0x0ad50, 0x05b52, 0x04b60, 0x0a6e6, 0x0a4e0, 0x0d260, 0x0ea65, 0x0d530,
  0x05aa0, 0x076a3, 0x096d0, 0x04afb, 0x04ad0, 0x0a4d0, 0x1d0b6, 0x0d250, 0x0d520, 0x0dd45,
  0x0b5a0, 0x056d0, 0x055b2, 0x049b0, 0x0a577, 0x0a4b0, 0x0aa50, 0x1b255, 0x06d20, 0x0ada0,
  0x14b63, 0x09370, 0x049f8, 0x04970, 0x064b0, 0x168a6, 0x0ea50, 0x06b20, 0x1a6c4, 0x0aae0,
  0x0a2e0, 0x0d2e3, 0x0c960, 0x0d557, 0x0d4a0, 0x0da50, 0x05d55, 0x056a0, 0x0a6d0, 0x055d4,
  0x052d0, 0x0a9b8, 0x0a950, 0x0b4a0, 0x0b6a6, 0x0ad50, 0x055a0, 0x0aba4, 0x0a5b0, 0x052b0,
  0x0b273, 0x06930, 0x07337, 0x06aa0, 0x0ad50, 0x14b55, 0x04b60, 0x0a570, 0x054e4, 0x0d160,
  0x0e968, 0x0d520, 0x0daa0, 0x16aa6, 0x056d0, 0x04ae0, 0x0a9d4, 0x0a2d0, 0x0d150, 0x0f252,
  0x0d520,
];

const lunarMonthNames = ['正月', '二月', '三月', '四月', '五月', '六月', '七月', '八月', '九月', '十月', '冬月', '腊月'];

const lunarDayNames = [
  '初一', '初二', '初三', '初四', '初五', '初六', '初七', '初八', '初九', '初十',
  '十一', '十二', '十三', '十四', '十五', '十六', '十七', '十八', '十九', '二十',
  '廿一', '廿二', '廿三', '廿四', '廿五', '廿六', '廿七', '廿八', '廿九', '三十',
];

class LunarDate {
  const LunarDate({
    required this.lunarYear,
    required this.lunarMonth,
    required this.lunarDay,
    required this.isLeapMonth,
    required this.monthName,
    required this.dayName,
    required this.text,
  });

  final int lunarYear;
  final int lunarMonth;
  final int lunarDay;
  final bool isLeapMonth;
  final String monthName;
  final String dayName;
  final String text;
}

class CalendarApi {
  const CalendarApi._();

  static int leapMonth(int year) => lunarInfo[year - 1900] & 0xf;

  static int leapDays(int year) {
    if (leapMonth(year) == 0) return 0;
    return (lunarInfo[year - 1900] & 0x10000) != 0 ? 30 : 29;
  }

  static int monthDays(int year, int month) => (lunarInfo[year - 1900] & (0x10000 >> month)) != 0 ? 30 : 29;

  static int yearDays(int year) {
    var sum = 348;
    final info = lunarInfo[year - 1900];
    for (var i = 0x8000; i > 0x8; i >>= 1) {
      sum += (info & i) != 0 ? 1 : 0;
    }
    return sum + leapDays(year);
  }

  static LunarDate solarToLunar(DateTime date) {
    final y = date.year;
    if (y < 1900 || y > 2100) {
      throw ArgumentError('农历转换仅支持 1900-2100 年');
    }
    var offset = _utcDay(y, date.month, date.day) - _utcDay(1900, 1, 31);
    var lunarYear = 1900;
    while (lunarYear <= 2100) {
      final days = yearDays(lunarYear);
      if (offset < days) break;
      offset -= days;
      lunarYear++;
    }
    final leap = leapMonth(lunarYear);
    var isLeap = false;
    var lunarMonth = 1;
    for (var m = 1; m <= 12; m++) {
      var days = monthDays(lunarYear, m);
      if (leap > 0 && m == leap + 1 && !isLeap) {
        m--;
        isLeap = true;
        days = leapDays(lunarYear);
      }
      if (offset < days) break;
      offset -= days;
      if (isLeap && m == leap + 1) {
        isLeap = false;
      } else {
        lunarMonth++;
      }
    }
    final lunarDay = offset + 1;
    final monthName = (isLeap ? '闰' : '') + lunarMonthNames[lunarMonth - 1];
    final dayName = lunarDayNames[lunarDay - 1];
    return LunarDate(
      lunarYear: lunarYear,
      lunarMonth: lunarMonth,
      lunarDay: lunarDay,
      isLeapMonth: isLeap,
      monthName: monthName,
      dayName: dayName,
      text: '$lunarYear年$monthName$dayName',
    );
  }

  static int _utcDay(int year, int month, int day) => DateTime.utc(year, month, day).millisecondsSinceEpoch ~/ 86400000;
}
