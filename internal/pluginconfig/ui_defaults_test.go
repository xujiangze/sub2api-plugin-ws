package pluginconfig

import (
	"bytes"
	"encoding/json"
	"fmt"
	"os"
	"os/exec"
	"slices"
	"strconv"
	"strings"
	"testing"

	"golang.org/x/net/html"

	"github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/timezone"
)

// 宿主对从未保存过配置的安装下发 {}，配置页只能显示表单自带的默认值；
// 它们必须与 Default() 一致，否则页面所见并非插件实际使用的配置，
// 原样保存还会把页面上的值写进去。
func TestUIFormDefaultsMatchDefault(t *testing.T) {
	page, err := os.ReadFile("../../ui/index.html")
	if err != nil {
		t.Fatal(err)
	}
	doc, err := html.Parse(bytes.NewReader(page))
	if err != nil {
		t.Fatal(err)
	}
	form := formDefaults(doc)
	if len(form) == 0 {
		t.Fatal("ui/index.html 中没有找到表单字段")
	}

	encoded, err := json.Marshal(Default())
	if err != nil {
		t.Fatal(err)
	}
	dec := json.NewDecoder(bytes.NewReader(encoded))
	dec.UseNumber()
	var want map[string]any
	if err := dec.Decode(&want); err != nil {
		t.Fatal(err)
	}
	for name, got := range form {
		value, ok := want[name]
		if !ok {
			t.Errorf("表单字段 %s 不是配置字段", name)
			continue
		}
		if w := formValue(value); got != w {
			t.Errorf("%s：表单默认值 %q，Default() 为 %q", name, got, w)
		}
	}
}

// formDefaults 按浏览器加载页面后的初始状态取各字段的值：复选框看 checked，
// select 取带 selected 的选项（没有则取第一个），其余取 value 属性。
func formDefaults(n *html.Node) map[string]string {
	out := map[string]string{}
	var walk func(*html.Node)
	walk = func(n *html.Node) {
		if n.Type == html.ElementNode && attr(n, "name") != "" {
			switch n.Data {
			case "input":
				if attr(n, "type") == "checkbox" {
					out[attr(n, "name")] = strconv.FormatBool(hasAttr(n, "checked"))
				} else {
					out[attr(n, "name")] = attr(n, "value")
				}
			case "select":
				out[attr(n, "name")] = selectedOption(n)
			case "textarea":
				out[attr(n, "name")] = textContent(n)
			}
		}
		for c := n.FirstChild; c != nil; c = c.NextSibling {
			walk(c)
		}
	}
	walk(n)
	return out
}

func textContent(n *html.Node) string {
	var b strings.Builder
	for c := n.FirstChild; c != nil; c = c.NextSibling {
		if c.Type == html.TextNode {
			b.WriteString(c.Data)
		}
	}
	return strings.TrimSpace(b.String())
}

// ui/assets/timezones.js 与后端内嵌 463 项 IANA 白名单必须逐项一致，防止漂移。
func TestUITimezoneListMatchesBackendCatalog(t *testing.T) {
	raw, err := os.ReadFile("../../ui/assets/timezones.js")
	if err != nil {
		t.Fatal(err)
	}
	s := string(raw)
	start := strings.IndexByte(s, '[')
	end := strings.LastIndexByte(s, ']')
	if start < 0 || end <= start {
		t.Fatal("ui/assets/timezones.js 未包含 JSON 数组")
	}
	var uiZones []string
	if err := json.Unmarshal([]byte(s[start:end+1]), &uiZones); err != nil {
		t.Fatalf("解析 ui/assets/timezones.js 失败: %v", err)
	}
	want := timezone.Options()
	if !slices.Equal(uiZones, want) {
		t.Fatalf("UI IANA 时区目录（%d 项）与后端目录（%d 项）不一致", len(uiZones), len(want))
	}
}

// Plus 代理池没有默认池或默认账号分配。空宿主配置加载时编辑器保持空白，
// eligibility 文案必须明确，避免把本地账号分配误当成宿主订阅策略。
func TestUIPlusProxyPoolEmptyDefaultsAndEligibility(t *testing.T) {
	page, err := os.ReadFile("../../ui/index.html")
	if err != nil {
		t.Fatal(err)
	}
	doc, err := html.Parse(bytes.NewReader(page))
	if err != nil {
		t.Fatal(err)
	}
	ids := map[string]*html.Node{}
	var walk func(*html.Node)
	walk = func(n *html.Node) {
		if n.Type == html.ElementNode && attr(n, "id") != "" {
			ids[attr(n, "id")] = n
		}
		for c := n.FirstChild; c != nil; c = c.NextSibling {
			walk(c)
		}
	}
	walk(doc)
	for _, id := range []string{"plus-proxy-section", "plus-proxy-pools", "plus-proxy-accounts", "plus-proxy-add-pool", "plus-proxy-add-account"} {
		if ids[id] == nil {
			t.Errorf("missing Plus proxy editor element %s", id)
		}
	}
	for _, id := range []string{"plus-proxy-pools", "plus-proxy-accounts"} {
		if n := ids[id]; n != nil && n.FirstChild != nil {
			t.Errorf("%s must have no implicit pool or account rows", id)
		}
	}
	for _, hint := range []string{"access-token", "精确为 plus", "Pro", "Team", "Business", "Enterprise", "free", "unknown", "不能", "活跃请求", "绑定会话", "粘性", "全局代理", "账号 ID", "不修改宿主"} {
		if !strings.Contains(string(page), hint) {
			t.Errorf("Plus proxy eligibility/help text must explain %q", hint)
		}
	}
}

