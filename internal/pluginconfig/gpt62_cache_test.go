package pluginconfig

import (
	"bytes"
	"encoding/json"
	"errors"
	"fmt"
	"os"
	"os/exec"
	"reflect"
	"testing"

	"golang.org/x/net/html"
)

func TestGPT62CacheDefaultInstructionsDefault(t *testing.T) {
	encoded, err := json.Marshal(Default())
	if err != nil {
		t.Fatal(err)
	}
	var fields map[string]json.RawMessage
	if err := json.Unmarshal(encoded, &fields); err != nil {
		t.Fatal(err)
	}
	if got := string(fields["gpt62_cache_default_instructions"]); got != "false" {
		t.Fatalf("指令缓存修复默认应显式序列化为 false，得到 %q", got)
	}
}

func TestGPT62CacheDefaultInstructionsParse(t *testing.T) {
	for _, tc := range []struct {
		name string
		json string
		want bool
	}{
		{"空输入", "", false},
		{"旧空配置", "{}", false},
		{"显式开启", `{"gpt62_cache_default_instructions":true}`, true},
		{"显式关闭", `{"gpt62_cache_default_instructions":false}`, false},
	} {
		t.Run(tc.name, func(t *testing.T) {
			cfg, normalized, err := Parse([]byte(tc.json))
			if err != nil {
				t.Fatalf("合法指令缓存修复配置被拒: %v", err)
			}
			if cfg.GPT62CacheDefaultInstructions != tc.want {
				t.Fatalf("指令缓存修复应为 %v，得到 %v", tc.want, cfg.GPT62CacheDefaultInstructions)
			}
			var fields map[string]json.RawMessage
			if err := json.Unmarshal(normalized, &fields); err != nil {
				t.Fatal(err)
			}
			if got := string(fields["gpt62_cache_default_instructions"]); got != fmt.Sprint(tc.want) {
				t.Fatalf("规范化配置的开关应为 %v，得到 %q", tc.want, got)
			}
			again, normalizedAgain, err := Parse(normalized)
			if err != nil {
				t.Fatalf("规范化配置无法重新解析: %v", err)
			}
			if again.GPT62CacheDefaultInstructions != tc.want {
				t.Fatalf("指令缓存开关 roundtrip 后应为 %v，得到 %v", tc.want, again.GPT62CacheDefaultInstructions)
			}
			if err := json.Unmarshal(normalizedAgain, &fields); err != nil {
				t.Fatal(err)
			}
			if got := string(fields["gpt62_cache_default_instructions"]); got != fmt.Sprint(tc.want) {
				t.Fatalf("指令缓存开关 roundtrip 序列化后应为 %v，得到 %q", tc.want, got)
			}
			cfg.GPT62CacheDefaultInstructions = false
			if !reflect.DeepEqual(cfg, Default()) {
				t.Fatal("指令缓存开关不应改变其他配置默认值")
			}
		})
	}
}

func TestGPT62CacheDefaultInstructionsRejectsWrongTypes(t *testing.T) {
	for _, value := range []string{`"true"`, `"false"`, `0`, `1`, `[]`, `{}`} {
		t.Run(value, func(t *testing.T) {
			cfg, normalized, err := Parse([]byte(`{"gpt62_cache_default_instructions":` + value + `}`))
			var typeErr *json.UnmarshalTypeError
			if !errors.As(err, &typeErr) {
				t.Fatalf("非布尔开关应报类型错误，得到 %v", err)
			}
			if normalized != nil || !reflect.DeepEqual(cfg, Config{}) {
				t.Fatal("类型错误应返回零配置且不生成规范化配置")
			}
		})
	}
}

func TestGPT62CacheDefaultInstructionsLegacyConfig(t *testing.T) {
	const legacy = `{"websocket_enabled":false,"http_fallback_before_first_event":false,"enable_http2":false,"websocket_scope":"denylist","websocket_accounts":[7,42],"dial_timeout_seconds":45,"idle_websocket_timeout_seconds":120,"max_idle_websockets_per_account":8,"proxy_mode":"fixed","fixed_proxy_url":"socks5://127.0.0.1:1080","request_timezone_mode":"fixed","fixed_request_timezone":"Asia/Singapore","request_timezone_probe_urls":["http://127.0.0.1:8080/geo"]}`
	cfg, normalized, err := Parse([]byte(legacy))
	if err != nil {
		t.Fatalf("旧配置应兼容: %v", err)
	}
	want := Default()
	want.WebSocketEnabled = false
	want.HTTPFallbackBeforeFirstEvent = false
	want.EnableHTTP2 = false
	want.WebSocketScope = "denylist"
	want.WebSocketAccounts = []int64{7, 42}
	want.DialTimeoutSeconds = 45
	want.IdleWebSocketTimeoutSeconds = 120
	want.MaxIdleWebSocketsPerAccount = 8
	want.ProxyMode = "fixed"
	want.FixedProxyURL = "socks5://127.0.0.1:1080"
	want.RequestTimezoneMode = "fixed"
	want.FixedRequestTimezone = "Asia/Singapore"
	want.RequestTimezoneProbeURLs = []string{"http://127.0.0.1:8080/geo"}
	if !reflect.DeepEqual(cfg, want) {
		t.Fatalf("旧配置应保持原值且指令缓存默认关闭，得到 %+v", cfg)
	}
	again, _, err := Parse(normalized)
	if err != nil || !reflect.DeepEqual(again, want) {
		t.Fatalf("旧配置规范化后不能保持原值: %+v, %v", again, err)
	}
}

