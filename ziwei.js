/**
 * 紫微斗数计算工具
 * 依赖 vendor/iztro.min.js，输入时间戳生成完整命盘
 */
(function (global) {
  'use strict';

  /** 地支在命盘方格中的位置（寅左下起，顺排十二宫） */
  const BRANCH_GRID = {
    寅: { row: 3, col: 0 },
    卯: { row: 2, col: 0 },
    辰: { row: 1, col: 0 },
    巳: { row: 0, col: 0 },
    午: { row: 0, col: 1 },
    未: { row: 0, col: 2 },
    申: { row: 0, col: 3 },
    酉: { row: 1, col: 3 },
    戌: { row: 2, col: 3 },
    亥: { row: 3, col: 3 },
    子: { row: 3, col: 2 },
    丑: { row: 3, col: 1 },
  };

  const GRID_ORDER = [
    '巳', '午', '未', '申',
    '辰', null, null, '酉',
    '卯', null, null, '戌',
    '寅', '丑', '子', '亥',
  ];

  /** iztro 宫位索引 0=寅 … 11=丑 */
  const INDEX_TO_BRANCH = ['寅', '卯', '辰', '巳', '午', '未', '申', '酉', '戌', '亥', '子', '丑'];

  function fixIndex(i) {
    return ((i % 12) + 12) % 12;
  }

  /** 三方四正：本宫、对宫、财帛位(+4)、官禄位(+8) */
  function getSurrounded(palaceIndex) {
    const idx = fixIndex(palaceIndex);
    const opposite = fixIndex(idx + 6);
    const wealth = fixIndex(idx + 4);
    const career = fixIndex(idx + 8);
    return {
      self: idx,
      opposite,
      wealth,
      career,
      branches: {
        self: INDEX_TO_BRANCH[idx],
        opposite: INDEX_TO_BRANCH[opposite],
        wealth: INDEX_TO_BRANCH[wealth],
        career: INDEX_TO_BRANCH[career],
      },
    };
  }

  function pad2(n) {
    return String(n).padStart(2, '0');
  }

  function toDate(input) {
    const ts = Number(input);
    if (Number.isNaN(ts)) throw new Error('无效时间戳');
    return new Date(ts);
  }

  /** iztro 时辰序号：0=早子 … 11=亥，12=晚子 */
  function hourToTimeIndex(hour) {
    if (hour === 23) return 12;
    return Math.floor((hour + 1) / 2);
  }

  function formatSolarDate(date) {
    return `${date.getFullYear()}-${date.getMonth() + 1}-${date.getDate()}`;
  }

  function normalizeStar(star) {
    return {
      name: star.name,
      type: star.type || '',
      brightness: star.brightness || '',
      mutagen: star.mutagen || '',
    };
  }

  function normalizePalace(p) {
    return {
      index: p.index,
      name: p.name,
      heavenlyStem: p.heavenlyStem,
      earthlyBranch: p.earthlyBranch,
      isBodyPalace: !!p.isBodyPalace,
      isOriginalPalace: !!p.isOriginalPalace,
      majorStars: (p.majorStars || []).map(normalizeStar),
      minorStars: (p.minorStars || []).map(normalizeStar),
      adjectiveStars: (p.adjectiveStars || []).map(normalizeStar),
      changsheng12: p.changsheng12 || '',
      boshi12: p.boshi12 || '',
      decadal: p.decadal ? {
        range: p.decadal.range,
        heavenlyStem: p.decadal.heavenlyStem,
        earthlyBranch: p.decadal.earthlyBranch,
      } : null,
    };
  }

  function buildPalaceMap(palaces) {
    const map = {};
    palaces.forEach((p) => {
      map[p.earthlyBranch] = p;
    });
    return map;
  }

  function analyze(timestamp, options) {
    if (!global.iztro || !global.iztro.astro) {
      throw new Error('紫微斗数库未加载，请确认 vendor/iztro.min.js 已引入');
    }

    const opts = options || {};
    const gender = opts.gender === '女' ? '女' : '男';
    const date = toDate(timestamp);
    const solarDate = formatSolarDate(date);
    const timeIndex = hourToTimeIndex(date.getHours());

    const astrolabe = global.iztro.astro.bySolar(
      solarDate,
      timeIndex,
      gender,
      true,
      'zh-CN'
    );

    const palaces = astrolabe.palaces.map(normalizePalace);
    const palaceMap = buildPalaceMap(palaces);
    const soulPalace = palaces.find((p) => p.name === '命宫') || null;

    return {
      timestamp: Number(timestamp),
      solar: {
        year: date.getFullYear(),
        month: date.getMonth() + 1,
        day: date.getDate(),
        hour: date.getHours(),
        minute: date.getMinutes(),
        text: `${date.getFullYear()}-${pad2(date.getMonth() + 1)}-${pad2(date.getDate())} ${pad2(date.getHours())}:${pad2(date.getMinutes())}`,
        dateStr: solarDate,
      },
      lunar: { text: astrolabe.lunarDate },
      bazi: { text: astrolabe.chineseDate },
      time: astrolabe.time,
      timeRange: astrolabe.timeRange,
      timeIndex,
      gender,
      fiveElementsClass: astrolabe.fiveElementsClass,
      soul: astrolabe.soul,
      body: astrolabe.body,
      zodiac: astrolabe.zodiac,
      sign: astrolabe.sign,
      earthlyBranchOfSoulPalace: astrolabe.earthlyBranchOfSoulPalace,
      earthlyBranchOfBodyPalace: astrolabe.earthlyBranchOfBodyPalace,
      palaces,
      palaceMap,
      gridOrder: GRID_ORDER,
      soulPalace,
      geju: typeof global.ZiweiGeju !== 'undefined'
        ? global.ZiweiGeju.infer({ palaces, soulPalace, palaceMap })
        : null,
    };
  }

  const ZiweiUtil = {
    analyze,
    hourToTimeIndex,
    getSurrounded,
    fixIndex,
    BRANCH_GRID,
    GRID_ORDER,
    INDEX_TO_BRANCH,
  };

  if (typeof module !== 'undefined' && module.exports) {
    module.exports = ZiweiUtil;
  } else {
    global.ZiweiUtil = ZiweiUtil;
  }
})(typeof window !== 'undefined' ? window : global);
