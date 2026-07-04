/**
 * 紫微斗数命盘面板
 */
const ZiweiPanel = (function () {
  'use strict';

  const $ = (id) => document.getElementById(id);
  let lastTimestamp = null;
  let lastResult = null;
  let selectedBranch = null;
  let activeGender = '男';
  let boardBound = false;

  const MUTAGEN_CLASS = { 禄: 'lu', 权: 'quan', 科: 'ke', 忌: 'ji' };
  const EVIL_STARS = new Set(['擎羊', '陀罗', '火星', '铃星']);

  function starLabel(star, level) {
    const classes = ['star-item'];
    if (level === 1) classes.push('star-l1');
    else if (level === 2) classes.push('star-l2');
    if (EVIL_STARS.has(star.name)) classes.push('star-evil');

    const mutagen = star.mutagen
      ? `<span class="star-mutagen ${MUTAGEN_CLASS[star.mutagen] || ''}">${star.mutagen}</span>`
      : '';
    const brightness = star.brightness
      ? `<span class="star-brightness">${star.brightness}</span>`
      : '';
    return `<span class="${classes.join(' ')}"><span class="star-name">${star.name}</span>${brightness}${mutagen}</span>`;
  }

  function renderStars(stars, className, level) {
    if (!stars.length) return '';
    return `<div class="${className}">${stars.map((s) => starLabel(s, level)).join('')}</div>`;
  }

  function renderPalaceCell(p, branch) {
    if (!p) return `<div class="ziwei-cell empty" data-zhi="${branch}"></div>`;

    const tags = [];
    if (p.name === '命宫') tags.push('<span class="palace-tag ming">命</span>');
    if (p.isBodyPalace) tags.push('<span class="palace-tag shen">身</span>');
    if (p.isOriginalPalace) tags.push('<span class="palace-tag laiyin">来因</span>');

    const decadal = p.decadal
      ? `<div class="palace-decadal">${p.decadal.heavenlyStem}${p.decadal.earthlyBranch} ${p.decadal.range[0]}-${p.decadal.range[1]}</div>`
      : '';

    const extras = [p.changsheng12, p.boshi12].filter(Boolean);
    const extraLine = extras.length
      ? `<div class="palace-extra">${extras.join(' · ')}</div>`
      : '';

    const adj = p.adjectiveStars.slice(0, 6);
    const moreAdj = p.adjectiveStars.length > 6
      ? `<span class="star-more">+${p.adjectiveStars.length - 6}</span>`
      : '';

    return `<div class="ziwei-cell palace-clickable${p.name === '命宫' ? ' soul-palace' : ''}${p.isBodyPalace ? ' body-palace' : ''}" data-zhi="${branch}" data-index="${p.index}" data-name="${p.name}" role="button" tabindex="0" title="点击查看三方四正">
      <div class="palace-head">
        <span class="palace-name">${p.name}</span>
        <span class="palace-ganzhi">${p.heavenlyStem}${p.earthlyBranch}</span>
        ${tags.join('')}
      </div>
      ${renderStars(p.majorStars, 'palace-major', 1)}
      ${renderStars(p.minorStars, 'palace-minor', 2)}
      ${adj.length ? `<div class="palace-adj">${adj.map((s) => starLabel(s, 0)).join('')}${moreAdj}</div>` : ''}
      ${extraLine}
      ${decadal}
    </div>`;
  }

  function renderCenterMeta(result) {
    return `
      <div class="center-title">紫微斗数</div>
      <div class="center-row"><span class="label">五行局</span>${result.fiveElementsClass}</div>
      <div class="center-row"><span class="label">命主</span>${result.soul}</div>
      <div class="center-row"><span class="label">身主</span>${result.body}</div>
      <div class="center-row"><span class="label">生肖</span>${result.zodiac}</div>
      <div class="center-row"><span class="label">星座</span>${result.sign}</div>
      <div class="center-row"><span class="label">命宫</span>${result.earthlyBranchOfSoulPalace}宫</div>
      <div class="center-row"><span class="label">身宫</span>${result.earthlyBranchOfBodyPalace}宫</div>
      <div class="center-hint">点击宫位查看三方四正</div>
    `;
  }

  function renderBoard(result) {
    const map = result.palaceMap;
    const branches = ['巳', '午', '未', '申', '辰', '酉', '卯', '戌', '寅', '丑', '子', '亥'];
    const cells = branches.map((b) => renderPalaceCell(map[b], b)).join('');
    const center = `<div class="ziwei-cell ziwei-center">${renderCenterMeta(result)}</div>`;
    $('ziweiBoard').innerHTML = cells + center;
    bindBoardEvents();
    requestAnimationFrame(() => {
      if (selectedBranch) applySurrounded(selectedBranch);
      else clearSurrounded();
    });
  }

  function getCellCenter(branch) {
    const scroller = $('ziweiBoardScroller');
    const cell = $('ziweiBoard').querySelector(`.ziwei-cell[data-zhi="${branch}"]`);
    if (!scroller || !cell) return null;
    const cellRect = cell.getBoundingClientRect();
    const scRect = scroller.getBoundingClientRect();
    return {
      x: cellRect.left + cellRect.width / 2 - scRect.left,
      y: cellRect.top + cellRect.height / 2 - scRect.top,
    };
  }

  function syncSvgSize() {
    const scroller = $('ziweiBoardScroller');
    const board = $('ziweiBoard');
    const svg = $('ziweiLines');
    if (!scroller || !board || !svg) return;
    svg.setAttribute('width', board.offsetWidth);
    svg.setAttribute('height', board.offsetHeight);
  }

  function clearSurrounded() {
    $('ziweiBoard')?.querySelectorAll('.ziwei-cell').forEach((el) => {
      el.classList.remove('sf-self', 'sf-wealth', 'sf-career', 'sf-opposite', 'sf-selected');
    });
    const svg = $('ziweiLines');
    if (svg) svg.innerHTML = '';
  }

  function drawSurroundedLines(branches) {
    syncSvgSize();
    const svg = $('ziweiLines');
    const { self, wealth, career, opposite } = branches;
    const pts = {
      self: getCellCenter(self),
      wealth: getCellCenter(wealth),
      career: getCellCenter(career),
      opposite: getCellCenter(opposite),
    };
    if (!pts.self || !pts.wealth || !pts.career || !pts.opposite) return;

    const line = (a, b, cls) =>
      `<line x1="${a.x}" y1="${a.y}" x2="${b.x}" y2="${b.y}" class="${cls}"/>`;

    svg.innerHTML = [
      line(pts.self, pts.wealth, 'sf-line sf-line-triangle'),
      line(pts.self, pts.career, 'sf-line sf-line-triangle'),
      line(pts.wealth, pts.career, 'sf-line sf-line-triangle'),
      line(pts.self, pts.opposite, 'sf-line sf-line-opposite'),
    ].join('');
  }

  function applySurrounded(branch) {
    const palace = lastResult?.palaceMap?.[branch];
    if (!palace) return;

    clearSurrounded();
    selectedBranch = branch;
    const sf = ZiweiUtil.getSurrounded(palace.index);
    const b = sf.branches;

    const board = $('ziweiBoard');
    board.querySelector(`[data-zhi="${b.self}"]`)?.classList.add('sf-self', 'sf-selected');
    board.querySelector(`[data-zhi="${b.wealth}"]`)?.classList.add('sf-wealth');
    board.querySelector(`[data-zhi="${b.career}"]`)?.classList.add('sf-career');
    board.querySelector(`[data-zhi="${b.opposite}"]`)?.classList.add('sf-opposite');

    drawSurroundedLines(b);
  }

  function togglePalace(branch) {
    if (selectedBranch === branch) {
      selectedBranch = null;
      clearSurrounded();
      return;
    }
    applySurrounded(branch);
  }

  function bindBoardEvents() {
    if (boardBound) return;
    boardBound = true;

    const board = $('ziweiBoard');
    board.addEventListener('click', (e) => {
      const cell = e.target.closest('.palace-clickable[data-zhi]');
      if (!cell) return;
      togglePalace(cell.dataset.zhi);
    });

    board.addEventListener('keydown', (e) => {
      if (e.key !== 'Enter' && e.key !== ' ') return;
      const cell = e.target.closest('.palace-clickable[data-zhi]');
      if (!cell) return;
      e.preventDefault();
      togglePalace(cell.dataset.zhi);
    });

    window.addEventListener('resize', () => {
      if (selectedBranch) applySurrounded(selectedBranch);
    });
  }

  function renderSummary(result) {
    $('solarText').textContent = '公历：' + result.solar.text;
    $('lunarText').textContent = '农历：' + result.lunar.text;
    $('baziText').textContent = '四柱：' + result.bazi.text;
    $('timeText').textContent = `时辰：${result.time}（${result.timeRange}）`;
  }

  const GEJU_LEVEL_CLASS = { 吉: 'ji', 中: 'zhong', 凶: 'xiong' };

  function renderGeju(result) {
    const el = $('gejuContent');
    if (!el) return;

    const geju = result.geju || (typeof ZiweiGeju !== 'undefined'
      ? ZiweiGeju.infer(result)
      : null);

    if (!geju || !geju.patterns.length) {
      el.innerHTML = '<p class="geju-empty">未识别到典型格局，可结合星曜亮度与大限流年进一步分析。</p>';
      return;
    }

    el.innerHTML = geju.patterns.map((p) => `
      <div class="geju-item ${GEJU_LEVEL_CLASS[p.level] || 'zhong'}">
        <div class="geju-head">
          <span class="geju-name">${p.name}</span>
          <span class="geju-level">${p.level}</span>
        </div>
        <p class="geju-summary">${p.summary}</p>
        <p class="geju-basis">${p.basis}</p>
      </div>
    `).join('');
  }

  function render(result) {
    const prevBranch = selectedBranch;
    lastResult = result;
    $('result').classList.remove('hidden');
    renderSummary(result);
    selectedBranch = prevBranch;
    renderBoard(result);
    renderGeju(result);
    $('tabMale').classList.toggle('active', activeGender === '男');
    $('tabFemale').classList.toggle('active', activeGender === '女');
  }

  function calc(timestamp) {
    lastTimestamp = timestamp;
    const result = ZiweiUtil.analyze(timestamp, { gender: activeGender });
    render(result);
    return result;
  }

  function init() {
    $('tabMale').addEventListener('click', () => {
      activeGender = '男';
      if (lastTimestamp != null) calc(lastTimestamp);
    });
    $('tabFemale').addEventListener('click', () => {
      activeGender = '女';
      if (lastTimestamp != null) calc(lastTimestamp);
    });
  }

  return { init, calc, render };
})();
