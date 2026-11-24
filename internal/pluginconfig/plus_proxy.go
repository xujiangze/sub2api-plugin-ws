package pluginconfig

import (
	"errors"
	"fmt"
	"net"
	"net/netip"
	"strconv"
	"strings"
	"unicode/utf8"

	"golang.org/x/net/idna"
)

const (
	maxPlusProxyPools        = 32
	maxPlusProxyNodesPerPool = 128
	maxPlusProxyNodes        = 1024
	maxPlusProxyAccounts     = 1024
	maxPlusProxyURLBytes     = 4096
)

// PlusProxyPool is an explicitly assigned set of proxy nodes. It does not imply
// that an account is Plus; request eligibility must be checked separately.
type PlusProxyPool struct {
	ID        string   `json:"id"`
	Name      string   `json:"name"`
	ProxyURLs []string `json:"proxy_urls"`
}

// PlusProxyAccount assigns a host account ID to a pool, without changing its plan.
type PlusProxyAccount struct {
	AccountID int64  `json:"account_id"`
	PoolID    string `json:"pool_id"`
}

// PlusProxyPool returns the pool for a positive account ID, with a copied node
// slice: an explicit assignment wins, otherwise the optional default pool is
// used. A dangling explicit assignment never falls back to the default pool. It
// does not determine request eligibility: callers must independently require an
// access-token account whose plan is exactly plus.
func (c Config) PlusProxyPool(accountID int64) (PlusProxyPool, bool) {
	if accountID <= 0 {
		return PlusProxyPool{}, false
	}
	poolID := c.PlusProxyDefaultPoolID
	for _, account := range c.PlusProxyAccounts {
		if account.AccountID == accountID {
			poolID = account.PoolID
			break
		}
	}
	if poolID == "" {
		return PlusProxyPool{}, false
	}
	for _, pool := range c.PlusProxyPools {
		if pool.ID == poolID {
			pool.ProxyURLs = append([]string(nil), pool.ProxyURLs...)
			return pool, true
		}
	}
	return PlusProxyPool{}, false
}

func (c Config) validatePlusProxy() error {
	if len(c.PlusProxyPools) > maxPlusProxyPools {
		return fmt.Errorf("plus_proxy_pools 最多 %d 个代理池", maxPlusProxyPools)
	}
	if len(c.PlusProxyAccounts) > maxPlusProxyAccounts {
		return fmt.Errorf("plus_proxy_accounts 最多 %d 个账号分配", maxPlusProxyAccounts)
	}
	totalNodes := 0
	pools := make(map[string]struct{}, len(c.PlusProxyPools))
	for i, pool := range c.PlusProxyPools {
		if !validPlusProxyPoolID(pool.ID) {
			return fmt.Errorf("plus_proxy_pools[%d].id 必须为 1 到 64 位字母、数字、点、下划线或连字符，并以字母或数字开头", i)
		}
		if _, exists := pools[pool.ID]; exists {
			return fmt.Errorf("plus_proxy_pools[%d].id 重复", i)
		}
		pools[pool.ID] = struct{}{}
		if utf8.RuneCountInString(pool.Name) > 128 {
			return fmt.Errorf("plus_proxy_pools[%d].name 最多 128 个字符", i)
		}
		if len(pool.ProxyURLs) == 0 || len(pool.ProxyURLs) > maxPlusProxyNodesPerPool {
			return fmt.Errorf("plus_proxy_pools[%d].proxy_urls 必须包含 1 到 %d 个节点", i, maxPlusProxyNodesPerPool)
		}
		totalNodes += len(pool.ProxyURLs)
		if totalNodes > maxPlusProxyNodes {
			return fmt.Errorf("plus_proxy_pools.proxy_urls 合计最多 %d 个节点", maxPlusProxyNodes)
		}
		for j, proxyURL := range pool.ProxyURLs {
			if _, err := canonicalPlusProxyURL(proxyURL); err != nil {
				return fmt.Errorf("plus_proxy_pools[%d].proxy_urls[%d]: %w", i, j, err)
			}
		}
	}
	if c.PlusProxyDefaultPoolID != "" {
		if _, exists := pools[c.PlusProxyDefaultPoolID]; !exists {
			return errors.New("plus_proxy_default_pool_id 必须引用已存在的代理池")
		}
	}
	accounts := make(map[int64]struct{}, len(c.PlusProxyAccounts))
	for i, account := range c.PlusProxyAccounts {
		if account.AccountID <= 0 {
			return fmt.Errorf("plus_proxy_accounts[%d].account_id 必须为正整数", i)
		}
		if _, exists := accounts[account.AccountID]; exists {
			return fmt.Errorf("plus_proxy_accounts[%d].account_id 重复", i)
		}
		accounts[account.AccountID] = struct{}{}
		if _, exists := pools[account.PoolID]; !exists {
			return fmt.Errorf("plus_proxy_accounts[%d].pool_id 必须引用已存在的代理池", i)
		}
	}
	return nil
}

