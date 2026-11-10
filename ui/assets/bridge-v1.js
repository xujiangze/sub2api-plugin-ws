(function () {
  'use strict';
  const fragment = new URLSearchParams(location.hash.slice(1));
  const bridgeToken = fragment.get('bridge_token') || '';
  const pending = new Map();
  let sequence = 0;
  function request(type, payload) {
    const requestId = 'req-' + (++sequence) + '-' + Date.now().toString(36);
    return new Promise((resolve, reject) => {
      const timer = setTimeout(() => { pending.delete(requestId); reject(new Error('请求超时')); }, 15000);
      pending.set(requestId, { resolve, reject, timer });
      parent.postMessage(Object.assign({ source: 'sub2api-plugin-ui', bridge_token: bridgeToken, type, request_id: requestId }, payload || {}), '*');
    });
  }
  window.Sub2APIPluginBridge = {
    ready: () => parent.postMessage({ source: 'sub2api-plugin-ui', bridge_token: bridgeToken, type: 'sub2api.plugin.ready' }, '*'),
    load: () => request('config.load'),
    save: (config) => request('config.save', { config }),
    test: () => request('config.test'),
    accountPolicyOptions: () => request('account-policy.options'),
    previewAccountPolicy: (config) => request('account-policy.preview', { config }),
    applyAccountPolicy: () => request('account-policy.apply'),
    resize: (height) => parent.postMessage({ source: 'sub2api-plugin-ui', bridge_token: bridgeToken, type: 'ui.resize', request_id: 'resize-' + Date.now(), height }, '*')
  };
  window.addEventListener('message', (event) => {
    if (event.source !== parent || !event.data || event.data.source !== 'sub2api-plugin-host' || event.data.bridge_token !== bridgeToken) return;
    const item = pending.get(event.data.request_id);
    if (!item) return;
    pending.delete(event.data.request_id); clearTimeout(item.timer);
    if (event.data.ok) item.resolve(event.data); else item.reject(new Error(event.data.message || '宿主请求失败'));
  });
}());
