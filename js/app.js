/**
 * 主应用：Tab 切换、iframe 子页面通信（支持 file:// 直接打开）
 */
(function () {
  'use strict';

  const $ = (id) => document.getElementById(id);
  let baziFrameReady = false;
  let ziweiFrameReady = false;

  function switchMainTab(tab) {
    $('tabBazi').classList.toggle('active', tab === 'bazi');
    $('tabZiwei').classList.toggle('active', tab === 'ziwei');
    $('panelBazi').classList.toggle('hidden', tab !== 'bazi');
    $('panelZiwei').classList.toggle('hidden', tab !== 'ziwei');
  }

  function showError(msg) {
    $('error').textContent = msg;
    $('error').classList.toggle('hidden', !msg);
  }

  function postCalcToBazi(ts) {
    const frame = $('frameBazi');
    if (!frame || !frame.contentWindow) return;
    frame.contentWindow.postMessage({ type: 'calc', ts }, '*');
  }

  function postCalcToZiwei(ts) {
    const frame = $('frameZiwei');
    if (!frame || !frame.contentWindow) return;
    frame.contentWindow.postMessage({ type: 'calc', ts }, '*');
  }

  function calc() {
    showError('');
    const val = $('datetime').value;
    if (!val) {
      showError('请选择公历日期时间');
      return;
    }
    const ts = new Date(val).getTime();
    if (Number.isNaN(ts)) {
      showError('日期时间格式无效');
      return;
    }
    if (baziFrameReady) postCalcToBazi(ts);
    if (ziweiFrameReady) postCalcToZiwei(ts);
  }

  function bindEvents() {
    $('tabBazi').addEventListener('click', () => switchMainTab('bazi'));
    $('tabZiwei').addEventListener('click', () => switchMainTab('ziwei'));
    $('datetime').addEventListener('change', calc);

    $('frameBazi').addEventListener('load', () => {
      baziFrameReady = true;
      calc();
    });

    $('frameZiwei').addEventListener('load', () => {
      ziweiFrameReady = true;
      calc();
    });

    window.addEventListener('message', (e) => {
      if (e.data?.type === 'calc-error') {
        showError(e.data.message);
      }
    });
  }

  bindEvents();
  $('datetime').value = '2024-01-01T00:00:00';
})();
