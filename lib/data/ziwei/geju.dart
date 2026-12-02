import 'ziwei_api.dart';

/// 紫微格局推断。只读取命盘宫位，不依赖界面。
class GejuPattern {
  const GejuPattern({required this.name, required this.level, required this.summary, required this.basis});

  final String name;
  final String level;
  final String summary;
  final String basis;
}

class GejuResult {
  const GejuResult({required this.patterns});

  final List<GejuPattern> patterns;
}

class GejuApi {
  const GejuApi._();

  static int _fix(int i) => ((i % 12) + 12) % 12;

  static ZiweiPalace? _at(List<ZiweiPalace> palaces, int index) {
    final i = _fix(index);
    for (final palace in palaces) {
      if (palace.index == i) return palace;
    }
    return null;
  }

  static List<ZiweiStar> _stars(ZiweiPalace palace, [bool adj = false]) {
    return [...palace.majorStars, ...palace.minorStars, if (adj) ...palace.adjectiveStars];
  }

  static bool _has(ZiweiPalace palace, String name, [bool adj = false]) => _stars(palace, adj).any((s) => s.name == name);

  static bool _major(ZiweiPalace palace, String name) => palace.majorStars.any((s) => s.name == name);

  static bool _bright(ZiweiStar? star) => star != null && const {'庙', '旺', '得', '利'}.contains(star.brightness);

