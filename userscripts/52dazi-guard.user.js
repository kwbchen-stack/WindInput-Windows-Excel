// ==UserScript==
// @name         我爱打字网 · 成绩防护与录制
// @namespace    kwbchen-stack
// @version      2.0
// @description  拦截「已经完成后」的重复完成（会把用时变成时间戳、速度变 0.00）；并录制按键/输入法/焦点/站点计时状态，计时异常时给出红色提示并可复制记录。事件驱动，不轮询。
// @icon         data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAYAAACqaXHeAAAJrUlEQVR4AexYW2xcVxXdMzW0UmMqgaWqFR8YgWoZpEAfbpKWSv0AJCKH5lH3EQmExA+iDeKHxhA0loIfaVpBhajUCpWPqPmIDUnqtP3hUaAVpAQVUIchSoXSVI3t2GNnEluxse/ZrHXm3pk7d2Z85ml71Mfds+8+59y991pnn32vE5cP+H8fEvABLwD5sALWowK2PjXTte3w3MA9T88l73lqNnnv03MDHFuPXNasAghw2+H0wNbD6WRMYykRk1BjulW12xiT4Bjn7BoQtFZkNJUAgt5yaBqgZ5JqNAWwCQFgaDFqcKs5oQ2DhCTESGrLkzPJbYdAWJPJaDgBW4dmugh6y8h0Uj2DnRbstHaLimgItNtGZYiXUE9T9EWf9C0N/q8hBDCxLcNTA3ePTCVNzEsBaQJgs6CNv9PQQhKsxs5bDVKgVQttPC+K8WA9ZrthJzRuUncPTyUZizEbwUXNBGwdutjVA9A9Q5NJT1ZSSDKhRruhBWcauamwrFXwP8FAcxyWUAO61DjfbVQTJraSYmzmcAdyQcCarqoIYKCewYmBnqGJ5AobmZqE4kxbMD5IkIBEVIzhdit2EloUtrHjDZ0XEI4Gep3EUncNTiSZG3NEoIovJwF0eOfB9wfu+snFZNxvZACB8tYsOFu+Sg5gA2TOXut5kIENiaOBMtce5MzcXUw4CZCgkSlfWSIm18iyZ7vQ3jDz3cguEUMDrZ8A7mgItLSa7WDAWQEod7Ggw2eaJMDG+ZeNPu/A7/5bACdZ2NBKaYIvNR6s3wjzUQKidgUVgMaGLq65Lt9adhRw1HYSICh3Q/DQlgTolrKjiCO2kwADwJYEaJ75VrMjeItMJwEET+Atq4sgFw44CWDZkwBqSwKOQyvZhXCLLTcBLH2CRiPk2Q/AZ7s/Pjc2+Hwx5MKRigjAh4Ao3vtWA7DVLWIXwi22nAQIABuCbVVdjLlgxEmAQflbEvA5bHXE/viNcRnuu0VeO/AZSR7qkrchzdZ/PPBZGULMjk1xfKThu4SbUya/ArQlDCcB2XLPBlEGQS+wGkGp9++4WXbccZN0tLeVcN+coY7262zMJ3pvRgB0I39TmI/Nl3n6+WHBqpeTAJ59hBCr6RTHQUP6S13tqwZo5iRj27y4KZG87DjydMV3ExB1HrHbb8i7mLmyJD8d+48Mvvi2Fd5zjElQ065njs/TD/1RGLtocyL5cd1qks++zCqNllfEDj/23Pg5+fGv/inDR5NWeM8xrqGmXc8cn6cf+gukmvyCZ8LaSYCgjExwpnzwgW0bZNjbetzXmZ+TAKO6ZEnwz5iBDmzqMOZNNxQ3wmAs0KXWVzMXXYv80PcUbwNFOmo1bnwtS+F4pe6dBIjRRTY9RIFf/NsfzxhYz9t5t3u/3CkHv7VZ+h/9nBXec4wrqGnXM8fn6Yf+coJcyuZnzGJuXZkbJwGqZkEZBOVfSof9dnzsevn+ni750d7PW+E9x7iGmnY9c3yefugvEPaAUnlxHJu0EKwrp90EiE7TmXLnwyT4dtgxOzQ7dT2dns/SB33RNzXt6DjnKDnwfj5h26iZ5prVxE2AZ86DSVH/7DNAzkbQsHN2aHbqejo9n6UP+qJvatrRcc5RCvJhpUKC/DCH3LmqvDgJwKPv5BofnUNyNknBgnW9wvngXiBBfuhf77hycxKgxrxunfqvQoNjELbDAaIdmnPBWKA5FkgwFuhgnDoYCzTHKFE7mk/YtrnzoVXESYC0tf0VjlBV6AIkAWVfaOe9s0OzU9fT6fksfdAXPVPTjo5zLivIy98UjeTH3LNryv86CTj/bM8kdvysotwV5WW1JQGBYYdds0OzU9fT6fksfdAXfVPTjo5zjhLNJ2Sftblz0SriJIDPeqoncuAB2gbxNedLSWZhWX5+/Kz9m4AdvFahD/oqFYNjZfNCzpx3SUUExDQ2pkF5UauiKAx888MIqsQ19qcL0v/Lf9i/CdjBaxX6oK8SIeyQzSuUT95eGbMLHD8VEfDeC/eeQdWfZoNRBMP7FT1BhPaVa17JEJOz10qO1zJYzhdj5/NRm0/W1tPvvXD/mUpiVUQAHRmjz2DbheUvJMFvPH/4V5rTRfLYA7fJ8Le/YD+J2cBqFfqgr6IAGGDsfD6oRuRFWwW5Yr6Sq2ICLr6ro3CO9yrcoyEKSgK2JI6ek7E3JmU687+CeDfd+BF5fOdt9pOYDaxWoQ/6CjtnLMZMvHgOw4X5wPrvxflLxzBR0VUxAfLa/Ssx1UGDnUcQUV9PzS3Kvuf/LZsf/7Pc+s3fyy3f+J3Vt/q6Gfbmfa/LvueScimzlC17uxn4J3qr9aCM9pU+lyUoqZwAPPz+YvqIqJ624FlxIAG2bCD7zCRzRK6VXlURQGY1Zr4nPGu5twGZQE2su+15sZh+hzlWCp7rqiMAT0wd+eppz+jP/G6LVqBiLCFZTXLWyX5m4shXziDFqq6qCaD36fZP/ABl/zcLNnQM1svGZvz90qaO/cytWqmJAHn+zuW2uHkQJODvbew8SUBk2PwVNkrcgI/sx1LOtutC63ls0LjqnJ9Zjnm7mRNjViu1EYAoE0e3vxtT2WmMLuMcWNAKMGrQEzBvABY7g3HaCp3r0piVrI2jY+z6mueveZ634zJysU5r+KmZAMa6dOxrbwDeIxY0wFATtAI8tl+U4Pxx8XVD5z15ZHa09y/MpVapiwAGnT22/dciussYs2RBoqwtSOhm2fCLWOaB9Nj2k8yhHqmbAAZPj/Yej8dj9xk1F/LgRWAjV4WgF6BUGmRfkBW5Lz22o27wzL0hBNARSHjTiy99UYx5FYihCBrg7TEAGZFjgYoRrsseE4ms14jtz4u8yhjpE71vMmYjpGEEMJkro32zc23LvdjpQ4KGaAgeWgkeOm+jHApskFVgF8+jsp6ciy/1MgZjNUoaSoBNarTPyxzftd/zzNdBwnkD8GrBBSCDt0GhzXVYb3ee6wPSoM9LTHdnTux8otqvPJuP46fxBPgBr760+6XMiV2dMdF+gLgMDgQaGAGPpGCTw3bRvEhaPG9/5uTuzsvHd/3Gd9tw1TQCgkwzJ/eMxLylT4t6g0A/j1KGwoW3BO/zgsrgq1IVa2Tk+o96n8qMP4ijFHhqjm46AUw78/LeuSvjfQdUlztRBsOqBiBRCVnAotD4mTeqIyLLnVfH9/RPj/bN89lmy5oQEIC4Ov7ozNVTD/2wbVE+KWq+i/G3cAzeEqOPcWzhVF8/12B8za41JSBANffbvsz8yw8/O3+q7/aFVx6+ff6Vh37BsWB+LfW6ELCWAF2xWp4AF0DX/P8BAAD//03szywAAAAGSURBVAMAePZkgEWJwfwAAAAASUVORK5CYII=
// @icon64       data:image/png;base64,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
// @match        *://www.52dazi.cn/*
// @match        *://52dazi.cn/*
// @run-at       document-start
// @grant        none
// @updateURL    https://raw.githubusercontent.com/kwbchen-stack/windinput-windows-excel/main/userscripts/52dazi-guard.user.js
// @downloadURL  https://raw.githubusercontent.com/kwbchen-stack/windinput-windows-excel/main/userscripts/52dazi-guard.user.js
// ==/UserScript==
(function () {
  'use strict';

  var GRAY = '#455a64', GREEN = '#2e7d32', RED = '#c62828', ORANGE = '#ef6c00';
  var MAX_LOG = 600;          // 环形缓冲：最近 600 条事件
  var SAVE_KEY = 'wind_dump_last';
  var VERSION = '2.0';
  var ICON = 'data:image/png;base64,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';

  function createGuard(store, log, onBlocked, onAnomaly) {
    // 包一层 store.commit：只拦「状态已是 finished 时又来的 racing/finish」。
    // 站点每次非组合状态的按键松开都会判一次「是否打完」，且没有「已完成」判断；
    // 第二次完成时 start 已被清零，会把 Date.now() 整个加进用时。拦掉第二次，用时仍是第一次算出的真实值。
    var origCommit = store.commit;
    store.commit = function (type) {
      if (type === 'racing/finish') {
        var r = store.state.racing || {};
        var before = { status: r.status, start: r.start, time: r.time };
        if (before.status === 'finished') {
          log({ k: 'guard', msg: '拦截重复完成', before: before });
          onBlocked(before);
          return;
        }
        var ret = origCommit.apply(store, arguments);
        var after = { status: r.status, start: r.start, time: r.time };
        log({ k: 'finish', before: before, after: after });
        // 第一次完成时 start 就是 0（开局没记到开始时间）或用时离谱：拦不了，只能报警，别上传这一局。
        if (!(before.start > 0) || !(after.time >= 0 && after.time < 1e9)) {
          onAnomaly(before, after);
        }
        return ret;
      }
      return origCommit.apply(store, arguments);
    };
    return function restore() { store.commit = origCommit; };
  }

  function createRecorder() {
    var buf = [];
    var t0 = Date.now();
    function log(o) {
      o.t = Date.now() - t0;                  // 相对页面加载的毫秒
      buf.push(o);
      if (buf.length > MAX_LOG) buf.shift();
    }
    function dump(extra) {
      return JSON.stringify({
        ua: navigator.userAgent, url: location.href, at: new Date().toString(),
        extra: extra || null, events: buf.slice()
      });
    }
    return { log: log, dump: dump };
  }

  function install(win, doc, store) {
    var rec = createRecorder();
    var blocked = 0;
    var badge = null;
    var fadeTimer = 0;
    var lastExtra = null;   // 异常时带进复制内容，由你点提示才复制，不自动改剪贴板

    function ui(text, color) {
      try {
        if (!badge) {
          badge = doc.createElement('div');
          badge.style.cssText = 'position:fixed;right:8px;bottom:8px;z-index:2147483647;padding:3px 10px 3px 6px;' +
            'font:12px/1.4 sans-serif;color:#fff;border-radius:4px;cursor:pointer;opacity:.9;max-width:60vw;' +
            'display:flex;align-items:center;gap:6px;transition:opacity .3s';
          badge.title = '成绩防护与录制 v' + VERSION + '：点击复制最近的录制记录';
          var img = doc.createElement('img');
          img.src = ICON; img.style.cssText = 'width:16px;height:16px;flex:none';
          badge.appendChild(img);
          badge.appendChild(doc.createElement('span'));
          // 不抢输入框焦点
          badge.addEventListener('mousedown', function (e) { e.preventDefault(); });
          badge.addEventListener('click', function () { copyDump(lastExtra); });
          (doc.body || doc.documentElement).appendChild(badge);
        }
        badge.lastChild.textContent = text;
        badge.style.background = color;
        badge.style.opacity = '.9';
        // 灰色常驻提示 3 秒后淡成半透明小标；绿、红、橙是需要你看到的，保持醒目
        if (fadeTimer) { win.clearTimeout(fadeTimer); fadeTimer = 0; }
        if (color === GRAY) {
          fadeTimer = win.setTimeout(function () { badge.style.opacity = '.35'; }, 3000);
        }
      } catch (e) { /* 页面没准备好就算了 */ }
    }
    function copyDump(extra) {
      var s = rec.dump(extra);
      try { win.navigator.clipboard.writeText(s); ui('记录已复制，可以粘贴给 Claude', GREEN); }
      catch (e) { win.__windDump = s; ui('复制失败：在控制台输入 __windDump 取记录', ORANGE); }
    }
    function save(extra) {
      try { win.localStorage.setItem(SAVE_KEY, rec.dump(extra)); } catch (e) { /* 存不了就算了 */ }
    }

    // 键盘 / 输入法 / 焦点
    var kb = function (e) {
      rec.log({ k: e.type, key: e.key, code: e.code, comp: e.isComposing, kc: e.keyCode, rep: e.repeat });
    };
    ['keydown', 'keyup'].forEach(function (n) { win.addEventListener(n, kb, true); });
    ['compositionstart', 'compositionupdate', 'compositionend'].forEach(function (n) {
      win.addEventListener(n, function (e) { rec.log({ k: n, data: e.data }); }, true);
    });
    ['beforeinput', 'input'].forEach(function (n) {
      win.addEventListener(n, function (e) {
        var v = e.target && e.target.value;
        rec.log({ k: n, it: e.inputType, len: typeof v === 'string' ? v.length : null });
      }, true);
    });
    win.addEventListener('blur', function () { rec.log({ k: 'win-blur' }); }, true);
    win.addEventListener('focus', function () { rec.log({ k: 'win-focus' }); }, true);
    doc.addEventListener('visibilitychange', function () { rec.log({ k: 'visibility', v: doc.visibilityState }); });

    // 站点状态变化（不记高频的 typing / accept / elapse / summary）
    store.subscribe(function (m) {
      if (/typing|accept|elapse|summary/.test(m.type)) return;
      var r = store.state.racing || {};
      rec.log({ k: 'mut', type: m.type, status: r.status, start: r.start, time: r.time });
    });

    createGuard(store, rec.log,
      function (before) {
        blocked++;
        ui('已拦截 ' + blocked + ' 次重复完成', GREEN);
        save({ blocked: blocked, before: before });
      },
      function (before, after) {
        ui('⚠ 本局计时异常（开始时间=' + before.start + '，用时=' + after.time + '）请勿上传；点这里复制记录', RED);
        save({ anomaly: { before: before, after: after } });
        lastExtra = { anomaly: { before: before, after: after } };
      });

    ui('成绩防护已启用', GRAY);
    win.__wind = { dump: rec.dump, copy: copyDump, version: VERSION };
    return rec;
  }

  // 启动：等 Vue 挂载完，拿到 store。用 MutationObserver 等，不轮询。
  function findStore(doc) {
    var app = doc.getElementById('app');
    return app && app.__vue__ && app.__vue__.$store || null;
  }
  function boot() {
    var done = false;
    function tryInstall() {
      if (done) return true;
      var s = findStore(document);
      if (!s) return false;
      done = true;
      install(window, document, s);
      return true;
    }
    if (tryInstall()) return;
    var mo = new MutationObserver(function () { if (tryInstall()) mo.disconnect(); });
    mo.observe(document.documentElement, { childList: true, subtree: true });
    // 页面加载完还没找到站点的计时状态：多半是站点改版了，明说防护没生效，别让人以为有保护。
    var warnLater = function () {
      setTimeout(function () {
        if (done) return;
        mo.disconnect();
        var n = document.createElement('div');
        n.textContent = '成绩防护未启用：没找到站点的计时状态（站点可能改版了），请告诉 Claude';
        n.style.cssText = 'position:fixed;right:8px;bottom:8px;z-index:2147483647;padding:4px 10px;' +
          'font:12px/1.4 sans-serif;color:#fff;background:#ef6c00;border-radius:4px';
        (document.body || document.documentElement).appendChild(n);
      }, 3000);
    };
    if (document.readyState === 'complete') warnLater();
    else window.addEventListener('load', warnLater);
  }

  if (typeof module !== 'undefined' && module.exports) {
    module.exports = { createGuard: createGuard, createRecorder: createRecorder };
  } else {
    boot();
  }
})();
