(function () {
  var TB_ORDER_URL = 'https://main.m.taobao.com/olist/index.html?tabCode=all';
  var msgEl = document.getElementById('msg');

  document.getElementById('btnOpenTb').addEventListener('click', function () {
    chrome.tabs.create({ url: TB_ORDER_URL });
  });

  document.getElementById('btnGrab').addEventListener('click', function () {
    msgEl.textContent = '';
    chrome.tabs.query({ active: true, currentWindow: true }, function (tabs) {
      var tab = tabs && tabs[0];
      if (!tab || !tab.id) { msgEl.textContent = '找不到目前分頁'; return; }
      if (!/^https:\/\/[^/]*taobao\.com\//i.test(tab.url || '')) {
        msgEl.textContent = '請先切到淘寶頁面（可點下方「打開淘寶訂單列表頁」）';
        return;
      }
      chrome.scripting.executeScript({
        target: { tabId: tab.id },
        world: 'MAIN',
        files: ['inject.js']
      }, function () {
        if (chrome.runtime.lastError) {
          msgEl.textContent = '執行失敗：' + chrome.runtime.lastError.message;
        } else {
          window.close();
        }
      });
    });
  });
})();