func TestGPT62CacheUIFormDefault(t *testing.T) {
	controls := gpt62CacheUIControls(t)
	field, ok := controls["gpt62_cache_default_instructions"]
	if !ok {
		t.Fatal("配置页缺少独立的指令缓存复选框")
	}
	if field["type"] != "checkbox" || field["checked"] != false {
		t.Fatalf("指令缓存应是默认未选中的复选框，得到 %v", field)
	}
}

func TestGPT62CacheUISaveSerializesBoolean(t *testing.T) {
	node, err := exec.LookPath("node")
	if err != nil {
		t.Skip("UI 保存行为测试需要 Node.js")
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
const key = 'gpt62_cache_default_instructions';
async function save(initial, selected, want) {
  const elements = Object.fromEntries(Object.entries(defaults).map(([name, field]) =>
    [name, Object.assign({}, field, { addEventListener() {} })]));
  const form = Object.assign({ elements }, elements);
  const listeners = {};
  const nodes = Object.fromEntries(['status', 'fixed-proxy-row', 'ws-accounts-row',
    'ws-accounts-label', 'fixed-timezone-row', 'timezone-probe-urls-row',
    'plus-proxy-pools', 'plus-proxy-accounts', 'plus-proxy-add-pool',
    'plus-proxy-add-account', 'plus-proxy-pools-empty', 'plus-proxy-accounts-empty',
    'plus-proxy-default-pool', 'iana-timezones', 'save', 'test'].map((id) => [id, {
      style: {}, replaceChildren() {},
      addEventListener(event, handler) { listeners[id + ':' + event] = handler; }
    }]));
  nodes['config-form'] = form;
  const payloads = [];
  const bridge = {
    ready() {}, resize() {},
    async load() { return { config: initial }; },
    async save(data) {
      payloads.push(JSON.parse(JSON.stringify(data)));
      return { config: data };
    }
  };
  class FormData {
    constructor(target) { this.target = target; }
    *entries() {
      for (const [name, field] of Object.entries(this.target.elements)) {
        if (field.type !== 'checkbox' || field.checked) yield [name, String(field.value)];
      }
    }
  }
  vm.runInNewContext(source, {
    window: { Sub2APIPluginBridge: bridge },
    document: {
      getElementById: (id) => nodes[id], body: { scrollHeight: 600 },
      createElement() { return {}; }, createDocumentFragment() { return { appendChild() {} }; }
    },
    FormData
  });
  await Promise.resolve();
  assert.ok(form[key], '配置页缺少指令缓存复选框');
  assert.equal(form[key].checked, !!initial[key], '加载配置应正确回显开关');
  if (selected !== undefined) form[key].checked = selected;
  assert.equal(typeof listeners['save:click'], 'function', '保存必须继续走 click 通道');
  listeners['save:click']();
  await Promise.resolve();
  assert.equal(payloads.length, 1);
  assert.equal(typeof payloads[0][key], 'boolean', '保存开关必须是 JSON 布尔值');
  assert.equal(payloads[0][key], want, '保存应读取 checked，而不是 on 字符串或旧值');
  assert.equal(payloads[0].websocket_enabled, true);
  assert.equal(payloads[0].enable_http2, true);
  assert.equal(payloads[0].request_timezone_mode, 'egress_auto');
}
(async () => {
  await save({}, undefined, false);
  await save({ [key]: true }, undefined, true);
  await save({ [key]: false }, undefined, false);
  await save({ [key]: true }, false, false);
  await save({ [key]: false }, true, true);
})().catch((error) => { console.error(error); process.exitCode = 1; });
`
	cmd := exec.Command(node, "-e", script, "../../ui/assets/app.js", string(controls))
	if output, err := cmd.CombinedOutput(); err != nil {
		t.Fatalf("UI click 保存未正确序列化开关: %v\n%s", err, output)
	}
}

func gpt62CacheUIControls(t *testing.T) map[string]map[string]any {
	t.Helper()
	page, err := os.ReadFile("../../ui/index.html")
	if err != nil {
		t.Fatal(err)
	}
	doc, err := html.Parse(bytes.NewReader(page))
	if err != nil {
		t.Fatal(err)
	}
	defaults := formDefaults(doc)
	controls := map[string]map[string]any{}
	var walk func(*html.Node)
	walk = func(n *html.Node) {
		name := attr(n, "name")
		if n.Type == html.ElementNode && name != "" && (n.Data == "input" || n.Data == "select" || n.Data == "textarea") {
			if _, exists := controls[name]; exists {
				t.Fatalf("配置页字段 %s 重复", name)
			}
			kind := attr(n, "type")
			value := defaults[name]
			if kind == "checkbox" {
				value = "on"
			}
			controls[name] = map[string]any{"type": kind, "value": value, "checked": hasAttr(n, "checked")}
		}
		for child := n.FirstChild; child != nil; child = child.NextSibling {
			walk(child)
		}
	}
	walk(doc)
	return controls
}
