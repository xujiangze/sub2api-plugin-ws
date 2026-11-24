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
  const poolsContainer = document.getElementById('plus-proxy-pools');
  const accountsContainer = document.getElementById('plus-proxy-accounts');
  const addPoolButton = document.getElementById('plus-proxy-add-pool');
  const addAccountButton = document.getElementById('plus-proxy-add-account');
  const defaultPoolSelect = document.getElementById('plus-proxy-default-pool');
  const plusLimits = { pools: 32, nodesPerPool: 128, nodes: 1024, accounts: 1024, urlBytes: 4096 };
  const defaultFixedTimezone = 'Asia/Singapore';
  const accountListLabels = {
    allowlist: 'WS 账号名单（仅这些 OpenAI OAuth 宿主账号 ID 走 WS）',
    denylist: 'WS 排除名单（这些 OpenAI OAuth 宿主账号 ID 不走 WS，其余账号都走）'
  };
  let current = {};
  let poolRows = [];
  let accountRows = [];
  let editorSequence = 0;
  let defaultOrphanPoolID = '';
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
  function formatCount(value) { return value.toLocaleString('en-US'); }
  function node(tag, className, text) {
    const element = document.createElement(tag);
    if (className) element.className = className;
    if (text != null) element.textContent = text;
    return element;
  }
  function editorField(parent, title, tag, key) {
    const label = node('label', '', title);
    const input = node(tag || 'input');
    input.id = key;
    input.setAttribute('aria-describedby', 'status');
    label.htmlFor = key;
    label.appendChild(input);
    parent.appendChild(label);
    input.addEventListener('input', () => input.removeAttribute('aria-invalid'));
    return input;
  }
  function editorFrame(container, className) {
    const element = node('fieldset', className);
    const legend = node('legend');
    element.appendChild(legend);
    container.appendChild(element);
    return { element, legend, key: 'plus-editor-' + (++editorSequence) };
  }
  function removeButton(parent, title, action) {
    const button = node('button', 'secondary remove-editor', title);
    button.type = 'button';
    button.addEventListener('click', action);
    parent.appendChild(button);
    return button;
  }
  function poolOptions(placeholderText, orphanPoolID) {
    const options = document.createDocumentFragment();
    const placeholder = node('option', '', placeholderText);
    placeholder.value = '';
    options.appendChild(placeholder);
    for (const pool of poolRows) {
      const id = pool.id.value.trim();
      const name = pool.name.value.trim();
      const option = node('option', '', (name ? name + ' · ' : '') + (id || '未填写池 ID'));
      // Stable editor keys keep assignments and the default pool attached
      // while a pool ID is edited.
      option.value = pool.key;
      options.appendChild(option);
    }
    if (orphanPoolID) {
      const missing = node('option', '', '未找到代理池：' + orphanPoolID);
      missing.value = 'unavailable';
      options.appendChild(missing);
    }
    return options;
  }
  function syncPoolOptionsFor(account) {
    const selected = account.select.value;
    account.select.replaceChildren(poolOptions('请选择代理池', account.orphanPoolID));
    account.select.value = selected;
  }
  function syncDefaultPoolOptions() {
    const selected = defaultPoolSelect.value;
    defaultPoolSelect.replaceChildren(poolOptions('不使用默认池（仅按账号分配）', defaultOrphanPoolID));
    defaultPoolSelect.value = selected;
    // An orphaned default stays editable so it can be cleared without a pool.
    defaultPoolSelect.disabled = poolRows.length === 0 && !defaultOrphanPoolID;
  }
  function syncPoolOptions() {
    accountRows.forEach(syncPoolOptionsFor);
    syncDefaultPoolOptions();
  }
  function syncPlusProxyLayout() {
    poolRows.forEach((row, index) => { row.legend.textContent = '代理池 ' + (index + 1); });
    accountRows.forEach((row, index) => { row.legend.textContent = '账号分配 ' + (index + 1); });
    document.getElementById('plus-proxy-pools-empty').hidden = poolRows.length !== 0;
    document.getElementById('plus-proxy-accounts-empty').hidden = accountRows.length !== 0;
    addPoolButton.disabled = poolRows.length >= plusLimits.pools;
    addAccountButton.disabled = poolRows.length === 0 || accountRows.length >= plusLimits.accounts;
    syncPoolOptions();
    bridge.resize(document.body.scrollHeight);
  }
  function addPool(data, deferLayout) {
    data = data || {};
    const row = editorFrame(poolsContainer, 'pool-editor');
    const fields = node('div', 'grid');
    row.element.appendChild(fields);
    row.id = editorField(fields, '池 ID（必填，区分大小写）', 'input', row.key + '-id');
    row.id.maxLength = 64;
    row.id.placeholder = '如：plus-sg';
    row.id.autocomplete = 'off';
    row.id.value = data.id || '';
    row.name = editorField(fields, '显示名称（可选，最多 128 个字符）', 'input', row.key + '-name');
    row.name.maxLength = 256;
    row.name.placeholder = '如：新加坡出口';
    row.name.value = data.name || '';
    row.urls = editorField(row.element, '代理 URL（每行一个，必填）', 'textarea', row.key + '-urls');
    row.urls.rows = 4;
    row.urls.placeholder = 'http://user:pass@proxy.example:8080\nsocks5h://proxy.example:1080';
    row.urls.spellcheck = false;
    row.urls.autocomplete = 'off';
    row.urls.value = Array.isArray(data.proxy_urls) ? data.proxy_urls.join('\n') : '';
    for (const input of [row.id, row.name]) input.addEventListener('input', syncPoolOptions);
    removeButton(row.element, '移除代理池', () => {
      const assigned = accountRows.find((account) => account.select.value === row.key);
      if (assigned) {
        setStatus('此代理池仍有账号分配，请先移除对应分配或改选其他池。', true);
        assigned.select.focus();
        return;
      }
      if (defaultPoolSelect.value === row.key) {
        setStatus('此代理池是默认池，请先更改默认池。', true);
        defaultPoolSelect.focus();
        return;
      }
      poolRows = poolRows.filter((pool) => pool !== row);
      row.element.remove();
      setStatus('代理池已从本页移除，保存后生效。');
      syncPlusProxyLayout();
    });
    poolRows.push(row);
    if (!deferLayout) syncPlusProxyLayout();
    return row;
  }
  function addAccount(data, deferLayout) {
    data = data || {};
    const row = editorFrame(accountsContainer, 'account-editor');
    const fields = node('div', 'assignment-fields');
    row.element.appendChild(fields);
    row.id = editorField(fields, '宿主账号 ID（正整数）', 'input', row.key + '-account');
    row.id.type = 'number';
    row.id.min = '1';
    row.id.max = String(Number.MAX_SAFE_INTEGER);
    row.id.step = '1';
    row.id.inputMode = 'numeric';
    row.id.placeholder = '如：42';
    row.id.value = data.account_id == null ? '' : String(data.account_id);
    row.select = editorField(fields, '分配代理池', 'select', row.key + '-pool');
    row.select.addEventListener('change', () => {
      row.orphanPoolID = '';
      row.select.removeAttribute('aria-invalid');
    });
    row.orphanPoolID = '';
    accountRows.push(row);
    syncPoolOptionsFor(row);
    const assigned = poolRows.find((pool) => pool.id.value.trim() === data.pool_id);
    if (assigned) row.select.value = assigned.key;
    else if (data.pool_id) {
      row.orphanPoolID = String(data.pool_id);
      syncPoolOptionsFor(row);
      row.select.value = 'unavailable';
    }
    removeButton(row.element, '移除账号分配', () => {
      accountRows = accountRows.filter((account) => account !== row);
      row.element.remove();
      setStatus(poolRows.some((pool) => pool.key === defaultPoolSelect.value)
        ? '账号分配已从本页移除，保存后改用默认池。'
        : '账号分配已从本页移除，保存后恢复全局代理规则。');
      syncPlusProxyLayout();
    });
    if (!deferLayout) syncPlusProxyLayout();
    return row;
  }
  function writePlusProxy(data) {
    poolRows = [];
    accountRows = [];
    poolsContainer.replaceChildren();
    accountsContainer.replaceChildren();
    for (const pool of (data.plus_proxy_pools || [])) addPool(pool, true);
    for (const account of (data.plus_proxy_accounts || [])) addAccount(account, true);
    const defaultPoolID = data.plus_proxy_default_pool_id ? String(data.plus_proxy_default_pool_id) : '';
    const defaultPool = defaultPoolID && poolRows.find((pool) => pool.id.value.trim() === defaultPoolID);
    defaultOrphanPoolID = defaultPoolID && !defaultPool ? defaultPoolID : '';
    syncDefaultPoolOptions();
    defaultPoolSelect.value = defaultPool ? defaultPool.key : (defaultOrphanPoolID ? 'unavailable' : '');
    syncPlusProxyLayout();
  }
  function invalidField(field, message) {
    field.setAttribute('aria-invalid', 'true');
    field.focus();
    throw new Error(message);
  }
  function validatePoolURL(value, field, description) {
    // Check the original shape before URL(), which would silently erase /.,
    // whitespace and other junk. Never put a URL (or its credentials) in errors.
    const shape = /^([a-z][a-z0-9+.-]*):\/\/([^/?#]+)\/?$/i.exec(value);
    if (!shape || !['http', 'https', 'socks5', 'socks5h'].includes(shape[1].toLowerCase()) ||
        /[\u0000-\u0020\u007f]/.test(value) || /%(?![0-9a-f]{2})/i.test(value)) {
      invalidField(field, description + '：URL 仅支持 http / https / socks5 / socks5h，需包含主机，路径仅允许末尾 /，不允许查询参数或片段。');
    }
    if (new TextEncoder().encode(value).length > plusLimits.urlBytes) {
      invalidField(field, description + '：URL 最多 ' + formatCount(plusLimits.urlBytes) + ' 字节。');
    }
    try {
      // WHATWG URL rejects scoped IPv6 hosts, but Go's proxy parser supports
      // them. Validate the address without its zone; save the original URL.
      const authority = shape[2];
      const hostOffset = authority.lastIndexOf('@') + 1;
      const hostPort = authority.slice(hostOffset);
      const validationHost = hostPort.replace(/^(\[[^\]]+)%25[^\]]+(\](?::[0-9]+)?)$/, '$1$2');
      const validationURL = value.slice(0, value.indexOf('://') + 3 + hostOffset) + validationHost + (value.endsWith('/') ? '/' : '');
      const url = new URL(validationURL);
      if (!url.hostname || authority.endsWith(':') || (url.port && (Number(url.port) < 1 || Number(url.port) > 65535))) throw new Error();
    } catch (_) {
      invalidField(field, description + '：代理主机或端口无效，端口需在 1–65,535 之间。');
    }
  }
  function readPlusProxy() {
    if (poolRows.length > plusLimits.pools) throw new Error('最多允许 ' + formatCount(plusLimits.pools) + ' 个 Plus 代理池。');
    if (accountRows.length > plusLimits.accounts) throw new Error('最多允许 ' + formatCount(plusLimits.accounts) + ' 个 Plus 账号分配。');
    const ids = new Set();
    let totalNodes = 0;
    const pools = poolRows.map((row, index) => {
      const description = '代理池 ' + (index + 1);
      const id = row.id.value.trim();
      const name = row.name.value.trim();
      if (!/^[a-z0-9][a-z0-9._-]{0,63}$/i.test(id)) {
        invalidField(row.id, description + '：池 ID 必须为 1–64 位字母、数字、点、下划线或连字符，且以字母或数字开头。');
      }
      if (ids.has(id)) invalidField(row.id, description + '：池 ID 重复。');
      ids.add(id);
      if (Array.from(name).length > 128) invalidField(row.name, description + '：名称最多 128 个字符。');
      const urls = row.urls.value.split(/[\r\n]+/).map((url) => url.trim()).filter(Boolean);
      if (urls.length === 0 || urls.length > plusLimits.nodesPerPool) {
        invalidField(row.urls, description + '：每池需填写 1–' + formatCount(plusLimits.nodesPerPool) + ' 个代理 URL，每行一个。');
      }
      totalNodes += urls.length;
      if (totalNodes > plusLimits.nodes) invalidField(row.urls, 'Plus 代理池合计最多 ' + formatCount(plusLimits.nodes) + ' 个节点。');
      urls.forEach((url, line) => validatePoolURL(url, row.urls, description + '，URL 第 ' + (line + 1) + ' 行'));
      return { id, name, proxy_urls: urls };
    });
    const defaultPoolIndex = poolRows.findIndex((pool) => pool.key === defaultPoolSelect.value);
    if (defaultPoolSelect.value && defaultPoolIndex < 0) {
      invalidField(defaultPoolSelect, '默认代理池：请选择已存在的代理池，或选择“不使用默认池”。');
    }
    const accountIDs = new Set();
    const accounts = accountRows.map((row, index) => {
      const description = '账号分配 ' + (index + 1);
      const text = row.id.value.trim();
      const id = Number(text);
      if (!/^\d+$/.test(text) || !Number.isSafeInteger(id) || id <= 0) {
        invalidField(row.id, description + '：账号 ID 需为可精确表示的正整数（不超过 9,007,199,254,740,991）。');
      }
      if (accountIDs.has(id)) invalidField(row.id, description + '：账号 ID 重复，每个账号最多分配一个池。');
      accountIDs.add(id);
      const poolIndex = poolRows.findIndex((pool) => pool.key === row.select.value);
      if (poolIndex < 0) invalidField(row.select, description + '：请选择已存在的代理池；如需取消分配，请移除此行。');
      return { account_id: id, pool_id: pools[poolIndex].id };
    });
    return {
      plus_proxy_pools: pools,
      plus_proxy_accounts: accounts,
      // The select is unnamed, so FormData never serializes its editor key.
      plus_proxy_default_pool_id: defaultPoolIndex < 0 ? '' : pools[defaultPoolIndex].id
    };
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
    return Object.assign(data, readPlusProxy());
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
    writePlusProxy(current);
    syncLayout();
  }
  addPoolButton.addEventListener('click', () => {
    if (poolRows.length >= plusLimits.pools) return;
    const row = addPool();
    setStatus('填写代理池后，可设为默认池或为账号添加分配；保存后生效。');
    row.id.focus();
  });
  addAccountButton.addEventListener('click', () => {
    if (poolRows.length === 0 || accountRows.length >= plusLimits.accounts) return;
    const row = addAccount();
    setStatus('填写宿主账号 ID 并选择代理池；此操作不会更改账号的订阅档位。');
    row.id.focus();
  });
  defaultPoolSelect.addEventListener('change', () => {
    defaultPoolSelect.removeAttribute('aria-invalid');
    // Keep the orphan option while it is still selected; never clear it silently.
    if (defaultPoolSelect.value === 'unavailable') return;
    defaultOrphanPoolID = '';
    syncDefaultPoolOptions();
  });
  form.proxy_mode.addEventListener('change', syncLayout);
  form.websocket_scope.addEventListener('change', syncLayout);
  form.request_timezone_mode.addEventListener('change', syncLayout);
  // 宿主 iframe 的 sandbox 不含 allow-forms，submit 事件不会触发
  // （PluginsView.vue: sandbox="allow-scripts"），保存走 click 通道。
  async function saveConfig() {
    try {
      const data = readForm();
      setStatus('正在保存…');
      const result = await bridge.save(data);
      writeForm(result.config || result.normalized_config || data);
      setStatus('配置已保存');
      bridge.resize(document.body.scrollHeight);
    } catch (error) {
      setStatus(error.message, true);
    }
  }
  document.getElementById('save').addEventListener('click', saveConfig);
  document.getElementById('test').addEventListener('click', async () => {
    setStatus('正在测试已保存的配置；本页未保存的修改不参与测试…');
    try {
      const result = await bridge.test();
      const msg = result.result && result.result.message ? result.result.message : '已保存的传输配置可用';
      setStatus(msg);
    } catch (error) {
      setStatus(error.message, true);
    }
  });
  syncPlusProxyLayout();
  bridge.ready();
  bridge.load().then((result) => writeForm(result.config || result.normalized_config || {})).catch((error) => setStatus(error.message, true));
}());
