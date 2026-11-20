// Package timezone 实现插件侧的「请求时区绑定」：内嵌 463 项 IANA 时区目录、
// 出口 IP 时区探测（带单飞与正负缓存）以及对齐 sub2api-bps 的保守请求改写。
package timezone

import (
	_ "embed"
	"sort"
	"strings"
	"time"
	_ "time/tzdata"
)

// DefaultFixedTimezone 是固定时区模式在配置页的默认预填值（对齐 sub2api-bps）。
const DefaultFixedTimezone = "Asia/Singapore"

//go:embed timezones.txt
var rawTimezones string

var (
	catalogList []string
	catalogSet  map[string]struct{}
)

func init() {
	lines := strings.Split(rawTimezones, "\n")
	catalogList = make([]string, 0, len(lines))
	catalogSet = make(map[string]struct{}, len(lines))
	for _, line := range lines {
		name := strings.TrimSpace(line)
		if name == "" {
			continue
		}
		if _, dup := catalogSet[name]; dup {
			continue
		}
		catalogSet[name] = struct{}{}
		catalogList = append(catalogList, name)
	}
	sort.Strings(catalogList)
}

// Options 返回按字典序排列的合法 IANA 时区列表副本。
func Options() []string {
	out := make([]string, len(catalogList))
	copy(out, catalogList)
	return out
}

// IsAllowed 判断 name 是否在 463 项 IANA 白名单内且可被标准库 tzdata 加载。
// 要求精确匹配（不允许首尾空白）。
func IsAllowed(name string) bool {
	if name == "" {
		return false
	}
	if _, ok := catalogSet[name]; !ok {
		return false
	}
	_, err := time.LoadLocation(name)
	return err == nil
}