  static GejuResult infer({required List<ZiweiPalace> palaces, required ZiweiPalace soulPalace}) {
    final patterns = <GejuPattern>[];
    void add(String name, String level, String summary, String basis) {
      if (patterns.any((p) => p.name == name)) return;
      patterns.add(GejuPattern(name: name, level: level, summary: summary, basis: basis));
    }

    final soul = soulPalace.index;
    final sf = [_at(palaces, soul), _at(palaces, soul + 4), _at(palaces, soul + 8), _at(palaces, soul + 6)].whereType<ZiweiPalace>().toList();
    final sfStars = {for (final p in sf) ..._stars(p, true).map((s) => s.name)};
    final sfMajors = {for (final p in sf) ...p.majorStars.map((s) => s.name)};
    final sfMutagens = {for (final p in sf) ..._stars(p, true).map((s) => s.mutagen).where((m) => m.isNotEmpty)};
    final parent = _at(palaces, soul - 1);
    final sibling = _at(palaces, soul + 1);
    final branch = soulPalace.earthlyBranch;

    ZiweiPalace? findPalace(String name) {
      for (final palace in palaces) {
        if (_major(palace, name)) return palace;
      }
      return null;
    }

    ZiweiStar? findStar(String name) {
      for (final palace in palaces) {
        for (final star in palace.majorStars) {
          if (star.name == name) return star;
        }
      }
      return null;
    }

    if (_major(soulPalace, '紫微') && _major(soulPalace, '天府')) {
      add('紫府同宫', '吉', '紫微天府同坐命宫，主贵显稳健，有统御之才。', '命宫${soulPalace.heavenlyStem}$branch同见紫微、天府');
    }
    if (sfMajors.containsAll({'天府', '天相'})) {
      add('府相朝垣', '吉', '天府天相会于命盘三方四正，主官禄稳固、得人扶持。', '三方四正会齐天府、天相');
    }
    if (sfMajors.containsAll({'紫微', '天府', '天相', '天梁'})) {
      add('君臣庆会', '吉', '紫微天府天相天梁会齐，主格局清正，宜从政或管理。', '三方四正会齐紫微、天府、天相、天梁');
    }
    if ((_major(soulPalace, '紫微') || sfMajors.contains('紫微')) && sfMajors.contains('天府') && sfMajors.contains('天相')) {
      add('紫府相照', '吉', '紫微与天府天相呼应，主名位与财禄兼得。', '紫微与天府、天相会于三方四正');
    }
    final ziweiPalace = findPalace('紫微');
    if (ziweiPalace != null && const {'寅', '申'}.contains(ziweiPalace.earthlyBranch) && sfMajors.contains('天府')) {
      add('紫府朝垣', '吉', '紫微居寅申，天府会照三方，主清贵有权，可成大器。', '紫微在${ziweiPalace.earthlyBranch}宫，三方见天府');
    }
    if (_major(soulPalace, '紫微') && branch == '午') {
      add('极向离明', '吉', '紫微居午宫坐命，如日照中天，主光明磊落、权威显著。', '紫微坐守午宫命宫');
    }
    if (_major(soulPalace, '紫微') && const {'丑', '未'}.contains(branch)) {
      add('紫微守垣', '吉', '紫微坐丑未，为入库之格，主稳藏其才、后发制人。', '紫微坐命于$branch宫');
    }
    if (_major(soulPalace, '廉贞') && const {'寅', '申'}.contains(branch)) {
      add('雄宿朝垣', '吉', '廉贞独坐寅申，主威权果断，宜武职或开创事业。', '廉贞坐命于$branch宫');
    }
    if (_major(soulPalace, '廉贞') && _major(soulPalace, '七杀') && const {'寅', '申'}.contains(branch)) {
      add('雄宿乾元', '吉', '廉贞七杀同坐寅申，主威权勇略，宜开创与武职。', '廉贞七杀同坐$branch宫');
    }
    if (sfMutagens.containsAll({'禄', '权', '科'})) {
      add('三奇嘉会', '吉', '化禄化权化科会于三方四正，主才学机遇并佳，多能成器。', '命宫三方四正汇齐禄、权、科');
    }
    if (sf.any((p) => _has(p, '禄存')) && sf.any((p) => _stars(p, true).any((s) => s.mutagen == '禄'))) {
      add('双禄朝垣', '吉', '禄存与化禄会于三方四正，主财禄丰厚，进财有道。', '命宫三方四正禄存、化禄并见');
    }
    if ((sfStars.contains('禄存') || sf.any((p) => _stars(p, true).any((s) => s.mutagen == '禄'))) && sfStars.contains('天马')) {
      add('禄马交驰', '吉', '禄存或化禄与天马会照，主动中求财，越动越发。', '三方四正禄马同会');
    }
    if (sf.any((p) => _stars(p, true).any((s) => s.mutagen == '科')) && sf.any((p) => _stars(p, true).any((s) => s.mutagen == '禄'))) {
      add('科明禄暗', '吉', '化科化禄会于三方，主名声与财禄并得。', '三方四正科禄并见');
    }
    if (_has(soulPalace, '太阳') && _has(soulPalace, '天梁') && (_has(soulPalace, '文昌') || sfStars.contains('文昌')) && (sfMutagens.contains('禄') || _stars(soulPalace, true).any((s) => s.name == '文昌' && s.mutagen == '禄'))) {
      add('阳梁昌禄', '吉', '太阳天梁会照，文昌化禄相助，主考试仕途、名誉显扬。', '命身会太阳天梁，文昌化禄');
    }

    final pojun = findPalace('破军');
    final pojunStar = findStar('破军');
    if (pojun != null && const {'子', '午'}.contains(pojun.earthlyBranch) && _bright(pojunStar)) {
      add('英星入庙', '吉', '破军居子午庙旺，主开创勇毅，可成大将之器，遇吉更贵。', '破军坐${pojun.earthlyBranch}宫（${pojunStar?.brightness}）');
    }
    if (_major(soulPalace, '七杀') && branch == '午') {
      add('威震边疆', '吉', '七杀坐午宫，主威勇果决，宜军警武职或外派开拓。', '七杀坐守午宫命宫');
    }
    if (_major(soulPalace, '七杀') && const {'辰', '戌', '丑', '未'}.contains(branch)) {
      add('雄屠入库', '吉', '七杀坐四库，主藏锋蓄势，宜武职或管理要职。', '七杀坐命于$branch宫');
    }

    final sun = findPalace('太阳');
    final moon = findPalace('太阴');
    if (sun != null && sun.earthlyBranch == '卯' && _bright(findStar('太阳'))) {
      add('日照雷门', '吉', '太阳居卯宫庙旺，如日出扶桑，主光明进取、声名渐显。', '太阳在卯宫');
    }
    if (sun != null && sun.earthlyBranch == '午' && _bright(findStar('太阳'))) {
      add('日立中天', '吉', '太阳居午宫旺地，主志向高远，男命主外发、女命亦贵。', '太阳在午宫');
    }
    if (moon != null && moon.earthlyBranch == '亥' && _bright(findStar('太阴'))) {
      add('月朗天门', '吉', '太阴居亥宫庙旺，如月朗天门，主聪慧温和、财名两遂。', '太阴在亥宫');
    }
    if (_major(soulPalace, '太阴') && branch == '子') {
      add('月生沧海', '吉', '太阴居子宫坐命，如月生沧海，主清贵内秀、智谋深远。', '太阴坐守子宫命宫');
    }
    if (_major(soulPalace, '太阴') && branch == '亥') {
      add('明珠出海', '吉', '太阴居亥宫坐命，如明珠出海，主聪慧内秀、晚运渐佳。', '太阴坐守亥宫命宫');
    }
    if (_major(soulPalace, '太阳') && _major(soulPalace, '太阴')) {
      add('日月同宫', '中', '日月同坐命宫，主性格反差并存，吉凶随亮度与辅煞而定。', '日月同坐$branch宫');
    }
    if (sun != null && moon != null) {
      final sb = sun.earthlyBranch;
      final mb = moon.earthlyBranch;
      if ((const {'辰', '巳'}.contains(sb) && const {'酉', '戌'}.contains(mb)) || (sb == '丑' && mb == '未') || (sb == '未' && mb == '丑')) {
        add('日月并明', '吉', '太阳太阴各居旺地，主阴阳调和，男女皆主智识清明。', '太阳在$sb、太阴在$mb');
      }
      if ((const {'酉', '戌', '亥'}.contains(sb) && const {'卯', '辰', '巳'}.contains(mb)) || (sb == '卯' && mb == '酉')) {
        add('日月反背', '凶', '日月失辉相对，主早年辛劳，需凭自身努力求进。', '太阳在$sb、太阴在$mb');
      }
    }
    final liang = findPalace('天梁');
    if (moon != null && liang != null) {
      final around = [_fix(moon.index), _fix(moon.index + 4), _fix(moon.index + 8), _fix(moon.index + 6)];
      if (around.contains(liang.index)) {
        add('天梁荫覆', '吉', '天梁拱照太阴，主得长辈荫庇，遇难有解。', '太阴在${moon.earthlyBranch}，天梁会照');
      }
    }
    if (const {'天机', '太阴', '天同', '天梁'}.every(sfMajors.contains)) {
      add('机月同梁', '中', '天机太阴天同天梁会齐，主智谋、服务、公职或技术名望。', '三方四正会齐天机、太阴、天同、天梁');
    }
    if ((_major(soulPalace, '天机') && _major(soulPalace, '天梁')) || (sfMajors.contains('天机') && sfMajors.contains('天梁'))) {
      if (const {'辰', '戌'}.contains(branch) && _major(soulPalace, '天机') && _major(soulPalace, '天梁')) {
        add('善荫朝纲', '吉', '天机天梁同坐辰戌，主智略、清望与公职之运。', '天机天梁同坐$branch宫');
      } else {
        add('机梁加会', '吉', '天机天梁会于三方，主善谋善断，宜策划、教育、公职。', '命宫三方四正会齐天机、天梁');
      }
    }
    if (_major(soulPalace, '太阴') && _major(soulPalace, '天同') && branch == '子') {
      add('水澄桂萼', '吉', '太阴天同会于子地，主清秀内慧，文名易显。', '太阴天同坐子宫');
    }
    if (_major(soulPalace, '武曲') && const {'辰', '戌'}.contains(branch)) {
      add('武曲守垣', '吉', '武曲坐辰戌，为财星入库，主理财守成、积财有方。', '武曲坐命于$branch宫');
    }
    if (_major(soulPalace, '武曲') && _major(soulPalace, '天相')) {
      add('财星佩印', '吉', '武曲天相同宫，财星配印，主财权并重、事业稳健。', '命宫武曲天相同宫');
    }
    const evils = ['擎羊', '陀罗', '火星', '铃星', '地空', '地劫'];
    if (_major(soulPalace, '巨门') && const {'子', '午'}.contains(branch) && !evils.any((e) => _has(soulPalace, e))) {
      add('石中隐玉', '吉', '巨门居子午且无煞冲破，主口才思辨，终能显扬。', '巨门坐命于$branch宫，无羊陀火铃空劫');
    }
    if (const {'七杀', '破军', '贪狼'}.every(sfMajors.contains)) {
      add('杀破狼', '中', '七杀破军贪狼会于三方，主变动开创，成败起伏较大。', '命宫三方四正会齐七杀、破军、贪狼');
    } else if (const {'七杀', '破军', '贪狼'}.any((s) => _major(soulPalace, s))) {
      final inSoul = const ['七杀', '破军', '贪狼'].where((s) => _major(soulPalace, s)).join('、');
      add('杀破狼坐命', '中', '命坐杀破狼之一，主个性果决、人生多变动与开拓。', '命宫主星为$inSoul');
    }
    if (_major(soulPalace, '武曲') && _major(soulPalace, '贪狼')) {
      add('贪武同行', '中', '武曲贪狼同坐，主物欲与交际并强，宜经商或创意求财。', '命宫武曲贪狼同宫');
    }
    if (_major(soulPalace, '廉贞') && _major(soulPalace, '七杀')) {
      add('廉杀同宫', '中', '廉贞七杀同坐，主刚毅果断，权力欲强，成败皆速。', '命宫廉贞七杀同宫');
    }
    for (final palace in palaces) {
      final where = '${palace.name}（${palace.heavenlyStem}${palace.earthlyBranch}）';
      if (_has(palace, '贪狼') && _has(palace, '火星')) add('火贪格', '吉', '贪狼火星同宫，主突发机遇，横发之运。', '$where贪狼火星同宫');
      if (_has(palace, '贪狼') && _has(palace, '铃星')) add('铃贪格', '吉', '贪狼铃星同宫，主暗中得机，亦主突发进取之机。', '$where贪狼铃星同宫');
      if (_has(palace, '贪狼') && _has(palace, '陀罗')) add('风流彩杖', '凶', '贪狼陀罗同宫，主情感纠葛、因色败事，宜自律。', '${palace.name}贪狼陀罗同宫');
      if (_major(palace, '贪狼') && palace.earthlyBranch == '子') add('泛水桃花', '凶', '贪狼坐子，为泛水桃花，主风流多情、易因情欲生波。', '${palace.name}贪狼在子');
      if (_has(palace, '天马') && (_has(palace, '地空') || _has(palace, '地劫'))) add('马落空亡', '凶', '天马与空劫同宫，主奔波劳碌而财名难聚。', '${palace.name}天马遇空劫');
    }
    if (_has(soulPalace, '天马') && _has(soulPalace, '擎羊') && branch == '午') {
      add('马头带箭', '吉', '天马擎羊会于午宫，主奔波中建功，宜外出发展。', '命宫午宫见天马、擎羊');
    }
    if (parent != null && sibling != null) {
      if (_has(parent, '文昌') && _has(sibling, '文曲')) add('昌曲夹命', '吉', '文昌文曲夹命宫，主聪慧文才，利于考试与学术。', '父母、兄弟宫分守文昌、文曲夹命');
      if (_has(parent, '左辅') && _has(sibling, '右弼')) add('左右夹命', '吉', '左辅右弼夹命宫，主贵人扶持，行事多助。', '父母、兄弟宫分守左辅、右弼夹命');
      if (_has(parent, '天魁') && _has(sibling, '天钺')) add('坐贵向贵', '吉', '天魁天钺夹命宫，主贵人显达，逢难有助。', '父母、兄弟宫分守魁钺夹命');
      if (_has(parent, '地空') && _has(sibling, '地劫')) add('空劫夹命', '凶', '地空地劫夹命宫，主理想与现实张力大，宜守成修身。', '父母、兄弟宫分守地空、地劫夹命');
      if ((_has(parent, '火星') && _has(sibling, '铃星')) || (_has(parent, '铃星') && _has(sibling, '火星'))) {
        add('火铃夹命', '凶', '火星铃星夹命宫，主性急多虑，人生波动较大。', '父母、兄弟宫火铃夹命');
      }
    }
    if (!_has(soulPalace, '文昌') && !_has(soulPalace, '文曲') && sfStars.contains('文昌') && sfStars.contains('文曲')) {
      add('文星拱命', '吉', '昌曲在三方拱命而命宫不空，主文采内蕴、利考学。', '三方四正会齐文昌、文曲拱命');
    }
    if (_has(soulPalace, '左辅') && _has(soulPalace, '右弼')) {
      add('辅弼同宫', '吉', '左辅右弼同坐命宫，主得力助手多，行事有援。', '命宫左辅右弼同宫');
    }
    final tianxiang = findPalace('天相');
    if (tianxiang != null) {
      final left = _at(palaces, tianxiang.index - 1);
      final right = _at(palaces, tianxiang.index + 1);
      final leftNames = left == null ? <String>{} : _stars(left, true).map((s) => s.name).toSet();
      final rightNames = right == null ? <String>{} : _stars(right, true).map((s) => s.name).toSet();
      if ((leftNames.contains('擎羊') || rightNames.contains('擎羊')) && (leftNames.contains('廉贞') || rightNames.contains('廉贞') || _major(tianxiang, '廉贞') || leftNames.contains('陀罗') || rightNames.contains('陀罗'))) {
        add('刑囚夹印', '凶', '天相受刑忌夹制，主官非口舌、契约纠纷，宜谨慎守法。', '天相在${tianxiang.earthlyBranch}宫受羊陀或廉贞所夹');
      }
    }
    if (ziweiPalace != null) {
      final opposite = _at(palaces, ziweiPalace.index + 6);
      if (opposite != null && (_has(opposite, '擎羊') || _has(opposite, '陀罗'))) {
        add('羊陀冲斗', '凶', '擎羊陀罗冲照紫微，主权威受损、进展多阻，宜以柔克刚。', '紫微在${ziweiPalace.earthlyBranch}，对宫见羊陀');
      }
    }
    if (soulPalace.majorStars.isEmpty) {
      final opposite = _at(palaces, soul + 6);
      final borrow = opposite?.majorStars.map((s) => s.name).join('、') ?? '—';
      add('命无正曜', '中', '命宫无主星，借对宫主星为用，性格受对宫影响较大。', '借对宫主星：$borrow');
    }
    final soulEvils = evils.where((e) => _has(soulPalace, e)).toList();
    if (soulEvils.length >= 2) {
      add('命坐煞星', '凶', '命宫多煞，主个性刚烈或波折较多，宜修身养性、谨慎行事。', '命宫见${soulEvils.join('、')}');
    }

    const order = {'吉': 0, '中': 1, '凶': 2};
    patterns.sort((a, b) => (order[a.level] ?? 9).compareTo(order[b.level] ?? 9));
    return GejuResult(patterns: patterns);
  }
}
