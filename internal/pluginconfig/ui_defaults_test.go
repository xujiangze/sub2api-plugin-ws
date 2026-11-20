package pluginconfig

import (
	"bytes"
	"encoding/json"
	"fmt"
	"os"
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