// Exercise the public load/edit/click-save seam without an account-list or
// account-policy bridge. Node is required: missing UI coverage must not be green.
func TestUIPlusProxyPoolRoundTripAndValidation(t *testing.T) {
	node, err := exec.LookPath("node")
	if err != nil {
		t.Fatal("Plus proxy UI behavior tests require Node.js")
	}
	controls, err := json.Marshal(gpt62CacheUIControls(t))
	if err != nil {
		t.Fatal(err)
	}
	const script = `
const assert = require('node:assert/strict');
const fs = require('node:fs');
const vm = require('node:vm');
const source = fs.readFileSync(process.argv[1], 'utf8');
const defaults = JSON.parse(process.argv[2]);
class Element {
  constructor(tag) {
    this.tag = tag; this.children = []; this.parent = null; this.listeners = {};
    this.style = {}; this.attributes = {}; this.value = ''; this.text = '';
  }
  set textContent(value) { this.text = String(value); this.children = []; }
  get textContent() { return this.text + this.children.map((child) => child.textContent).join(''); }
  set innerHTML(_) { throw new Error('dynamic HTML must not be used'); }
  appendChild(child) {
    if (child.tag === 'fragment') { for (const item of child.children) this.appendChild(item); }
    else { child.parent = this; this.children.push(child); }
    return child;
  }
  replaceChildren(...children) { this.children = []; for (const child of children) this.appendChild(child); }
  remove() { if (this.parent) this.parent.children = this.parent.children.filter((child) => child !== this); }
  addEventListener(event, handler) { this.listeners[event] = handler; }
  setAttribute(key, value) { this.attributes[key] = value; }
  removeAttribute(key) { delete this.attributes[key]; }
  focus() { this.focused = true; }
  fire(event) { return this.listeners[event] && this.listeners[event](); }
}
function find(root, predicate) {
  if (predicate(root)) return root;
  for (const child of root.children) { const match = find(child, predicate); if (match) return match; }
}
function field(row, label) {
  const found = find(row, (element) => element.tag === 'label' && element.text === label);
  assert.ok(found, 'missing labeled control: ' + label);
  return found.children[0];
}
const poolID = '池 ID（必填，区分大小写）';
const poolName = '显示名称（可选，最多 128 个字符）';
const poolURLs = '代理 URL（每行一个，必填）';
const accountID = '宿主账号 ID（正整数）';
const accountPool = '分配代理池';
async function ui(initial = {}, response) {
  const nodes = Object.fromEntries(['status', 'fixed-proxy-row', 'ws-accounts-row', 'ws-accounts-label',
    'fixed-timezone-row', 'timezone-probe-urls-row', 'iana-timezones', 'save', 'test',
    'plus-proxy-pools', 'plus-proxy-accounts', 'plus-proxy-add-pool', 'plus-proxy-add-account',
    'plus-proxy-pools-empty', 'plus-proxy-accounts-empty'].map((id) => [id, new Element('div')]));
  const elements = Object.fromEntries(Object.entries(defaults).map(([name, item]) =>
    [name, Object.assign(new Element('input'), item)]));
  const form = Object.assign(new Element('form'), { elements }, elements);
  nodes['config-form'] = form;
  const payloads = [];
  const tags = [];
  const bridge = {
    ready() {}, resize() {}, async load() { return { config: initial }; },
    async save(data) {
      payloads.push(JSON.parse(JSON.stringify(data)));
      return response ? response(data) : { config: data };
    },
    async test() { return { result: { message: 'saved config tested' } }; }
  };
  class FormData {
    constructor(target) { this.target = target; }
    *entries() {
      for (const [name, input] of Object.entries(this.target.elements)) {
        if (input.type !== 'checkbox' || input.checked) yield [name, String(input.value)];
      }
    }
  }
  vm.runInNewContext(source, {
    window: { Sub2APIPluginBridge: bridge }, FormData, URL, TextEncoder,
    document: {
      getElementById: (id) => nodes[id], body: { scrollHeight: 800 },
      createElement(tag) { tags.push(tag); return new Element(tag); },
      createDocumentFragment() { return new Element('fragment'); }
    }
  });
  await Promise.resolve();
  return {
    nodes, form, payloads, tags,
    pools: () => nodes['plus-proxy-pools'].children,
    accounts: () => nodes['plus-proxy-accounts'].children,
    save: () => nodes.save.fire('click'),
    status: () => nodes.status.textContent
  };
}
function base() {
  return {
    max_cached_transports: 777,
    plus_proxy_pools: [{ id: 'west', name: '<img src=x onerror=alert(1)>', proxy_urls: ['http://user:secret@west.example:8080', 'socks5h://west.example:1080'] }],
    plus_proxy_accounts: [{ account_id: 42, pool_id: 'west' }]
  };
}
function remove(row, label) {
  const button = find(row, (element) => element.tag === 'button' && element.textContent === label);
  assert.ok(button, 'missing remove control');
  return button.fire('click');
}
(async () => {
  const empty = await ui({ max_cached_transports: 777 });
  assert.equal(empty.pools().length, 0);
  assert.equal(empty.accounts().length, 0);
  assert.equal(empty.nodes['plus-proxy-add-account'].disabled, true);
  await empty.save();
  assert.deepEqual(empty.payloads[0].plus_proxy_pools, []);
  assert.deepEqual(empty.payloads[0].plus_proxy_accounts, []);
  assert.equal(empty.payloads[0].max_cached_transports, 777);
  assert.equal(empty.payloads[0].proxy_mode, 'account');

  const loaded = await ui(base());
  assert.equal(loaded.pools().length, 1);
  assert.equal(field(loaded.accounts()[0], accountID).type, 'number');
  assert.equal(field(loaded.accounts()[0], accountPool).tag, 'select');
  assert.ok(field(loaded.accounts()[0], accountPool).textContent.includes('<img src=x onerror=alert(1)>'));
  assert.ok(!loaded.tags.includes('img'), 'pool names must remain text, not HTML');
  await loaded.save();
  assert.deepEqual(loaded.payloads[0].plus_proxy_pools, base().plus_proxy_pools);
  assert.deepEqual(loaded.payloads[0].plus_proxy_accounts, base().plus_proxy_accounts);
  assert.equal(loaded.payloads[0].max_cached_transports, 777);

  const rename = field(loaded.pools()[0], poolID);
  rename.value = ' west-renamed '; rename.fire('input');
  await loaded.save();
  assert.equal(loaded.payloads[1].plus_proxy_pools[0].id, 'west-renamed');
  assert.equal(loaded.payloads[1].plus_proxy_accounts[0].pool_id, 'west-renamed');

  loaded.nodes['plus-proxy-add-pool'].fire('click');
  const addedPool = loaded.pools()[1];
  field(addedPool, poolID).value = 'east'; field(addedPool, poolID).fire('input');
  field(addedPool, poolName).value = ' East '; field(addedPool, poolName).fire('input');
  field(addedPool, poolURLs).value = '\n https://east.example:8443/ \n';
  loaded.nodes['plus-proxy-add-account'].fire('click');
  const addedAccount = loaded.accounts()[1];
  assert.equal(field(addedAccount, accountPool).value, '', 'new accounts must not get an implicit pool');
  field(addedAccount, accountID).value = '7';
  const select = field(addedAccount, accountPool);
  select.value = select.children.find((option) => option.textContent === 'East · east').value;
  select.fire('change');
  await loaded.save();
  assert.deepEqual(loaded.payloads[2].plus_proxy_pools[1], { id: 'east', name: 'East', proxy_urls: ['https://east.example:8443/'] });
  assert.deepEqual(loaded.payloads[2].plus_proxy_accounts[1], { account_id: 7, pool_id: 'east' });
  remove(loaded.pools()[0], '移除代理池');
  assert.equal(loaded.pools().length, 2, 'assigned pools must not be removed silently');
  assert.ok(loaded.status().includes('仍有账号分配'));
  for (const row of [...loaded.accounts()]) remove(row, '移除账号分配');
  for (const row of [...loaded.pools()]) remove(row, '移除代理池');
  await loaded.save();
  assert.deepEqual(loaded.payloads[3].plus_proxy_pools, []);
  assert.deepEqual(loaded.payloads[3].plus_proxy_accounts, []);

  for (const [label, edit, want] of [
    ['invalid pool ID', (page) => { field(page.pools()[0], poolID).value = 'bad/id'; }, '池 ID'],
    ['empty nodes', (page) => { field(page.pools()[0], poolURLs).value = ''; }, '1–128'],
    ['junk path', (page) => { field(page.pools()[0], poolURLs).value = 'http://private-user:private-password@host/path'; }, 'URL 第 1 行'],
    ['junk query', (page) => { field(page.pools()[0], poolURLs).value = 'http://host?'; }, 'URL 第 1 行'],
    ['junk fragment', (page) => { field(page.pools()[0], poolURLs).value = 'http://host#'; }, 'URL 第 1 行'],
    ['bad port', (page) => { field(page.pools()[0], poolURLs).value = 'socks5://host:65536'; }, '端口'],
    ['too many nodes', (page) => { field(page.pools()[0], poolURLs).value = Array(129).fill('http://host').join('\n'); }, '1–128'],
    ['zero ID', (page) => { field(page.accounts()[0], accountID).value = '0'; }, '正整数'],
    ['fraction ID', (page) => { field(page.accounts()[0], accountID).value = '1.5'; }, '正整数'],
    ['unsafe ID', (page) => { field(page.accounts()[0], accountID).value = '9007199254740992'; }, '精确'],
    ['no pool', (page) => { field(page.accounts()[0], accountPool).value = ''; }, '请选择']
  ]) {
    const page = await ui(base()); edit(page); await page.save();
    assert.equal(page.payloads.length, 0, label + ' must not call bridge.save');
    assert.ok(page.status().includes(want), label + ': ' + page.status());
    assert.ok(!page.status().includes('private-user') && !page.status().includes('private-password'), 'validation must not expose credentials');
  }
  const duplicatePool = base(); duplicatePool.plus_proxy_pools.push({ id: 'west', proxy_urls: ['http://other'] });
  const badPool = await ui(duplicatePool); await badPool.save();
  assert.equal(badPool.payloads.length, 0); assert.ok(badPool.status().includes('池 ID 重复'));
  const duplicateAccount = base(); duplicateAccount.plus_proxy_accounts.push({ account_id: 42, pool_id: 'west' });
  const badAccount = await ui(duplicateAccount); await badAccount.save();
  assert.equal(badAccount.payloads.length, 0); assert.ok(badAccount.status().includes('账号 ID 重复'));
  const missingPool = base(); missingPool.plus_proxy_accounts[0].pool_id = 'missing';
  const orphan = await ui(missingPool); await orphan.save();
  assert.equal(orphan.payloads.length, 0); assert.ok(orphan.status().includes('请选择'));

  const ipv6Config = base(); ipv6Config.plus_proxy_pools[0].proxy_urls = ['http://[fe80::1%25en0]:8080'];
  const ipv6 = await ui(ipv6Config); await ipv6.save();
  assert.deepEqual(ipv6.payloads[0].plus_proxy_pools, ipv6Config.plus_proxy_pools, 'valid scoped IPv6 proxies must roundtrip');

  const normalized = await ui(base(), (data) => ({ normalized_config: Object.assign({}, data, {
    plus_proxy_pools: [{ id: 'west', name: 'Normalized', proxy_urls: ['http://canonical.example'] }]
  }) }));
  await normalized.save();
  assert.equal(field(normalized.pools()[0], poolURLs).value, 'http://canonical.example');
  assert.equal(field(normalized.accounts()[0], accountID).value, '42');
  await normalized.save();
  assert.deepEqual(normalized.payloads[1].plus_proxy_pools, [{ id: 'west', name: 'Normalized', proxy_urls: ['http://canonical.example'] }]);
  assert.deepEqual(normalized.payloads[1].plus_proxy_accounts, [{ account_id: 42, pool_id: 'west' }]);
})().catch((error) => { console.error(error); process.exitCode = 1; });
`
	cmd := exec.Command(node, "-e", script, "../../ui/assets/app.js", string(controls))
	if output, err := cmd.CombinedOutput(); err != nil {
		t.Fatalf("Plus proxy UI load/edit/save behavior failed: %v\n%s", err, output)
	}
}

func selectedOption(sel *html.Node) string {
	first := ""
	for c := sel.FirstChild; c != nil; c = c.NextSibling {
		if c.Type != html.ElementNode || c.Data != "option" {
			continue
		}
		if hasAttr(c, "selected") {
			return attr(c, "value")
		}
		if first == "" {
			first = attr(c, "value")
		}
	}
	return first
}

// formValue 把配置 JSON 值转成表单里的写法（名单为逗号分隔）。
func formValue(v any) string {
	list, ok := v.([]any)
	if !ok {
		return fmt.Sprint(v)
	}
	parts := make([]string, len(list))
	for i, item := range list {
		parts[i] = fmt.Sprint(item)
	}
	return strings.Join(parts, ",")
}

func attr(n *html.Node, key string) string {
	for _, a := range n.Attr {
		if a.Key == key {
			return a.Val
		}
	}
	return ""
}

func hasAttr(n *html.Node, key string) bool {
	for _, a := range n.Attr {
		if a.Key == key {
			return true
		}
	}
	return false
}
