import 'jiedu_table.dart';
import 'rules.dart';

/// 神煞查询接口。查法表在 [rules.dart]，解读在 [jiedu_table.dart]。
class ShenShaItem {
  const ShenShaItem({required this.name, required this.type, required this.typeLabel, required this.interpretation});

  final String name;
  final String type;
  final String typeLabel;
  final String interpretation;
}

class ShenShaPillar {
  const ShenShaPillar({required this.name, required this.ganZhi, required this.items});

  final String name;
  final String ganZhi;
  final List<ShenShaItem> items;
}

class ShenShaResult {
  const ShenShaResult({required this.pillars});

  final List<ShenShaPillar> pillars;
}

class ShenShaApi {
  const ShenShaApi._();

  static const types = {
    '天乙': 'ji', '太极': 'ji', '天德': 'ji', '月德': 'ji', '德秀': 'ji',
    '天德合': 'ji', '月德合': 'ji', '福星': 'ji', '文昌': 'ji', '学堂': 'ji',
    '词馆': 'ji', '国印': 'ji', '将星': 'ji', '金舆': 'ji', '天医': 'ji',
    '禄神': 'ji', '天赦': 'ji', '红鸾': 'ji', '天喜': 'ji', '天厨': 'ji',
    '驿马': 'zhong', '华盖': 'zhong', '魁罡': 'zhong', '金神': 'zhong',
    '空亡': 'zhong', '童子': 'zhong', '十灵': 'zhong', '红艳': 'zhong',
    '流霞': 'zhong', '桃花': 'zhong',
    '五鬼': 'xiong', '天罗': 'xiong', '地网': 'xiong', '羊刃': 'xiong',
    '飞刃': 'xiong', '血刃': 'xiong', '八专': 'xiong', '九丑': 'xiong',
    '劫煞': 'xiong', '灾煞': 'xiong', '元辰': 'xiong', '孤辰': 'xiong',
    '寡宿': 'xiong', '亡神': 'xiong', '十恶大败': 'xiong', '孤鸾': 'xiong',
    '阴差阳错': 'xiong', '四废': 'xiong', '丧门': 'xiong', '吊客': 'xiong',
    '披麻': 'xiong',
  };

  static const _labels = {'ji': '吉', 'zhong': '中性', 'xiong': '凶'};

  static ShenShaItem _item(String name) {
    final type = types[name] ?? 'zhong';
    return ShenShaItem(
      name: name,
      type: type,
      typeLabel: _labels[type] ?? '中性',
      interpretation: shenShaJieDu[name] ?? '',
    );
  }

  static ShenShaResult query(List<String> pillars, List<String> chars, {required bool isMale, required String yearNaYin}) {
    const names = ['年柱', '月柱', '日柱', '时柱'];
    return ShenShaResult(
      pillars: [
        for (var i = 0; i < 4; i++)
          ShenShaPillar(
            name: names[i],
            ganZhi: pillars[i],
            items: [
              for (final name in queryShenSha(pillars[i], chars, isMale, i + 1, yearNaYin)) _item(name),
            ],
          ),
      ],
    );
  }
}
