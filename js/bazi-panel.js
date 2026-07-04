/**
 * 八字排盘面板逻辑
 */
const BaziPanel = (function () {
  'use strict';

  const $ = (id) => document.getElementById(id);
  const wuXingClass = { 木: 'mu', 火: 'huo', 土: 'tu', 金: 'jin', 水: 'shui' };
  let lastChengGu = null;
  let activeGender = 'male';

  function charRow(char, wuXing) {
    return `<div class="char-row">
      <span class="char">${char}</span>
      <span class="tag ${wuXingClass[wuXing]}">${wuXing}</span>
    </div>`;
  }

  function cangGanRows(pillar) {
    if (!pillar.cangGan.length) return '';
    return `<div class="canggan-block">${pillar.cangGan.map((c) =>
      `<div class="canggan-row">
        <span class="cg-gan">${c.gan}</span>
        <span class="cg-ss">(${c.shiShen})</span>
      </div>`
    ).join('')}</div>`;
  }

  function renderShenSha(shenSha) {
    if (!shenSha || shenSha.error) {
      $('shenshaBoard').innerHTML = `<div class="shensha-empty" style="grid-column:1/-1">${shenSha?.error || '神煞数据未加载'}</div>`;
      return;
    }
    $('shenshaBoard').innerHTML = shenSha.pillars.map((p) => {
      if (!p.shenSha.length) {
        return '<div class="shensha-col"><span class="shensha-empty">—</span></div>';
      }
      return `<div class="shensha-col">${p.shenSha.map((s) =>
        `<div class="shensha-item ${s.type}">${s.name}</div>`
      ).join('')}</div>`;
    }).join('');
  }

  function renderShenShaJieDu(shenShaJieDu) {
    const el = $('shenshaJieduContent');
    if (!shenShaJieDu || shenShaJieDu.error) {
      el.innerHTML = `<p class="jiedu-empty">${shenShaJieDu?.error || '暂无解读'}</p>`;
      return;
    }
    const items = shenShaJieDu.items || [];
    if (!items.length) {
      el.innerHTML = '<p class="jiedu-empty">本命局未匹配到神煞</p>';
      return;
    }
    el.innerHTML = items.map((s) =>
      `<p class="jiedu-para ${s.type}"><span class="jiedu-name">${s.name}</span>：${s.interpretation || '暂无解读'}</p>`
    ).join('');
  }

  function renderChengGu() {
    const cg = lastChengGu;
    if (!cg || cg.error) {
      $('chengGuWeight').textContent = cg?.error || '称骨数据未加载';
      $('chengGuContent').innerHTML = '';
      return;
    }
    $('chengGuWeight').innerHTML = `总骨重：<span class="weight">${cg.totalWeightText}（${cg.totalWeight}）</span>`;
    const info = activeGender === 'male' ? cg.male : cg.female;
    $('chengGuContent').innerHTML = `
      <div class="ge-jue">${info.geJue.replace(/；/g, '；<br>').replace(/。/g, '。<br>')}</div>
      ${info.explanation ? `<div class="explain">${info.explanation}</div>` : ''}
    `;
    $('tabMale').classList.toggle('active', activeGender === 'male');
    $('tabFemale').classList.toggle('active', activeGender === 'female');
  }

  function render(result) {
    $('result').classList.remove('hidden');
    $('solarText').textContent = '公历：' + result.solar.text;
    $('lunarText').textContent = result.lunar.text;

    const pillarNames = ['年柱', '月柱', '日柱', '时柱'];
    $('baziBoard').innerHTML = result.wuXing.pillars.map((p, i) => {
      const ny = result.naYin[i];
      const cg = result.cangGan.pillars[i];
      return `<div class="bazi-col">
        <div class="pillar-name">${pillarNames[i]}</div>
        <div class="bazi-chars">
          ${charRow(p.gan, p.ganWuXing)}
          ${charRow(p.zhi, p.zhiWuXing)}
        </div>
        <div class="nayin">${ny.naYin}</div>
        ${cangGanRows(cg)}
      </div>`;
    }).join('');

    renderShenSha(result.shenSha);
    renderShenShaJieDu(result.shenShaJieDu);
    lastChengGu = result.chengGu;
    renderChengGu();
  }

  function calc(timestamp) {
    const result = BaziUtil.analyze(timestamp);
    render(result);
    return result;
  }

  function init() {
    $('tabMale').addEventListener('click', () => {
      activeGender = 'male';
      renderChengGu();
    });
    $('tabFemale').addEventListener('click', () => {
      activeGender = 'female';
      renderChengGu();
    });
  }

  return { init, calc, render };
})();
