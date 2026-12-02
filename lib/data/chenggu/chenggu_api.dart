import '../bazi/bazi_api.dart';
import '../calendar/calendar_api.dart';
import 'poems.dart';
import 'weights.dart';

/// 袁天罡称骨。骨重表和歌诀分文件存放，界面只读 [ChengGuApi]。
class ChengGuFortune {
  const ChengGuFortune({required this.geJue, required this.explanation});

  final String geJue;
  final String explanation;
}

class ChengGuResult {
  const ChengGuResult({
    required this.totalQian,
    required this.totalWeight,
    required this.totalWeightText,
    required this.male,
    required this.female,
  });

  final int totalQian;
  final String totalWeight;
  final String totalWeightText;
  final ChengGuFortune male;
  final ChengGuFortune female;
}

class ChengGuApi {
  const ChengGuApi._();

  static const _digit = ['零', '一', '二', '三', '四', '五', '六', '七', '八', '九'];

  static String weightKey(int qian) {
    final liang = qian ~/ 10;
    final rest = qian % 10;
    if (rest == 0) return '${_digit[liang]}两';
    return '${_digit[liang]}两${_digit[rest]}钱';
  }

  static ChengGuFortune _fortune(Map<String, String> poems, Map<String, String> details, Map<String, String> fallbackPoems, Map<String, String> fallbackDetails, String key) {
    return ChengGuFortune(
      geJue: poems[key] ?? fallbackPoems[key] ?? '（此骨重暂无对应歌诀）',
      explanation: details[key] ?? fallbackDetails[key] ?? '',
    );
  }

  static ChengGuResult weigh({required String year, required String hourZhi, required LunarDate lunar}) {
    final total = chengguYearQian[BaziApi.ganZhiIndex(year)] +
        chengguMonthQian[lunar.lunarMonth - 1] +
        chengguDayQian[lunar.lunarDay - 1] +
        chengguHourQian[BaziApi.diZhi.indexOf(hourZhi)];
    final key = weightKey(total);
    return ChengGuResult(
      totalQian: total,
      totalWeight: key,
      totalWeightText: '${(total / 10).toStringAsFixed(1)}两',
      male: _fortune(chengguManPoems, chengguManDetails, chengguManPoems, chengguManDetails, key),
      female: _fortune(chengguWomanPoems, chengguWomanDetails, chengguManPoems, chengguManDetails, key),
    );
  }
}
