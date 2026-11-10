# 逆向工具链（本次还原实际使用的脚本）

复现本项目的逆向分析流程：

1. **解包**：`unzip xxx.s2plugin -d extract/`
2. **pcln.go** — 从被剥离符号的 Go 二进制恢复函数名与地址边界
   ```bash
   go run pcln.go <binary> '正则过滤'        # 如 'ws-sse-accelerator'
   ```
   原理：`-s -w` 只删符号表；运行时必需的 pclntab（`__gopclntab` /
   `.gopclntab` 段）原样保留，`debug/gosym` 可直接解析。
3. **llvm-objdump** — 按函数边界逐函数反汇编
   ```bash
   llvm-objdump --disassemble --start-address=0x... --stop-address=0x... <binary>
   ```
4. **annotate.py** — 把反汇编里的 `bl/b` 目标地址批量注释为函数名
   （依赖 funcs-all.txt 全量函数表；ARM64 的 ADRP+ADD 对解析内联在其中）
5. **vread.go** — 按虚拟地址 dump 字符串常量（验证 rodata 引用）
   ```bash
   go run vread.go <binary> 0x10058bed6 0x1005907f7
   ```

无对应工具的补充手法（本次用到，见 REVERSE_ENGINEERING.md §4）：
- MOVK 立即数小端解码 → 还原编译器内联的短字符串比较
  （如 `".completed"`、`"data: "`）
- 手工解析 Go rtype/structType/name 编码 → 拿到结构体字段名与 json tag
  （Config 20 字段、parseEvent 的 `json:"response"` 即由此得来）
- GOMODCACHE 中的库源码 → 对齐结构体偏移（DialOptions、http.Transport）