// canonicalPlusProxyURL is deliberately stricter than the legacy global proxy
// parser. Never include raw input or net/url errors here: both may contain auth.
func canonicalPlusProxyURL(raw string) (string, error) {
	raw = strings.TrimSpace(raw)
	if raw == "" || len(raw) > maxPlusProxyURLBytes {
		return "", fmt.Errorf("代理地址不能为空且最多 %d 字节", maxPlusProxyURLBytes)
	}
	u, err := ParseProxyURL(raw)
	if err != nil {
		return "", err // ParseProxyURL already uses credential-free errors.
	}
	if u.Opaque != "" || u.RawQuery != "" || u.ForceQuery || strings.Contains(raw, "#") ||
		u.Fragment != "" || u.Path != "" && u.Path != "/" || u.RawPath != "" {
		return "", errors.New("代理地址路径仅允许 /，不允许查询参数或片段")
	}
	u.Scheme = strings.ToLower(u.Scheme)
	host, port := u.Hostname(), u.Port()
	if host == "" || port == "" && strings.HasSuffix(u.Host, ":") {
		return "", errors.New("代理主机或端口无效")
	}
	isIPv6 := strings.Contains(host, ":")
	if isIPv6 {
		addr, err := netip.ParseAddr(host)
		if err != nil || !addr.Is6() || !strings.HasPrefix(u.Host, "[") {
			return "", errors.New("代理 IPv6 地址无效，必须使用方括号")
		}
		host = addr.String()
	} else {
		if strings.ContainsAny(u.Host, "[]") {
			return "", errors.New("代理主机无效")
		}
		ascii, err := idna.Lookup.ToASCII(host)
		if err != nil || strings.Trim(ascii, ".") == "" {
			return "", errors.New("代理主机无效")
		}
		host = strings.ToLower(ascii)
	}
	if port != "" {
		n, err := strconv.Atoi(port)
		if err != nil || n < 1 || n > 65535 {
			return "", errors.New("代理端口必须在 1 到 65535 之间")
		}
		port = strconv.Itoa(n)
		if u.Scheme == "http" && n == 80 || u.Scheme == "https" && n == 443 ||
			(u.Scheme == "socks5" || u.Scheme == "socks5h") && n == 1080 {
			port = ""
		}
	}
	switch {
	case port != "":
		u.Host = net.JoinHostPort(host, port)
	case isIPv6:
		u.Host = "[" + host + "]"
	default:
		u.Host = host
	}
	u.Path = ""
	return u.String(), nil
}

// normalizePlusProxyPools operates only on Parse's private nested-slice copies.
// Validate runs first so submitted-node limits cannot be bypassed by duplicates.
func (c *Config) normalizePlusProxyPools() error {
	for i := range c.PlusProxyPools {
		pool := &c.PlusProxyPools[i]
		nodes := make([]string, 0, len(pool.ProxyURLs))
		seen := make(map[string]struct{}, len(pool.ProxyURLs))
		for j, proxyURL := range pool.ProxyURLs {
			canonical, err := canonicalPlusProxyURL(proxyURL)
			if err != nil {
				return fmt.Errorf("plus_proxy_pools[%d].proxy_urls[%d]: %w", i, j, err)
			}
			if _, duplicate := seen[canonical]; !duplicate {
				seen[canonical] = struct{}{}
				nodes = append(nodes, canonical)
			}
		}
		pool.ProxyURLs = nodes
	}
	return nil
}

func validPlusProxyPoolID(id string) bool {
	if len(id) == 0 || len(id) > 64 {
		return false
	}
	for i := range id {
		ch := id[i]
		if ch >= 'a' && ch <= 'z' || ch >= 'A' && ch <= 'Z' || ch >= '0' && ch <= '9' {
			continue
		}
		if i == 0 || ch != '.' && ch != '_' && ch != '-' {
			return false
		}
	}
	return true
}

func clonePlusProxyPools(pools []PlusProxyPool) []PlusProxyPool {
	out := make([]PlusProxyPool, len(pools))
	for i, pool := range pools {
		out[i] = pool
		out[i].ID = strings.TrimSpace(pool.ID)
		out[i].Name = strings.TrimSpace(pool.Name)
		out[i].ProxyURLs = make([]string, len(pool.ProxyURLs))
		for j, proxyURL := range pool.ProxyURLs {
			out[i].ProxyURLs[j] = strings.TrimSpace(proxyURL)
		}
	}
	return out
}
