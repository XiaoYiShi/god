/**
 * 农历 / 八字 / 五行 / 纳音 计算工具
 * 输入：时间戳（毫秒）
 */
(function (global) {
  'use strict';

  // ─── 基础常量 ───────────────────────────────────────────

  const TIAN_GAN = ['甲', '乙', '丙', '丁', '戊', '己', '庚', '辛', '壬', '癸'];
  const DI_ZHI = ['子', '丑', '寅', '卯', '辰', '巳', '午', '未', '申', '酉', '戌', '亥'];

  const GAN_WU_XING = {
    甲: '木', 乙: '木', 丙: '火', 丁: '火', 戊: '土',
    己: '土', 庚: '金', 辛: '金', 壬: '水', 癸: '水',
  };

  const ZHI_WU_XING = {
    子: '水', 丑: '土', 寅: '木', 卯: '木', 辰: '土', 巳: '火',
    午: '火', 未: '土', 申: '金', 酉: '金', 戌: '土', 亥: '水',
  };

  /** 地支藏干（本气→中气→余气） */
  const ZHI_CANG_GAN = {
    子: ['癸'],
    丑: ['己', '癸', '辛'],
    寅: ['甲', '丙', '戊'],
    卯: ['乙'],
    辰: ['戊', '乙', '癸'],
    巳: ['丙', '庚', '戊'],
    午: ['丁', '己'],
    未: ['己', '丁', '乙'],
    申: ['庚', '壬', '戊'],
    酉: ['辛'],
    戌: ['戊', '辛', '丁'],
    亥: ['壬', '甲'],
  };

  const WU_XING_SHENG = { 木: '火', 火: '土', 土: '金', 金: '水', 水: '木' };
  const WU_XING_KE = { 木: '土', 土: '水', 水: '火', 火: '金', 金: '木' };

  /** 六十甲子纳音（索引 0=甲子 … 59=癸亥） */
  const NA_YIN = [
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

  const LUNAR_MONTH_NAMES = [
    '正月', '二月', '三月', '四月', '五月', '六月',
    '七月', '八月', '九月', '十月', '冬月', '腊月',
  ];

  const LUNAR_DAY_NAMES = [
    '初一', '初二', '初三', '初四', '初五', '初六', '初七', '初八', '初九', '初十',
    '十一', '十二', '十三', '十四', '十五', '十六', '十七', '十八', '十九', '二十',
    '廿一', '廿二', '廿三', '廿四', '廿五', '廿六', '廿七', '廿八', '廿九', '三十',
  ];

  /** 1900-2100 农历数据（位编码） */
  const LUNAR_INFO = [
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

  /** 节气名称（0=小寒 … 23=大寒前的大寒） */
  const JIE_QI_NAMES = [
    '小寒', '大寒', '立春', '雨水', '惊蛰', '春分', '清明', '谷雨',
    '立夏', '小满', '芒种', '夏至', '小暑', '大暑', '立秋', '处暑',
    '白露', '秋分', '寒露', '霜降', '立冬', '小雪', '大雪', '冬至',
  ];

  /** 月支对应节气序号（该节气之后进入此月，仅「节」不计「气」） */
  const MONTH_JIE_QI_INDEX = [2, 4, 6, 8, 10, 12, 14, 16, 18, 20, 22, 0];
  // 寅月←立春(2), 卯月←惊蛰(4), …, 子月←大雪(22), 丑月←小寒(0)

  // ─── 工具函数 ───────────────────────────────────────────

  function mod(n, m) {
    return ((n % m) + m) % m;
  }

  function pad2(n) {
    return String(n).padStart(2, '0');
  }

  function toDate(input) {
    if (input instanceof Date) return input;
    const ts = Number(input);
    if (Number.isNaN(ts)) throw new Error('无效时间戳');
    return new Date(ts);
  }

  function ganZhiIndex(gan, zhi) {
    const g = TIAN_GAN.indexOf(gan);
    const z = DI_ZHI.indexOf(zhi);
    if (g < 0 || z < 0) throw new Error(`无效干支: ${gan}${zhi}`);
    for (let i = 0; i < 60; i++) {
      if (i % 10 === g && i % 12 === z) return i;
    }
    throw new Error(`无效干支组合: ${gan}${zhi}`);
  }

  function indexToGanZhi(index) {
    return TIAN_GAN[mod(index, 10)] + DI_ZHI[mod(index, 12)];
  }

  // ─── 节气计算（寿星天文历简化公式，1900-2100） ───────────

  const JIE_QI_MONTH = [
    1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6,
    7, 7, 8, 8, 9, 9, 10, 10, 11, 11, 12, 12,
  ];

  function calcJieQi(year, index) {
    const offsets = [
      6.11, 20.84, 4.6295, 19.4599, 6.3826, 21.4155,
      5.59, 20.888, 6.318, 21.86, 6.5, 22.2,
      7.928, 23.65, 8.35, 23.95, 8.44, 23.822,
      9.098, 24.218, 8.218, 23.08, 7.9, 22.6,
    ];
    const y = year >= 2000 ? year - 2000 : year - 1900;
    let day = y * 0.2422 + offsets[index] - Math.floor(y / 4);
    if (index === 0) {
      day = y * 0.2422 + 6.11 - Math.floor((y - 1) / 4);
    }
    const m = JIE_QI_MONTH[index];
    let d = Math.floor(day);
    let h = Math.floor((day - d) * 24);
    let min = Math.floor(((day - d) * 24 - h) * 60);
    if (min >= 60) { h++; min -= 60; }
    if (h >= 24) { d++; h -= 24; }
    return new Date(year, m - 1, d, h, min, 0);
  }

  function getJieQiDate(year, index) {
    return calcJieQi(year, index);
  }

  // ─── 农历转换 ───────────────────────────────────────────

  function lunarLeapMonth(year) {
    return LUNAR_INFO[year - 1900] & 0xf;
  }

  function lunarLeapDays(year) {
    if (lunarLeapMonth(year)) {
      return (LUNAR_INFO[year - 1900] & 0x10000) ? 30 : 29;
    }
    return 0;
  }

  function lunarMonthDays(year, month) {
    return (LUNAR_INFO[year - 1900] & (0x10000 >> month)) ? 30 : 29;
  }

  function lunarYearDays(year) {
    let sum = 348;
    const info = LUNAR_INFO[year - 1900];
    for (let i = 0x8000; i > 0x8; i >>= 1) {
      sum += info & i ? 1 : 0;
    }
    return sum + lunarLeapDays(year);
  }

  /** 公历 → 农历 */
  function solarToLunar(date) {
    const d = toDate(date);
    const y = d.getFullYear();
    if (y < 1900 || y > 2100) {
      throw new Error('农历转换仅支持 1900-2100 年');
    }

    let offset = Math.floor((Date.UTC(y, d.getMonth(), d.getDate()) - Date.UTC(1900, 0, 31)) / 86400000);

    let lunarYear = 1900;
    let daysInYear;
    while (lunarYear <= 2100) {
      daysInYear = lunarYearDays(lunarYear);
      if (offset < daysInYear) break;
      offset -= daysInYear;
      lunarYear++;
    }

    const leap = lunarLeapMonth(lunarYear);
    let isLeap = false;
    let lunarMonth = 1;

    for (let m = 1; m <= 12; m++) {
      let daysInMonth = lunarMonthDays(lunarYear, m);
      if (leap > 0 && m === leap + 1 && !isLeap) {
        --m;
        isLeap = true;
        daysInMonth = lunarLeapDays(lunarYear);
      }
      if (offset < daysInMonth) break;
      offset -= daysInMonth;
      if (isLeap && m === leap + 1) isLeap = false;
      else lunarMonth++;
    }

    const lunarDay = offset + 1;
    const monthName = (isLeap ? '闰' : '') + LUNAR_MONTH_NAMES[lunarMonth - 1];
    const dayName = LUNAR_DAY_NAMES[lunarDay - 1];

    return {
      lunarYear,
      lunarMonth,
      lunarDay,
      isLeapMonth: isLeap,
      monthName,
      dayName,
      text: `${lunarYear}年${monthName}${dayName}`,
      hour: d.getHours(),
      minute: d.getMinutes(),
      second: d.getSeconds(),
      solarYear: y,
      solarMonth: d.getMonth() + 1,
      solarDay: d.getDate(),
    };
  }

  // ─── 八字计算 ───────────────────────────────────────────

  /** 获取八字用的年（以立春为界） */
  function getBaziYear(date) {
    const d = toDate(date);
    let year = d.getFullYear();
    const liChun = getJieQiDate(year, 2);
    if (d < liChun) year -= 1;
    return year;
  }

  /** 年柱 */
  function getYearPillar(date) {
    const year = getBaziYear(date);
    const gan = TIAN_GAN[mod(year - 4, 10)];
    const zhi = DI_ZHI[mod(year - 4, 12)];
    return gan + zhi;
  }

  /** 获取八字月序（寅月=0 … 丑月=11）：取最近一个已过的「节」 */
  function getMonthIndex(date) {
    const d = toDate(date);
    const baseYear = d.getFullYear();
    let monthIndex = 11;
    let latestJieQi = null;

    for (let yearOffset = -1; yearOffset <= 1; yearOffset++) {
      const yr = baseYear + yearOffset;
      for (let i = 0; i < 12; i++) {
        const jqIdx = MONTH_JIE_QI_INDEX[i];
        const jqDate = getJieQiDate(yr, jqIdx);
        if (d >= jqDate && (!latestJieQi || jqDate > latestJieQi)) {
          latestJieQi = jqDate;
          monthIndex = i;
        }
      }
    }
    return monthIndex;
  }

  /** 月柱（以十二「节」为界，年上起月） */
  function getMonthPillar(date) {
    const monthIndex = getMonthIndex(date);
    const monthZhi = DI_ZHI[mod(monthIndex + 2, 12)]; // 寅=2
    const yearGan = getYearPillar(date)[0];
    const yearGanIdx = TIAN_GAN.indexOf(yearGan);
    // 甲己丙作首，乙庚戊为头，丙辛寻庚起，丁壬壬位流，戊癸甲寅好追求
    const monthGanStart = [2, 4, 6, 8, 0][mod(yearGanIdx, 5)];
    const monthGan = TIAN_GAN[mod(monthGanStart + monthIndex, 10)];
    return monthGan + monthZhi;
  }

  /** 日柱（以 0 点为界；子时 23:00 起算时柱） */
  function getDayPillar(date) {
    const d = toDate(date);
    // 基准：2000-01-01 = 戊午日
    const ref = new Date(2000, 0, 1);
    const refGan = 4;
    const refZhi = 6;
    const days = Math.floor(
      (Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()) -
        Date.UTC(ref.getFullYear(), ref.getMonth(), ref.getDate())) / 86400000
    );
    const gan = TIAN_GAN[mod(refGan + days, 10)];
    const zhi = DI_ZHI[mod(refZhi + days, 12)];
    return gan + zhi;
  }

  /** 时柱 */
  function getHourPillar(date) {
    const d = toDate(date);
    const hour = d.getHours();
    // 子时 23:00-00:59
    let hourZhiIdx;
    if (hour >= 23 || hour < 1) hourZhiIdx = 0;
    else hourZhiIdx = Math.floor((hour + 1) / 2);

    const dayGan = getDayPillar(date)[0];
    const dayGanIdx = TIAN_GAN.indexOf(dayGan);
    // 日上起时：甲己还加甲…
    const hourGanStart = [0, 2, 4, 6, 8][mod(dayGanIdx, 5)];
    const hourGan = TIAN_GAN[mod(hourGanStart + hourZhiIdx, 10)];
    const hourZhi = DI_ZHI[hourZhiIdx];
    return hourGan + hourZhi;
  }

  /** 由农历日期推算八字（需配合时辰；默认用 solar 时间戳中的时分） */
  function lunarToSolar(lunarYear, lunarMonth, lunarDay, hour, minute, second, isLeapMonth) {
    if (lunarYear < 1900 || lunarYear > 2100) {
      throw new Error('农历转换仅支持 1900-2100 年');
    }
    let offset = 0;
    for (let y = 1900; y < lunarYear; y++) offset += lunarYearDays(y);

    const leap = lunarLeapMonth(lunarYear);
    for (let m = 1; m < lunarMonth; m++) {
      offset += lunarMonthDays(lunarYear, m);
      if (leap > 0 && m === leap) offset += lunarLeapDays(lunarYear);
    }
    if (isLeapMonth) {
      if (leap !== lunarMonth) throw new Error('该年无此闰月');
      offset += lunarMonthDays(lunarYear, lunarMonth);
    }
    offset += lunarDay - 1;

    const base = new Date(1900, 0, 31, hour || 0, minute || 0, second || 0);
    base.setDate(base.getDate() + offset);
    return base;
  }

  function buildBazi(date) {
    const year = getYearPillar(date);
    const month = getMonthPillar(date);
    const day = getDayPillar(date);
    const hour = getHourPillar(date);
    return {
      year,
      month,
      day,
      hour,
      text: `${year} ${month} ${day} ${hour}`,
      pillars: [
        { name: '年柱', ganZhi: year },
        { name: '月柱', ganZhi: month },
        { name: '日柱', ganZhi: day },
        { name: '时柱', ganZhi: hour },
      ],
    };
  }

  // ─── 五行 ───────────────────────────────────────────────

  function ganZhiWuXing(ganZhi) {
    const gan = ganZhi[0];
    const zhi = ganZhi[1];
    return {
      ganZhi,
      gan,
      zhi,
      ganWuXing: GAN_WU_XING[gan],
      zhiWuXing: ZHI_WU_XING[zhi],
    };
  }

  function baziWuXing(bazi) {
    const pillars = (bazi.pillars || [
      { name: '年柱', ganZhi: bazi.year },
      { name: '月柱', ganZhi: bazi.month },
      { name: '日柱', ganZhi: bazi.day },
      { name: '时柱', ganZhi: bazi.hour },
    ]).map((p) => ({
      name: p.name,
      ...ganZhiWuXing(p.ganZhi),
    }));

    const allChars = pillars.flatMap((p) => [
      { pillar: p.name, char: p.gan, type: '天干', wuXing: p.ganWuXing },
      { pillar: p.name, char: p.zhi, type: '地支', wuXing: p.zhiWuXing },
    ]);

    return { pillars, chars: allChars };
  }

  // ─── 纳音 ───────────────────────────────────────────────

  function ganZhiNaYin(ganZhi) {
    const idx = ganZhiIndex(ganZhi[0], ganZhi[1]);
    return {
      ganZhi,
      naYin: NA_YIN[idx],
      index: idx,
    };
  }

  function baziNaYin(bazi) {
    const keys = ['year', 'month', 'day', 'hour'];
    const names = ['年柱', '月柱', '日柱', '时柱'];
    return keys.map((k, i) => ({
      name: names[i],
      ...ganZhiNaYin(bazi[k]),
    }));
  }

  // ─── 藏干 / 十神 ─────────────────────────────────────────

  function isYangGan(gan) {
    return TIAN_GAN.indexOf(gan) % 2 === 0;
  }

  /** 以日干为基准，推算十神 */
  function getShiShen(dayGan, targetGan) {
    const dayWx = GAN_WU_XING[dayGan];
    const targetWx = GAN_WU_XING[targetGan];
    const sameYinYang = isYangGan(dayGan) === isYangGan(targetGan);

    if (dayWx === targetWx) return sameYinYang ? '比肩' : '劫财';
    if (WU_XING_SHENG[dayWx] === targetWx) return sameYinYang ? '食神' : '伤官';
    if (WU_XING_KE[dayWx] === targetWx) return sameYinYang ? '偏财' : '正财';
    if (WU_XING_KE[targetWx] === dayWx) return sameYinYang ? '七杀' : '正官';
    if (WU_XING_SHENG[targetWx] === dayWx) return sameYinYang ? '偏印' : '正印';
    return '';
  }

  function baziCangGan(bazi) {
    const dayGan = bazi.day[0];
    const keys = ['year', 'month', 'day', 'hour'];
    const names = ['年柱', '月柱', '日柱', '时柱'];

    const pillars = keys.map((k, i) => {
      const zhi = bazi[k][1];
      const stems = ZHI_CANG_GAN[zhi] || [];
      return {
        name: names[i],
        zhi,
        ganZhi: bazi[k],
        cangGan: stems.map((gan) => ({
          gan,
          wuXing: GAN_WU_XING[gan],
          shiShen: getShiShen(dayGan, gan),
        })),
      };
    });

    return { dayGan, pillars };
  }

  // ─── 神煞 ───────────────────────────────────────────────

  /** 全部神煞类型及吉凶属性：ji=吉, zhong=中性, xiong=凶 */
  const SHEN_SHA_TYPES = {
    天乙: 'ji', 太极: 'ji', 天德: 'ji', 月德: 'ji', 德秀: 'ji',
    天德合: 'ji', 月德合: 'ji', 福星: 'ji', 文昌: 'ji', 学堂: 'ji',
    词馆: 'ji', 国印: 'ji', 将星: 'ji', 金舆: 'ji', 天医: 'ji',
    禄神: 'ji', 天赦: 'ji', 红鸾: 'ji', 天喜: 'ji', 天厨: 'ji',
    驿马: 'zhong', 华盖: 'zhong', 魁罡: 'zhong', 金神: 'zhong',
    空亡: 'zhong', 童子: 'zhong', 十灵: 'zhong', 红艳: 'zhong',
    流霞: 'zhong', 桃花: 'zhong',
    五鬼: 'xiong', 天罗: 'xiong', 地网: 'xiong', 羊刃: 'xiong',
    飞刃: 'xiong', 血刃: 'xiong', 八专: 'xiong', 九丑: 'xiong',
    劫煞: 'xiong', 灾煞: 'xiong', 元辰: 'xiong', 孤辰: 'xiong',
    寡宿: 'xiong', 亡神: 'xiong', 十恶大败: 'xiong', 孤鸾: 'xiong',
    阴差阳错: 'xiong', 四废: 'xiong', 丧门: 'xiong', 吊客: 'xiong',
    披麻: 'xiong',
  };

  const SHEN_SHA_ALL = Object.keys(SHEN_SHA_TYPES);

  function getShenShaData() {
    if (typeof ShenShaData !== 'undefined') return ShenShaData;
    if (typeof require !== 'undefined') {
      try {
        return require('./shensha-data.js');
      } catch (e) {
        throw new Error('请先引入 shensha-data.js');
      }
    }
    throw new Error('请先引入 shensha-data.js');
  }

  function getShenShaJieDuData() {
    if (typeof ShenShaJieDu !== 'undefined') return ShenShaJieDu.SHEN_SHA_JIEDU;
    if (typeof require !== 'undefined') {
      try {
        return require('./shensha-jiedu.js').SHEN_SHA_JIEDU;
      } catch (e) {
        return {};
      }
    }
    return {};
  }

  function baziToArray(bazi) {
    return [
      bazi.year[0], bazi.year[1],
      bazi.month[0], bazi.month[1],
      bazi.day[0], bazi.day[1],
      bazi.hour[0], bazi.hour[1],
    ];
  }

  function wrapShenShaItem(name, jieDuMap) {
    const type = SHEN_SHA_TYPES[name] || 'zhong';
    return {
      name,
      type,
      typeLabel: { ji: '吉', zhong: '中性', xiong: '凶' }[type],
      interpretation: (jieDuMap && jieDuMap[name]) || '',
    };
  }

  /** 根据八字获取神煞（逐柱匹配，涵盖全部神煞类型） */
  function baziShenSha(bazi, options) {
    const { isMale = true, withInterpretation = true } = options || {};
    const { queryShenSha } = getShenShaData();
    const jieDuMap = withInterpretation ? getShenShaJieDuData() : null;
    const baziArr = baziToArray(bazi);
    const nianNaYin = ganZhiNaYin(bazi.year).naYin;
    const keys = ['year', 'month', 'day', 'hour'];
    const names = ['年柱', '月柱', '日柱', '时柱'];
    const witches = [1, 2, 3, 4];

    const pillars = keys.map((k, i) => {
      const ganZhi = bazi[k];
      const matched = queryShenSha(ganZhi, baziArr, isMale, witches[i], nianNaYin);
      return {
        name: names[i],
        ganZhi,
        shenSha: matched.map((n) => wrapShenShaItem(n, jieDuMap)),
      };
    });

    return {
      allTypes: SHEN_SHA_ALL.map((n) => wrapShenShaItem(n, jieDuMap)),
      pillars,
    };
  }

  /** 根据八字获取神煞解读（去重，按四柱出现顺序） */
  function baziShenShaJieDu(bazi, options) {
    const shenSha = baziShenSha(bazi, { ...options, withInterpretation: true });
    const seen = new Set();
    const items = [];
    shenSha.pillars.forEach((p) => {
      p.shenSha.forEach((s) => {
        if (seen.has(s.name)) return;
        seen.add(s.name);
        items.push({
          name: s.name,
          type: s.type,
          typeLabel: s.typeLabel,
          interpretation: s.interpretation,
        });
      });
    });
    return { items };
  }

  // ─── 袁天罡称骨 ─────────────────────────────────────────

  const CHINESE_DIGIT = ['零', '一', '二', '三', '四', '五', '六', '七', '八', '九'];

  function getChengguData() {
    if (typeof ChengguData !== 'undefined') return ChengguData;
    if (typeof require !== 'undefined') {
      try {
        return require('./chenggu-data.js');
      } catch (e) {
        throw new Error('请先引入 chenggu-data.js');
      }
    }
    throw new Error('请先引入 chenggu-data.js');
  }

  /** 将「钱」为单位的骨重转为中文键名，如 39 → 三两九钱 */
  function qianToWeightKey(totalQian) {
    const liang = Math.floor(totalQian / 10);
    const qian = totalQian % 10;
    if (qian === 0) return `${CHINESE_DIGIT[liang]}两`;
    return `${CHINESE_DIGIT[liang]}两${CHINESE_DIGIT[qian]}钱`;
  }

  function qianToWeightText(qian) {
    const liang = Math.floor(qian / 10);
    const qianPart = qian % 10;
    if (liang === 0) return `${CHINESE_DIGIT[qianPart]}钱`;
    if (qianPart === 0) return `${CHINESE_DIGIT[liang]}两`;
    return `${CHINESE_DIGIT[liang]}两${CHINESE_DIGIT[qianPart]}钱`;
  }

  function buildGenderFortune(data, key, isMale) {
    const geJueMap = isMale ? data.MAN : data.WOMAN;
    const detailMap = isMale ? data.DETAIL_MAN : data.DETAIL_WOMAN;
    const fallbackGeJue = isMale ? null : data.MAN[key];
    const fallbackDetail = isMale ? null : data.DETAIL_MAN[key];
    return {
      gender: isMale ? '男' : '女',
      geJue: geJueMap[key] || fallbackGeJue || '（此骨重暂无女命歌诀，可参考男命）',
      explanation: detailMap[key] || fallbackDetail || '',
    };
  }

  /** 根据八字 + 农历计算袁天罡称骨 */
  function calcChengGu(bazi, lunar) {
    const data = getChengguData();
    const yearIdx = ganZhiIndex(bazi.year[0], bazi.year[1]);
    const hourZhiIdx = DI_ZHI.indexOf(bazi.hour[1]);
    const month = lunar.lunarMonth;
    const day = lunar.lunarDay;

    const yearQian = data.YEAR[yearIdx];
    const monthQian = data.MONTH[month - 1];
    const dayQian = data.DAY[day - 1];
    const hourQian = data.HOUR[hourZhiIdx];
    const totalQian = yearQian + monthQian + dayQian + hourQian;
    const weightKey = qianToWeightKey(totalQian);

    return {
      totalQian,
      totalWeight: weightKey,
      totalWeightNum: totalQian / 10,
      totalWeightText: `${(totalQian / 10).toFixed(1)}两`,
      breakdown: {
        year: {
          name: '年骨',
          ganZhi: bazi.year,
          qian: yearQian,
          weight: qianToWeightText(yearQian),
        },
        month: {
          name: '月骨',
          lunarMonth: month,
          monthName: lunar.monthName || LUNAR_MONTH_NAMES[month - 1],
          qian: monthQian,
          weight: qianToWeightText(monthQian),
        },
        day: {
          name: '日骨',
          lunarDay: day,
          dayName: lunar.dayName || LUNAR_DAY_NAMES[day - 1],
          qian: dayQian,
          weight: qianToWeightText(dayQian),
        },
        hour: {
          name: '时骨',
          zhi: bazi.hour[1],
          ganZhi: bazi.hour,
          qian: hourQian,
          weight: qianToWeightText(hourQian),
        },
      },
      male: buildGenderFortune(data, weightKey, true),
      female: buildGenderFortune(data, weightKey, false),
    };
  }

  // ─── 对外 API ───────────────────────────────────────────

  const BaziUtil = {
    /** 1. 根据时间戳计算农历 */
    getLunarFromTimestamp(timestamp) {
      return solarToLunar(timestamp);
    },

    /** 2a. 根据时间戳计算八字 */
    getBaziFromTimestamp(timestamp) {
      return buildBazi(toDate(timestamp));
    },

    /** 2b. 根据农历时间计算八字 */
    getBaziFromLunar(lunar) {
      const {
        lunarYear, lunarMonth, lunarDay,
        hour = 0, minute = 0, second = 0,
        isLeapMonth = false,
      } = lunar;
      const solar = lunarToSolar(lunarYear, lunarMonth, lunarDay, hour, minute, second, isLeapMonth);
      const bazi = buildBazi(solar);
      return { ...bazi, solarDate: solar.toISOString(), lunar };
    },

    /** 3. 根据八字转换每个字的五行 */
    getWuXing(bazi) {
      return baziWuXing(bazi);
    },

    /** 4. 根据八字转换纳音 */
    getNaYin(bazi) {
      return baziNaYin(bazi);
    },

    /** 6. 根据八字获取藏干（含十神，以日干为基准） */
    getCangGan(bazi) {
      return baziCangGan(bazi);
    },

    /** 7. 根据八字获取神煞（含全部类型逐柱匹配） */
    getShenSha(bazi, options) {
      return baziShenSha(bazi, options);
    },

    /** 7a. 根据八字获取神煞解读（按柱、按出现顺序） */
    getShenShaJieDu(bazi, options) {
      return baziShenShaJieDu(bazi, options);
    },

    /** 8. 根据八字计算袁天罡称骨（需配合农历月日） */
    getChengGu(bazi, lunar) {
      return calcChengGu(bazi, lunar);
    },

    /** 5a. 根据时间戳计算称骨（自动推算八字与农历） */
    getChengGuFromTimestamp(timestamp) {
      const date = toDate(timestamp);
      const lunar = solarToLunar(date);
      const bazi = buildBazi(date);
      return { ...calcChengGu(bazi, lunar), bazi, lunar };
    },

    /** 一站式：时间戳 → 农历 + 八字 + 五行 + 纳音 + 称骨 */
    analyze(timestamp) {
      const date = toDate(timestamp);
      const lunar = solarToLunar(date);
      const bazi = buildBazi(date);
      const wuXing = baziWuXing(bazi);
      const naYin = baziNaYin(bazi);
      const cangGan = baziCangGan(bazi);
      let shenSha;
      let shenShaJieDu;
      try {
        shenSha = baziShenSha(bazi, { isMale: true });
        shenShaJieDu = baziShenShaJieDu(bazi, { isMale: true });
      } catch (e) {
        shenSha = { error: e.message, pillars: [] };
        shenShaJieDu = { error: e.message, pillars: [] };
      }
      let chengGu;
      try {
        chengGu = calcChengGu(bazi, lunar);
      } catch (e) {
        chengGu = { error: e.message };
      }
      return {
        timestamp: Number(timestamp),
        solar: {
          year: date.getFullYear(),
          month: date.getMonth() + 1,
          day: date.getDate(),
          hour: date.getHours(),
          minute: date.getMinutes(),
          second: date.getSeconds(),
          text: `${date.getFullYear()}-${pad2(date.getMonth() + 1)}-${pad2(date.getDate())} ${pad2(date.getHours())}:${pad2(date.getMinutes())}:${pad2(date.getSeconds())}`,
        },
        lunar,
        bazi,
        wuXing,
        naYin,
        cangGan,
        shenSha,
        shenShaJieDu,
        chengGu,
      };
    },

    // 暴露常量，便于外部引用
    TIAN_GAN,
    DI_ZHI,
    GAN_WU_XING,
    ZHI_WU_XING,
    ZHI_CANG_GAN,
    SHEN_SHA_TYPES,
    SHEN_SHA_ALL,
    NA_YIN,
    getShiShen,
  };

  if (typeof module !== 'undefined' && module.exports) {
    module.exports = BaziUtil;
  } else {
    global.BaziUtil = BaziUtil;
  }
})(typeof window !== 'undefined' ? window : global);
