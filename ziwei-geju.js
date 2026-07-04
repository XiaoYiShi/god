/**
 * 紫微斗数格局推断
 * 基于命盘十二宫、三方四正星曜组合识别常见格局
 */
(function (global) {
  'use strict';

  const GOOD_BRIGHTNESS = new Set(['庙', '旺', '得', '利']);
  const EVIL_STARS = ['擎羊', '陀罗', '火星', '铃星', '地空', '地劫'];

  function fixIndex(i) {
    return ((i % 12) + 12) % 12;
  }

  function palaceAt(palaces, idx) {
    return palaces.find((p) => p.index === fixIndex(idx));
  }

  function surroundedIndices(idx) {
    const i = fixIndex(idx);
    return [i, fixIndex(i + 4), fixIndex(i + 8), fixIndex(i + 6)];
  }

  function surroundedPalaces(palaces, idx) {
    return surroundedIndices(idx).map((i) => palaceAt(palaces, i)).filter(Boolean);
  }

  function allStars(palace, includeAdj) {
    const list = [...palace.majorStars, ...palace.minorStars];
    if (includeAdj) list.push(...palace.adjectiveStars);
    return list;
  }

  function starNames(palace, includeAdj) {
    return new Set(allStars(palace, includeAdj).map((s) => s.name));
  }

  function hasStar(palace, name, includeAdj) {
    return starNames(palace, includeAdj).has(name);
  }

  function hasMajor(palace, name) {
    return palace.majorStars.some((s) => s.name === name);
  }

  function getMajor(palace, name) {
    return palace.majorStars.find((s) => s.name === name);
  }

  function isBright(star) {
    return star && GOOD_BRIGHTNESS.has(star.brightness);
  }

  function collectStarNames(palaces, includeAdj) {
    const names = new Set();
    palaces.forEach((p) => starNames(p, includeAdj).forEach((n) => names.add(n)));
    return names;
  }

  function collectMutagens(palaces) {
    const m = new Set();
    palaces.forEach((p) => {
      allStars(p, true).forEach((s) => {
        if (s.mutagen) m.add(s.mutagen);
      });
    });
    return m;
  }

  function findStar(palaces, name) {
    for (const p of palaces) {
      const star = allStars(p, true).find((s) => s.name === name);
      if (star) return { palace: p, star };
    }
    return null;
  }

  function findMajor(palaces, name) {
    for (const p of palaces) {
      const star = getMajor(p, name);
      if (star) return { palace: p, star };
    }
    return null;
  }

  function hasEvilIn(palace) {
    return EVIL_STARS.some((e) => hasStar(palace, e));
  }

  function hasMutagen(palaces, mutagen) {
    return palaces.some((p) => allStars(p, true).some((s) => s.mutagen === mutagen));
  }

  function pushPattern(list, item) {
    list.push(item);
  }

  function detectPatterns(chart) {
    const { palaces, soulPalace } = chart;
    if (!soulPalace) return [];

    const soulIdx = soulPalace.index;
    const sf = surroundedPalaces(palaces, soulIdx);
    const sfStars = collectStarNames(sf, true);
    const sfMajors = new Set();
    sf.forEach((p) => p.majorStars.forEach((s) => sfMajors.add(s.name)));
    const sfMutagens = collectMutagens(sf);
    const parentPalace = palaceAt(palaces, soulIdx - 1);
    const siblingPalace = palaceAt(palaces, soulIdx + 1);
    const patterns = [];

    // ── 富贵吉格 ──

    if (hasMajor(soulPalace, '紫微') && hasMajor(soulPalace, '天府')) {
      pushPattern(patterns, {
        name: '紫府同宫',
        level: '吉',
        summary: '紫微天府同坐命宫，主贵显稳健，有统御之才。',
        basis: `命宫${soulPalace.heavenlyStem}${soulPalace.earthlyBranch}同见紫微、天府`,
      });
    }

    if (sfMajors.has('天府') && sfMajors.has('天相')) {
      pushPattern(patterns, {
        name: '府相朝垣',
        level: '吉',
        summary: '天府天相会于命盘三方四正，主官禄稳固、得人扶持。',
        basis: '三方四正会齐天府、天相',
      });
    }

    if (['紫微', '天府', '天相', '天梁'].every((s) => sfMajors.has(s))) {
      pushPattern(patterns, {
        name: '君臣庆会',
        level: '吉',
        summary: '紫微天府天相天梁会齐，主格局清正，宜从政或管理。',
        basis: '三方四正会齐紫微、天府、天相、天梁',
      });
    }

    if (
      (hasMajor(soulPalace, '紫微') || sfMajors.has('紫微'))
      && sfMajors.has('天府') && sfMajors.has('天相')
    ) {
      pushPattern(patterns, {
        name: '紫府相照',
        level: '吉',
        summary: '紫微与天府天相呼应，主名位与财禄兼得。',
        basis: '紫微与天府、天相会于三方四正',
      });
    }

    const ziwei = findMajor(palaces, '紫微');
    if (ziwei && ['寅', '申'].includes(ziwei.palace.earthlyBranch) && sfMajors.has('天府')) {
      pushPattern(patterns, {
        name: '紫府朝垣',
        level: '吉',
        summary: '紫微居寅申，天府会照三方，主清贵有权，可成大器。',
        basis: `紫微在${ziwei.palace.earthlyBranch}宫，三方见天府`,
      });
    }

    if (hasMajor(soulPalace, '紫微') && soulPalace.earthlyBranch === '午') {
      pushPattern(patterns, {
        name: '极向离明',
        level: '吉',
        summary: '紫微居午宫坐命，如日照中天，主光明磊落、权威显著。',
        basis: '紫微坐守午宫命宫',
      });
    }

    if (hasMajor(soulPalace, '紫微') && ['丑', '未'].includes(soulPalace.earthlyBranch)) {
      pushPattern(patterns, {
        name: '紫微守垣',
        level: '吉',
        summary: '紫微坐丑未，为入库之格，主稳藏其才、后发制人。',
        basis: `紫微坐命于${soulPalace.earthlyBranch}宫`,
      });
    }

    if (hasMajor(soulPalace, '廉贞') && ['寅', '申'].includes(soulPalace.earthlyBranch)) {
      pushPattern(patterns, {
        name: '雄宿朝垣',
        level: '吉',
        summary: '廉贞独坐寅申，主威权果断，宜武职或开创事业。',
        basis: `廉贞坐命于${soulPalace.earthlyBranch}宫`,
      });
    }

    if (hasMajor(soulPalace, '廉贞') && hasMajor(soulPalace, '七杀') && ['寅', '申'].includes(soulPalace.earthlyBranch)) {
      pushPattern(patterns, {
        name: '雄宿乾元',
        level: '吉',
        summary: '廉贞七杀同坐寅申，主威权勇略，宜开创与武职。',
        basis: `廉贞七杀同坐${soulPalace.earthlyBranch}宫`,
      });
    }

    if (sfMutagens.has('禄') && sfMutagens.has('权') && sfMutagens.has('科')) {
      pushPattern(patterns, {
        name: '三奇嘉会',
        level: '吉',
        summary: '化禄化权化科会于三方四正，主才学机遇并佳，多能成器。',
        basis: '命宫三方四正汇齐禄、权、科',
      });
    }

    const hasLuCun = sf.some((p) => hasStar(p, '禄存'));
    if (hasLuCun && hasMutagen(sf, '禄')) {
      pushPattern(patterns, {
        name: '双禄朝垣',
        level: '吉',
        summary: '禄存与化禄会于三方四正，主财禄丰厚，进财有道。',
        basis: '命宫三方四正禄存、化禄并见',
      });
    }

    if ((sfStars.has('禄存') || hasMutagen(sf, '禄')) && sfStars.has('天马')) {
      pushPattern(patterns, {
        name: '禄马交驰',
        level: '吉',
        summary: '禄存或化禄与天马会照，主动中求财，越动越发。',
        basis: '三方四正禄马同会',
      });
    }

    if (hasMutagen(sf, '科') && hasMutagen(sf, '禄')) {
      pushPattern(patterns, {
        name: '科明禄暗',
        level: '吉',
        summary: '化科化禄会于三方，主名声与财禄并得。',
        basis: '三方四正科禄并见',
      });
    }

    if (
      hasStar(soulPalace, '太阳') && hasStar(soulPalace, '天梁')
      && (hasStar(soulPalace, '文昌') || sfStars.has('文昌'))
      && (sfMutagens.has('禄') || allStars(soulPalace, true).some((s) => s.name === '文昌' && s.mutagen === '禄'))
    ) {
      pushPattern(patterns, {
        name: '阳梁昌禄',
        level: '吉',
        summary: '太阳天梁会照，文昌化禄相助，主考试仕途、名誉显扬。',
        basis: '命身会太阳天梁，文昌化禄',
      });
    }

    // ── 英星 / 破军在庙 ──

    const pojiunHit = findMajor(palaces, '破军');
    if (pojiunHit && ['子', '午'].includes(pojiunHit.palace.earthlyBranch) && isBright(pojiunHit.star)) {
      const atSoul = pojiunHit.palace.index === soulIdx;
      pushPattern(patterns, {
        name: '英星入庙',
        level: '吉',
        summary: '破军居子午庙旺，主开创勇毅，可成大将之器，遇吉更贵。',
        basis: `破军坐${pojiunHit.palace.earthlyBranch}宫（${pojiunHit.star.brightness}）${atSoul ? '，入命' : `，在${pojiunHit.palace.name}`}`,
      });
    }

    if (hasMajor(soulPalace, '七杀') && soulPalace.earthlyBranch === '午') {
      pushPattern(patterns, {
        name: '威震边疆',
        level: '吉',
        summary: '七杀坐午宫，主威勇果决，宜军警武职或外派开拓。',
        basis: '七杀坐守午宫命宫',
      });
    }

    if (hasMajor(soulPalace, '七杀') && ['辰', '戌', '丑', '未'].includes(soulPalace.earthlyBranch)) {
      pushPattern(patterns, {
        name: '雄屠入库',
        level: '吉',
        summary: '七杀坐四库，主藏锋蓄势，宜武职或管理要职。',
        basis: `七杀坐命于${soulPalace.earthlyBranch}宫`,
      });
    }

    // ── 日月格局 ──

    const sunHit = findMajor(palaces, '太阳');
    const moonHit = findMajor(palaces, '太阴');

    if (sunHit && sunHit.palace.earthlyBranch === '卯' && isBright(sunHit.star)) {
      pushPattern(patterns, {
        name: '日照雷门',
        level: '吉',
        summary: '太阳居卯宫庙旺，如日出扶桑，主光明进取、声名渐显。',
        basis: `太阳在卯宫（${sunHit.star.brightness}）${sunHit.palace.index === soulIdx ? '，入命' : ''}`,
      });
    }

    if (sunHit && sunHit.palace.earthlyBranch === '午' && isBright(sunHit.star)) {
      pushPattern(patterns, {
        name: '日立中天',
        level: '吉',
        summary: '太阳居午宫旺地，主志向高远，男命主外发、女命亦贵。',
        basis: `太阳在午宫（${sunHit.star.brightness}）`,
      });
    }

    if (moonHit && moonHit.palace.earthlyBranch === '亥' && isBright(moonHit.star)) {
      pushPattern(patterns, {
        name: '月朗天门',
        level: '吉',
        summary: '太阴居亥宫庙旺，如月朗天门，主聪慧温和、财名两遂。',
        basis: `太阴在亥宫（${moonHit.star.brightness}）${moonHit.palace.index === soulIdx ? '，入命' : ''}`,
      });
    }

    if (hasMajor(soulPalace, '太阴') && soulPalace.earthlyBranch === '子') {
      pushPattern(patterns, {
        name: '月生沧海',
        level: '吉',
        summary: '太阴居子宫坐命，如月生沧海，主清贵内秀、智谋深远。',
        basis: '太阴坐守子宫命宫',
      });
    }

    if (hasMajor(soulPalace, '太阴') && soulPalace.earthlyBranch === '亥') {
      pushPattern(patterns, {
        name: '明珠出海',
        level: '吉',
        summary: '太阴居亥宫坐命，如明珠出海，主聪慧内秀、晚运渐佳。',
        basis: '太阴坐守亥宫命宫',
      });
    }

    if (hasMajor(soulPalace, '太阳') && hasMajor(soulPalace, '太阴')) {
      pushPattern(patterns, {
        name: '日月同宫',
        level: '中',
        summary: '日月同坐命宫，主性格反差并存，吉凶随亮度与辅煞而定。',
        basis: `日月同坐${soulPalace.earthlyBranch}宫`,
      });
    }

    if (sunHit && moonHit) {
      const sunBranch = sunHit.palace.earthlyBranch;
      const moonBranch = moonHit.palace.earthlyBranch;
      if (
        (['辰', '巳'].includes(sunBranch) && ['酉', '戌'].includes(moonBranch))
        || (sunBranch === '丑' && moonBranch === '未')
        || (sunBranch === '未' && moonBranch === '丑')
      ) {
        pushPattern(patterns, {
          name: '日月并明',
          level: '吉',
          summary: '太阳太阴各居旺地，主阴阳调和，男女皆主智识清明。',
          basis: `太阳在${sunBranch}、太阴在${moonBranch}`,
        });
      }
      if (
        (['酉', '戌', '亥'].includes(sunBranch) && ['卯', '辰', '巳'].includes(moonBranch))
        || (sunBranch === '卯' && moonBranch === '酉')
      ) {
        pushPattern(patterns, {
          name: '日月反背',
          level: '凶',
          summary: '日月失辉相对，主早年辛劳，需凭自身努力求进。',
          basis: `太阳在${sunBranch}、太阴在${moonBranch}`,
        });
      }
    }

    const tianliang = findMajor(palaces, '天梁');
    if (moonHit && tianliang && surroundedIndices(moonHit.palace.index).includes(tianliang.palace.index)) {
      pushPattern(patterns, {
        name: '天梁荫覆',
        level: '吉',
        summary: '天梁拱照太阴，主得长辈荫庇，遇难有解。',
        basis: `太阴在${moonHit.palace.earthlyBranch}，天梁会照`,
      });
    }

    // ── 机月同梁 / 善荫 ──

    const jiyue = ['天机', '太阴', '天同', '天梁'];
    if (jiyue.every((s) => sfMajors.has(s))) {
      pushPattern(patterns, {
        name: '机月同梁',
        level: '中',
        summary: '天机太阴天同天梁会齐，主智谋、服务、公职或技术名望。',
        basis: '三方四正会齐天机、太阴、天同、天梁',
      });
    }

    if (
      (hasMajor(soulPalace, '天机') && hasMajor(soulPalace, '天梁'))
      || (sfMajors.has('天机') && sfMajors.has('天梁'))
    ) {
      if (['辰', '戌'].includes(soulPalace.earthlyBranch) && hasMajor(soulPalace, '天机') && hasMajor(soulPalace, '天梁')) {
        pushPattern(patterns, {
          name: '善荫朝纲',
          level: '吉',
          summary: '天机天梁同坐辰戌，主智略、清望与公职之运。',
          basis: `天机天梁同坐${soulPalace.earthlyBranch}宫`,
        });
      } else {
        pushPattern(patterns, {
          name: '机梁加会',
          level: '吉',
          summary: '天机天梁会于三方，主善谋善断，宜策划、教育、公职。',
          basis: '命宫三方四正会齐天机、天梁',
        });
      }
    }

    if (hasMajor(soulPalace, '太阴') && hasMajor(soulPalace, '天同') && soulPalace.earthlyBranch === '子') {
      pushPattern(patterns, {
        name: '水澄桂萼',
        level: '吉',
        summary: '太阴天同会于子地，主清秀内慧，文名易显。',
        basis: '太阴天同坐子宫',
      });
    }

    // ── 武曲 / 巨门 ──

    if (hasMajor(soulPalace, '武曲') && ['辰', '戌'].includes(soulPalace.earthlyBranch)) {
      pushPattern(patterns, {
        name: '武曲守垣',
        level: '吉',
        summary: '武曲坐辰戌，为财星入库，主理财守成、积财有方。',
        basis: `武曲坐命于${soulPalace.earthlyBranch}宫`,
      });
    }

    if (hasMajor(soulPalace, '武曲') && hasMajor(soulPalace, '天相')) {
      pushPattern(patterns, {
        name: '财星佩印',
        level: '吉',
        summary: '武曲天相同宫，财星配印，主财权并重、事业稳健。',
        basis: '命宫武曲天相同宫',
      });
    }

    if (hasMajor(soulPalace, '巨门') && ['子', '午'].includes(soulPalace.earthlyBranch) && !hasEvilIn(soulPalace)) {
      pushPattern(patterns, {
        name: '石中隐玉',
        level: '吉',
        summary: '巨门居子午且无煞冲破，主口才思辨，终能显扬。',
        basis: `巨门坐命于${soulPalace.earthlyBranch}宫，无羊陀火铃空劫`,
      });
    }

    // ── 杀破狼 ──

    const killGreedy = ['七杀', '破军', '贪狼'];
    if (killGreedy.every((s) => sfMajors.has(s))) {
      pushPattern(patterns, {
        name: '杀破狼',
        level: '中',
        summary: '七杀破军贪狼会于三方，主变动开创，成败起伏较大。',
        basis: '命宫三方四正会齐七杀、破军、贪狼',
      });
    } else if (killGreedy.some((s) => hasMajor(soulPalace, s))) {
      const inSoul = killGreedy.filter((s) => hasMajor(soulPalace, s));
      pushPattern(patterns, {
        name: '杀破狼坐命',
        level: '中',
        summary: '命坐杀破狼之一，主个性果决、人生多变动与开拓。',
        basis: `命宫主星为${inSoul.join('、')}`,
      });
    }

    if (hasMajor(soulPalace, '武曲') && hasMajor(soulPalace, '贪狼')) {
      pushPattern(patterns, {
        name: '贪武同行',
        level: '中',
        summary: '武曲贪狼同坐，主物欲与交际并强，宜经商或创意求财。',
        basis: '命宫武曲贪狼同宫',
      });
    }

    if (hasMajor(soulPalace, '廉贞') && hasMajor(soulPalace, '七杀')) {
      pushPattern(patterns, {
        name: '廉杀同宫',
        level: '中',
        summary: '廉贞七杀同坐，主刚毅果断，权力欲强，成败皆速。',
        basis: '命宫廉贞七杀同宫',
      });
    }

    // ── 火贪铃贪 / 桃花 ──

    palaces.forEach((p) => {
      if (hasStar(p, '贪狼') && hasStar(p, '火星')) {
        pushPattern(patterns, {
          name: '火贪格',
          level: '吉',
          summary: '贪狼火星同宫，主突发机遇，横发之运（需配合大限流年）。',
          basis: `${p.name}（${p.heavenlyStem}${p.earthlyBranch}）贪狼火星同宫`,
        });
      }
      if (hasStar(p, '贪狼') && hasStar(p, '铃星')) {
        pushPattern(patterns, {
          name: '铃贪格',
          level: '吉',
          summary: '贪狼铃星同宫，主暗中得机，亦主突发进取之机。',
          basis: `${p.name}（${p.heavenlyStem}${p.earthlyBranch}）贪狼铃星同宫`,
        });
      }
      if (hasStar(p, '贪狼') && hasStar(p, '陀罗')) {
        pushPattern(patterns, {
          name: '风流彩杖',
          level: '凶',
          summary: '贪狼陀罗同宫，主情感纠葛、因色败事，宜自律。',
          basis: `${p.name}贪狼陀罗同宫`,
        });
      }
      if (hasMajor(p, '贪狼') && p.earthlyBranch === '子') {
        pushPattern(patterns, {
          name: '泛水桃花',
          level: '凶',
          summary: '贪狼坐子，为泛水桃花，主风流多情、易因情欲生波。',
          basis: `${p.name === '命宫' ? '命宫' : p.name}贪狼在子`,
        });
      }
      if (hasStar(p, '天马') && (hasStar(p, '地空') || hasStar(p, '地劫'))) {
        pushPattern(patterns, {
          name: '马落空亡',
          level: '凶',
          summary: '天马与空劫同宫，主奔波劳碌而财名难聚，宜守不宜盲动。',
          basis: `${p.name}天马遇空劫`,
        });
      }
    });

    if (hasStar(soulPalace, '天马') && hasStar(soulPalace, '擎羊') && soulPalace.earthlyBranch === '午') {
      pushPattern(patterns, {
        name: '马头带箭',
        level: '吉',
        summary: '天马擎羊会于午宫，主奔波中建功，宜外出发展。',
        basis: '命宫午宫见天马、擎羊',
      });
    }

    // ── 夹命 / 拱照 ──

    if (parentPalace && siblingPalace) {
      if (hasStar(parentPalace, '文昌') && hasStar(siblingPalace, '文曲')) {
        pushPattern(patterns, {
          name: '昌曲夹命',
          level: '吉',
          summary: '文昌文曲夹命宫，主聪慧文才，利于考试与学术。',
          basis: '父母、兄弟宫分守文昌、文曲夹命',
        });
      }
      if (hasStar(parentPalace, '左辅') && hasStar(siblingPalace, '右弼')) {
        pushPattern(patterns, {
          name: '左右夹命',
          level: '吉',
          summary: '左辅右弼夹命宫，主贵人扶持，行事多助。',
          basis: '父母、兄弟宫分守左辅、右弼夹命',
        });
      }
      if (hasStar(parentPalace, '天魁') && hasStar(siblingPalace, '天钺')) {
        pushPattern(patterns, {
          name: '坐贵向贵',
          level: '吉',
          summary: '天魁天钺夹命宫，主贵人显达，逢难有助。',
          basis: '父母、兄弟宫分守魁钺夹命',
        });
      }
      if (hasStar(parentPalace, '地空') && hasStar(siblingPalace, '地劫')) {
        pushPattern(patterns, {
          name: '空劫夹命',
          level: '凶',
          summary: '地空地劫夹命宫，主理想与现实张力大，宜守成修身。',
          basis: '父母、兄弟宫分守地空、地劫夹命',
        });
      }
      if (
        (hasStar(parentPalace, '火星') && hasStar(siblingPalace, '铃星'))
        || (hasStar(parentPalace, '铃星') && hasStar(siblingPalace, '火星'))
      ) {
        pushPattern(patterns, {
          name: '火铃夹命',
          level: '凶',
          summary: '火星铃星夹命宫，主性急多虑，人生波动较大。',
          basis: '父母、兄弟宫火铃夹命',
        });
      }
    }

    if (!hasStar(soulPalace, '文昌') && !hasStar(soulPalace, '文曲') && sfStars.has('文昌') && sfStars.has('文曲')) {
      pushPattern(patterns, {
        name: '文星拱命',
        level: '吉',
        summary: '昌曲在三方拱命而命宫不空，主文采内蕴、利考学。',
        basis: '三方四正会齐文昌、文曲拱命',
      });
    }

    if (hasStar(soulPalace, '左辅') && hasStar(soulPalace, '右弼')) {
      pushPattern(patterns, {
        name: '辅弼同宫',
        level: '吉',
        summary: '左辅右弼同坐命宫，主得力助手多，行事有援。',
        basis: '命宫左辅右弼同宫',
      });
    }

    // ── 刑囚夹印 ──

    const tianxiangPalace = findMajor(palaces, '天相')?.palace;
    if (tianxiangPalace) {
      const txIdx = tianxiangPalace.index;
      const left = palaceAt(palaces, txIdx - 1);
      const right = palaceAt(palaces, txIdx + 1);
      const leftStars = left ? starNames(left, true) : new Set();
      const rightStars = right ? starNames(right, true) : new Set();
      const hasQingyang = leftStars.has('擎羊') || rightStars.has('擎羊');
      const hasLianzhen = leftStars.has('廉贞') || rightStars.has('廉贞') || hasMajor(tianxiangPalace, '廉贞');
      if (hasQingyang && (hasLianzhen || leftStars.has('陀罗') || rightStars.has('陀罗'))) {
        pushPattern(patterns, {
          name: '刑囚夹印',
          level: '凶',
          summary: '天相受刑忌夹制，主官非口舌、契约纠纷，宜谨慎守法。',
          basis: `天相在${tianxiangPalace.earthlyBranch}宫受羊陀或廉贞刑忌所夹`,
        });
      }
    }

    // ── 羊陀冲斗 ──

    const ziweiPos = findMajor(palaces, '紫微');
    if (ziweiPos) {
      const opp = palaceAt(palaces, ziweiPos.palace.index + 6);
      if (opp && (hasStar(opp, '擎羊') || hasStar(opp, '陀罗'))) {
        pushPattern(patterns, {
          name: '羊陀冲斗',
          level: '凶',
          summary: '擎羊陀罗冲照紫微，主权威受损、进展多阻，宜以柔克刚。',
          basis: `紫微在${ziweiPos.palace.earthlyBranch}，对宫见羊陀`,
        });
      }
    }

    // ── 命无正曜 / 煞星 ──

    if (soulPalace.majorStars.length === 0) {
      const opposite = palaceAt(palaces, soulIdx + 6);
      const borrow = opposite?.majorStars.map((s) => s.name).join('、') || '—';
      pushPattern(patterns, {
        name: '命无正曜',
        level: '中',
        summary: '命宫无主星，借对宫主星为用，性格受对宫影响较大。',
        basis: `借对宫${opposite?.name || ''}主星：${borrow}`,
      });
    }

    const soulEvils = EVIL_STARS.filter((e) => hasStar(soulPalace, e));
    if (soulEvils.length >= 2) {
      pushPattern(patterns, {
        name: '命坐煞星',
        level: '凶',
        summary: '命宫多煞，主个性刚烈或波折较多，宜修身养性、谨慎行事。',
        basis: `命宫见${soulEvils.join('、')}`,
      });
    }

    // 去重
    const seen = new Set();
    const unique = patterns.filter((p) => {
      if (seen.has(p.name)) return false;
      seen.add(p.name);
      return true;
    });

    const order = { 吉: 0, 中: 1, 凶: 2 };
    unique.sort((a, b) => (order[a.level] ?? 9) - (order[b.level] ?? 9));

    return unique;
  }

  function infer(chart) {
    const patterns = detectPatterns(chart);
    return {
      patterns,
      count: patterns.length,
      auspicious: patterns.filter((p) => p.level === '吉'),
      neutral: patterns.filter((p) => p.level === '中'),
      inauspicious: patterns.filter((p) => p.level === '凶'),
    };
  }

  const ZiweiGeju = { infer, detectPatterns };

  if (typeof module !== 'undefined' && module.exports) {
    module.exports = ZiweiGeju;
  } else {
    global.ZiweiGeju = ZiweiGeju;
  }
})(typeof window !== 'undefined' ? window : global);
