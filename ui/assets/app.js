(function () {
  'use strict';
  const bridge = window.Sub2APIPluginBridge;
  const form = document.getElementById('config-form');
  const status = document.getElementById('status');
  const fixedRow = document.getElementById('fixed-proxy-row');
  const wsAccountsRow = document.getElementById('ws-accounts-row');
  const wsAccountsLabel = document.getElementById('ws-accounts-label');
  const fixedTimezoneRow = document.getElementById('fixed-timezone-row');
  const timezoneProbeRow = document.getElementById('timezone-probe-urls-row');
  const ianaDatalist = document.getElementById('iana-timezones');
  const defaultFixedTimezone = 'Asia/Singapore';
  const accountListLabels = {
    allowlist: 'WS 账号名单（仅这些 OpenAI OAuth 宿主账号 ID 走 WS）',
    denylist: 'WS 排除名单（这些 OpenAI OAuth 宿主账号 ID 不走 WS，其余账号都走）'
  };
  let current = {};
  const numeric = ['dial_timeout_seconds','first_event_timeout_seconds','event_read_timeout_seconds','idle_websocket_timeout_seconds','max_idle_websockets_per_account','max_websocket_message_bytes'];
  if (ianaDatalist && Array.isArray(window.SUB2API_IANA_TIMEZONES)) {
    const frag = document.createDocumentFragment();
    for (const tz of window.SUB2API_IANA_TIMEZONES) {
      const opt = document.createElement('option');
      opt.value = tz;
      frag.appendChild(opt);
    }
    ianaDatalist.appendChild(frag);
  }
  function setStatus(message, error) { status.textContent = message || ''; status.style.color = error ? '#dc2626' : ''; }
  function parseAccountIDs(text) {
    return String(text == null ? '' : text).split(/[\s,，;；]+/).filter(Boolean).map(Number).filter(Number.isInteger);
  }
  function parseProbeURLs(text) {
    return String(text == null ? '' : text).split(/[\r\n,，]+/).map((item) => item.trim()).filter(Boolean);
  }
  function readForm() {
    const data = Object.assign({}, current);
    const formData = new FormData(form);
    for (const [key, value] of formData.entries()) data[key] = value;
    data.websocket_enabled = form.websocket_enabled.checked;
    data.http_fallback_before_first_event = form.http_fallback_before_first_event.checked;
    data.enable_http2 = form.enable_http2.checked;
    data.gpt62_cache_default_instructions = form.gpt62_cache_default_instructions.checked;
    for (const key of numeric) data[key] = Number(data[key]);
    data.websocket_accounts = parseAccountIDs(form.websocket_accounts.value);
    data.request_timezone_probe_urls = parseProbeURLs(form.request_timezone_probe_urls.value);
    if (data.proxy_mode !== 'fixed') data.fixed_proxy_url = '';
    if (data.websocket_scope === 'all') data.websocket_accounts = [];
    if (data.request_timezone_mode === 'fixed') {
      data.fixed_request_timezone = String(data.fixed_request_timezone || '').trim();
    } else {
      data.fixed_request_timezone = '';
    }
    return data;
  }
  function syncScope() {
    const label = accountListLabels[form.websocket_scope.value];
    wsAccountsRow.hidden = !label;
    if (label) wsAccountsLabel.textContent = label;
  }
  function syncTimezoneMode() {
    const mode = form.request_timezone_mode.value;
    fixedTimezoneRow.hidden = mode !== 'fixed';
    if (mode === 'fixed' && !String(form.fixed_request_timezone.value || '').trim()) {
      form.fixed_request_timezone.value = defaultFixedTimezone;
    }
    timezoneProbeRow.hidden = mode !== 'egress_auto';
  }
  function syncLayout() {
    fixedRow.hidden = form.proxy_mode.value !== 'fixed';
    syncScope();
    syncTimezoneMode();
    bridge.resize(document.body.scrollHeight);
  }
  function writeForm(data) {
    current = data || {};
    for (const [key, value] of Object.entries(current)) {
      const element = form.elements[key];
      if (!element) continue;
      if (element.type === 'checkbox') element.checked = !!value;
      else if (key === 'websocket_accounts') element.value = Array.isArray(value) ? value.join(',') : (value || '');
      else if (key === 'request_timezone_probe_urls') element.value = Array.isArray(value) ? value.join('\n') : (value || '');
      else element.value = value == null ? '' : value;
    }
    syncLayout();
  }
  form.proxy_mode.addEventListener('change', syncLayout);
  form.websocket_scope.addEventListener('change', syncLayout);
  form.request_timezone_mode.addEventListener('change', syncLayout);
  // 宿主 iframe 的 sandbox 不含 allow-forms，submit 事件不会触发
  // （PluginsView.vue: sandbox="allow-scripts"），保存走 click 通道。
  function saveConfig() {
    setStatus('正在保存…');
    bridge.save(readForm())
      .then((result) => { writeForm(result.config || result.normalized_config || readForm()); setStatus('配置已保存'); bridge.resize(document.body.scrollHeight); })
      .catch((error) => setStatus(error.message, true));
  }
  document.getElementById('save').addEventListener('click', saveConfig);
  document.getElementById('test').addEventListener('click', async () => {
    setStatus('正在测试…');
    try {
      const result = await bridge.test();
      const msg = result.result && result.result.message ? result.result.message : '传输配置可用';
      setStatus(msg);
    } catch (error) {
      setStatus(error.message, true);
    }
  });
  bridge.ready();
  bridge.load().then((result) => writeForm(result.config || result.normalized_config || {})).catch((error) => setStatus(error.message, true));
}());
