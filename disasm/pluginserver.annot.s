===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.New
RANGE: 0x100527c90-0x100527f20
===============================================================

0000000100001000 <__text>:
100527c90: f9400b90    	ldr	x16, [x28, #0x10]
100527c94: d109c3f1    	sub	x17, sp, #0x270
100527c98: eb10023f    	cmp	x17, x16
100527c9c: 54001389    	b.ls	0x100527f0c <__text+0x526f0c>
100527ca0: d10bc3f4    	sub	x20, sp, #0x2f0
100527ca4: a93ffa9d    	stp	x29, x30, [x20, #-0x8]
100527ca8: 9100029f    	mov	sp, x20
100527cac: d10023fd    	sub	x29, sp, #0x8
100527cb0: 910303e0    	add	x0, sp, #0xc0
100527cb4: f0002e41    	adrp	x1, 0x100af2000 <_xpc_date_create_from_current+0x100af2000>
100527cb8: 9128e021    	add	x1, x1, #0xa38
100527cbc: ad404430    	ldp	q16, q17, [x1]
100527cc0: ad004410    	stp	q16, q17, [x0]
100527cc4: ad414430    	ldp	q16, q17, [x1, #0x20]
100527cc8: ad014410    	stp	q16, q17, [x0, #0x20]
100527ccc: ad424430    	ldp	q16, q17, [x1, #0x40]
100527cd0: ad024410    	stp	q16, q17, [x0, #0x40]
100527cd4: ad434430    	ldp	q16, q17, [x1, #0x60]
100527cd8: ad034410    	stp	q16, q17, [x0, #0x60]
100527cdc: ad444430    	ldp	q16, q17, [x1, #0x80]
100527ce0: ad044410    	stp	q16, q17, [x0, #0x80]
100527ce4: f9405039    	ldr	x25, [x1, #0xa0]
100527ce8: f9005019    	str	x25, [x0, #0xa0]
100527cec: 97ed5c5d    	bl	0x10007ee60 <__text+0x7de60>    ; -> runtime.makemap_small
100527cf0: f900b3e0    	str	x0, [sp, #0x160]
100527cf4: 910863e0    	add	x0, sp, #0x218
100527cf8: 910303e1    	add	x1, sp, #0xc0
100527cfc: ad404430    	ldp	q16, q17, [x1]
100527d00: ad004410    	stp	q16, q17, [x0]
100527d04: ad414430    	ldp	q16, q17, [x1, #0x20]
100527d08: ad014410    	stp	q16, q17, [x0, #0x20]
100527d0c: ad424430    	ldp	q16, q17, [x1, #0x40]
100527d10: ad024410    	stp	q16, q17, [x0, #0x40]
100527d14: ad434430    	ldp	q16, q17, [x1, #0x60]
100527d18: ad034410    	stp	q16, q17, [x0, #0x60]
100527d1c: ad444430    	ldp	q16, q17, [x1, #0x80]
100527d20: ad044410    	stp	q16, q17, [x0, #0x80]
100527d24: f9405039    	ldr	x25, [x1, #0xa0]
100527d28: f9005019    	str	x25, [x0, #0xa0]
100527d2c: 910023e0    	add	x0, sp, #0x8
100527d30: ad404430    	ldp	q16, q17, [x1]
100527d34: ad004410    	stp	q16, q17, [x0]
100527d38: ad414430    	ldp	q16, q17, [x1, #0x20]
100527d3c: ad014410    	stp	q16, q17, [x0, #0x20]
100527d40: ad424430    	ldp	q16, q17, [x1, #0x40]
100527d44: ad024410    	stp	q16, q17, [x0, #0x40]
100527d48: ad434430    	ldp	q16, q17, [x1, #0x60]
100527d4c: ad034410    	stp	q16, q17, [x0, #0x60]
100527d50: ad444430    	ldp	q16, q17, [x1, #0x80]
100527d54: ad044410    	stp	q16, q17, [x0, #0x80]
100527d58: f9405039    	ldr	x25, [x1, #0xa0]
100527d5c: f9005019    	str	x25, [x0, #0xa0]
100527d60: 97ffc1cc    	bl	0x100518490 <__text+0x517490>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.New
100527d64: f900b7e0    	str	x0, [sp, #0x168]
100527d68: 9105c3e0    	add	x0, sp, #0x170
100527d6c: 910863e1    	add	x1, sp, #0x218
100527d70: ad404430    	ldp	q16, q17, [x1]
100527d74: ad004410    	stp	q16, q17, [x0]
100527d78: ad414430    	ldp	q16, q17, [x1, #0x20]
100527d7c: ad014410    	stp	q16, q17, [x0, #0x20]
100527d80: ad424430    	ldp	q16, q17, [x1, #0x40]
100527d84: ad024410    	stp	q16, q17, [x0, #0x40]
100527d88: ad434430    	ldp	q16, q17, [x1, #0x60]
100527d8c: ad034410    	stp	q16, q17, [x0, #0x60]
100527d90: ad444430    	ldp	q16, q17, [x1, #0x80]
100527d94: ad044410    	stp	q16, q17, [x0, #0x80]
100527d98: f9405039    	ldr	x25, [x1, #0xa0]
100527d9c: f9005019    	str	x25, [x0, #0xa0]
100527da0: 97ed5c30    	bl	0x10007ee60 <__text+0x7de60>    ; -> runtime.makemap_small
100527da4: f90173e0    	str	x0, [sp, #0x2e0]
100527da8: 97ed5c2e    	bl	0x10007ee60 <__text+0x7de60>    ; -> runtime.makemap_small
100527dac: f9016fe0    	str	x0, [sp, #0x2d8]
100527db0: 97ed5c2c    	bl	0x10007ee60 <__text+0x7de60>    ; -> runtime.makemap_small
100527db4: f9016be0    	str	x0, [sp, #0x2d0]
100527db8: 90003920    	adrp	x0, 0x100c4b000 <_xpc_date_create_from_current+0x100c4b000>
100527dbc: 912fa000    	add	x0, x0, #0xbe8
100527dc0: 97ebd940    	bl	0x10001e2c0 <__text+0x1d2c0>    ; -> runtime.newobject
100527dc4: f9005fe0    	str	x0, [sp, #0xb8]
100527dc8: 91002001    	add	x1, x0, #0x8
100527dcc: 9000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100527dd0: b94c2362    	ldr	w2, [x27, #0xc20]
100527dd4: 34000262    	cbz	w2, 0x100527e20 <__text+0x526e20>
100527dd8: f90167e1    	str	x1, [sp, #0x2c8]
100527ddc: a94b1003    	ldp	x3, x4, [x0, #0xb0]
100527de0: a94c1805    	ldp	x5, x6, [x0, #0xc0]
100527de4: 97ed7ffb    	bl	0x100087dd0 <__text+0x86dd0>    ; -> runtime.gcWriteBarrier8
100527de8: f940b7e7    	ldr	x7, [sp, #0x168]
100527dec: a9000f27    	stp	x7, x3, [x25]
100527df0: f94173e3    	ldr	x3, [sp, #0x2e0]
100527df4: a9011323    	stp	x3, x4, [x25, #0x10]
100527df8: f9416fe3    	ldr	x3, [sp, #0x2d8]
100527dfc: a9021723    	stp	x3, x5, [x25, #0x20]
100527e00: f9416be3    	ldr	x3, [sp, #0x2d0]
100527e04: a9031b23    	stp	x3, x6, [x25, #0x30]
100527e08: 90003a20    	adrp	x0, 0x100c6b000 <_xpc_date_create_from_current+0x100c6b000>
100527e0c: 911d6000    	add	x0, x0, #0x758
100527e10: 9105c3e2    	add	x2, sp, #0x170
100527e14: 97ebe8a3    	bl	0x1000220a0 <__text+0x210a0>    ; -> runtime.wbMove
100527e18: f9405fe0    	ldr	x0, [sp, #0xb8]
100527e1c: f94167e1    	ldr	x1, [sp, #0x2c8]
100527e20: 9105c3e2    	add	x2, sp, #0x170
100527e24: ad404450    	ldp	q16, q17, [x2]
100527e28: ad004430    	stp	q16, q17, [x1]
100527e2c: ad414450    	ldp	q16, q17, [x2, #0x20]
100527e30: ad014430    	stp	q16, q17, [x1, #0x20]
100527e34: ad424450    	ldp	q16, q17, [x2, #0x40]
100527e38: ad024430    	stp	q16, q17, [x1, #0x40]
100527e3c: ad434450    	ldp	q16, q17, [x2, #0x60]
100527e40: ad034430    	stp	q16, q17, [x1, #0x60]
100527e44: ad444450    	ldp	q16, q17, [x2, #0x80]
100527e48: ad044430    	stp	q16, q17, [x1, #0x80]
100527e4c: f9405059    	ldr	x25, [x2, #0xa0]
100527e50: f9005039    	str	x25, [x1, #0xa0]
100527e54: f940b7e1    	ldr	x1, [sp, #0x168]
100527e58: f94173e2    	ldr	x2, [sp, #0x2e0]
100527e5c: a90b0801    	stp	x1, x2, [x0, #0xb0]
100527e60: f9416fe1    	ldr	x1, [sp, #0x2d8]
100527e64: f9416be2    	ldr	x2, [sp, #0x2d0]
100527e68: a90c0801    	stp	x1, x2, [x0, #0xc0]
100527e6c: b0003940    	adrp	x0, 0x100c50000 <_xpc_date_create_from_current+0x100c50000>
100527e70: 9108e000    	add	x0, x0, #0x238
100527e74: 97ebd913    	bl	0x10001e2c0 <__text+0x1d2c0>    ; -> runtime.newobject
100527e78: 91006001    	add	x1, x0, #0x18
100527e7c: 9000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100527e80: b94c2362    	ldr	w2, [x27, #0xc20]
100527e84: 340001e2    	cbz	w2, 0x100527ec0 <__text+0x526ec0>
100527e88: f90163e0    	str	x0, [sp, #0x2c0]
100527e8c: f90167e1    	str	x1, [sp, #0x2c8]
100527e90: a94c1003    	ldp	x3, x4, [x0, #0xc0]
100527e94: 97ed7fbf    	bl	0x100087d90 <__text+0x86d90>    ; -> runtime.gcWriteBarrier4
100527e98: f940b7e5    	ldr	x5, [sp, #0x168]
100527e9c: a9000f25    	stp	x5, x3, [x25]
100527ea0: f9405fe3    	ldr	x3, [sp, #0xb8]
100527ea4: a9011323    	stp	x3, x4, [x25, #0x10]
100527ea8: 90003a20    	adrp	x0, 0x100c6b000 <_xpc_date_create_from_current+0x100c6b000>
100527eac: 911d6000    	add	x0, x0, #0x758
100527eb0: 910863e2    	add	x2, sp, #0x218
100527eb4: 97ebe87b    	bl	0x1000220a0 <__text+0x210a0>    ; -> runtime.wbMove
100527eb8: f94163e0    	ldr	x0, [sp, #0x2c0]
100527ebc: f94167e1    	ldr	x1, [sp, #0x2c8]
100527ec0: 910863e2    	add	x2, sp, #0x218
100527ec4: ad404450    	ldp	q16, q17, [x2]
100527ec8: ad004430    	stp	q16, q17, [x1]
100527ecc: ad414450    	ldp	q16, q17, [x2, #0x20]
100527ed0: ad014430    	stp	q16, q17, [x1, #0x20]
100527ed4: ad424450    	ldp	q16, q17, [x2, #0x40]
100527ed8: ad024430    	stp	q16, q17, [x1, #0x40]
100527edc: ad434450    	ldp	q16, q17, [x2, #0x60]
100527ee0: ad034430    	stp	q16, q17, [x1, #0x60]
100527ee4: ad444450    	ldp	q16, q17, [x2, #0x80]
100527ee8: ad044430    	stp	q16, q17, [x1, #0x80]
100527eec: f9405059    	ldr	x25, [x2, #0xa0]
100527ef0: f9005039    	str	x25, [x1, #0xa0]
100527ef4: f940b7e1    	ldr	x1, [sp, #0x168]
100527ef8: f9405fe2    	ldr	x2, [sp, #0xb8]
100527efc: a90c0801    	stp	x1, x2, [x0, #0xc0]
100527f00: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100527f04: 910bc3ff    	add	sp, sp, #0x2f0
100527f08: d65f03c0    	ret
100527f0c: aa1e03e3    	mov	x3, x30
100527f10: 97ed7808    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
100527f14: 17ffff5f    	b	0x100527c90 <__text+0x526c90>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.New
		...
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).GetInfo
RANGE: 0x100527f20-0x100527fe0
===============================================================

0000000100001000 <__text>:
100527f20: f9400b90    	ldr	x16, [x28, #0x10]
100527f24: eb3063ff    	cmp	sp, x16
100527f28: 54000569    	b.ls	0x100527fd4 <__text+0x526fd4>
100527f2c: f81c0ffe    	str	x30, [sp, #-0x40]!
100527f30: f81f83fd    	stur	x29, [sp, #-0x8]
100527f34: d10023fd    	sub	x29, sp, #0x8
100527f38: d0003960    	adrp	x0, 0x100c55000 <_xpc_date_create_from_current+0x100c55000>
100527f3c: 91330000    	add	x0, x0, #0xcc0
100527f40: 97ebd8e0    	bl	0x10001e2c0 <__text+0x1d2c0>    ; -> runtime.newobject
100527f44: f9001be0    	str	x0, [sp, #0x30]
100527f48: 900003e1    	adrp	x1, 0x1005a3000 <_xpc_date_create_from_current+0x1005a3000>
100527f4c: 910a0421    	add	x1, x1, #0x281
100527f50: d28004e2    	mov	x2, #0x27               ; =39
100527f54: a9008801    	stp	x1, x2, [x0, #0x8]
100527f58: 90000301    	adrp	x1, 0x100587000 <_xpc_date_create_from_current+0x100587000>
100527f5c: 9112fc21    	add	x1, x1, #0x4bf
100527f60: d28000a2    	mov	x2, #0x5                ; =5
100527f64: a9018801    	stp	x1, x2, [x0, #0x18]
100527f68: b20003e1    	mov	x1, #0x100000001        ; =4294967297
100527f6c: f9001401    	str	x1, [x0, #0x28]
100527f70: b27c03e0    	orr	x0, xzr, #0x10
100527f74: f0003161    	adrp	x1, 0x100b56000 <_xpc_date_create_from_current+0x100b56000>
100527f78: 9126c021    	add	x1, x1, #0x9b0
100527f7c: b24003e2    	orr	x2, xzr, #0x1
100527f80: 97ebdb10    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
100527f84: f00003a1    	adrp	x1, 0x10059e000 <_xpc_date_create_from_current+0x10059e000>
100527f88: 91385021    	add	x1, x1, #0xe14
100527f8c: d2800442    	mov	x2, #0x22               ; =34
100527f90: a9000801    	stp	x1, x2, [x0]
100527f94: b24003e1    	orr	x1, xzr, #0x1
100527f98: f9401be2    	ldr	x2, [sp, #0x30]
100527f9c: a9038441    	stp	x1, x1, [x2, #0x38]
100527fa0: 9000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100527fa4: b94c2361    	ldr	w1, [x27, #0xc20]
100527fa8: 34000081    	cbz	w1, 0x100527fb8 <__text+0x526fb8>
100527fac: f9401843    	ldr	x3, [x2, #0x30]
100527fb0: 97ed7f70    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
100527fb4: a9000f20    	stp	x0, x3, [x25]
100527fb8: f9001840    	str	x0, [x2, #0x30]
100527fbc: aa0203e0    	mov	x0, x2
100527fc0: aa1f03e1    	mov	x1, xzr
100527fc4: aa1f03e2    	mov	x2, xzr
100527fc8: f85f83fd    	ldur	x29, [sp, #-0x8]
100527fcc: f84407fe    	ldr	x30, [sp], #0x40
100527fd0: d65f03c0    	ret
100527fd4: aa1e03e3    	mov	x3, x30
100527fd8: 97ed77d6    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
100527fdc: 17ffffd1    	b	0x100527f20 <__text+0x526f20>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).GetInfo
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).Health
RANGE: 0x100527fe0-0x1005280a0
===============================================================

0000000100001000 <__text>:
100527fe0: f9400b90    	ldr	x16, [x28, #0x10]
100527fe4: eb3063ff    	cmp	sp, x16
100527fe8: 540004c9    	b.ls	0x100528080 <__text+0x527080>
100527fec: f81c0ffe    	str	x30, [sp, #-0x40]!
100527ff0: f81f83fd    	stur	x29, [sp, #-0x8]
100527ff4: d10023fd    	sub	x29, sp, #0x8
100527ff8: b4000280    	cbz	x0, 0x100528048 <__text+0x527048>
100527ffc: a94c1003    	ldp	x3, x4, [x0, #0xc0]
100528000: b4000243    	cbz	x3, 0x100528048 <__text+0x527048>
100528004: b4000224    	cbz	x4, 0x100528048 <__text+0x527048>
100528008: b27a03e0    	orr	x0, xzr, #0x40
10052800c: 900038c1    	adrp	x1, 0x100c40000 <_xpc_date_create_from_current+0x100c40000>
100528010: 91086021    	add	x1, x1, #0x218
100528014: b24003e2    	orr	x2, xzr, #0x1
100528018: 97ebde82    	bl	0x10001fa20 <__text+0x1ea20>    ; -> runtime.mallocgcSmallScanNoHeaderSC6
10052801c: b24003e3    	orr	x3, xzr, #0x1
100528020: 39002003    	strb	w3, [x0, #0x8]
100528024: b00003c3    	adrp	x3, 0x1005a1000 <_xpc_date_create_from_current+0x1005a1000>
100528028: 911a4063    	add	x3, x3, #0x690
10052802c: d28004a4    	mov	x4, #0x25               ; =37
100528030: a9011003    	stp	x3, x4, [x0, #0x10]
100528034: aa1f03e1    	mov	x1, xzr
100528038: aa1f03e2    	mov	x2, xzr
10052803c: f85f83fd    	ldur	x29, [sp, #-0x8]
100528040: f84407fe    	ldr	x30, [sp], #0x40
100528044: d65f03c0    	ret
100528048: b27a03e0    	orr	x0, xzr, #0x40
10052804c: 900038c1    	adrp	x1, 0x100c40000 <_xpc_date_create_from_current+0x100c40000>
100528050: 91086021    	add	x1, x1, #0x218
100528054: b24003e2    	orr	x2, xzr, #0x1
100528058: 97ebde72    	bl	0x10001fa20 <__text+0x1ea20>    ; -> runtime.mallocgcSmallScanNoHeaderSC6
10052805c: b0000363    	adrp	x3, 0x100595000 <_xpc_date_create_from_current+0x100595000>
100528060: 913eb463    	add	x3, x3, #0xfad
100528064: b27d07e4    	orr	x4, xzr, #0x18
100528068: a9011003    	stp	x3, x4, [x0, #0x10]
10052806c: aa1f03e1    	mov	x1, xzr
100528070: aa1f03e2    	mov	x2, xzr
100528074: f85f83fd    	ldur	x29, [sp, #-0x8]
100528078: f84407fe    	ldr	x30, [sp], #0x40
10052807c: d65f03c0    	ret
100528080: a90087e0    	stp	x0, x1, [sp, #0x8]
100528084: a9018fe2    	stp	x2, x3, [sp, #0x18]
100528088: aa1e03e3    	mov	x3, x30
10052808c: 97ed77a9    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
100528090: a94087e0    	ldp	x0, x1, [sp, #0x8]
100528094: a9418fe2    	ldp	x2, x3, [sp, #0x18]
100528098: 17ffffd2    	b	0x100527fe0 <__text+0x526fe0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).Health
10052809c: 00000000    	udf	#0x0
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).ValidateConfig
RANGE: 0x1005280a0-0x1005281d0
===============================================================

0000000100001000 <__text>:
1005280a0: f9400b90    	ldr	x16, [x28, #0x10]
1005280a4: d10203f1    	sub	x17, sp, #0x80
1005280a8: eb10023f    	cmp	x17, x16
1005280ac: 540007e9    	b.ls	0x1005281a8 <__text+0x5271a8>
1005280b0: d10403f4    	sub	x20, sp, #0x100
1005280b4: a93ffa9d    	stp	x29, x30, [x20, #-0x8]
1005280b8: 9100029f    	mov	sp, x20
1005280bc: d10023fd    	sub	x29, sp, #0x8
1005280c0: b4000083    	cbz	x3, 0x1005280d0 <__text+0x5270d0>
1005280c4: a9408460    	ldp	x0, x1, [x3, #0x8]
1005280c8: f9400c62    	ldr	x2, [x3, #0x18]
1005280cc: 14000004    	b	0x1005280dc <__text+0x5270dc>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).ValidateConfig
1005280d0: aa1f03e2    	mov	x2, xzr
1005280d4: aa1f03e1    	mov	x1, xzr
1005280d8: aa1f03e0    	mov	x0, xzr
1005280dc: 97ffaa71    	bl	0x100512aa0 <__text+0x511aa0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.Parse
1005280e0: b4000323    	cbz	x3, 0x100528144 <__text+0x527144>
1005280e4: aa0303e0    	mov	x0, x3
1005280e8: aa0403e1    	mov	x1, x4
1005280ec: 940013a1    	bl	0x10052cf70 <__text+0x52bf70>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.publicError
1005280f0: f90073e1    	str	x1, [sp, #0xe0]
1005280f4: f9007be0    	str	x0, [sp, #0xf0]
1005280f8: f0003900    	adrp	x0, 0x100c4b000 <_xpc_date_create_from_current+0x100c4b000>
1005280fc: 91066000    	add	x0, x0, #0x198
100528100: 97ebd870    	bl	0x10001e2c0 <__text+0x1d2c0>    ; -> runtime.newobject
100528104: f94073e2    	ldr	x2, [sp, #0xe0]
100528108: f9000c02    	str	x2, [x0, #0x18]
10052810c: f000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100528110: b94c2362    	ldr	w2, [x27, #0xc20]
100528114: 35000062    	cbnz	w2, 0x100528120 <__text+0x527120>
100528118: f9407be3    	ldr	x3, [sp, #0xf0]
10052811c: 14000004    	b	0x10052812c <__text+0x52712c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).ValidateConfig
100528120: 97ed7f10    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
100528124: f9407be3    	ldr	x3, [sp, #0xf0]
100528128: f9000323    	str	x3, [x25]
10052812c: f9000803    	str	x3, [x0, #0x10]
100528130: aa1f03e1    	mov	x1, xzr
100528134: aa1f03e2    	mov	x2, xzr
100528138: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
10052813c: 910403ff    	add	sp, sp, #0x100
100528140: d65f03c0    	ret
100528144: f90077e0    	str	x0, [sp, #0xe8]
100528148: f9006fe2    	str	x2, [sp, #0xd8]
10052814c: f9006be1    	str	x1, [sp, #0xd0]
100528150: f0003900    	adrp	x0, 0x100c4b000 <_xpc_date_create_from_current+0x100c4b000>
100528154: 91066000    	add	x0, x0, #0x198
100528158: 97ebd85a    	bl	0x10001e2c0 <__text+0x1d2c0>    ; -> runtime.newobject
10052815c: b24003e1    	orr	x1, xzr, #0x1
100528160: 39002001    	strb	w1, [x0, #0x8]
100528164: f9406be1    	ldr	x1, [sp, #0xd0]
100528168: f9406fe2    	ldr	x2, [sp, #0xd8]
10052816c: a9028801    	stp	x1, x2, [x0, #0x28]
100528170: f000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100528174: b94c2361    	ldr	w1, [x27, #0xc20]
100528178: 35000061    	cbnz	w1, 0x100528184 <__text+0x527184>
10052817c: f94077e3    	ldr	x3, [sp, #0xe8]
100528180: 14000004    	b	0x100528190 <__text+0x527190>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).ValidateConfig
100528184: 97ed7ef7    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
100528188: f94077e3    	ldr	x3, [sp, #0xe8]
10052818c: f9000323    	str	x3, [x25]
100528190: f9001003    	str	x3, [x0, #0x20]
100528194: aa1f03e1    	mov	x1, xzr
100528198: aa1f03e2    	mov	x2, xzr
10052819c: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
1005281a0: 910403ff    	add	sp, sp, #0x100
1005281a4: d65f03c0    	ret
1005281a8: a90087e0    	stp	x0, x1, [sp, #0x8]
1005281ac: a9018fe2    	stp	x2, x3, [sp, #0x18]
1005281b0: aa1e03e3    	mov	x3, x30
1005281b4: 97ed775f    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
1005281b8: a94087e0    	ldp	x0, x1, [sp, #0x8]
1005281bc: a9418fe2    	ldp	x2, x3, [sp, #0x18]
1005281c0: 17ffffb8    	b	0x1005280a0 <__text+0x5270a0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).ValidateConfig
		...
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).ApplyConfig
RANGE: 0x1005281d0-0x100528480
===============================================================

0000000100001000 <__text>:
1005281d0: f9400b90    	ldr	x16, [x28, #0x10]
1005281d4: d10703f1    	sub	x17, sp, #0x1c0
1005281d8: eb10023f    	cmp	x17, x16
1005281dc: 54001409    	b.ls	0x10052845c <__text+0x52745c>
1005281e0: d10903f4    	sub	x20, sp, #0x240
1005281e4: a93ffa9d    	stp	x29, x30, [x20, #-0x8]
1005281e8: 9100029f    	mov	sp, x20
1005281ec: d10023fd    	sub	x29, sp, #0x8
1005281f0: f90127e0    	str	x0, [sp, #0x248]
1005281f4: b4000083    	cbz	x3, 0x100528204 <__text+0x527204>
1005281f8: a9408464    	ldp	x4, x1, [x3, #0x8]
1005281fc: f9400c62    	ldr	x2, [x3, #0x18]
100528200: 14000004    	b	0x100528210 <__text+0x527210>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).ApplyConfig
100528204: aa1f03e2    	mov	x2, xzr
100528208: aa1f03e1    	mov	x1, xzr
10052820c: aa1f03e4    	mov	x4, xzr
100528210: 910643e3    	add	x3, sp, #0x190
100528214: a9007c7f    	stp	xzr, xzr, [x3]
100528218: a9017c7f    	stp	xzr, xzr, [x3, #0x10]
10052821c: a9027c7f    	stp	xzr, xzr, [x3, #0x20]
100528220: a9037c7f    	stp	xzr, xzr, [x3, #0x30]
100528224: a9047c7f    	stp	xzr, xzr, [x3, #0x40]
100528228: a9057c7f    	stp	xzr, xzr, [x3, #0x50]
10052822c: a9067c7f    	stp	xzr, xzr, [x3, #0x60]
100528230: a9077c7f    	stp	xzr, xzr, [x3, #0x70]
100528234: a9087c7f    	stp	xzr, xzr, [x3, #0x80]
100528238: a9097c7f    	stp	xzr, xzr, [x3, #0x90]
10052823c: f900507f    	str	xzr, [x3, #0xa0]
100528240: aa0403e0    	mov	x0, x4
100528244: 97ffaa17    	bl	0x100512aa0 <__text+0x511aa0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.Parse
100528248: 910643e5    	add	x5, sp, #0x190
10052824c: 910023e6    	add	x6, sp, #0x8
100528250: ad4044d0    	ldp	q16, q17, [x6]
100528254: ad0044b0    	stp	q16, q17, [x5]
100528258: ad4144d0    	ldp	q16, q17, [x6, #0x20]
10052825c: ad0144b0    	stp	q16, q17, [x5, #0x20]
100528260: ad4244d0    	ldp	q16, q17, [x6, #0x40]
100528264: ad0244b0    	stp	q16, q17, [x5, #0x40]
100528268: ad4344d0    	ldp	q16, q17, [x6, #0x60]
10052826c: ad0344b0    	stp	q16, q17, [x5, #0x60]
100528270: ad4444d0    	ldp	q16, q17, [x6, #0x80]
100528274: ad0444b0    	stp	q16, q17, [x5, #0x80]
100528278: f94050d9    	ldr	x25, [x6, #0xa0]
10052827c: f90050b9    	str	x25, [x5, #0xa0]
100528280: 910363e6    	add	x6, sp, #0xd8
100528284: ad4044b0    	ldp	q16, q17, [x5]
100528288: ad0044d0    	stp	q16, q17, [x6]
10052828c: ad4144b0    	ldp	q16, q17, [x5, #0x20]
100528290: ad0144d0    	stp	q16, q17, [x6, #0x20]
100528294: ad4244b0    	ldp	q16, q17, [x5, #0x40]
100528298: ad0244d0    	stp	q16, q17, [x6, #0x40]
10052829c: ad4344b0    	ldp	q16, q17, [x5, #0x60]
1005282a0: ad0344d0    	stp	q16, q17, [x6, #0x60]
1005282a4: ad4444b0    	ldp	q16, q17, [x5, #0x80]
1005282a8: ad0444d0    	stp	q16, q17, [x6, #0x80]
1005282ac: f94050b9    	ldr	x25, [x5, #0xa0]
1005282b0: f90050d9    	str	x25, [x6, #0xa0]
1005282b4: b4000363    	cbz	x3, 0x100528320 <__text+0x527320>
1005282b8: aa0303e0    	mov	x0, x3
1005282bc: aa0403e1    	mov	x1, x4
1005282c0: 9400132c    	bl	0x10052cf70 <__text+0x52bf70>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.publicError
1005282c4: f9006be1    	str	x1, [sp, #0xd0]
1005282c8: f900c7e0    	str	x0, [sp, #0x188]
1005282cc: b27a03e0    	orr	x0, xzr, #0x40
1005282d0: 900038c1    	adrp	x1, 0x100c40000 <_xpc_date_create_from_current+0x100c40000>
1005282d4: 9101a021    	add	x1, x1, #0x68
1005282d8: b24003e2    	orr	x2, xzr, #0x1
1005282dc: 97ebddd1    	bl	0x10001fa20 <__text+0x1ea20>    ; -> runtime.mallocgcSmallScanNoHeaderSC6
1005282e0: f9406be2    	ldr	x2, [sp, #0xd0]
1005282e4: f9000c02    	str	x2, [x0, #0x18]
1005282e8: f000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
1005282ec: b94c2362    	ldr	w2, [x27, #0xc20]
1005282f0: 35000062    	cbnz	w2, 0x1005282fc <__text+0x5272fc>
1005282f4: f940c7e3    	ldr	x3, [sp, #0x188]
1005282f8: 14000004    	b	0x100528308 <__text+0x527308>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).ApplyConfig
1005282fc: 97ed7e99    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
100528300: f940c7e3    	ldr	x3, [sp, #0x188]
100528304: f9000323    	str	x3, [x25]
100528308: f9000803    	str	x3, [x0, #0x10]
10052830c: aa1f03e1    	mov	x1, xzr
100528310: aa1f03e2    	mov	x2, xzr
100528314: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100528318: 910903ff    	add	sp, sp, #0x240
10052831c: d65f03c0    	ret
100528320: f94127e0    	ldr	x0, [sp, #0x248]
100528324: 3980001b    	ldrsb	x27, [x0]
100528328: 97ed93fe    	bl	0x10008d320 <__text+0x8c320>    ; -> sync.(*RWMutex).Lock
10052832c: f94127e1    	ldr	x1, [sp, #0x248]
100528330: 91006022    	add	x2, x1, #0x18
100528334: f000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100528338: b94c2363    	ldr	w3, [x27, #0xc20]
10052833c: 34000123    	cbz	w3, 0x100528360 <__text+0x527360>
100528340: f900c3e2    	str	x2, [sp, #0x180]
100528344: f0003a00    	adrp	x0, 0x100c6b000 <_xpc_date_create_from_current+0x100c6b000>
100528348: 911d6000    	add	x0, x0, #0x758
10052834c: aa0203e1    	mov	x1, x2
100528350: 910363e2    	add	x2, sp, #0xd8
100528354: 97ebe753    	bl	0x1000220a0 <__text+0x210a0>    ; -> runtime.wbMove
100528358: f94127e1    	ldr	x1, [sp, #0x248]
10052835c: f940c3e2    	ldr	x2, [sp, #0x180]
100528360: 910363e3    	add	x3, sp, #0xd8
100528364: ad404470    	ldp	q16, q17, [x3]
100528368: ad004450    	stp	q16, q17, [x2]
10052836c: ad414470    	ldp	q16, q17, [x3, #0x20]
100528370: ad014450    	stp	q16, q17, [x2, #0x20]
100528374: ad424470    	ldp	q16, q17, [x3, #0x40]
100528378: ad024450    	stp	q16, q17, [x2, #0x40]
10052837c: ad434470    	ldp	q16, q17, [x3, #0x60]
100528380: ad034450    	stp	q16, q17, [x2, #0x60]
100528384: ad444470    	ldp	q16, q17, [x3, #0x80]
100528388: ad044450    	stp	q16, q17, [x2, #0x80]
10052838c: f9405079    	ldr	x25, [x3, #0xa0]
100528390: f9005059    	str	x25, [x2, #0xa0]
100528394: f9406020    	ldr	x0, [x1, #0xc0]
100528398: 910023e1    	add	x1, sp, #0x8
10052839c: ad404470    	ldp	q16, q17, [x3]
1005283a0: ad004430    	stp	q16, q17, [x1]
1005283a4: ad414470    	ldp	q16, q17, [x3, #0x20]
1005283a8: ad014430    	stp	q16, q17, [x1, #0x20]
1005283ac: ad424470    	ldp	q16, q17, [x3, #0x40]
1005283b0: ad024430    	stp	q16, q17, [x1, #0x40]
1005283b4: ad434470    	ldp	q16, q17, [x3, #0x60]
1005283b8: ad034430    	stp	q16, q17, [x1, #0x60]
1005283bc: ad444470    	ldp	q16, q17, [x3, #0x80]
1005283c0: ad044430    	stp	q16, q17, [x1, #0x80]
1005283c4: f9405079    	ldr	x25, [x3, #0xa0]
1005283c8: f9005039    	str	x25, [x1, #0xa0]
1005283cc: 97ffc079    	bl	0x1005185b0 <__text+0x5175b0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*Pool).Apply
1005283d0: f94127e1    	ldr	x1, [sp, #0x248]
1005283d4: f9406420    	ldr	x0, [x1, #0xc8]
1005283d8: 910023e1    	add	x1, sp, #0x8
1005283dc: 910363e2    	add	x2, sp, #0xd8
1005283e0: ad404450    	ldp	q16, q17, [x2]
1005283e4: ad004430    	stp	q16, q17, [x1]
1005283e8: ad414450    	ldp	q16, q17, [x2, #0x20]
1005283ec: ad014430    	stp	q16, q17, [x1, #0x20]
1005283f0: ad424450    	ldp	q16, q17, [x2, #0x40]
1005283f4: ad024430    	stp	q16, q17, [x1, #0x40]
1005283f8: ad434450    	ldp	q16, q17, [x2, #0x60]
1005283fc: ad034430    	stp	q16, q17, [x1, #0x60]
100528400: ad444450    	ldp	q16, q17, [x2, #0x80]
100528404: ad044430    	stp	q16, q17, [x1, #0x80]
100528408: f9405059    	ldr	x25, [x2, #0xa0]
10052840c: f9005039    	str	x25, [x1, #0xa0]
100528410: 97fff4c8    	bl	0x100525730 <__text+0x524730>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Apply
100528414: f94127e0    	ldr	x0, [sp, #0x248]
100528418: 97ed945a    	bl	0x10008d580 <__text+0x8c580>    ; -> sync.(*RWMutex).Unlock
10052841c: b27a03e0    	orr	x0, xzr, #0x40
100528420: 900038c1    	adrp	x1, 0x100c40000 <_xpc_date_create_from_current+0x100c40000>
100528424: 9101a021    	add	x1, x1, #0x68
100528428: b24003e2    	orr	x2, xzr, #0x1
10052842c: 97ebdd7d    	bl	0x10001fa20 <__text+0x1ea20>    ; -> runtime.mallocgcSmallScanNoHeaderSC6
100528430: b24003e1    	orr	x1, xzr, #0x1
100528434: 39002001    	strb	w1, [x0, #0x8]
100528438: f0000341    	adrp	x1, 0x100593000 <_xpc_date_create_from_current+0x100593000>
10052843c: 91267021    	add	x1, x1, #0x99c
100528440: d28002a2    	mov	x2, #0x15               ; =21
100528444: a9010801    	stp	x1, x2, [x0, #0x10]
100528448: aa1f03e1    	mov	x1, xzr
10052844c: aa1f03e2    	mov	x2, xzr
100528450: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100528454: 910903ff    	add	sp, sp, #0x240
100528458: d65f03c0    	ret
10052845c: a90087e0    	stp	x0, x1, [sp, #0x8]
100528460: a9018fe2    	stp	x2, x3, [sp, #0x18]
100528464: aa1e03e3    	mov	x3, x30
100528468: 97ed76b2    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
10052846c: a94087e0    	ldp	x0, x1, [sp, #0x8]
100528470: a9418fe2    	ldp	x2, x3, [sp, #0x18]
100528474: 17ffff57    	b	0x1005281d0 <__text+0x5271d0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).ApplyConfig
		...
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).TestConfig
RANGE: 0x100528480-0x100528740
===============================================================

0000000100001000 <__text>:
100528480: f9400b90    	ldr	x16, [x28, #0x10]
100528484: d10503f1    	sub	x17, sp, #0x140
100528488: eb10023f    	cmp	x17, x16
10052848c: 54001469    	b.ls	0x100528718 <__text+0x527718>
100528490: d10703f4    	sub	x20, sp, #0x1c0
100528494: a93ffa9d    	stp	x29, x30, [x20, #-0x8]
100528498: 9100029f    	mov	sp, x20
10052849c: d10023fd    	sub	x29, sp, #0x8
1005284a0: f900efe2    	str	x2, [sp, #0x1d8]
1005284a4: f900ebe1    	str	x1, [sp, #0x1d0]
1005284a8: b4000083    	cbz	x3, 0x1005284b8 <__text+0x5274b8>
1005284ac: a9409060    	ldp	x0, x4, [x3, #0x8]
1005284b0: f9400c63    	ldr	x3, [x3, #0x18]
1005284b4: 14000004    	b	0x1005284c4 <__text+0x5274c4>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).TestConfig
1005284b8: aa1f03e3    	mov	x3, xzr
1005284bc: aa1f03e4    	mov	x4, xzr
1005284c0: aa1f03e0    	mov	x0, xzr
1005284c4: 910443e5    	add	x5, sp, #0x110
1005284c8: a9007cbf    	stp	xzr, xzr, [x5]
1005284cc: a9017cbf    	stp	xzr, xzr, [x5, #0x10]
1005284d0: a9027cbf    	stp	xzr, xzr, [x5, #0x20]
1005284d4: a9037cbf    	stp	xzr, xzr, [x5, #0x30]
1005284d8: a9047cbf    	stp	xzr, xzr, [x5, #0x40]
1005284dc: a9057cbf    	stp	xzr, xzr, [x5, #0x50]
1005284e0: a9067cbf    	stp	xzr, xzr, [x5, #0x60]
1005284e4: a9077cbf    	stp	xzr, xzr, [x5, #0x70]
1005284e8: a9087cbf    	stp	xzr, xzr, [x5, #0x80]
1005284ec: a9097cbf    	stp	xzr, xzr, [x5, #0x90]
1005284f0: f90050bf    	str	xzr, [x5, #0xa0]
1005284f4: aa0403e1    	mov	x1, x4
1005284f8: aa0303e2    	mov	x2, x3
1005284fc: 97ffa969    	bl	0x100512aa0 <__text+0x511aa0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.Parse
100528500: 910443e5    	add	x5, sp, #0x110
100528504: 910023e6    	add	x6, sp, #0x8
100528508: ad4044d0    	ldp	q16, q17, [x6]
10052850c: ad0044b0    	stp	q16, q17, [x5]
100528510: ad4144d0    	ldp	q16, q17, [x6, #0x20]
100528514: ad0144b0    	stp	q16, q17, [x5, #0x20]
100528518: ad4244d0    	ldp	q16, q17, [x6, #0x40]
10052851c: ad0244b0    	stp	q16, q17, [x5, #0x40]
100528520: ad4344d0    	ldp	q16, q17, [x6, #0x60]
100528524: ad0344b0    	stp	q16, q17, [x5, #0x60]
100528528: ad4444d0    	ldp	q16, q17, [x6, #0x80]
10052852c: ad0444b0    	stp	q16, q17, [x5, #0x80]
100528530: f94050d9    	ldr	x25, [x6, #0xa0]
100528534: f90050b9    	str	x25, [x5, #0xa0]
100528538: b4000363    	cbz	x3, 0x1005285a4 <__text+0x5275a4>
10052853c: aa0303e0    	mov	x0, x3
100528540: aa0403e1    	mov	x1, x4
100528544: 9400128b    	bl	0x10052cf70 <__text+0x52bf70>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.publicError
100528548: f9007be1    	str	x1, [sp, #0xf0]
10052854c: f90087e0    	str	x0, [sp, #0x108]
100528550: d2800900    	mov	x0, #0x48               ; =72
100528554: f0003901    	adrp	x1, 0x100c4b000 <_xpc_date_create_from_current+0x100c4b000>
100528558: 9102a021    	add	x1, x1, #0xa8
10052855c: b24003e2    	orr	x2, xzr, #0x1
100528560: 97ebde08    	bl	0x10001fd80 <__text+0x1ed80>    ; -> runtime.mallocgcSmallScanNoHeaderSC7
100528564: f9407be2    	ldr	x2, [sp, #0xf0]
100528568: f9000c02    	str	x2, [x0, #0x18]
10052856c: f000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100528570: b94c2362    	ldr	w2, [x27, #0xc20]
100528574: 35000062    	cbnz	w2, 0x100528580 <__text+0x527580>
100528578: f94087e3    	ldr	x3, [sp, #0x108]
10052857c: 14000004    	b	0x10052858c <__text+0x52758c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).TestConfig
100528580: 97ed7df8    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
100528584: f94087e3    	ldr	x3, [sp, #0x108]
100528588: f9000323    	str	x3, [x25]
10052858c: f9000803    	str	x3, [x0, #0x10]
100528590: aa1f03e1    	mov	x1, xzr
100528594: aa1f03e2    	mov	x2, xzr
100528598: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
10052859c: 910703ff    	add	sp, sp, #0x1c0
1005285a0: d65f03c0    	ret
1005285a4: ad4044b0    	ldp	q16, q17, [x5]
1005285a8: ad0044d0    	stp	q16, q17, [x6]
1005285ac: ad4144b0    	ldp	q16, q17, [x5, #0x20]
1005285b0: ad0144d0    	stp	q16, q17, [x6, #0x20]
1005285b4: ad4244b0    	ldp	q16, q17, [x5, #0x40]
1005285b8: ad0244d0    	stp	q16, q17, [x6, #0x40]
1005285bc: ad4344b0    	ldp	q16, q17, [x5, #0x60]
1005285c0: ad0344d0    	stp	q16, q17, [x6, #0x60]
1005285c4: ad4444b0    	ldp	q16, q17, [x5, #0x80]
1005285c8: ad0444d0    	stp	q16, q17, [x6, #0x80]
1005285cc: f94050b9    	ldr	x25, [x5, #0xa0]
1005285d0: f90050d9    	str	x25, [x6, #0xa0]
1005285d4: 97ffbfaf    	bl	0x100518490 <__text+0x517490>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.New
1005285d8: f9007fe0    	str	x0, [sp, #0xf8]
1005285dc: 97eec7fd    	bl	0x1000da5d0 <__text+0xd95d0>    ; -> time.Now
1005285e0: f90077e0    	str	x0, [sp, #0xe8]
1005285e4: f90073e1    	str	x1, [sp, #0xe0]
1005285e8: f90083e2    	str	x2, [sp, #0x100]
1005285ec: f9407fe0    	ldr	x0, [sp, #0xf8]
1005285f0: f940ebe1    	ldr	x1, [sp, #0x1d0]
1005285f4: f940efe2    	ldr	x2, [sp, #0x1d8]
1005285f8: 97ffc202    	bl	0x100518e00 <__text+0x517e00>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*Pool).Probe
1005285fc: b4000520    	cbz	x0, 0x1005286a0 <__text+0x5276a0>
100528600: 9400125c    	bl	0x10052cf70 <__text+0x52bf70>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.publicError
100528604: f9007be1    	str	x1, [sp, #0xf0]
100528608: f90087e0    	str	x0, [sp, #0x108]
10052860c: f94077e0    	ldr	x0, [sp, #0xe8]
100528610: f94073e1    	ldr	x1, [sp, #0xe0]
100528614: f94083e2    	ldr	x2, [sp, #0x100]
100528618: 97eeac52    	bl	0x1000d3760 <__text+0xd2760>    ; -> time.Since
10052861c: f9006fe0    	str	x0, [sp, #0xd8]
100528620: d2869b62    	mov	x2, #0x34db             ; =13531
100528624: f2baf6c2    	movk	x2, #0xd7b6, lsl #16
100528628: f2dbd042    	movk	x2, #0xde82, lsl #32
10052862c: f2e86362    	movk	x2, #0x431b, lsl #48
100528630: 9b427c02    	smulh	x2, x0, x2
100528634: 9352fc42    	asr	x2, x2, #18
100528638: f90073e2    	str	x2, [sp, #0xe0]
10052863c: d2800900    	mov	x0, #0x48               ; =72
100528640: f0003901    	adrp	x1, 0x100c4b000 <_xpc_date_create_from_current+0x100c4b000>
100528644: 9102a021    	add	x1, x1, #0xa8
100528648: b24003e2    	orr	x2, xzr, #0x1
10052864c: 97ebddcd    	bl	0x10001fd80 <__text+0x1ed80>    ; -> runtime.mallocgcSmallScanNoHeaderSC7
100528650: f9407be2    	ldr	x2, [sp, #0xf0]
100528654: f9000c02    	str	x2, [x0, #0x18]
100528658: f94073e2    	ldr	x2, [sp, #0xe0]
10052865c: f9406fe3    	ldr	x3, [sp, #0xd8]
100528660: cb83fc42    	sub	x2, x2, x3, asr #63
100528664: f000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100528668: b94c2363    	ldr	w3, [x27, #0xc20]
10052866c: 35000063    	cbnz	w3, 0x100528678 <__text+0x527678>
100528670: f94087e3    	ldr	x3, [sp, #0x108]
100528674: 14000004    	b	0x100528684 <__text+0x527684>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).TestConfig
100528678: 97ed7dba    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
10052867c: f94087e3    	ldr	x3, [sp, #0x108]
100528680: f9000323    	str	x3, [x25]
100528684: f9000803    	str	x3, [x0, #0x10]
100528688: f9001002    	str	x2, [x0, #0x20]
10052868c: aa1f03e1    	mov	x1, xzr
100528690: aa1f03e2    	mov	x2, xzr
100528694: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100528698: 910703ff    	add	sp, sp, #0x1c0
10052869c: d65f03c0    	ret
1005286a0: f94077e0    	ldr	x0, [sp, #0xe8]
1005286a4: f94073e1    	ldr	x1, [sp, #0xe0]
1005286a8: f94083e2    	ldr	x2, [sp, #0x100]
1005286ac: 97eeac2d    	bl	0x1000d3760 <__text+0xd2760>    ; -> time.Since
1005286b0: d2869b63    	mov	x3, #0x34db             ; =13531
1005286b4: f2baf6c3    	movk	x3, #0xd7b6, lsl #16
1005286b8: f2dbd043    	movk	x3, #0xde82, lsl #32
1005286bc: f2e86363    	movk	x3, #0x431b, lsl #48
1005286c0: 9b437c03    	smulh	x3, x0, x3
1005286c4: 9352fc63    	asr	x3, x3, #18
1005286c8: cb80fc63    	sub	x3, x3, x0, asr #63
1005286cc: f9006be3    	str	x3, [sp, #0xd0]
1005286d0: d2800900    	mov	x0, #0x48               ; =72
1005286d4: f0003901    	adrp	x1, 0x100c4b000 <_xpc_date_create_from_current+0x100c4b000>
1005286d8: 9102a021    	add	x1, x1, #0xa8
1005286dc: b24003e2    	orr	x2, xzr, #0x1
1005286e0: 97ebdda8    	bl	0x10001fd80 <__text+0x1ed80>    ; -> runtime.mallocgcSmallScanNoHeaderSC7
1005286e4: b24003e3    	orr	x3, xzr, #0x1
1005286e8: 39002003    	strb	w3, [x0, #0x8]
1005286ec: f0000423    	adrp	x3, 0x1005af000 <_xpc_date_create_from_current+0x1005af000>
1005286f0: 9109f863    	add	x3, x3, #0x27e
1005286f4: d2800744    	mov	x4, #0x3a               ; =58
1005286f8: a9011003    	stp	x3, x4, [x0, #0x10]
1005286fc: f9406be3    	ldr	x3, [sp, #0xd0]
100528700: f9001003    	str	x3, [x0, #0x20]
100528704: aa1f03e1    	mov	x1, xzr
100528708: aa1f03e2    	mov	x2, xzr
10052870c: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100528710: 910703ff    	add	sp, sp, #0x1c0
100528714: d65f03c0    	ret
100528718: a90087e0    	stp	x0, x1, [sp, #0x8]
10052871c: a9018fe2    	stp	x2, x3, [sp, #0x18]
100528720: aa1e03e3    	mov	x3, x30
100528724: 97ed7603    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
100528728: a94087e0    	ldp	x0, x1, [sp, #0x8]
10052872c: a9418fe2    	ldp	x2, x3, [sp, #0x18]
100528730: 17ffff54    	b	0x100528480 <__text+0x527480>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).TestConfig
		...
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).Forward
RANGE: 0x100528740-0x100529070
===============================================================

0000000100001000 <__text>:
100528740: f9400b90    	ldr	x16, [x28, #0x10]
100528744: d10603f1    	sub	x17, sp, #0x180
100528748: eb10023f    	cmp	x17, x16
10052874c: 540047e9    	b.ls	0x100529048 <__text+0x528048>
100528750: d10803f4    	sub	x20, sp, #0x200
100528754: a93ffa9d    	stp	x29, x30, [x20, #-0x8]
100528758: 9100029f    	mov	sp, x20
10052875c: d10023fd    	sub	x29, sp, #0x8
100528760: f9010fe2    	str	x2, [sp, #0x218]
100528764: f9010be1    	str	x1, [sp, #0x210]
100528768: b4004020    	cbz	x0, 0x100528f6c <__text+0x527f6c>
10052876c: a94c1003    	ldp	x3, x4, [x0, #0xc0]
100528770: b4003fe3    	cbz	x3, 0x100528f6c <__text+0x527f6c>
100528774: b4003fc4    	cbz	x4, 0x100528f6c <__text+0x527f6c>
100528778: f90107e0    	str	x0, [sp, #0x208]
10052877c: f9401021    	ldr	x1, [x1, #0x20]
100528780: aa0203e0    	mov	x0, x2
100528784: d63f0020    	blr	x1
100528788: b5003661    	cbnz	x1, 0x100528e54 <__text+0x527e54>
10052878c: b4000140    	cbz	x0, 0x1005287b4 <__text+0x5277b4>
100528790: a9409003    	ldp	x3, x4, [x0, #0x8]
100528794: d0003a65    	adrp	x5, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
100528798: 912b00a5    	add	x5, x5, #0xac0
10052879c: eb05007f    	cmp	x3, x5
1005287a0: 54000040    	b.eq	0x1005287a8 <__text+0x5277a8>
1005287a4: aa1f03e4    	mov	x4, xzr
1005287a8: 54000061    	b.ne	0x1005287b4 <__text+0x5277b4>
1005287ac: f9400083    	ldr	x3, [x4]
1005287b0: 14000002    	b	0x1005287b8 <__text+0x5277b8>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).Forward
1005287b4: aa1f03e3    	mov	x3, xzr
1005287b8: b4002e03    	cbz	x3, 0x100528d78 <__text+0x527d78>
1005287bc: a9471464    	ldp	x4, x5, [x3, #0x70]
1005287c0: f10018bf    	cmp	x5, #0x6
1005287c4: 540002a1    	b.ne	0x100528818 <__text+0x527818>
1005287c8: b9400085    	ldr	w5, [x4]
1005287cc: d28e0de6    	mov	x6, #0x706f             ; =28783
1005287d0: f2adcca6    	movk	x6, #0x6e65, lsl #16
1005287d4: 6b0600bf    	cmp	w5, w6
1005287d8: 54000201    	b.ne	0x100528818 <__text+0x527818>
1005287dc: 79400884    	ldrh	w4, [x4, #0x4]
1005287e0: d28d2c25    	mov	x5, #0x6961             ; =26977
1005287e4: 6b05009f    	cmp	w4, w5
1005287e8: 54000181    	b.ne	0x100528818 <__text+0x527818>
1005287ec: a9481464    	ldp	x4, x5, [x3, #0x80]
1005287f0: f10014bf    	cmp	x5, #0x5
1005287f4: 54000121    	b.ne	0x100528818 <__text+0x527818>
1005287f8: b9400085    	ldr	w5, [x4]
1005287fc: d28c2de6    	mov	x6, #0x616f             ; =24943
100528800: f2ae8ea6    	movk	x6, #0x7475, lsl #16
100528804: 6b0600bf    	cmp	w5, w6
100528808: 54000081    	b.ne	0x100528818 <__text+0x527818>
10052880c: 39401084    	ldrb	w4, [x4, #0x4]
100528810: 7101a09f    	cmp	w4, #0x68
100528814: 54000700    	b.eq	0x1005288f4 <__text+0x5278f4>
100528818: b27d03e0    	orr	x0, xzr, #0x8
10052881c: b0003621    	adrp	x1, 0x100bed000 <_xpc_date_create_from_current+0x100bed000>
100528820: 91366021    	add	x1, x1, #0xd98
100528824: b24003e2    	orr	x2, xzr, #0x1
100528828: 97ebd852    	bl	0x10001e970 <__text+0x1d970>    ; -> runtime.mallocgcSmallScanNoHeaderSC1
10052882c: f900fbe0    	str	x0, [sp, #0x1f0]
100528830: d2800a00    	mov	x0, #0x50               ; =80
100528834: d0003901    	adrp	x1, 0x100c4a000 <_xpc_date_create_from_current+0x100c4a000>
100528838: 913ee021    	add	x1, x1, #0xfb8
10052883c: b24003e2    	orr	x2, xzr, #0x1
100528840: 97ebdd50    	bl	0x10001fd80 <__text+0x1ed80>    ; -> runtime.mallocgcSmallScanNoHeaderSC7
100528844: f0000343    	adrp	x3, 0x100593000 <_xpc_date_create_from_current+0x100593000>
100528848: 91271863    	add	x3, x3, #0x9c6
10052884c: d28002a4    	mov	x4, #0x15               ; =21
100528850: a9009003    	stp	x3, x4, [x0, #0x8]
100528854: f00003a3    	adrp	x3, 0x10059f000 <_xpc_date_create_from_current+0x10059f000>
100528858: 91301863    	add	x3, x3, #0xc06
10052885c: d2800464    	mov	x4, #0x23               ; =35
100528860: a9019003    	stp	x3, x4, [x0, #0x18]
100528864: 3900a01f    	strb	wzr, [x0, #0x28]
100528868: f000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052886c: b94c2363    	ldr	w3, [x27, #0xc20]
100528870: 35000063    	cbnz	w3, 0x10052887c <__text+0x52787c>
100528874: f940fbe3    	ldr	x3, [sp, #0x1f0]
100528878: 14000005    	b	0x10052888c <__text+0x52788c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).Forward
10052887c: f940fbe3    	ldr	x3, [sp, #0x1f0]
100528880: f9400064    	ldr	x4, [x3]
100528884: 97ed7d3b    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
100528888: a9001320    	stp	x0, x4, [x25]
10052888c: f9000060    	str	x0, [x3]
100528890: b27d0be0    	orr	x0, xzr, #0x38
100528894: 90003861    	adrp	x1, 0x100c34000 <_xpc_date_create_from_current+0x100c34000>
100528898: 91264021    	add	x1, x1, #0x990
10052889c: b24003e2    	orr	x2, xzr, #0x1
1005288a0: 97ebdc60    	bl	0x10001fa20 <__text+0x1ea20>    ; -> runtime.mallocgcSmallScanNoHeaderSC6
1005288a4: d0003a63    	adrp	x3, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
1005288a8: 91260063    	add	x3, x3, #0x980
1005288ac: f9000403    	str	x3, [x0, #0x8]
1005288b0: f000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
1005288b4: b94c2363    	ldr	w3, [x27, #0xc20]
1005288b8: 35000063    	cbnz	w3, 0x1005288c4 <__text+0x5278c4>
1005288bc: f940fbe2    	ldr	x2, [sp, #0x1f0]
1005288c0: 14000004    	b	0x1005288d0 <__text+0x5278d0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).Forward
1005288c4: 97ed7d27    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
1005288c8: f940fbe2    	ldr	x2, [sp, #0x1f0]
1005288cc: f9000322    	str	x2, [x25]
1005288d0: f9000802    	str	x2, [x0, #0x10]
1005288d4: f9410be2    	ldr	x2, [sp, #0x210]
1005288d8: f9401842    	ldr	x2, [x2, #0x30]
1005288dc: aa0003e1    	mov	x1, x0
1005288e0: f9410fe0    	ldr	x0, [sp, #0x218]
1005288e4: d63f0040    	blr	x2
1005288e8: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
1005288ec: 910803ff    	add	sp, sp, #0x200
1005288f0: d65f03c0    	ret
1005288f4: f9008fe3    	str	x3, [sp, #0x118]
1005288f8: f94107e0    	ldr	x0, [sp, #0x208]
1005288fc: 940001dd    	bl	0x100529070 <__text+0x528070>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).config
100528900: f94023e3    	ldr	x3, [sp, #0x40]
100528904: 910503e1    	add	x1, sp, #0x140
100528908: 910023e2    	add	x2, sp, #0x8
10052890c: ad404450    	ldp	q16, q17, [x2]
100528910: ad004430    	stp	q16, q17, [x1]
100528914: ad414450    	ldp	q16, q17, [x2, #0x20]
100528918: ad014430    	stp	q16, q17, [x1, #0x20]
10052891c: ad424450    	ldp	q16, q17, [x2, #0x40]
100528920: ad024430    	stp	q16, q17, [x1, #0x40]
100528924: ad434450    	ldp	q16, q17, [x2, #0x60]
100528928: ad034430    	stp	q16, q17, [x1, #0x60]
10052892c: ad444450    	ldp	q16, q17, [x2, #0x80]
100528930: ad044430    	stp	q16, q17, [x1, #0x80]
100528934: f9405059    	ldr	x25, [x2, #0xa0]
100528938: f9005039    	str	x25, [x1, #0xa0]
10052893c: f9408fe1    	ldr	x1, [sp, #0x118]
100528940: 39426022    	ldrb	w2, [x1, #0x98]
100528944: f9410be0    	ldr	x0, [sp, #0x210]
100528948: f9410fe1    	ldr	x1, [sp, #0x218]
10052894c: 94000de9    	bl	0x10052c0f0 <__text+0x52b0f0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.receiveRequestBody
100528950: b40007e3    	cbz	x3, 0x100528a4c <__text+0x527a4c>
100528954: aa0303e0    	mov	x0, x3
100528958: aa0403e1    	mov	x1, x4
10052895c: 94001185    	bl	0x10052cf70 <__text+0x52bf70>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.publicError
100528960: f9007fe1    	str	x1, [sp, #0xf8]
100528964: f9009be0    	str	x0, [sp, #0x130]
100528968: b27d03e0    	orr	x0, xzr, #0x8
10052896c: b0003621    	adrp	x1, 0x100bed000 <_xpc_date_create_from_current+0x100bed000>
100528970: 91366021    	add	x1, x1, #0xd98
100528974: b24003e2    	orr	x2, xzr, #0x1
100528978: 97ebd7fe    	bl	0x10001e970 <__text+0x1d970>    ; -> runtime.mallocgcSmallScanNoHeaderSC1
10052897c: f900fbe0    	str	x0, [sp, #0x1f0]
100528980: d2800a00    	mov	x0, #0x50               ; =80
100528984: d0003901    	adrp	x1, 0x100c4a000 <_xpc_date_create_from_current+0x100c4a000>
100528988: 913ee021    	add	x1, x1, #0xfb8
10052898c: b24003e2    	orr	x2, xzr, #0x1
100528990: 97ebdcfc    	bl	0x10001fd80 <__text+0x1ed80>    ; -> runtime.mallocgcSmallScanNoHeaderSC7
100528994: d0000342    	adrp	x2, 0x100592000 <_xpc_date_create_from_current+0x100592000>
100528998: 9100f842    	add	x2, x2, #0x3e
10052899c: d2800263    	mov	x3, #0x13               ; =19
1005289a0: a9008c02    	stp	x2, x3, [x0, #0x8]
1005289a4: f9407fe2    	ldr	x2, [sp, #0xf8]
1005289a8: f9001002    	str	x2, [x0, #0x20]
1005289ac: f000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
1005289b0: b94c2362    	ldr	w2, [x27, #0xc20]
1005289b4: 35000082    	cbnz	w2, 0x1005289c4 <__text+0x5279c4>
1005289b8: f940fbe3    	ldr	x3, [sp, #0x1f0]
1005289bc: f9409be5    	ldr	x5, [sp, #0x130]
1005289c0: 14000007    	b	0x1005289dc <__text+0x5279dc>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).Forward
1005289c4: f940fbe3    	ldr	x3, [sp, #0x1f0]
1005289c8: f9400064    	ldr	x4, [x3]
1005289cc: 97ed7ced    	bl	0x100087d80 <__text+0x86d80>    ; -> runtime.gcWriteBarrier3
1005289d0: f9409be5    	ldr	x5, [sp, #0x130]
1005289d4: a9000325    	stp	x5, x0, [x25]
1005289d8: f9000b24    	str	x4, [x25, #0x10]
1005289dc: f9000c05    	str	x5, [x0, #0x18]
1005289e0: 3900a01f    	strb	wzr, [x0, #0x28]
1005289e4: f9000060    	str	x0, [x3]
1005289e8: b27d0be0    	orr	x0, xzr, #0x38
1005289ec: 90003861    	adrp	x1, 0x100c34000 <_xpc_date_create_from_current+0x100c34000>
1005289f0: 91264021    	add	x1, x1, #0x990
1005289f4: b24003e2    	orr	x2, xzr, #0x1
1005289f8: 97ebdc0a    	bl	0x10001fa20 <__text+0x1ea20>    ; -> runtime.mallocgcSmallScanNoHeaderSC6
1005289fc: d0003a63    	adrp	x3, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
100528a00: 91260063    	add	x3, x3, #0x980
100528a04: f9000403    	str	x3, [x0, #0x8]
100528a08: f000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100528a0c: b94c2363    	ldr	w3, [x27, #0xc20]
100528a10: 35000063    	cbnz	w3, 0x100528a1c <__text+0x527a1c>
100528a14: f940fbe2    	ldr	x2, [sp, #0x1f0]
100528a18: 14000004    	b	0x100528a28 <__text+0x527a28>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).Forward
100528a1c: 97ed7cd1    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
100528a20: f940fbe2    	ldr	x2, [sp, #0x1f0]
100528a24: f9000322    	str	x2, [x25]
100528a28: f9000802    	str	x2, [x0, #0x10]
100528a2c: f9410be2    	ldr	x2, [sp, #0x210]
100528a30: f9401842    	ldr	x2, [x2, #0x30]
100528a34: aa0003e1    	mov	x1, x0
100528a38: f9410fe0    	ldr	x0, [sp, #0x218]
100528a3c: d63f0040    	blr	x2
100528a40: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100528a44: 910803ff    	add	sp, sp, #0x200
100528a48: d65f03c0    	ret
100528a4c: f9008be2    	str	x2, [sp, #0x110]
100528a50: f90087e1    	str	x1, [sp, #0x108]
100528a54: f900f7e0    	str	x0, [sp, #0x1e8]
100528a58: 910023e4    	add	x4, sp, #0x8
100528a5c: 910503e5    	add	x5, sp, #0x140
100528a60: ad4044b0    	ldp	q16, q17, [x5]
100528a64: ad004490    	stp	q16, q17, [x4]
100528a68: ad4144b0    	ldp	q16, q17, [x5, #0x20]
100528a6c: ad014490    	stp	q16, q17, [x4, #0x20]
100528a70: ad4244b0    	ldp	q16, q17, [x5, #0x40]
100528a74: ad024490    	stp	q16, q17, [x4, #0x40]
100528a78: ad4344b0    	ldp	q16, q17, [x5, #0x60]
100528a7c: ad034490    	stp	q16, q17, [x4, #0x60]
100528a80: ad4444b0    	ldp	q16, q17, [x5, #0x80]
100528a84: ad044490    	stp	q16, q17, [x4, #0x80]
100528a88: f94050b9    	ldr	x25, [x5, #0xa0]
100528a8c: f9005099    	str	x25, [x4, #0xa0]
100528a90: aa0203e3    	mov	x3, x2
100528a94: aa0103e2    	mov	x2, x1
100528a98: aa0003e1    	mov	x1, x0
100528a9c: f9408fe0    	ldr	x0, [sp, #0x118]
100528aa0: 940001c4    	bl	0x1005291b0 <__text+0x5281b0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.eligibleForWebSocket
100528aa4: 36000360    	tbz	w0, #0x0, 0x100528b10 <__text+0x527b10>
100528aa8: 910023e7    	add	x7, sp, #0x8
100528aac: 910503e8    	add	x8, sp, #0x140
100528ab0: ad404510    	ldp	q16, q17, [x8]
100528ab4: ad0044f0    	stp	q16, q17, [x7]
100528ab8: ad414510    	ldp	q16, q17, [x8, #0x20]
100528abc: ad0144f0    	stp	q16, q17, [x7, #0x20]
100528ac0: ad424510    	ldp	q16, q17, [x8, #0x40]
100528ac4: ad0244f0    	stp	q16, q17, [x7, #0x40]
100528ac8: ad434510    	ldp	q16, q17, [x8, #0x60]
100528acc: ad0344f0    	stp	q16, q17, [x7, #0x60]
100528ad0: ad444510    	ldp	q16, q17, [x8, #0x80]
100528ad4: ad0444f0    	stp	q16, q17, [x7, #0x80]
100528ad8: f9405119    	ldr	x25, [x8, #0xa0]
100528adc: f90050f9    	str	x25, [x7, #0xa0]
100528ae0: f94107e0    	ldr	x0, [sp, #0x208]
100528ae4: f9410be1    	ldr	x1, [sp, #0x210]
100528ae8: f9410fe2    	ldr	x2, [sp, #0x218]
100528aec: f9408fe3    	ldr	x3, [sp, #0x118]
100528af0: f940f7e4    	ldr	x4, [sp, #0x1e8]
100528af4: f94087e5    	ldr	x5, [sp, #0x108]
100528af8: f9408be6    	ldr	x6, [sp, #0x110]
100528afc: 9400031d    	bl	0x100529770 <__text+0x528770>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
100528b00: b4001321    	cbz	x1, 0x100528d64 <__text+0x527d64>
100528b04: 37000b40    	tbnz	w0, #0x0, 0x100528c6c <__text+0x527c6c>
100528b08: 394507e7    	ldrb	w7, [sp, #0x141]
100528b0c: 36000347    	tbz	w7, #0x0, 0x100528b74 <__text+0x527b74>
100528b10: 910023e7    	add	x7, sp, #0x8
100528b14: 910503e8    	add	x8, sp, #0x140
100528b18: ad404510    	ldp	q16, q17, [x8]
100528b1c: ad0044f0    	stp	q16, q17, [x7]
100528b20: ad414510    	ldp	q16, q17, [x8, #0x20]
100528b24: ad0144f0    	stp	q16, q17, [x7, #0x20]
100528b28: ad424510    	ldp	q16, q17, [x8, #0x40]
100528b2c: ad0244f0    	stp	q16, q17, [x7, #0x40]
100528b30: ad434510    	ldp	q16, q17, [x8, #0x60]
100528b34: ad0344f0    	stp	q16, q17, [x7, #0x60]
100528b38: ad444510    	ldp	q16, q17, [x8, #0x80]
100528b3c: ad0444f0    	stp	q16, q17, [x7, #0x80]
100528b40: f9405119    	ldr	x25, [x8, #0xa0]
100528b44: f90050f9    	str	x25, [x7, #0xa0]
100528b48: f94107e0    	ldr	x0, [sp, #0x208]
100528b4c: f9410be1    	ldr	x1, [sp, #0x210]
100528b50: f9410fe2    	ldr	x2, [sp, #0x218]
100528b54: f9408fe3    	ldr	x3, [sp, #0x118]
100528b58: f940f7e4    	ldr	x4, [sp, #0x1e8]
100528b5c: f94087e5    	ldr	x5, [sp, #0x108]
100528b60: f9408be6    	ldr	x6, [sp, #0x110]
100528b64: 940007ef    	bl	0x10052ab20 <__text+0x529b20>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardHTTP
100528b68: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100528b6c: 910803ff    	add	sp, sp, #0x200
100528b70: d65f03c0    	ret
100528b74: aa0103e0    	mov	x0, x1
100528b78: aa0203e1    	mov	x1, x2
100528b7c: 940010fd    	bl	0x10052cf70 <__text+0x52bf70>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.publicError
100528b80: f90077e1    	str	x1, [sp, #0xe8]
100528b84: f90093e0    	str	x0, [sp, #0x120]
100528b88: b27d03e0    	orr	x0, xzr, #0x8
100528b8c: b0003621    	adrp	x1, 0x100bed000 <_xpc_date_create_from_current+0x100bed000>
100528b90: 91366021    	add	x1, x1, #0xd98
100528b94: b24003e2    	orr	x2, xzr, #0x1
100528b98: 97ebd776    	bl	0x10001e970 <__text+0x1d970>    ; -> runtime.mallocgcSmallScanNoHeaderSC1
100528b9c: f900fbe0    	str	x0, [sp, #0x1f0]
100528ba0: d2800a00    	mov	x0, #0x50               ; =80
100528ba4: d0003901    	adrp	x1, 0x100c4a000 <_xpc_date_create_from_current+0x100c4a000>
100528ba8: 913ee021    	add	x1, x1, #0xfb8
100528bac: b24003e2    	orr	x2, xzr, #0x1
100528bb0: 97ebdc74    	bl	0x10001fd80 <__text+0x1ed80>    ; -> runtime.mallocgcSmallScanNoHeaderSC7
100528bb4: d0000342    	adrp	x2, 0x100592000 <_xpc_date_create_from_current+0x100592000>
100528bb8: 91014442    	add	x2, x2, #0x51
100528bbc: d2800263    	mov	x3, #0x13               ; =19
100528bc0: a9008c02    	stp	x2, x3, [x0, #0x8]
100528bc4: f94077e2    	ldr	x2, [sp, #0xe8]
100528bc8: f9001002    	str	x2, [x0, #0x20]
100528bcc: f000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100528bd0: b94c2362    	ldr	w2, [x27, #0xc20]
100528bd4: 35000082    	cbnz	w2, 0x100528be4 <__text+0x527be4>
100528bd8: f940fbe3    	ldr	x3, [sp, #0x1f0]
100528bdc: f94093e5    	ldr	x5, [sp, #0x120]
100528be0: 14000007    	b	0x100528bfc <__text+0x527bfc>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).Forward
100528be4: f940fbe3    	ldr	x3, [sp, #0x1f0]
100528be8: f9400064    	ldr	x4, [x3]
100528bec: 97ed7c65    	bl	0x100087d80 <__text+0x86d80>    ; -> runtime.gcWriteBarrier3
100528bf0: f94093e5    	ldr	x5, [sp, #0x120]
100528bf4: a9000325    	stp	x5, x0, [x25]
100528bf8: f9000b24    	str	x4, [x25, #0x10]
100528bfc: f9000c05    	str	x5, [x0, #0x18]
100528c00: b24003e2    	orr	x2, xzr, #0x1
100528c04: 3900a002    	strb	w2, [x0, #0x28]
100528c08: f9000060    	str	x0, [x3]
100528c0c: b27d0be0    	orr	x0, xzr, #0x38
100528c10: 90003861    	adrp	x1, 0x100c34000 <_xpc_date_create_from_current+0x100c34000>
100528c14: 91264021    	add	x1, x1, #0x990
100528c18: 97ebdb82    	bl	0x10001fa20 <__text+0x1ea20>    ; -> runtime.mallocgcSmallScanNoHeaderSC6
100528c1c: d0003a63    	adrp	x3, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
100528c20: 91260063    	add	x3, x3, #0x980
100528c24: f9000403    	str	x3, [x0, #0x8]
100528c28: f000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100528c2c: b94c2363    	ldr	w3, [x27, #0xc20]
100528c30: 35000063    	cbnz	w3, 0x100528c3c <__text+0x527c3c>
100528c34: f940fbe2    	ldr	x2, [sp, #0x1f0]
100528c38: 14000004    	b	0x100528c48 <__text+0x527c48>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).Forward
100528c3c: 97ed7c49    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
100528c40: f940fbe2    	ldr	x2, [sp, #0x1f0]
100528c44: f9000322    	str	x2, [x25]
100528c48: f9000802    	str	x2, [x0, #0x10]
100528c4c: f9410be2    	ldr	x2, [sp, #0x210]
100528c50: f9401842    	ldr	x2, [x2, #0x30]
100528c54: aa0003e1    	mov	x1, x0
100528c58: f9410fe0    	ldr	x0, [sp, #0x218]
100528c5c: d63f0040    	blr	x2
100528c60: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100528c64: 910803ff    	add	sp, sp, #0x200
100528c68: d65f03c0    	ret
100528c6c: aa0103e0    	mov	x0, x1
100528c70: aa0203e1    	mov	x1, x2
100528c74: 940010bf    	bl	0x10052cf70 <__text+0x52bf70>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.publicError
100528c78: f9007be1    	str	x1, [sp, #0xf0]
100528c7c: f90097e0    	str	x0, [sp, #0x128]
100528c80: b27d03e0    	orr	x0, xzr, #0x8
100528c84: b0003621    	adrp	x1, 0x100bed000 <_xpc_date_create_from_current+0x100bed000>
100528c88: 91366021    	add	x1, x1, #0xd98
100528c8c: b24003e2    	orr	x2, xzr, #0x1
100528c90: 97ebd738    	bl	0x10001e970 <__text+0x1d970>    ; -> runtime.mallocgcSmallScanNoHeaderSC1
100528c94: f900fbe0    	str	x0, [sp, #0x1f0]
100528c98: d2800a00    	mov	x0, #0x50               ; =80
100528c9c: d0003901    	adrp	x1, 0x100c4a000 <_xpc_date_create_from_current+0x100c4a000>
100528ca0: 913ee021    	add	x1, x1, #0xfb8
100528ca4: b24003e2    	orr	x2, xzr, #0x1
100528ca8: 97ebdc36    	bl	0x10001fd80 <__text+0x1ed80>    ; -> runtime.mallocgcSmallScanNoHeaderSC7
100528cac: f0000322    	adrp	x2, 0x10058f000 <_xpc_date_create_from_current+0x10058f000>
100528cb0: 912e9842    	add	x2, x2, #0xba6
100528cb4: b27c03e3    	orr	x3, xzr, #0x10
100528cb8: a9008c02    	stp	x2, x3, [x0, #0x8]
100528cbc: f9407be2    	ldr	x2, [sp, #0xf0]
100528cc0: f9001002    	str	x2, [x0, #0x20]
100528cc4: f000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100528cc8: b94c2362    	ldr	w2, [x27, #0xc20]
100528ccc: 35000082    	cbnz	w2, 0x100528cdc <__text+0x527cdc>
100528cd0: f940fbe3    	ldr	x3, [sp, #0x1f0]
100528cd4: f94097e5    	ldr	x5, [sp, #0x128]
100528cd8: 14000007    	b	0x100528cf4 <__text+0x527cf4>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).Forward
100528cdc: f940fbe3    	ldr	x3, [sp, #0x1f0]
100528ce0: f9400064    	ldr	x4, [x3]
100528ce4: 97ed7c27    	bl	0x100087d80 <__text+0x86d80>    ; -> runtime.gcWriteBarrier3
100528ce8: f94097e5    	ldr	x5, [sp, #0x128]
100528cec: a9000325    	stp	x5, x0, [x25]
100528cf0: f9000b24    	str	x4, [x25, #0x10]
100528cf4: f9000c05    	str	x5, [x0, #0x18]
100528cf8: b24003e2    	orr	x2, xzr, #0x1
100528cfc: 3900a002    	strb	w2, [x0, #0x28]
100528d00: f9000060    	str	x0, [x3]
100528d04: b27d0be0    	orr	x0, xzr, #0x38
100528d08: 90003861    	adrp	x1, 0x100c34000 <_xpc_date_create_from_current+0x100c34000>
100528d0c: 91264021    	add	x1, x1, #0x990
100528d10: 97ebdb44    	bl	0x10001fa20 <__text+0x1ea20>    ; -> runtime.mallocgcSmallScanNoHeaderSC6
100528d14: d0003a63    	adrp	x3, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
100528d18: 91260063    	add	x3, x3, #0x980
100528d1c: f9000403    	str	x3, [x0, #0x8]
100528d20: f000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100528d24: b94c2363    	ldr	w3, [x27, #0xc20]
100528d28: 35000063    	cbnz	w3, 0x100528d34 <__text+0x527d34>
100528d2c: f940fbe2    	ldr	x2, [sp, #0x1f0]
100528d30: 14000004    	b	0x100528d40 <__text+0x527d40>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).Forward
100528d34: 97ed7c0b    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
100528d38: f940fbe2    	ldr	x2, [sp, #0x1f0]
100528d3c: f9000322    	str	x2, [x25]
100528d40: f9000802    	str	x2, [x0, #0x10]
100528d44: f9410be2    	ldr	x2, [sp, #0x210]
100528d48: f9401842    	ldr	x2, [x2, #0x30]
100528d4c: aa0003e1    	mov	x1, x0
100528d50: f9410fe0    	ldr	x0, [sp, #0x218]
100528d54: d63f0040    	blr	x2
100528d58: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100528d5c: 910803ff    	add	sp, sp, #0x200
100528d60: d65f03c0    	ret
100528d64: aa1f03e0    	mov	x0, xzr
100528d68: aa1f03e1    	mov	x1, xzr
100528d6c: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100528d70: 910803ff    	add	sp, sp, #0x200
100528d74: d65f03c0    	ret
100528d78: b27d03e0    	orr	x0, xzr, #0x8
100528d7c: b0003621    	adrp	x1, 0x100bed000 <_xpc_date_create_from_current+0x100bed000>
100528d80: 91366021    	add	x1, x1, #0xd98
100528d84: b24003e2    	orr	x2, xzr, #0x1
100528d88: 97ebd6fa    	bl	0x10001e970 <__text+0x1d970>    ; -> runtime.mallocgcSmallScanNoHeaderSC1
100528d8c: f900fbe0    	str	x0, [sp, #0x1f0]
100528d90: d2800a00    	mov	x0, #0x50               ; =80
100528d94: d0003901    	adrp	x1, 0x100c4a000 <_xpc_date_create_from_current+0x100c4a000>
100528d98: 913ee021    	add	x1, x1, #0xfb8
100528d9c: b24003e2    	orr	x2, xzr, #0x1
100528da0: 97ebdbf8    	bl	0x10001fd80 <__text+0x1ed80>    ; -> runtime.mallocgcSmallScanNoHeaderSC7
100528da4: 90000363    	adrp	x3, 0x100594000 <_xpc_date_create_from_current+0x100594000>
100528da8: 9112bc63    	add	x3, x3, #0x4af
100528dac: d28002c4    	mov	x4, #0x16               ; =22
100528db0: a9009003    	stp	x3, x4, [x0, #0x8]
100528db4: b00003a3    	adrp	x3, 0x10059d000 <_xpc_date_create_from_current+0x10059d000>
100528db8: 9137d863    	add	x3, x3, #0xdf6
100528dbc: d2800424    	mov	x4, #0x21               ; =33
100528dc0: a9019003    	stp	x3, x4, [x0, #0x18]
100528dc4: 3900a01f    	strb	wzr, [x0, #0x28]
100528dc8: f000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100528dcc: b94c2363    	ldr	w3, [x27, #0xc20]
100528dd0: 35000063    	cbnz	w3, 0x100528ddc <__text+0x527ddc>
100528dd4: f940fbe3    	ldr	x3, [sp, #0x1f0]
100528dd8: 14000005    	b	0x100528dec <__text+0x527dec>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).Forward
100528ddc: f940fbe3    	ldr	x3, [sp, #0x1f0]
100528de0: f9400064    	ldr	x4, [x3]
100528de4: 97ed7be3    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
100528de8: a9001320    	stp	x0, x4, [x25]
100528dec: f9000060    	str	x0, [x3]
100528df0: b27d0be0    	orr	x0, xzr, #0x38
100528df4: 90003861    	adrp	x1, 0x100c34000 <_xpc_date_create_from_current+0x100c34000>
100528df8: 91264021    	add	x1, x1, #0x990
100528dfc: b24003e2    	orr	x2, xzr, #0x1
100528e00: 97ebdb08    	bl	0x10001fa20 <__text+0x1ea20>    ; -> runtime.mallocgcSmallScanNoHeaderSC6
100528e04: d0003a63    	adrp	x3, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
100528e08: 91260063    	add	x3, x3, #0x980
100528e0c: f9000403    	str	x3, [x0, #0x8]
100528e10: f000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100528e14: b94c2363    	ldr	w3, [x27, #0xc20]
100528e18: 35000063    	cbnz	w3, 0x100528e24 <__text+0x527e24>
100528e1c: f940fbe2    	ldr	x2, [sp, #0x1f0]
100528e20: 14000004    	b	0x100528e30 <__text+0x527e30>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).Forward
100528e24: 97ed7bcf    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
100528e28: f940fbe2    	ldr	x2, [sp, #0x1f0]
100528e2c: f9000322    	str	x2, [x25]
100528e30: f9000802    	str	x2, [x0, #0x10]
100528e34: f9410be2    	ldr	x2, [sp, #0x210]
100528e38: f9401842    	ldr	x2, [x2, #0x30]
100528e3c: aa0003e1    	mov	x1, x0
100528e40: f9410fe0    	ldr	x0, [sp, #0x218]
100528e44: d63f0040    	blr	x2
100528e48: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100528e4c: 910803ff    	add	sp, sp, #0x200
100528e50: d65f03c0    	ret
100528e54: f9009fe2    	str	x2, [sp, #0x138]
100528e58: f90083e1    	str	x1, [sp, #0x100]
100528e5c: d0003ddb    	adrp	x27, 0x100ce2000 <_xpc_date_create_from_current+0x100ce2000>
100528e60: 9101037b    	add	x27, x27, #0x40
100528e64: a9400f64    	ldp	x4, x3, [x27]
100528e68: aa0103e0    	mov	x0, x1
100528e6c: aa0203e1    	mov	x1, x2
100528e70: aa0403e2    	mov	x2, x4
100528e74: 97edb117    	bl	0x1000952d0 <__text+0x942d0>    ; -> errors.Is
100528e78: 36000700    	tbz	w0, #0x0, 0x100528f58 <__text+0x527f58>
100528e7c: b27d03e0    	orr	x0, xzr, #0x8
100528e80: b0003621    	adrp	x1, 0x100bed000 <_xpc_date_create_from_current+0x100bed000>
100528e84: 91366021    	add	x1, x1, #0xd98
100528e88: b24003e2    	orr	x2, xzr, #0x1
100528e8c: 97ebd6b9    	bl	0x10001e970 <__text+0x1d970>    ; -> runtime.mallocgcSmallScanNoHeaderSC1
100528e90: f900fbe0    	str	x0, [sp, #0x1f0]
100528e94: d2800a00    	mov	x0, #0x50               ; =80
100528e98: d0003901    	adrp	x1, 0x100c4a000 <_xpc_date_create_from_current+0x100c4a000>
100528e9c: 913ee021    	add	x1, x1, #0xfb8
100528ea0: b24003e2    	orr	x2, xzr, #0x1
100528ea4: 97ebdbb7    	bl	0x10001fd80 <__text+0x1ed80>    ; -> runtime.mallocgcSmallScanNoHeaderSC7
100528ea8: 90000363    	adrp	x3, 0x100594000 <_xpc_date_create_from_current+0x100594000>
100528eac: 9112bc63    	add	x3, x3, #0x4af
100528eb0: d28002c4    	mov	x4, #0x16               ; =22
100528eb4: a9009003    	stp	x3, x4, [x0, #0x8]
100528eb8: f0000343    	adrp	x3, 0x100593000 <_xpc_date_create_from_current+0x100593000>
100528ebc: 9126c463    	add	x3, x3, #0x9b1
100528ec0: d28002a4    	mov	x4, #0x15               ; =21
100528ec4: a9019003    	stp	x3, x4, [x0, #0x18]
100528ec8: 3900a01f    	strb	wzr, [x0, #0x28]
100528ecc: f000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100528ed0: b94c2363    	ldr	w3, [x27, #0xc20]
100528ed4: 35000063    	cbnz	w3, 0x100528ee0 <__text+0x527ee0>
100528ed8: f940fbe3    	ldr	x3, [sp, #0x1f0]
100528edc: 14000005    	b	0x100528ef0 <__text+0x527ef0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).Forward
100528ee0: f940fbe3    	ldr	x3, [sp, #0x1f0]
100528ee4: f9400064    	ldr	x4, [x3]
100528ee8: 97ed7ba2    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
100528eec: a9001320    	stp	x0, x4, [x25]
100528ef0: f9000060    	str	x0, [x3]
100528ef4: b27d0be0    	orr	x0, xzr, #0x38
100528ef8: 90003861    	adrp	x1, 0x100c34000 <_xpc_date_create_from_current+0x100c34000>
100528efc: 91264021    	add	x1, x1, #0x990
100528f00: b24003e2    	orr	x2, xzr, #0x1
100528f04: 97ebdac7    	bl	0x10001fa20 <__text+0x1ea20>    ; -> runtime.mallocgcSmallScanNoHeaderSC6
100528f08: d0003a63    	adrp	x3, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
100528f0c: 91260063    	add	x3, x3, #0x980
100528f10: f9000403    	str	x3, [x0, #0x8]
100528f14: f000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100528f18: b94c2363    	ldr	w3, [x27, #0xc20]
100528f1c: 35000063    	cbnz	w3, 0x100528f28 <__text+0x527f28>
100528f20: f940fbe2    	ldr	x2, [sp, #0x1f0]
100528f24: 14000004    	b	0x100528f34 <__text+0x527f34>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).Forward
100528f28: 97ed7b8e    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
100528f2c: f940fbe2    	ldr	x2, [sp, #0x1f0]
100528f30: f9000322    	str	x2, [x25]
100528f34: f9000802    	str	x2, [x0, #0x10]
100528f38: f9410be2    	ldr	x2, [sp, #0x210]
100528f3c: f9401842    	ldr	x2, [x2, #0x30]
100528f40: aa0003e1    	mov	x1, x0
100528f44: f9410fe0    	ldr	x0, [sp, #0x218]
100528f48: d63f0040    	blr	x2
100528f4c: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100528f50: 910803ff    	add	sp, sp, #0x200
100528f54: d65f03c0    	ret
100528f58: f94083e0    	ldr	x0, [sp, #0x100]
100528f5c: f9409fe1    	ldr	x1, [sp, #0x138]
100528f60: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100528f64: 910803ff    	add	sp, sp, #0x200
100528f68: d65f03c0    	ret
100528f6c: b27d03e0    	orr	x0, xzr, #0x8
100528f70: b0003621    	adrp	x1, 0x100bed000 <_xpc_date_create_from_current+0x100bed000>
100528f74: 91366021    	add	x1, x1, #0xd98
100528f78: b24003e2    	orr	x2, xzr, #0x1
100528f7c: 97ebd67d    	bl	0x10001e970 <__text+0x1d970>    ; -> runtime.mallocgcSmallScanNoHeaderSC1
100528f80: f900fbe0    	str	x0, [sp, #0x1f0]
100528f84: d2800a00    	mov	x0, #0x50               ; =80
100528f88: d0003901    	adrp	x1, 0x100c4a000 <_xpc_date_create_from_current+0x100c4a000>
100528f8c: 913ee021    	add	x1, x1, #0xfb8
100528f90: b24003e2    	orr	x2, xzr, #0x1
100528f94: 97ebdb7b    	bl	0x10001fd80 <__text+0x1ed80>    ; -> runtime.mallocgcSmallScanNoHeaderSC7
100528f98: f0000323    	adrp	x3, 0x10058f000 <_xpc_date_create_from_current+0x10058f000>
100528f9c: 912e5863    	add	x3, x3, #0xb96
100528fa0: b27c03e4    	orr	x4, xzr, #0x10
100528fa4: a9009003    	stp	x3, x4, [x0, #0x8]
100528fa8: b0000363    	adrp	x3, 0x100595000 <_xpc_date_create_from_current+0x100595000>
100528fac: 913eb463    	add	x3, x3, #0xfad
100528fb0: b27d07e4    	orr	x4, xzr, #0x18
100528fb4: a9019003    	stp	x3, x4, [x0, #0x18]
100528fb8: 3900a01f    	strb	wzr, [x0, #0x28]
100528fbc: f000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100528fc0: b94c2363    	ldr	w3, [x27, #0xc20]
100528fc4: 35000063    	cbnz	w3, 0x100528fd0 <__text+0x527fd0>
100528fc8: f940fbe3    	ldr	x3, [sp, #0x1f0]
100528fcc: 14000005    	b	0x100528fe0 <__text+0x527fe0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).Forward
100528fd0: f940fbe3    	ldr	x3, [sp, #0x1f0]
100528fd4: f9400064    	ldr	x4, [x3]
100528fd8: 97ed7b66    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
100528fdc: a9001320    	stp	x0, x4, [x25]
100528fe0: f9000060    	str	x0, [x3]
100528fe4: b27d0be0    	orr	x0, xzr, #0x38
100528fe8: 90003861    	adrp	x1, 0x100c34000 <_xpc_date_create_from_current+0x100c34000>
100528fec: 91264021    	add	x1, x1, #0x990
100528ff0: b24003e2    	orr	x2, xzr, #0x1
100528ff4: 97ebda8b    	bl	0x10001fa20 <__text+0x1ea20>    ; -> runtime.mallocgcSmallScanNoHeaderSC6
100528ff8: d0003a63    	adrp	x3, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
100528ffc: 91260063    	add	x3, x3, #0x980
100529000: f9000403    	str	x3, [x0, #0x8]
100529004: d000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100529008: b94c2363    	ldr	w3, [x27, #0xc20]
10052900c: 35000063    	cbnz	w3, 0x100529018 <__text+0x528018>
100529010: f940fbe2    	ldr	x2, [sp, #0x1f0]
100529014: 14000004    	b	0x100529024 <__text+0x528024>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).Forward
100529018: 97ed7b52    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
10052901c: f940fbe2    	ldr	x2, [sp, #0x1f0]
100529020: f9000322    	str	x2, [x25]
100529024: f9000802    	str	x2, [x0, #0x10]
100529028: f9410be2    	ldr	x2, [sp, #0x210]
10052902c: f9401842    	ldr	x2, [x2, #0x30]
100529030: aa0003e1    	mov	x1, x0
100529034: f9410fe0    	ldr	x0, [sp, #0x218]
100529038: d63f0040    	blr	x2
10052903c: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100529040: 910803ff    	add	sp, sp, #0x200
100529044: d65f03c0    	ret
100529048: a90087e0    	stp	x0, x1, [sp, #0x8]
10052904c: f9000fe2    	str	x2, [sp, #0x18]
100529050: aa1e03e3    	mov	x3, x30
100529054: 97ed73b7    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
100529058: a94087e0    	ldp	x0, x1, [sp, #0x8]
10052905c: f9400fe2    	ldr	x2, [sp, #0x18]
100529060: 17fffdb8    	b	0x100528740 <__text+0x527740>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).Forward
		...
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).config
RANGE: 0x100529070-0x1005291b0
===============================================================

0000000100001000 <__text>:
100529070: f9400b90    	ldr	x16, [x28, #0x10]
100529074: eb3063ff    	cmp	sp, x16
100529078: 540008e9    	b.ls	0x100529194 <__text+0x528194>
10052907c: f81b0ffe    	str	x30, [sp, #-0x50]!
100529080: f81f83fd    	stur	x29, [sp, #-0x8]
100529084: d10023fd    	sub	x29, sp, #0x8
100529088: f90023ff    	str	xzr, [sp, #0x40]
10052908c: 3900bfff    	strb	wzr, [sp, #0x2f]
100529090: 910163e3    	add	x3, sp, #0x58
100529094: a9007c7f    	stp	xzr, xzr, [x3]
100529098: a9017c7f    	stp	xzr, xzr, [x3, #0x10]
10052909c: a9027c7f    	stp	xzr, xzr, [x3, #0x20]
1005290a0: a9037c7f    	stp	xzr, xzr, [x3, #0x30]
1005290a4: a9047c7f    	stp	xzr, xzr, [x3, #0x40]
1005290a8: a9057c7f    	stp	xzr, xzr, [x3, #0x50]
1005290ac: a9067c7f    	stp	xzr, xzr, [x3, #0x60]
1005290b0: a9077c7f    	stp	xzr, xzr, [x3, #0x70]
1005290b4: a9087c7f    	stp	xzr, xzr, [x3, #0x80]
1005290b8: a9097c7f    	stp	xzr, xzr, [x3, #0x90]
1005290bc: f900507f    	str	xzr, [x3, #0xa0]
1005290c0: 3980001b    	ldrsb	x27, [x0]
1005290c4: 91004004    	add	x4, x0, #0x10
1005290c8: d000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
1005290cc: 39524365    	ldrb	w5, [x27, #0x490]
1005290d0: 360000a5    	tbz	w5, #0x0, 0x1005290e4 <__text+0x5280e4>
1005290d4: b24003e5    	orr	x5, xzr, #0x1
1005290d8: b8e50086    	ldaddal	w5, w6, [x4]
1005290dc: 8b0500c6    	add	x6, x6, x5
1005290e0: 14000006    	b	0x1005290f8 <__text+0x5280f8>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).config
1005290e4: b24003e5    	orr	x5, xzr, #0x1
1005290e8: 885ffc86    	ldaxr	w6, [x4]
1005290ec: 8b0500c6    	add	x6, x6, x5
1005290f0: 881bfc86    	stlxr	w27, w6, [x4]
1005290f4: b5ffffbb    	cbnz	x27, 0x1005290e8 <__text+0x5280e8>
1005290f8: 36f80106    	tbz	w6, #0x1f, 0x100529118 <__text+0x528118>
1005290fc: f90083e0    	str	x0, [sp, #0x100]
100529100: 91003000    	add	x0, x0, #0xc
100529104: aa1f03e1    	mov	x1, xzr
100529108: aa1f03e2    	mov	x2, xzr
10052910c: 97ed64fd    	bl	0x100082500 <__text+0x81500>    ; -> sync.runtime_SemacquireRWMutexR
100529110: f94083e0    	ldr	x0, [sp, #0x100]
100529114: 910163e3    	add	x3, sp, #0x58
100529118: f0000001    	adrp	x1, 0x10052c000 <__text+0x52b000>
10052911c: 913fc021    	add	x1, x1, #0xff0
100529120: a90303e1    	stp	x1, x0, [sp, #0x30]
100529124: 9100c3e1    	add	x1, sp, #0x30
100529128: f90023e1    	str	x1, [sp, #0x40]
10052912c: b24003e1    	orr	x1, xzr, #0x1
100529130: 3900bfe1    	strb	w1, [sp, #0x2f]
100529134: 91006000    	add	x0, x0, #0x18
100529138: ad404410    	ldp	q16, q17, [x0]
10052913c: ad004470    	stp	q16, q17, [x3]
100529140: ad414410    	ldp	q16, q17, [x0, #0x20]
100529144: ad014470    	stp	q16, q17, [x3, #0x20]
100529148: ad424410    	ldp	q16, q17, [x0, #0x40]
10052914c: ad024470    	stp	q16, q17, [x3, #0x40]
100529150: ad434410    	ldp	q16, q17, [x0, #0x60]
100529154: ad034470    	stp	q16, q17, [x3, #0x60]
100529158: ad444410    	ldp	q16, q17, [x0, #0x80]
10052915c: ad044470    	stp	q16, q17, [x3, #0x80]
100529160: f9405019    	ldr	x25, [x0, #0xa0]
100529164: f9005079    	str	x25, [x3, #0xa0]
100529168: 3900bfff    	strb	wzr, [sp, #0x2f]
10052916c: f94023fa    	ldr	x26, [sp, #0x40]
100529170: f9400340    	ldr	x0, [x26]
100529174: d63f0000    	blr	x0
100529178: f85f83fd    	ldur	x29, [sp, #-0x8]
10052917c: f84507fe    	ldr	x30, [sp], #0x50
100529180: d65f03c0    	ret
100529184: 97ec7a73    	bl	0x100047b50 <__text+0x46b50>    ; -> runtime.deferreturn
100529188: f85f83fd    	ldur	x29, [sp, #-0x8]
10052918c: f84507fe    	ldr	x30, [sp], #0x50
100529190: d65f03c0    	ret
100529194: f9005be0    	str	x0, [sp, #0xb0]
100529198: aa1e03e3    	mov	x3, x30
10052919c: 97ed7365    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
1005291a0: f9405be0    	ldr	x0, [sp, #0xb0]
1005291a4: 17ffffb3    	b	0x100529070 <__text+0x528070>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).config
		...
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.eligibleForWebSocket
RANGE: 0x1005291b0-0x100529420
===============================================================

0000000100001000 <__text>:
1005291b0: f9400b90    	ldr	x16, [x28, #0x10]
1005291b4: eb3063ff    	cmp	sp, x16
1005291b8: 54001229    	b.ls	0x1005293fc <__text+0x5283fc>
1005291bc: f8190ffe    	str	x30, [sp, #-0x70]!
1005291c0: f81f83fd    	stur	x29, [sp, #-0x8]
1005291c4: d10023fd    	sub	x29, sp, #0x8
1005291c8: f90097e1    	str	x1, [sp, #0x128]
1005291cc: 3941e3e4    	ldrb	w4, [sp, #0x78]
1005291d0: 360010e4    	tbz	w4, #0x0, 0x1005293ec <__text+0x5283ec>
1005291d4: b40010c0    	cbz	x0, 0x1005293ec <__text+0x5283ec>
1005291d8: f90093e0    	str	x0, [sp, #0x120]
1005291dc: f9009be2    	str	x2, [sp, #0x130]
1005291e0: f9009fe3    	str	x3, [sp, #0x138]
1005291e4: f90097e1    	str	x1, [sp, #0x128]
1005291e8: a9418400    	ldp	x0, x1, [x0, #0x18]
1005291ec: b00002e2    	adrp	x2, 0x100586000 <__text+0x585000>
1005291f0: 9136bc42    	add	x2, x2, #0xdaf
1005291f4: b27e03e3    	orr	x3, xzr, #0x4
1005291f8: 97ef788a    	bl	0x100107420 <__text+0x106420>    ; -> strings.EqualFold
1005291fc: 36000f80    	tbz	w0, #0x0, 0x1005293ec <__text+0x5283ec>
100529200: f94093e2    	ldr	x2, [sp, #0x120]
100529204: a9428440    	ldp	x0, x1, [x2, #0x28]
100529208: 97f648aa    	bl	0x1002bb4b0 <__text+0x2ba4b0>    ; -> net/url.Parse
10052920c: b5000e81    	cbnz	x1, 0x1005293dc <__text+0x5283dc>
100529210: 97f64d48    	bl	0x1002bc730 <__text+0x2bb730>    ; -> net/url.(*URL).EscapedPath
100529214: d503201f    	nop
100529218: b40000e1    	cbz	x1, 0x100529234 <__text+0x528234>
10052921c: d1000423    	sub	x3, x1, #0x1
100529220: 38a36804    	ldrsb	x4, [x0, x3]
100529224: d3401c84    	ubfx	x4, x4, #0, #8
100529228: 7100bc9f    	cmp	w4, #0x2f
10052922c: 54000041    	b.ne	0x100529234 <__text+0x528234>
100529230: aa0303e1    	mov	x1, x3
100529234: d503201f    	nop
100529238: f100283f    	cmp	x1, #0xa
10052923c: 54000c8b    	b.lt	0x1005293cc <__text+0x5283cc>
100529240: d1002823    	sub	x3, x1, #0xa
100529244: 8b000064    	add	x4, x3, x0
100529248: f8636803    	ldr	x3, [x0, x3]
10052924c: 79801084    	ldrsh	x4, [x4, #0x8]
100529250: d3403c84    	ubfx	x4, x4, #0, #16
100529254: d28e6ca5    	mov	x5, #0x7365             ; =29541
100529258: 6b05009f    	cmp	w4, w5
10052925c: 9a9f17e4    	cset	x4, eq
100529260: d28e45e5    	mov	x5, #0x722f             ; =29231
100529264: f2ae6ca5    	movk	x5, #0x7365, lsl #16
100529268: f2cdee05    	movk	x5, #0x6f70, lsl #32
10052926c: f2ee6dc5    	movk	x5, #0x736e, lsl #48
100529270: eb05007f    	cmp	x3, x5
100529274: 9a9f17e3    	cset	x3, eq
100529278: 8a040063    	and	x3, x3, x4
10052927c: 36000a83    	tbz	w3, #0x0, 0x1005293cc <__text+0x5283cc>
100529280: d503201f    	nop
100529284: f100483f    	cmp	x1, #0x12
100529288: 540002ab    	b.lt	0x1005292dc <__text+0x5282dc>
10052928c: d1004823    	sub	x3, x1, #0x12
100529290: 8b000064    	add	x4, x3, x0
100529294: f8636803    	ldr	x3, [x0, x3]
100529298: f9400486    	ldr	x6, [x4, #0x8]
10052929c: 79802084    	ldrsh	x4, [x4, #0x10]
1005292a0: d3403c84    	ubfx	x4, x4, #0, #16
1005292a4: d28e6ca7    	mov	x7, #0x7365             ; =29541
1005292a8: f2ac65e7    	movk	x7, #0x632f, lsl #16
1005292ac: f2cdade7    	movk	x7, #0x6d6f, lsl #32
1005292b0: f2ec2e07    	movk	x7, #0x6170, lsl #48
1005292b4: eb0700df    	cmp	x6, x7
1005292b8: 9a9f17e6    	cset	x6, eq
1005292bc: d28e8c67    	mov	x7, #0x7463             ; =29795
1005292c0: 6b07009f    	cmp	w4, w7
1005292c4: 9a9f17e4    	cset	x4, eq
1005292c8: eb05007f    	cmp	x3, x5
1005292cc: 9a9f17e3    	cset	x3, eq
1005292d0: 8a060063    	and	x3, x3, x6
1005292d4: 8a040063    	and	x3, x3, x4
1005292d8: 370007a3    	tbnz	w3, #0x0, 0x1005293cc <__text+0x5283cc>
1005292dc: b27d03e0    	orr	x0, xzr, #0x8
1005292e0: 900032e1    	adrp	x1, 0x100b85000 <_xpc_date_create_from_current+0x100b85000>
1005292e4: 91226021    	add	x1, x1, #0x898
1005292e8: b24003e2    	orr	x2, xzr, #0x1
1005292ec: 97ebd5a1    	bl	0x10001e970 <__text+0x1d970>    ; -> runtime.mallocgcSmallScanNoHeaderSC1
1005292f0: f90033e0    	str	x0, [sp, #0x60]
1005292f4: b0003a63    	adrp	x3, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
1005292f8: 91338063    	add	x3, x3, #0xce0
1005292fc: d0003e44    	adrp	x4, 0x100cf3000 <_xpc_date_create_from_current+0x100cf3000>
100529300: 91218084    	add	x4, x4, #0x860
100529304: a90493e3    	stp	x3, x4, [sp, #0x48]
100529308: f9409be1    	ldr	x1, [sp, #0x130]
10052930c: f9409fe2    	ldr	x2, [sp, #0x138]
100529310: b0003023    	adrp	x3, 0x100b2e000 <_xpc_date_create_from_current+0x100b2e000>
100529314: 913c2063    	add	x3, x3, #0xf08
100529318: aa0003e4    	mov	x4, x0
10052931c: 910123e5    	add	x5, sp, #0x48
100529320: b24003e6    	orr	x6, xzr, #0x1
100529324: aa0603e7    	mov	x7, x6
100529328: f94097e0    	ldr	x0, [sp, #0x128]
10052932c: 97f1400d    	bl	0x100179360 <__text+0x178360>    ; -> encoding/json/v2.Unmarshal
100529330: b5000460    	cbnz	x0, 0x1005293bc <__text+0x5283bc>
100529334: 90003520    	adrp	x0, 0x100bcd000 <_xpc_date_create_from_current+0x100bcd000>
100529338: 91214000    	add	x0, x0, #0x850
10052933c: 97ebd3e1    	bl	0x10001e2c0 <__text+0x1d2c0>    ; -> runtime.newobject
100529340: f9002fe0    	str	x0, [sp, #0x58]
100529344: f94033e1    	ldr	x1, [sp, #0x60]
100529348: f9400021    	ldr	x1, [x1]
10052934c: 900032e0    	adrp	x0, 0x100b85000 <_xpc_date_create_from_current+0x100b85000>
100529350: 91226000    	add	x0, x0, #0x898
100529354: f00002e2    	adrp	x2, 0x100588000 <_xpc_date_create_from_current+0x100588000>
100529358: 91046042    	add	x2, x2, #0x118
10052935c: b27f07e3    	orr	x3, xzr, #0x6
100529360: 97eb8b38    	bl	0x10000c040 <__text+0xb040>    ; -> runtime.mapaccess1_faststr
100529364: f9400802    	ldr	x2, [x0, #0x10]
100529368: a9400400    	ldp	x0, x1, [x0]
10052936c: b0003a63    	adrp	x3, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
100529370: 91338063    	add	x3, x3, #0xce0
100529374: d0003e44    	adrp	x4, 0x100cf3000 <_xpc_date_create_from_current+0x100cf3000>
100529378: 91218084    	add	x4, x4, #0x860
10052937c: a90493e3    	stp	x3, x4, [sp, #0x48]
100529380: b0002f03    	adrp	x3, 0x100b0a000 <_xpc_date_create_from_current+0x100b0a000>
100529384: 91010063    	add	x3, x3, #0x40
100529388: f9402fe4    	ldr	x4, [sp, #0x58]
10052938c: 910123e5    	add	x5, sp, #0x48
100529390: b24003e6    	orr	x6, xzr, #0x1
100529394: aa0603e7    	mov	x7, x6
100529398: 97f13ff2    	bl	0x100179360 <__text+0x178360>    ; -> encoding/json/v2.Unmarshal
10052939c: b4000060    	cbz	x0, 0x1005293a8 <__text+0x5283a8>
1005293a0: aa1f03e0    	mov	x0, xzr
1005293a4: 14000003    	b	0x1005293b0 <__text+0x5283b0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.eligibleForWebSocket
1005293a8: f9402fe1    	ldr	x1, [sp, #0x58]
1005293ac: 39400020    	ldrb	w0, [x1]
1005293b0: f85f83fd    	ldur	x29, [sp, #-0x8]
1005293b4: f84707fe    	ldr	x30, [sp], #0x70
1005293b8: d65f03c0    	ret
1005293bc: aa1f03e0    	mov	x0, xzr
1005293c0: f85f83fd    	ldur	x29, [sp, #-0x8]
1005293c4: f84707fe    	ldr	x30, [sp], #0x70
1005293c8: d65f03c0    	ret
1005293cc: aa1f03e0    	mov	x0, xzr
1005293d0: f85f83fd    	ldur	x29, [sp, #-0x8]
1005293d4: f84707fe    	ldr	x30, [sp], #0x70
1005293d8: d65f03c0    	ret
1005293dc: aa1f03e0    	mov	x0, xzr
1005293e0: f85f83fd    	ldur	x29, [sp, #-0x8]
1005293e4: f84707fe    	ldr	x30, [sp], #0x70
1005293e8: d65f03c0    	ret
1005293ec: aa1f03e0    	mov	x0, xzr
1005293f0: f85f83fd    	ldur	x29, [sp, #-0x8]
1005293f4: f84707fe    	ldr	x30, [sp], #0x70
1005293f8: d65f03c0    	ret
1005293fc: a90b07e0    	stp	x0, x1, [sp, #0xb0]
100529400: a90c0fe2    	stp	x2, x3, [sp, #0xc0]
100529404: aa1e03e3    	mov	x3, x30
100529408: 97ed72ca    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
10052940c: a94b07e0    	ldp	x0, x1, [sp, #0xb0]
100529410: a94c0fe2    	ldp	x2, x3, [sp, #0xc0]
100529414: 17ffff67    	b	0x1005291b0 <__text+0x5281b0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.eligibleForWebSocket
		...
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.prepareWebSocketPayload
RANGE: 0x100529420-0x100529770
===============================================================

0000000100001000 <__text>:
100529420: f9400b90    	ldr	x16, [x28, #0x10]
100529424: d100c3f1    	sub	x17, sp, #0x30
100529428: eb10023f    	cmp	x17, x16
10052942c: 54001929    	b.ls	0x100529750 <__text+0x528750>
100529430: f8150ffe    	str	x30, [sp, #-0xb0]!
100529434: f81f83fd    	stur	x29, [sp, #-0x8]
100529438: d10023fd    	sub	x29, sp, #0x8
10052943c: f90067e2    	str	x2, [sp, #0xc8]
100529440: f90063e1    	str	x1, [sp, #0xc0]
100529444: f9005fe0    	str	x0, [sp, #0xb8]
100529448: b27d03e0    	orr	x0, xzr, #0x8
10052944c: 900032e1    	adrp	x1, 0x100b85000 <_xpc_date_create_from_current+0x100b85000>
100529450: 91226021    	add	x1, x1, #0x898
100529454: b24003e2    	orr	x2, xzr, #0x1
100529458: 97ebd546    	bl	0x10001e970 <__text+0x1d970>    ; -> runtime.mallocgcSmallScanNoHeaderSC1
10052945c: f90053e0    	str	x0, [sp, #0xa0]
100529460: d2800500    	mov	x0, #0x28               ; =40
100529464: f00037c1    	adrp	x1, 0x100c24000 <_xpc_date_create_from_current+0x100c24000>
100529468: 91180021    	add	x1, x1, #0x600
10052946c: b24003e2    	orr	x2, xzr, #0x1
100529470: 97ebd874    	bl	0x10001f640 <__text+0x1e640>    ; -> runtime.mallocgcSmallScanNoHeaderSC5
100529474: f94063e3    	ldr	x3, [sp, #0xc0]
100529478: f94067e4    	ldr	x4, [sp, #0xc8]
10052947c: a9009003    	stp	x3, x4, [x0, #0x8]
100529480: d000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100529484: b94c2363    	ldr	w3, [x27, #0xc20]
100529488: 35000063    	cbnz	w3, 0x100529494 <__text+0x528494>
10052948c: f9405fe2    	ldr	x2, [sp, #0xb8]
100529490: 14000004    	b	0x1005294a0 <__text+0x5284a0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.prepareWebSocketPayload
100529494: 97ed7a33    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
100529498: f9405fe2    	ldr	x2, [sp, #0xb8]
10052949c: f9000322    	str	x2, [x25]
1005294a0: f9000002    	str	x2, [x0]
1005294a4: 92800002    	mov	x2, #-0x1               ; =-1
1005294a8: a901881f    	stp	xzr, x2, [x0, #0x18]
1005294ac: aa0003e1    	mov	x1, x0
1005294b0: b0003a60    	adrp	x0, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
1005294b4: 91330000    	add	x0, x0, #0xcc0
1005294b8: 97f1ffba    	bl	0x1001a93a0 <__text+0x1a83a0>    ; -> encoding/json.NewDecoder
1005294bc: f9003fe0    	str	x0, [sp, #0x78]
1005294c0: b0003021    	adrp	x1, 0x100b2e000 <_xpc_date_create_from_current+0x100b2e000>
1005294c4: 913c2021    	add	x1, x1, #0xf08
1005294c8: f94053e2    	ldr	x2, [sp, #0xa0]
1005294cc: 97f20035    	bl	0x1001a95a0 <__text+0x1a85a0>    ; -> encoding/json.(*Decoder).Decode
1005294d0: b5000080    	cbnz	x0, 0x1005294e0 <__text+0x5284e0>
1005294d4: f94053e3    	ldr	x3, [sp, #0xa0]
1005294d8: f9400064    	ldr	x4, [x3]
1005294dc: b50002a4    	cbnz	x4, 0x100529530 <__text+0x528530>
1005294e0: b27c03e0    	orr	x0, xzr, #0x10
1005294e4: b0003621    	adrp	x1, 0x100bee000 <_xpc_date_create_from_current+0x100bee000>
1005294e8: 91326021    	add	x1, x1, #0xc98
1005294ec: b24003e2    	orr	x2, xzr, #0x1
1005294f0: 97ebd5b4    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
1005294f4: d0000383    	adrp	x3, 0x10059b000 <_xpc_date_create_from_current+0x10059b000>
1005294f8: 91037c63    	add	x3, x3, #0xdf
1005294fc: b27f0fe4    	orr	x4, xzr, #0x1e
100529500: a9001003    	stp	x3, x4, [x0]
100529504: aa1f03e1    	mov	x1, xzr
100529508: aa1f03e2    	mov	x2, xzr
10052950c: aa1f03e3    	mov	x3, xzr
100529510: aa1f03e4    	mov	x4, xzr
100529514: b0003a65    	adrp	x5, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
100529518: 913280a5    	add	x5, x5, #0xca0
10052951c: aa0003e6    	mov	x6, x0
100529520: aa1f03e0    	mov	x0, xzr
100529524: f85f83fd    	ldur	x29, [sp, #-0x8]
100529528: f84b07fe    	ldr	x30, [sp], #0xb0
10052952c: d65f03c0    	ret
100529530: f9403fe0    	ldr	x0, [sp, #0x78]
100529534: d00030e1    	adrp	x1, 0x100b47000 <_xpc_date_create_from_current+0x100b47000>
100529538: 9139e021    	add	x1, x1, #0xe78
10052953c: d0004002    	adrp	x2, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100529540: 91120042    	add	x2, x2, #0x480
100529544: 97f20017    	bl	0x1001a95a0 <__text+0x1a85a0>    ; -> encoding/json.(*Decoder).Decode
100529548: b0003ddb    	adrp	x27, 0x100ce2000 <_xpc_date_create_from_current+0x100ce2000>
10052954c: 9101037b    	add	x27, x27, #0x40
100529550: a9400b63    	ldp	x3, x2, [x27]
100529554: eb03001f    	cmp	x0, x3
100529558: 54000061    	b.ne	0x100529564 <__text+0x528564>
10052955c: 97ebae95    	bl	0x100014fb0 <__text+0x13fb0>    ; -> runtime.ifaceeq
100529560: 370002a0    	tbnz	w0, #0x0, 0x1005295b4 <__text+0x5285b4>
100529564: b27c03e0    	orr	x0, xzr, #0x10
100529568: b0003621    	adrp	x1, 0x100bee000 <_xpc_date_create_from_current+0x100bee000>
10052956c: 91326021    	add	x1, x1, #0xc98
100529570: b24003e2    	orr	x2, xzr, #0x1
100529574: 97ebd593    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
100529578: 900003a3    	adrp	x3, 0x10059d000 <_xpc_date_create_from_current+0x10059d000>
10052957c: 91385c63    	add	x3, x3, #0xe17
100529580: d2800424    	mov	x4, #0x21               ; =33
100529584: a9001003    	stp	x3, x4, [x0]
100529588: aa1f03e1    	mov	x1, xzr
10052958c: aa1f03e2    	mov	x2, xzr
100529590: aa1f03e3    	mov	x3, xzr
100529594: aa1f03e4    	mov	x4, xzr
100529598: b0003a65    	adrp	x5, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
10052959c: 913280a5    	add	x5, x5, #0xca0
1005295a0: aa0003e6    	mov	x6, x0
1005295a4: aa1f03e0    	mov	x0, xzr
1005295a8: f85f83fd    	ldur	x29, [sp, #-0x8]
1005295ac: f84b07fe    	ldr	x30, [sp], #0xb0
1005295b0: d65f03c0    	ret
1005295b4: f94053e4    	ldr	x4, [sp, #0xa0]
1005295b8: f9400081    	ldr	x1, [x4]
1005295bc: 900032e0    	adrp	x0, 0x100b85000 <_xpc_date_create_from_current+0x100b85000>
1005295c0: 91226000    	add	x0, x0, #0x898
1005295c4: d0000302    	adrp	x2, 0x10058b000 <_xpc_date_create_from_current+0x10058b000>
1005295c8: 91377042    	add	x2, x2, #0xddc
1005295cc: d2800143    	mov	x3, #0xa                ; =10
1005295d0: 97eb8c90    	bl	0x10000c810 <__text+0xb810>    ; -> runtime.mapdelete_faststr
1005295d4: d2800220    	mov	x0, #0x11               ; =17
1005295d8: b0003161    	adrp	x1, 0x100b56000 <_xpc_date_create_from_current+0x100b56000>
1005295dc: 91008021    	add	x1, x1, #0x20
1005295e0: b24003e2    	orr	x2, xzr, #0x1
1005295e4: 97ebdc2f    	bl	0x1000206a0 <__text+0x1f6a0>    ; -> runtime.mallocgcSmallNoScanSC3
1005295e8: f90043e0    	str	x0, [sp, #0x80]
1005295ec: f000033b    	adrp	x27, 0x100590000 <_xpc_date_create_from_current+0x100590000>
1005295f0: 911fdf7b    	add	x27, x27, #0x7f7
1005295f4: 3dc00360    	ldr	q0, [x27]
1005295f8: 3d800000    	str	q0, [x0]
1005295fc: d28c65c4    	mov	x4, #0x632e             ; =25390
100529600: f2acae44    	movk	x4, #0x6572, lsl #16
100529604: f2ce8c24    	movk	x4, #0x7461, lsl #32
100529608: f2e44ca4    	movk	x4, #0x2265, lsl #48
10052960c: f8009004    	stur	x4, [x0, #0x9]
100529610: f94053e4    	ldr	x4, [sp, #0xa0]
100529614: f9400081    	ldr	x1, [x4]
100529618: 900032e0    	adrp	x0, 0x100b85000 <_xpc_date_create_from_current+0x100b85000>
10052961c: 91226000    	add	x0, x0, #0x898
100529620: b00002e2    	adrp	x2, 0x100586000 <__text+0x585000>
100529624: 9136cc42    	add	x2, x2, #0xdb3
100529628: b27e03e3    	orr	x3, xzr, #0x4
10052962c: 97eb8b41    	bl	0x10000c330 <__text+0xb330>    ; -> runtime.mapassign_faststr
100529630: d2800224    	mov	x4, #0x11               ; =17
100529634: a9009004    	stp	x4, x4, [x0, #0x8]
100529638: d000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052963c: b94c2364    	ldr	w4, [x27, #0xc20]
100529640: 35000064    	cbnz	w4, 0x10052964c <__text+0x52864c>
100529644: f94043e4    	ldr	x4, [sp, #0x80]
100529648: 14000005    	b	0x10052965c <__text+0x52865c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.prepareWebSocketPayload
10052964c: f9400003    	ldr	x3, [x0]
100529650: 97ed79c8    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
100529654: f94043e4    	ldr	x4, [sp, #0x80]
100529658: a9000f24    	stp	x4, x3, [x25]
10052965c: f9000004    	str	x4, [x0]
100529660: b27c03e0    	orr	x0, xzr, #0x10
100529664: 90003521    	adrp	x1, 0x100bcd000 <_xpc_date_create_from_current+0x100bcd000>
100529668: 91114021    	add	x1, x1, #0x450
10052966c: b24003e2    	orr	x2, xzr, #0x1
100529670: 97ebd554    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
100529674: f9004fe0    	str	x0, [sp, #0x98]
100529678: f94053e3    	ldr	x3, [sp, #0xa0]
10052967c: f9400061    	ldr	x1, [x3]
100529680: 900032e0    	adrp	x0, 0x100b85000 <_xpc_date_create_from_current+0x100b85000>
100529684: 91226000    	add	x0, x0, #0x898
100529688: b0000342    	adrp	x2, 0x100592000 <_xpc_date_create_from_current+0x100592000>
10052968c: 91383042    	add	x2, x2, #0xe0c
100529690: d2800283    	mov	x3, #0x14               ; =20
100529694: 97eb8a6b    	bl	0x10000c040 <__text+0xb040>    ; -> runtime.mapaccess1_faststr
100529698: a9400403    	ldp	x3, x1, [x0]
10052969c: f9400802    	ldr	x2, [x0, #0x10]
1005296a0: b0003a64    	adrp	x4, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
1005296a4: 91338084    	add	x4, x4, #0xce0
1005296a8: d0003e45    	adrp	x5, 0x100cf3000 <_xpc_date_create_from_current+0x100cf3000>
1005296ac: 912180a5    	add	x5, x5, #0x860
1005296b0: a90897e4    	stp	x4, x5, [sp, #0x88]
1005296b4: aa0303e0    	mov	x0, x3
1005296b8: d00030e3    	adrp	x3, 0x100b47000 <_xpc_date_create_from_current+0x100b47000>
1005296bc: 91050063    	add	x3, x3, #0x140
1005296c0: f9404fe4    	ldr	x4, [sp, #0x98]
1005296c4: 910223e5    	add	x5, sp, #0x88
1005296c8: b24003e6    	orr	x6, xzr, #0x1
1005296cc: aa0603e7    	mov	x7, x6
1005296d0: 97f13f24    	bl	0x100179360 <__text+0x178360>    ; -> encoding/json/v2.Unmarshal
1005296d4: f94053e3    	ldr	x3, [sp, #0xa0]
1005296d8: f9400061    	ldr	x1, [x3]
1005296dc: b0003a63    	adrp	x3, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
1005296e0: 91338063    	add	x3, x3, #0xce0
1005296e4: d0003e44    	adrp	x4, 0x100cf3000 <_xpc_date_create_from_current+0x100cf3000>
1005296e8: 91218084    	add	x4, x4, #0x860
1005296ec: a90893e3    	stp	x3, x4, [sp, #0x88]
1005296f0: 900032e0    	adrp	x0, 0x100b85000 <_xpc_date_create_from_current+0x100b85000>
1005296f4: 91226000    	add	x0, x0, #0x898
1005296f8: 910223e2    	add	x2, sp, #0x88
1005296fc: b24003e3    	orr	x3, xzr, #0x1
100529700: aa0303e4    	mov	x4, x3
100529704: 97f13cff    	bl	0x100178b00 <__text+0x177b00>    ; -> encoding/json/v2.Marshal
100529708: f9003be0    	str	x0, [sp, #0x70]
10052970c: f9002be3    	str	x3, [sp, #0x50]
100529710: f9002fe1    	str	x1, [sp, #0x58]
100529714: f90033e2    	str	x2, [sp, #0x60]
100529718: f90037e4    	str	x4, [sp, #0x68]
10052971c: f9404fe3    	ldr	x3, [sp, #0x98]
100529720: a9400460    	ldp	x0, x1, [x3]
100529724: 97ef751f    	bl	0x100106ba0 <__text+0x105ba0>    ; -> strings.TrimSpace
100529728: f94033e2    	ldr	x2, [sp, #0x60]
10052972c: aa0003e3    	mov	x3, x0
100529730: aa0103e4    	mov	x4, x1
100529734: f9402be5    	ldr	x5, [sp, #0x50]
100529738: f94037e6    	ldr	x6, [sp, #0x68]
10052973c: f9403be0    	ldr	x0, [sp, #0x70]
100529740: f9402fe1    	ldr	x1, [sp, #0x58]
100529744: f85f83fd    	ldur	x29, [sp, #-0x8]
100529748: f84b07fe    	ldr	x30, [sp], #0xb0
10052974c: d65f03c0    	ret
100529750: a90087e0    	stp	x0, x1, [sp, #0x8]
100529754: f9000fe2    	str	x2, [sp, #0x18]
100529758: aa1e03e3    	mov	x3, x30
10052975c: 97ed71f5    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
100529760: a94087e0    	ldp	x0, x1, [sp, #0x8]
100529764: f9400fe2    	ldr	x2, [sp, #0x18]
100529768: 17ffff2e    	b	0x100529420 <__text+0x528420>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.prepareWebSocketPayload
10052976c: 00000000    	udf	#0x0
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
RANGE: 0x100529770-0x10052ab20
===============================================================

0000000100001000 <__text>:
100529770: f9400b90    	ldr	x16, [x28, #0x10]
100529774: d11443f1    	sub	x17, sp, #0x510
100529778: eb10023f    	cmp	x17, x16
10052977c: 54009b89    	b.ls	0x10052aaec <__text+0x529aec>
100529780: d11643f4    	sub	x20, sp, #0x590
100529784: a93ffa9d    	stp	x29, x30, [x20, #-0x8]
100529788: 9100029f    	mov	sp, x20
10052978c: d10023fd    	sub	x29, sp, #0x8
100529790: f90333e4    	str	x4, [sp, #0x660]
100529794: f902c3ff    	str	xzr, [sp, #0x580]
100529798: f90323e0    	str	x0, [sp, #0x640]
10052979c: f9032fe3    	str	x3, [sp, #0x658]
1005297a0: f9032be2    	str	x2, [sp, #0x650]
1005297a4: f90327e1    	str	x1, [sp, #0x648]
1005297a8: 3901dfff    	strb	wzr, [sp, #0x77]
1005297ac: 3901d7ff    	strb	wzr, [sp, #0x75]
1005297b0: a912ffff    	stp	xzr, xzr, [sp, #0x128]
1005297b4: aa0403e0    	mov	x0, x4
1005297b8: aa0503e1    	mov	x1, x5
1005297bc: aa0603e2    	mov	x2, x6
1005297c0: 97ffff18    	bl	0x100529420 <__text+0x528420>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.prepareWebSocketPayload
1005297c4: b5000ec5    	cbnz	x5, 0x10052999c <__text+0x52899c>
1005297c8: f90057e4    	str	x4, [sp, #0xa8]
1005297cc: f900b3e3    	str	x3, [sp, #0x160]
1005297d0: f9005fe2    	str	x2, [sp, #0xb8]
1005297d4: f9005be1    	str	x1, [sp, #0xb0]
1005297d8: f900b7e0    	str	x0, [sp, #0x168]
1005297dc: f9432fe5    	ldr	x5, [sp, #0x658]
1005297e0: b4000065    	cbz	x5, 0x1005297ec <__text+0x5287ec>
1005297e4: a9429ca6    	ldp	x6, x7, [x5, #0x28]
1005297e8: 14000003    	b	0x1005297f4 <__text+0x5287f4>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
1005297ec: aa1f03e7    	mov	x7, xzr
1005297f0: aa1f03e6    	mov	x6, xzr
1005297f4: aa0603e0    	mov	x0, x6
1005297f8: aa0703e1    	mov	x1, x7
1005297fc: 9400087d    	bl	0x10052b9f0 <__text+0x52a9f0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.websocketURL
100529800: b5000be2    	cbnz	x2, 0x10052997c <__text+0x52897c>
100529804: f9003fe1    	str	x1, [sp, #0x78]
100529808: f9009fe0    	str	x0, [sp, #0x138]
10052980c: f9432fe2    	ldr	x2, [sp, #0x658]
100529810: b4000062    	cbz	x2, 0x10052981c <__text+0x52881c>
100529814: f9402443    	ldr	x3, [x2, #0x48]
100529818: 14000002    	b	0x100529820 <__text+0x528820>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
10052981c: aa1f03e3    	mov	x3, xzr
100529820: aa0303e0    	mov	x0, x3
100529824: 94000b23    	bl	0x10052c4b0 <__text+0x52b4b0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.headersFromProto
100529828: f900c7e0    	str	x0, [sp, #0x188]
10052982c: d503201f    	nop
100529830: d503201f    	nop
100529834: f00002e0    	adrp	x0, 0x100588000 <_xpc_date_create_from_current+0x100588000>
100529838: 91047800    	add	x0, x0, #0x11e
10052983c: b27f07e1    	orr	x1, xzr, #0x6
100529840: 97f96708    	bl	0x100383460 <__text+0x382460>    ; -> net/textproto.CanonicalMIMEHeaderKey
100529844: aa0003e2    	mov	x2, x0
100529848: aa0103e3    	mov	x3, x1
10052984c: b0003900    	adrp	x0, 0x100c4a000 <_xpc_date_create_from_current+0x100c4a000>
100529850: 91292000    	add	x0, x0, #0xa48
100529854: f940c7e1    	ldr	x1, [sp, #0x188]
100529858: 97eb8bee    	bl	0x10000c810 <__text+0xb810>    ; -> runtime.mapdelete_faststr
10052985c: d503201f    	nop
100529860: d503201f    	nop
100529864: 90000320    	adrp	x0, 0x10058d000 <_xpc_date_create_from_current+0x10058d000>
100529868: 910b8400    	add	x0, x0, #0x2e1
10052986c: b27e07e1    	orr	x1, xzr, #0xc
100529870: 97f966fc    	bl	0x100383460 <__text+0x382460>    ; -> net/textproto.CanonicalMIMEHeaderKey
100529874: aa0003e2    	mov	x2, x0
100529878: aa0103e3    	mov	x3, x1
10052987c: b0003900    	adrp	x0, 0x100c4a000 <_xpc_date_create_from_current+0x100c4a000>
100529880: 91292000    	add	x0, x0, #0xa48
100529884: f940c7e1    	ldr	x1, [sp, #0x188]
100529888: 97eb8be2    	bl	0x10000c810 <__text+0xb810>    ; -> runtime.mapdelete_faststr
10052988c: d503201f    	nop
100529890: d503201f    	nop
100529894: b0000320    	adrp	x0, 0x10058e000 <_xpc_date_create_from_current+0x10058e000>
100529898: 911a7400    	add	x0, x0, #0x69d
10052989c: b27f0be1    	orr	x1, xzr, #0xe
1005298a0: 97f966f0    	bl	0x100383460 <__text+0x382460>    ; -> net/textproto.CanonicalMIMEHeaderKey
1005298a4: aa0003e2    	mov	x2, x0
1005298a8: aa0103e3    	mov	x3, x1
1005298ac: b0003900    	adrp	x0, 0x100c4a000 <_xpc_date_create_from_current+0x100c4a000>
1005298b0: 91292000    	add	x0, x0, #0xa48
1005298b4: f940c7e1    	ldr	x1, [sp, #0x188]
1005298b8: 97eb8bd6    	bl	0x10000c810 <__text+0xb810>    ; -> runtime.mapdelete_faststr
1005298bc: d503201f    	nop
1005298c0: d503201f    	nop
1005298c4: f0000300    	adrp	x0, 0x10058c000 <_xpc_date_create_from_current+0x10058c000>
1005298c8: 91226c00    	add	x0, x0, #0x89b
1005298cc: d2800161    	mov	x1, #0xb                ; =11
1005298d0: 97f966e4    	bl	0x100383460 <__text+0x382460>    ; -> net/textproto.CanonicalMIMEHeaderKey
1005298d4: f9010be0    	str	x0, [sp, #0x210]
1005298d8: f90093e1    	str	x1, [sp, #0x120]
1005298dc: b27c03e0    	orr	x0, xzr, #0x10
1005298e0: b0003161    	adrp	x1, 0x100b56000 <_xpc_date_create_from_current+0x100b56000>
1005298e4: 9126c021    	add	x1, x1, #0x9b0
1005298e8: b24003e2    	orr	x2, xzr, #0x1
1005298ec: 97ebd4b5    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
1005298f0: f90107e0    	str	x0, [sp, #0x208]
1005298f4: d0000381    	adrp	x1, 0x10059b000 <_xpc_date_create_from_current+0x10059b000>
1005298f8: 913cac21    	add	x1, x1, #0xf2b
1005298fc: b24013e2    	orr	x2, xzr, #0x1f
100529900: a9000801    	stp	x1, x2, [x0]
100529904: b0003900    	adrp	x0, 0x100c4a000 <_xpc_date_create_from_current+0x100c4a000>
100529908: 91292000    	add	x0, x0, #0xa48
10052990c: f940c7e1    	ldr	x1, [sp, #0x188]
100529910: f9410be2    	ldr	x2, [sp, #0x210]
100529914: f94093e3    	ldr	x3, [sp, #0x120]
100529918: 97eb8a86    	bl	0x10000c330 <__text+0xb330>    ; -> runtime.mapassign_faststr
10052991c: b24003e1    	orr	x1, xzr, #0x1
100529920: a9008401    	stp	x1, x1, [x0, #0x8]
100529924: d000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100529928: b94c2361    	ldr	w1, [x27, #0xc20]
10052992c: 35000061    	cbnz	w1, 0x100529938 <__text+0x528938>
100529930: f94107e4    	ldr	x4, [sp, #0x208]
100529934: 14000005    	b	0x100529948 <__text+0x528948>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
100529938: f9400003    	ldr	x3, [x0]
10052993c: 97ed790d    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
100529940: f94107e4    	ldr	x4, [sp, #0x208]
100529944: a9000f24    	stp	x4, x3, [x25]
100529948: f9000004    	str	x4, [x0]
10052994c: f9431fe1    	ldr	x1, [sp, #0x638]
100529950: 911483e2    	add	x2, sp, #0x520
100529954: a9007c5f    	stp	xzr, xzr, [x2]
100529958: a9017c5f    	stp	xzr, xzr, [x2, #0x10]
10052995c: a9027c5f    	stp	xzr, xzr, [x2, #0x20]
100529960: a9037c5f    	stp	xzr, xzr, [x2, #0x30]
100529964: a9047c5f    	stp	xzr, xzr, [x2, #0x40]
100529968: a9057c5f    	stp	xzr, xzr, [x2, #0x50]
10052996c: b00032e0    	adrp	x0, 0x100b86000 <_xpc_date_create_from_current+0x100b86000>
100529970: 91002000    	add	x0, x0, #0x8
100529974: 97ebe193    	bl	0x100021fc0 <__text+0x20fc0>    ; -> runtime.mapIterStart
100529978: 14000014    	b	0x1005299c8 <__text+0x5289c8>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
10052997c: 3901d7ff    	strb	wzr, [sp, #0x75]
100529980: a9128fe2    	stp	x2, x3, [sp, #0x128]
100529984: 3941d7e0    	ldrb	w0, [sp, #0x75]
100529988: aa0203e1    	mov	x1, x2
10052998c: aa0303e2    	mov	x2, x3
100529990: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100529994: 911643ff    	add	sp, sp, #0x590
100529998: d65f03c0    	ret
10052999c: 3901d7ff    	strb	wzr, [sp, #0x75]
1005299a0: a9129be5    	stp	x5, x6, [sp, #0x128]
1005299a4: 3941d7e0    	ldrb	w0, [sp, #0x75]
1005299a8: aa0503e1    	mov	x1, x5
1005299ac: aa0603e2    	mov	x2, x6
1005299b0: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
1005299b4: 911643ff    	add	sp, sp, #0x590
1005299b8: d65f03c0    	ret
1005299bc: f9000002    	str	x2, [x0]
1005299c0: 911483e0    	add	x0, sp, #0x520
1005299c4: 97ebe19b    	bl	0x100022030 <__text+0x21030>    ; -> runtime.mapIterNext
1005299c8: 911483fb    	add	x27, sp, #0x520
1005299cc: a9400f62    	ldp	x2, x3, [x27]
1005299d0: b40005a2    	cbz	x2, 0x100529a84 <__text+0x528a84>
1005299d4: a9400440    	ldp	x0, x1, [x2]
1005299d8: a9400c62    	ldp	x2, x3, [x3]
1005299dc: f90047e3    	str	x3, [sp, #0x88]
1005299e0: f900a7e2    	str	x2, [sp, #0x148]
1005299e4: d503201f    	nop
1005299e8: d503201f    	nop
1005299ec: 97f9669d    	bl	0x100383460 <__text+0x382460>    ; -> net/textproto.CanonicalMIMEHeaderKey
1005299f0: f9010be0    	str	x0, [sp, #0x210]
1005299f4: f90093e1    	str	x1, [sp, #0x120]
1005299f8: b27c03e0    	orr	x0, xzr, #0x10
1005299fc: b0003161    	adrp	x1, 0x100b56000 <_xpc_date_create_from_current+0x100b56000>
100529a00: 9126c021    	add	x1, x1, #0x9b0
100529a04: b24003e2    	orr	x2, xzr, #0x1
100529a08: 97ebd46e    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
100529a0c: f94047e2    	ldr	x2, [sp, #0x88]
100529a10: f9000402    	str	x2, [x0, #0x8]
100529a14: d000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100529a18: b94c2362    	ldr	w2, [x27, #0xc20]
100529a1c: 35000062    	cbnz	w2, 0x100529a28 <__text+0x528a28>
100529a20: f940a7e4    	ldr	x4, [sp, #0x148]
100529a24: 14000004    	b	0x100529a34 <__text+0x528a34>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
100529a28: 97ed78ce    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
100529a2c: f940a7e4    	ldr	x4, [sp, #0x148]
100529a30: f9000324    	str	x4, [x25]
100529a34: f90107e0    	str	x0, [sp, #0x208]
100529a38: f9000004    	str	x4, [x0]
100529a3c: b0003900    	adrp	x0, 0x100c4a000 <_xpc_date_create_from_current+0x100c4a000>
100529a40: 91292000    	add	x0, x0, #0xa48
100529a44: f940c7e1    	ldr	x1, [sp, #0x188]
100529a48: f9410be2    	ldr	x2, [sp, #0x210]
100529a4c: f94093e3    	ldr	x3, [sp, #0x120]
100529a50: 97eb8a38    	bl	0x10000c330 <__text+0xb330>    ; -> runtime.mapassign_faststr
100529a54: b24003e4    	orr	x4, xzr, #0x1
100529a58: a9009004    	stp	x4, x4, [x0, #0x8]
100529a5c: d000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100529a60: b94c2364    	ldr	w4, [x27, #0xc20]
100529a64: 35000064    	cbnz	w4, 0x100529a70 <__text+0x528a70>
100529a68: f94107e2    	ldr	x2, [sp, #0x208]
100529a6c: 17ffffd4    	b	0x1005299bc <__text+0x5289bc>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
100529a70: f9400001    	ldr	x1, [x0]
100529a74: 97ed78bf    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
100529a78: f94107e2    	ldr	x2, [sp, #0x208]
100529a7c: a9000722    	stp	x2, x1, [x25]
100529a80: 17ffffcf    	b	0x1005299bc <__text+0x5289bc>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
100529a84: f94327e1    	ldr	x1, [sp, #0x648]
100529a88: f9400c21    	ldr	x1, [x1, #0x18]
100529a8c: f9432be0    	ldr	x0, [sp, #0x650]
100529a90: d63f0020    	blr	x1
100529a94: f9432fe2    	ldr	x2, [sp, #0x658]
100529a98: b4000062    	cbz	x2, 0x100529aa4 <__text+0x528aa4>
100529a9c: f9403046    	ldr	x6, [x2, #0x60]
100529aa0: 14000002    	b	0x100529aa8 <__text+0x528aa8>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
100529aa4: aa1f03e6    	mov	x6, xzr
100529aa8: b4000062    	cbz	x2, 0x100529ab4 <__text+0x528ab4>
100529aac: b9806847    	ldrsw	x7, [x2, #0x68]
100529ab0: 14000002    	b	0x100529ab8 <__text+0x528ab8>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
100529ab4: aa1f03e7    	mov	x7, xzr
100529ab8: b4000062    	cbz	x2, 0x100529ac4 <__text+0x528ac4>
100529abc: a9452448    	ldp	x8, x9, [x2, #0x50]
100529ac0: 14000003    	b	0x100529acc <__text+0x528acc>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
100529ac4: aa1f03e9    	mov	x9, xzr
100529ac8: aa1f03e8    	mov	x8, xzr
100529acc: f94323ec    	ldr	x12, [sp, #0x640]
100529ad0: f940658c    	ldr	x12, [x12, #0xc8]
100529ad4: aa0103e2    	mov	x2, x1
100529ad8: f9409fe3    	ldr	x3, [sp, #0x138]
100529adc: f9403fe4    	ldr	x4, [sp, #0x78]
100529ae0: f940c7e5    	ldr	x5, [sp, #0x188]
100529ae4: f940b3ea    	ldr	x10, [sp, #0x160]
100529ae8: f94057eb    	ldr	x11, [sp, #0xa8]
100529aec: aa0003e1    	mov	x1, x0
100529af0: aa0c03e0    	mov	x0, x12
100529af4: 97ffefef    	bl	0x100525ab0 <__text+0x524ab0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Acquire
100529af8: b5001282    	cbnz	x2, 0x100529d48 <__text+0x528d48>
100529afc: f900bfe0    	str	x0, [sp, #0x178]
100529b00: f900c3e1    	str	x1, [sp, #0x180]
100529b04: 3901dbff    	strb	wzr, [sp, #0x76]
100529b08: 90000021    	adrp	x1, 0x10052d000 <__text+0x52c000>
100529b0c: 9101c021    	add	x1, x1, #0x70
100529b10: 9101dbe2    	add	x2, sp, #0x76
100529b14: 911423fb    	add	x27, sp, #0x508
100529b18: a9000b61    	stp	x1, x2, [x27]
100529b1c: f9028fe0    	str	x0, [sp, #0x518]
100529b20: 911423e1    	add	x1, sp, #0x508
100529b24: f902c3e1    	str	x1, [sp, #0x580]
100529b28: b24003e1    	orr	x1, xzr, #0x1
100529b2c: 3901dfe1    	strb	w1, [sp, #0x77]
100529b30: f94327e1    	ldr	x1, [sp, #0x648]
100529b34: f9400c21    	ldr	x1, [x1, #0x18]
100529b38: f9432be0    	ldr	x0, [sp, #0x650]
100529b3c: d63f0020    	blr	x1
100529b40: f942d3e2    	ldr	x2, [sp, #0x5a0]
100529b44: d2994003    	mov	x3, #0xca00             ; =51712
100529b48: f2a77343    	movk	x3, #0x3b9a, lsl #16
100529b4c: 9b027c62    	mul	x2, x3, x2
100529b50: 97f3caf0    	bl	0x10021c710 <__text+0x21b710>    ; -> context.WithTimeout
100529b54: f900e7e2    	str	x2, [sp, #0x1c8]
100529b58: aa0103e2    	mov	x2, x1
100529b5c: f940b7e3    	ldr	x3, [sp, #0x168]
100529b60: f9405be4    	ldr	x4, [sp, #0xb0]
100529b64: f9405fe5    	ldr	x5, [sp, #0xb8]
100529b68: aa0003e1    	mov	x1, x0
100529b6c: f940bfe0    	ldr	x0, [sp, #0x178]
100529b70: 97fff604    	bl	0x100527380 <__text+0x526380>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Lease).Write
100529b74: f90083e0    	str	x0, [sp, #0x100]
100529b78: f900e3e1    	str	x1, [sp, #0x1c0]
100529b7c: f940e7fa    	ldr	x26, [sp, #0x1c8]
100529b80: f9400341    	ldr	x1, [x26]
100529b84: d63f0020    	blr	x1
100529b88: f94083e0    	ldr	x0, [sp, #0x100]
100529b8c: b5000c60    	cbnz	x0, 0x100529d18 <__text+0x528d18>
100529b90: f94327e1    	ldr	x1, [sp, #0x648]
100529b94: f9400c21    	ldr	x1, [x1, #0x18]
100529b98: f9432be0    	ldr	x0, [sp, #0x650]
100529b9c: d63f0020    	blr	x1
100529ba0: f942d7e2    	ldr	x2, [sp, #0x5a8]
100529ba4: d2994003    	mov	x3, #0xca00             ; =51712
100529ba8: f2a77343    	movk	x3, #0x3b9a, lsl #16
100529bac: 9b037c42    	mul	x2, x2, x3
100529bb0: 97f3cad8    	bl	0x10021c710 <__text+0x21b710>    ; -> context.WithTimeout
100529bb4: f900efe2    	str	x2, [sp, #0x1d8]
100529bb8: aa0103e2    	mov	x2, x1
100529bbc: aa0003e1    	mov	x1, x0
100529bc0: f940bfe0    	ldr	x0, [sp, #0x178]
100529bc4: 97fff61f    	bl	0x100527440 <__text+0x526440>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Lease).Read
100529bc8: f900d7e0    	str	x0, [sp, #0x1a8]
100529bcc: f90083e3    	str	x3, [sp, #0x100]
100529bd0: f9006fe1    	str	x1, [sp, #0xd8]
100529bd4: f90073e2    	str	x2, [sp, #0xe0]
100529bd8: f900e3e4    	str	x4, [sp, #0x1c0]
100529bdc: f940effa    	ldr	x26, [sp, #0x1d8]
100529be0: f9400341    	ldr	x1, [x26]
100529be4: d63f0020    	blr	x1
100529be8: f94083e0    	ldr	x0, [sp, #0x100]
100529bec: b50007e0    	cbnz	x0, 0x100529ce8 <__text+0x528ce8>
100529bf0: f940d7e0    	ldr	x0, [sp, #0x1a8]
100529bf4: f9406fe1    	ldr	x1, [sp, #0xd8]
100529bf8: f94073e2    	ldr	x2, [sp, #0xe0]
100529bfc: 9400080d    	bl	0x10052bc30 <__text+0x52ac30>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.parseEvent
100529c00: b50005e4    	cbnz	x4, 0x100529cbc <__text+0x528cbc>
100529c04: f9006be3    	str	x3, [sp, #0xd0]
100529c08: f900d3e2    	str	x2, [sp, #0x1a0]
100529c0c: f90067e1    	str	x1, [sp, #0xc8]
100529c10: f900cfe0    	str	x0, [sp, #0x198]
100529c14: f940c3e4    	ldr	x4, [sp, #0x180]
100529c18: b40004e4    	cbz	x4, 0x100529cb4 <__text+0x528cb4>
100529c1c: f9400085    	ldr	x5, [x4]
100529c20: 911363e6    	add	x6, sp, #0x4d8
100529c24: a9007cdf    	stp	xzr, xzr, [x6]
100529c28: a9017cdf    	stp	xzr, xzr, [x6, #0x10]
100529c2c: a9027cdf    	stp	xzr, xzr, [x6, #0x20]
100529c30: f10020bf    	cmp	x5, #0x8
100529c34: 540001cc    	b.gt	0x100529c6c <__text+0x528c6c>
100529c38: 910e43e7    	add	x7, sp, #0x390
100529c3c: d28000a8    	mov	x8, #0x5                ; =5
100529c40: a8817cff    	stp	xzr, xzr, [x7], #0x10
100529c44: a8817cff    	stp	xzr, xzr, [x7], #0x10
100529c48: a8817cff    	stp	xzr, xzr, [x7], #0x10
100529c4c: a8817cff    	stp	xzr, xzr, [x7], #0x10
100529c50: d1000508    	sub	x8, x8, #0x1
100529c54: b5ffff68    	cbnz	x8, 0x100529c40 <__text+0x528c40>
100529c58: f90000ff    	str	xzr, [x7]
100529c5c: b201c3e7    	mov	x7, #-0x7f7f7f7f7f7f7f80 ; =-9187201950435737472
100529c60: f901cbe7    	str	x7, [sp, #0x390]
100529c64: 910e43e7    	add	x7, sp, #0x390
100529c68: f90277e7    	str	x7, [sp, #0x4e8]
100529c6c: d00039a0    	adrp	x0, 0x100c5f000 <_xpc_date_create_from_current+0x100c5f000>
100529c70: 912aa000    	add	x0, x0, #0xaa8
100529c74: aa0503e1    	mov	x1, x5
100529c78: aa0603e2    	mov	x2, x6
100529c7c: 97ed548d    	bl	0x10007eeb0 <__text+0x7deb0>    ; -> runtime.makemap
100529c80: f90103e0    	str	x0, [sp, #0x200]
100529c84: 911483e2    	add	x2, sp, #0x520
100529c88: a9007c5f    	stp	xzr, xzr, [x2]
100529c8c: a9017c5f    	stp	xzr, xzr, [x2, #0x10]
100529c90: a9027c5f    	stp	xzr, xzr, [x2, #0x20]
100529c94: a9037c5f    	stp	xzr, xzr, [x2, #0x30]
100529c98: a9047c5f    	stp	xzr, xzr, [x2, #0x40]
100529c9c: a9057c5f    	stp	xzr, xzr, [x2, #0x50]
100529ca0: d00039a0    	adrp	x0, 0x100c5f000 <_xpc_date_create_from_current+0x100c5f000>
100529ca4: 912aa000    	add	x0, x0, #0xaa8
100529ca8: f940c3e1    	ldr	x1, [sp, #0x180]
100529cac: 97ebe0c5    	bl	0x100021fc0 <__text+0x20fc0>    ; -> runtime.mapIterStart
100529cb0: 1400034f    	b	0x10052a9ec <__text+0x5299ec>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
100529cb4: aa1f03e4    	mov	x4, xzr
100529cb8: 1400002c    	b	0x100529d68 <__text+0x528d68>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
100529cbc: 3901d7ff    	strb	wzr, [sp, #0x75]
100529cc0: a91297e4    	stp	x4, x5, [sp, #0x128]
100529cc4: 3901dfff    	strb	wzr, [sp, #0x77]
100529cc8: f942c3fa    	ldr	x26, [sp, #0x580]
100529ccc: f9400340    	ldr	x0, [x26]
100529cd0: d63f0000    	blr	x0
100529cd4: a9528be1    	ldp	x1, x2, [sp, #0x128]
100529cd8: 3941d7e0    	ldrb	w0, [sp, #0x75]
100529cdc: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100529ce0: 911643ff    	add	sp, sp, #0x590
100529ce4: d65f03c0    	ret
100529ce8: 3901d7ff    	strb	wzr, [sp, #0x75]
100529cec: f940e3e1    	ldr	x1, [sp, #0x1c0]
100529cf0: a91287e0    	stp	x0, x1, [sp, #0x128]
100529cf4: 3901dfff    	strb	wzr, [sp, #0x77]
100529cf8: f942c3fa    	ldr	x26, [sp, #0x580]
100529cfc: f9400340    	ldr	x0, [x26]
100529d00: d63f0000    	blr	x0
100529d04: a9528be1    	ldp	x1, x2, [sp, #0x128]
100529d08: 3941d7e0    	ldrb	w0, [sp, #0x75]
100529d0c: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100529d10: 911643ff    	add	sp, sp, #0x590
100529d14: d65f03c0    	ret
100529d18: 3901d7ff    	strb	wzr, [sp, #0x75]
100529d1c: f940e3e1    	ldr	x1, [sp, #0x1c0]
100529d20: a91287e0    	stp	x0, x1, [sp, #0x128]
100529d24: 3901dfff    	strb	wzr, [sp, #0x77]
100529d28: f942c3fa    	ldr	x26, [sp, #0x580]
100529d2c: f9400340    	ldr	x0, [x26]
100529d30: d63f0000    	blr	x0
100529d34: a9528be1    	ldp	x1, x2, [sp, #0x128]
100529d38: 3941d7e0    	ldrb	w0, [sp, #0x75]
100529d3c: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100529d40: 911643ff    	add	sp, sp, #0x590
100529d44: d65f03c0    	ret
100529d48: 3901d7ff    	strb	wzr, [sp, #0x75]
100529d4c: a9128fe2    	stp	x2, x3, [sp, #0x128]
100529d50: 3941d7e0    	ldrb	w0, [sp, #0x75]
100529d54: aa0203e1    	mov	x1, x2
100529d58: aa0303e2    	mov	x2, x3
100529d5c: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100529d60: 911643ff    	add	sp, sp, #0x590
100529d64: d65f03c0    	ret
100529d68: b50002a4    	cbnz	x4, 0x100529dbc <__text+0x528dbc>
100529d6c: 910d83e0    	add	x0, sp, #0x360
100529d70: a9007c1f    	stp	xzr, xzr, [x0]
100529d74: a9017c1f    	stp	xzr, xzr, [x0, #0x10]
100529d78: a9027c1f    	stp	xzr, xzr, [x0, #0x20]
100529d7c: 910863e0    	add	x0, sp, #0x218
100529d80: d28000a1    	mov	x1, #0x5                ; =5
100529d84: a8817c1f    	stp	xzr, xzr, [x0], #0x10
100529d88: a8817c1f    	stp	xzr, xzr, [x0], #0x10
100529d8c: a8817c1f    	stp	xzr, xzr, [x0], #0x10
100529d90: a8817c1f    	stp	xzr, xzr, [x0], #0x10
100529d94: d1000421    	sub	x1, x1, #0x1
100529d98: b5ffff61    	cbnz	x1, 0x100529d84 <__text+0x528d84>
100529d9c: f900001f    	str	xzr, [x0]
100529da0: b201c3e0    	mov	x0, #-0x7f7f7f7f7f7f7f80 ; =-9187201950435737472
100529da4: f9010fe0    	str	x0, [sp, #0x218]
100529da8: 910863e0    	add	x0, sp, #0x218
100529dac: f901bbe0    	str	x0, [sp, #0x370]
100529db0: 97ed5ef8    	bl	0x100081990 <__text+0x80990>    ; -> runtime.rand
100529db4: f901b7e0    	str	x0, [sp, #0x368]
100529db8: 910d83e4    	add	x4, sp, #0x360
100529dbc: f900cbe4    	str	x4, [sp, #0x190]
100529dc0: aa0403e0    	mov	x0, x4
100529dc4: 94000bb7    	bl	0x10052cca0 <__text+0x52bca0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.removeHopByHop
100529dc8: d503201f    	nop
100529dcc: d503201f    	nop
100529dd0: 90000320    	adrp	x0, 0x10058d000 <_xpc_date_create_from_current+0x10058d000>
100529dd4: 910b8400    	add	x0, x0, #0x2e1
100529dd8: b27e07e1    	orr	x1, xzr, #0xc
100529ddc: 97f965a1    	bl	0x100383460 <__text+0x382460>    ; -> net/textproto.CanonicalMIMEHeaderKey
100529de0: f9010be0    	str	x0, [sp, #0x210]
100529de4: f90093e1    	str	x1, [sp, #0x120]
100529de8: b27c03e0    	orr	x0, xzr, #0x10
100529dec: b0003161    	adrp	x1, 0x100b56000 <_xpc_date_create_from_current+0x100b56000>
100529df0: 9126c021    	add	x1, x1, #0x9b0
100529df4: b24003e2    	orr	x2, xzr, #0x1
100529df8: 97ebd372    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
100529dfc: f90107e0    	str	x0, [sp, #0x208]
100529e00: f0000321    	adrp	x1, 0x100590000 <_xpc_date_create_from_current+0x100590000>
100529e04: 91202021    	add	x1, x1, #0x808
100529e08: d2800222    	mov	x2, #0x11               ; =17
100529e0c: a9000801    	stp	x1, x2, [x0]
100529e10: b0003900    	adrp	x0, 0x100c4a000 <_xpc_date_create_from_current+0x100c4a000>
100529e14: 91292000    	add	x0, x0, #0xa48
100529e18: f940cbe1    	ldr	x1, [sp, #0x190]
100529e1c: f9410be2    	ldr	x2, [sp, #0x210]
100529e20: f94093e3    	ldr	x3, [sp, #0x120]
100529e24: 97eb8943    	bl	0x10000c330 <__text+0xb330>    ; -> runtime.mapassign_faststr
100529e28: b24003e1    	orr	x1, xzr, #0x1
100529e2c: a9008401    	stp	x1, x1, [x0, #0x8]
100529e30: d000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100529e34: b94c2361    	ldr	w1, [x27, #0xc20]
100529e38: 35000061    	cbnz	w1, 0x100529e44 <__text+0x528e44>
100529e3c: f94107e3    	ldr	x3, [sp, #0x208]
100529e40: 14000005    	b	0x100529e54 <__text+0x528e54>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
100529e44: f9400002    	ldr	x2, [x0]
100529e48: 97ed77ca    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
100529e4c: f94107e3    	ldr	x3, [sp, #0x208]
100529e50: a9000b23    	stp	x3, x2, [x25]
100529e54: f9000003    	str	x3, [x0]
100529e58: d503201f    	nop
100529e5c: d503201f    	nop
100529e60: 90000320    	adrp	x0, 0x10058d000 <_xpc_date_create_from_current+0x10058d000>
100529e64: 9133a400    	add	x0, x0, #0xce9
100529e68: d28001a1    	mov	x1, #0xd                ; =13
100529e6c: 97f9657d    	bl	0x100383460 <__text+0x382460>    ; -> net/textproto.CanonicalMIMEHeaderKey
100529e70: f9010be0    	str	x0, [sp, #0x210]
100529e74: f90093e1    	str	x1, [sp, #0x120]
100529e78: b27c03e0    	orr	x0, xzr, #0x10
100529e7c: b0003161    	adrp	x1, 0x100b56000 <_xpc_date_create_from_current+0x100b56000>
100529e80: 9126c021    	add	x1, x1, #0x9b0
100529e84: b24003e2    	orr	x2, xzr, #0x1
100529e88: 97ebd34e    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
100529e8c: f90107e0    	str	x0, [sp, #0x208]
100529e90: b0000302    	adrp	x2, 0x10058a000 <_xpc_date_create_from_current+0x10058a000>
100529e94: 9112b442    	add	x2, x2, #0x4ad
100529e98: b27d03e3    	orr	x3, xzr, #0x8
100529e9c: a9000c02    	stp	x2, x3, [x0]
100529ea0: b0003900    	adrp	x0, 0x100c4a000 <_xpc_date_create_from_current+0x100c4a000>
100529ea4: 91292000    	add	x0, x0, #0xa48
100529ea8: f940cbe1    	ldr	x1, [sp, #0x190]
100529eac: f9410be2    	ldr	x2, [sp, #0x210]
100529eb0: f94093e3    	ldr	x3, [sp, #0x120]
100529eb4: 97eb891f    	bl	0x10000c330 <__text+0xb330>    ; -> runtime.mapassign_faststr
100529eb8: b24003e2    	orr	x2, xzr, #0x1
100529ebc: a9008802    	stp	x2, x2, [x0, #0x8]
100529ec0: d000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100529ec4: b94c2362    	ldr	w2, [x27, #0xc20]
100529ec8: 35000062    	cbnz	w2, 0x100529ed4 <__text+0x528ed4>
100529ecc: f94107e3    	ldr	x3, [sp, #0x208]
100529ed0: 14000005    	b	0x100529ee4 <__text+0x528ee4>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
100529ed4: f9400002    	ldr	x2, [x0]
100529ed8: 97ed77a6    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
100529edc: f94107e3    	ldr	x3, [sp, #0x208]
100529ee0: a9000b23    	stp	x3, x2, [x25]
100529ee4: f9000003    	str	x3, [x0]
100529ee8: d503201f    	nop
100529eec: d503201f    	nop
100529ef0: f0000320    	adrp	x0, 0x100590000 <_xpc_date_create_from_current+0x100590000>
100529ef4: 91206400    	add	x0, x0, #0x819
100529ef8: d2800221    	mov	x1, #0x11               ; =17
100529efc: 97f96559    	bl	0x100383460 <__text+0x382460>    ; -> net/textproto.CanonicalMIMEHeaderKey
100529f00: f9010be0    	str	x0, [sp, #0x210]
100529f04: f90093e1    	str	x1, [sp, #0x120]
100529f08: b27c03e0    	orr	x0, xzr, #0x10
100529f0c: b0003161    	adrp	x1, 0x100b56000 <_xpc_date_create_from_current+0x100b56000>
100529f10: 9126c021    	add	x1, x1, #0x9b0
100529f14: b24003e2    	orr	x2, xzr, #0x1
100529f18: 97ebd32a    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
100529f1c: f90107e0    	str	x0, [sp, #0x208]
100529f20: b00002e2    	adrp	x2, 0x100586000 <__text+0x585000>
100529f24: 91241842    	add	x2, x2, #0x906
100529f28: b27f03e3    	orr	x3, xzr, #0x2
100529f2c: a9000c02    	stp	x2, x3, [x0]
100529f30: b0003900    	adrp	x0, 0x100c4a000 <_xpc_date_create_from_current+0x100c4a000>
100529f34: 91292000    	add	x0, x0, #0xa48
100529f38: f940cbe1    	ldr	x1, [sp, #0x190]
100529f3c: f9410be2    	ldr	x2, [sp, #0x210]
100529f40: f94093e3    	ldr	x3, [sp, #0x120]
100529f44: 97eb88fb    	bl	0x10000c330 <__text+0xb330>    ; -> runtime.mapassign_faststr
100529f48: b24003e2    	orr	x2, xzr, #0x1
100529f4c: a9008802    	stp	x2, x2, [x0, #0x8]
100529f50: d000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100529f54: b94c2362    	ldr	w2, [x27, #0xc20]
100529f58: 35000062    	cbnz	w2, 0x100529f64 <__text+0x528f64>
100529f5c: f94107e3    	ldr	x3, [sp, #0x208]
100529f60: 14000005    	b	0x100529f74 <__text+0x528f74>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
100529f64: f9400002    	ldr	x2, [x0]
100529f68: 97ed7782    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
100529f6c: f94107e3    	ldr	x3, [sp, #0x208]
100529f70: a9000b23    	stp	x3, x2, [x25]
100529f74: f9000003    	str	x3, [x0]
100529f78: d503201f    	nop
100529f7c: d503201f    	nop
100529f80: d0000380    	adrp	x0, 0x10059b000 <_xpc_date_create_from_current+0x10059b000>
100529f84: 9103f400    	add	x0, x0, #0xfd
100529f88: b27f0fe1    	orr	x1, xzr, #0x1e
100529f8c: 97f96535    	bl	0x100383460 <__text+0x382460>    ; -> net/textproto.CanonicalMIMEHeaderKey
100529f90: f9010be0    	str	x0, [sp, #0x210]
100529f94: f90093e1    	str	x1, [sp, #0x120]
100529f98: b27c03e0    	orr	x0, xzr, #0x10
100529f9c: b0003161    	adrp	x1, 0x100b56000 <_xpc_date_create_from_current+0x100b56000>
100529fa0: 9126c021    	add	x1, x1, #0x9b0
100529fa4: b24003e2    	orr	x2, xzr, #0x1
100529fa8: 97ebd306    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
100529fac: f90107e0    	str	x0, [sp, #0x208]
100529fb0: 900004e2    	adrp	x2, 0x1005c5000 <_xpc_date_create_from_current+0x1005c5000>
100529fb4: 912b4042    	add	x2, x2, #0xad0
100529fb8: b24003e3    	orr	x3, xzr, #0x1
100529fbc: a9000c02    	stp	x2, x3, [x0]
100529fc0: b0003900    	adrp	x0, 0x100c4a000 <_xpc_date_create_from_current+0x100c4a000>
100529fc4: 91292000    	add	x0, x0, #0xa48
100529fc8: f940cbe1    	ldr	x1, [sp, #0x190]
100529fcc: f9410be2    	ldr	x2, [sp, #0x210]
100529fd0: f94093e3    	ldr	x3, [sp, #0x120]
100529fd4: 97eb88d7    	bl	0x10000c330 <__text+0xb330>    ; -> runtime.mapassign_faststr
100529fd8: b24003e2    	orr	x2, xzr, #0x1
100529fdc: a9008802    	stp	x2, x2, [x0, #0x8]
100529fe0: d000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100529fe4: b94c2362    	ldr	w2, [x27, #0xc20]
100529fe8: 35000062    	cbnz	w2, 0x100529ff4 <__text+0x528ff4>
100529fec: f94107e3    	ldr	x3, [sp, #0x208]
100529ff0: 14000005    	b	0x10052a004 <__text+0x529004>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
100529ff4: f9400002    	ldr	x2, [x0]
100529ff8: 97ed775e    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
100529ffc: f94107e3    	ldr	x3, [sp, #0x208]
10052a000: a9000b23    	stp	x3, x2, [x25]
10052a004: f9000003    	str	x3, [x0]
10052a008: d503201f    	nop
10052a00c: d503201f    	nop
10052a010: f0000360    	adrp	x0, 0x100599000 <_xpc_date_create_from_current+0x100599000>
10052a014: 910ad000    	add	x0, x0, #0x2b4
10052a018: b27e0be1    	orr	x1, xzr, #0x1c
10052a01c: 97f96511    	bl	0x100383460 <__text+0x382460>    ; -> net/textproto.CanonicalMIMEHeaderKey
10052a020: f9010be0    	str	x0, [sp, #0x210]
10052a024: f90093e1    	str	x1, [sp, #0x120]
10052a028: b27c03e0    	orr	x0, xzr, #0x10
10052a02c: 90003161    	adrp	x1, 0x100b56000 <_xpc_date_create_from_current+0x100b56000>
10052a030: 9126c021    	add	x1, x1, #0x9b0
10052a034: b24003e2    	orr	x2, xzr, #0x1
10052a038: 97ebd2e2    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
10052a03c: f90107e0    	str	x0, [sp, #0x208]
10052a040: f0000302    	adrp	x2, 0x10058d000 <_xpc_date_create_from_current+0x10058d000>
10052a044: 910bb442    	add	x2, x2, #0x2ed
10052a048: b27e07e3    	orr	x3, xzr, #0xc
10052a04c: a9000c02    	stp	x2, x3, [x0]
10052a050: 90003900    	adrp	x0, 0x100c4a000 <_xpc_date_create_from_current+0x100c4a000>
10052a054: 91292000    	add	x0, x0, #0xa48
10052a058: f940cbe1    	ldr	x1, [sp, #0x190]
10052a05c: f9410be2    	ldr	x2, [sp, #0x210]
10052a060: f94093e3    	ldr	x3, [sp, #0x120]
10052a064: 97eb88b3    	bl	0x10000c330 <__text+0xb330>    ; -> runtime.mapassign_faststr
10052a068: b24003e2    	orr	x2, xzr, #0x1
10052a06c: a9008802    	stp	x2, x2, [x0, #0x8]
10052a070: b000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052a074: b94c2362    	ldr	w2, [x27, #0xc20]
10052a078: 35000062    	cbnz	w2, 0x10052a084 <__text+0x529084>
10052a07c: f94107e2    	ldr	x2, [sp, #0x208]
10052a080: 14000005    	b	0x10052a094 <__text+0x529094>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
10052a084: f9400001    	ldr	x1, [x0]
10052a088: 97ed773a    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
10052a08c: f94107e2    	ldr	x2, [sp, #0x208]
10052a090: a9000722    	stp	x2, x1, [x25]
10052a094: f9000002    	str	x2, [x0]
10052a098: f940cbe0    	ldr	x0, [sp, #0x190]
10052a09c: 94000a0d    	bl	0x10052c8d0 <__text+0x52b8d0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.headersToProto
10052a0a0: f900ffe0    	str	x0, [sp, #0x1f8]
10052a0a4: b27d03e0    	orr	x0, xzr, #0x8
10052a0a8: f0003601    	adrp	x1, 0x100bed000 <_xpc_date_create_from_current+0x100bed000>
10052a0ac: 913c0021    	add	x1, x1, #0xf00
10052a0b0: b24003e2    	orr	x2, xzr, #0x1
10052a0b4: 97ebd22f    	bl	0x10001e970 <__text+0x1d970>    ; -> runtime.mallocgcSmallScanNoHeaderSC1
10052a0b8: f900fbe0    	str	x0, [sp, #0x1f0]
10052a0bc: f0003980    	adrp	x0, 0x100c5d000 <_xpc_date_create_from_current+0x100c5d000>
10052a0c0: 912a0000    	add	x0, x0, #0xa80
10052a0c4: 97ebd07f    	bl	0x10001e2c0 <__text+0x1d2c0>    ; -> runtime.newobject
10052a0c8: d2801901    	mov	x1, #0xc8               ; =200
10052a0cc: b9000801    	str	w1, [x0, #0x8]
10052a0d0: d00002e1    	adrp	x1, 0x100588000 <_xpc_date_create_from_current+0x100588000>
10052a0d4: 91049021    	add	x1, x1, #0x124
10052a0d8: b27f07e2    	orr	x2, xzr, #0x6
10052a0dc: a9010801    	stp	x1, x2, [x0, #0x10]
10052a0e0: 90000301    	adrp	x1, 0x10058a000 <_xpc_date_create_from_current+0x10058a000>
10052a0e4: 9112d421    	add	x1, x1, #0x4b5
10052a0e8: b27d03e2    	orr	x2, xzr, #0x8
10052a0ec: a9020801    	stp	x1, x2, [x0, #0x20]
10052a0f0: b20003e1    	mov	x1, #0x100000001        ; =4294967297
10052a0f4: f9001801    	str	x1, [x0, #0x30]
10052a0f8: b000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052a0fc: b94c2361    	ldr	w1, [x27, #0xc20]
10052a100: 35000081    	cbnz	w1, 0x10052a110 <__text+0x529110>
10052a104: f940fbe3    	ldr	x3, [sp, #0x1f0]
10052a108: f940ffe5    	ldr	x5, [sp, #0x1f8]
10052a10c: 14000007    	b	0x10052a128 <__text+0x529128>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
10052a110: f940fbe3    	ldr	x3, [sp, #0x1f0]
10052a114: f9400064    	ldr	x4, [x3]
10052a118: 97ed771a    	bl	0x100087d80 <__text+0x86d80>    ; -> runtime.gcWriteBarrier3
10052a11c: f940ffe5    	ldr	x5, [sp, #0x1f8]
10052a120: a9000325    	stp	x5, x0, [x25]
10052a124: f9000b24    	str	x4, [x25, #0x10]
10052a128: 92800004    	mov	x4, #-0x1               ; =-1
10052a12c: a9039005    	stp	x5, x4, [x0, #0x38]
10052a130: f9000060    	str	x0, [x3]
10052a134: b27d0be0    	orr	x0, xzr, #0x38
10052a138: d0003841    	adrp	x1, 0x100c34000 <_xpc_date_create_from_current+0x100c34000>
10052a13c: 91264021    	add	x1, x1, #0x990
10052a140: b24003e2    	orr	x2, xzr, #0x1
10052a144: 97ebd637    	bl	0x10001fa20 <__text+0x1ea20>    ; -> runtime.mallocgcSmallScanNoHeaderSC6
10052a148: 90003a63    	adrp	x3, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
10052a14c: 91278063    	add	x3, x3, #0x9e0
10052a150: f9000403    	str	x3, [x0, #0x8]
10052a154: b000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052a158: b94c2363    	ldr	w3, [x27, #0xc20]
10052a15c: 35000063    	cbnz	w3, 0x10052a168 <__text+0x529168>
10052a160: f940fbe2    	ldr	x2, [sp, #0x1f0]
10052a164: 14000004    	b	0x10052a174 <__text+0x529174>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
10052a168: 97ed76fe    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
10052a16c: f940fbe2    	ldr	x2, [sp, #0x1f0]
10052a170: f9000322    	str	x2, [x25]
10052a174: f9000802    	str	x2, [x0, #0x10]
10052a178: f94327e2    	ldr	x2, [sp, #0x648]
10052a17c: f9401842    	ldr	x2, [x2, #0x30]
10052a180: aa0003e1    	mov	x1, x0
10052a184: f9432be0    	ldr	x0, [sp, #0x650]
10052a188: d63f0040    	blr	x2
10052a18c: b5001c20    	cbnz	x0, 0x10052a510 <__text+0x529510>
10052a190: 97eec110    	bl	0x1000da5d0 <__text+0xd95d0>    ; -> time.Now
10052a194: f9008fe0    	str	x0, [sp, #0x118]
10052a198: f9008be1    	str	x1, [sp, #0x110]
10052a19c: f900f7e2    	str	x2, [sp, #0x1e8]
10052a1a0: f9004fff    	str	xzr, [sp, #0x98]
10052a1a4: f94327e0    	ldr	x0, [sp, #0x648]
10052a1a8: f9432be1    	ldr	x1, [sp, #0x650]
10052a1ac: f940d7e2    	ldr	x2, [sp, #0x1a8]
10052a1b0: f9406fe3    	ldr	x3, [sp, #0xd8]
10052a1b4: f94073e4    	ldr	x4, [sp, #0xe0]
10052a1b8: 910263e5    	add	x5, sp, #0x98
10052a1bc: 94000705    	bl	0x10052bdd0 <__text+0x52add0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.sendSSEEvent
10052a1c0: b5001900    	cbnz	x0, 0x10052a4e0 <__text+0x5294e0>
10052a1c4: f940cfe0    	ldr	x0, [sp, #0x198]
10052a1c8: f94067e1    	ldr	x1, [sp, #0xc8]
10052a1cc: 97ef7275    	bl	0x100106ba0 <__text+0x105ba0>    ; -> strings.TrimSpace
10052a1d0: f1003c3f    	cmp	x1, #0xf
10052a1d4: 5400052c    	b.gt	0x10052a278 <__text+0x529278>
10052a1d8: f100343f    	cmp	x1, #0xd
10052a1dc: 54000221    	b.ne	0x10052a220 <__text+0x529220>
10052a1e0: f9400003    	ldr	x3, [x0]
10052a1e4: d28cae44    	mov	x4, #0x6572             ; =25970
10052a1e8: f2ae0e64    	movk	x4, #0x7073, lsl #16
10052a1ec: f2cdcde4    	movk	x4, #0x6e6f, lsl #32
10052a1f0: f2ecae64    	movk	x4, #0x6573, lsl #48
10052a1f4: eb04007f    	cmp	x3, x4
10052a1f8: 540016e1    	b.ne	0x10052a4d4 <__text+0x5294d4>
10052a1fc: b9400803    	ldr	w3, [x0, #0x8]
10052a200: d28c85c4    	mov	x4, #0x642e             ; =25646
10052a204: f2adcde4    	movk	x4, #0x6e6f, lsl #16
10052a208: 6b04007f    	cmp	w3, w4
10052a20c: 54001641    	b.ne	0x10052a4d4 <__text+0x5294d4>
10052a210: 39403003    	ldrb	w3, [x0, #0xc]
10052a214: 7101947f    	cmp	w3, #0x65
10052a218: 54000ce0    	b.eq	0x10052a3b4 <__text+0x5293b4>
10052a21c: 140000ae    	b	0x10052a4d4 <__text+0x5294d4>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
10052a220: f1003c3f    	cmp	x1, #0xf
10052a224: 54001581    	b.ne	0x10052a4d4 <__text+0x5294d4>
10052a228: f9400003    	ldr	x3, [x0]
10052a22c: d28cae44    	mov	x4, #0x6572             ; =25970
10052a230: f2ae0e64    	movk	x4, #0x7073, lsl #16
10052a234: f2cdcde4    	movk	x4, #0x6e6f, lsl #32
10052a238: f2ecae64    	movk	x4, #0x6573, lsl #48
10052a23c: eb04007f    	cmp	x3, x4
10052a240: 540014a1    	b.ne	0x10052a4d4 <__text+0x5294d4>
10052a244: b9400803    	ldr	w3, [x0, #0x8]
10052a248: d28cc5c4    	mov	x4, #0x662e             ; =26158
10052a24c: f2ad2c24    	movk	x4, #0x6961, lsl #16
10052a250: 6b04007f    	cmp	w3, w4
10052a254: 54001401    	b.ne	0x10052a4d4 <__text+0x5294d4>
10052a258: 79401803    	ldrh	w3, [x0, #0xc]
10052a25c: d28cad84    	mov	x4, #0x656c             ; =25964
10052a260: 6b04007f    	cmp	w3, w4
10052a264: 54001381    	b.ne	0x10052a4d4 <__text+0x5294d4>
10052a268: 39403803    	ldrb	w3, [x0, #0xe]
10052a26c: 7101907f    	cmp	w3, #0x64
10052a270: 54000a20    	b.eq	0x10052a3b4 <__text+0x5293b4>
10052a274: 14000098    	b	0x10052a4d4 <__text+0x5294d4>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
10052a278: f100443f    	cmp	x1, #0x11
10052a27c: 540002c1    	b.ne	0x10052a2d4 <__text+0x5292d4>
10052a280: 39804003    	ldrsb	x3, [x0, #0x10]
10052a284: d3401c63    	ubfx	x3, x3, #0, #8
10052a288: a9401404    	ldp	x4, x5, [x0]
10052a28c: d28c65c6    	mov	x6, #0x632e             ; =25390
10052a290: f2adcc26    	movk	x6, #0x6e61, lsl #16
10052a294: f2ccac66    	movk	x6, #0x6563, lsl #32
10052a298: f2ecad86    	movk	x6, #0x656c, lsl #48
10052a29c: eb0600bf    	cmp	x5, x6
10052a2a0: 9a9f17e5    	cset	x5, eq
10052a2a4: d28cae46    	mov	x6, #0x6572             ; =25970
10052a2a8: f2ae0e66    	movk	x6, #0x7073, lsl #16
10052a2ac: f2cdcde6    	movk	x6, #0x6e6f, lsl #32
10052a2b0: f2ecae66    	movk	x6, #0x6573, lsl #48
10052a2b4: eb06009f    	cmp	x4, x6
10052a2b8: 9a9f17e4    	cset	x4, eq
10052a2bc: 8a0400a4    	and	x4, x5, x4
10052a2c0: 7101907f    	cmp	w3, #0x64
10052a2c4: 9a9f17e3    	cset	x3, eq
10052a2c8: 8a040063    	and	x3, x3, x4
10052a2cc: 37000743    	tbnz	w3, #0x0, 0x10052a3b4 <__text+0x5293b4>
10052a2d0: 14000081    	b	0x10052a4d4 <__text+0x5294d4>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
10052a2d4: f100483f    	cmp	x1, #0x12
10052a2d8: 54000401    	b.ne	0x10052a358 <__text+0x529358>
10052a2dc: 79802003    	ldrsh	x3, [x0, #0x10]
10052a2e0: d3403c63    	ubfx	x3, x3, #0, #16
10052a2e4: a9401404    	ldp	x4, x5, [x0]
10052a2e8: d28c8ca6    	mov	x6, #0x6465             ; =25701
10052a2ec: 6b06007f    	cmp	w3, w6
10052a2f0: 9a9f17e3    	cset	x3, eq
10052a2f4: d28cae46    	mov	x6, #0x6572             ; =25970
10052a2f8: f2ae0e66    	movk	x6, #0x7073, lsl #16
10052a2fc: f2cdcde6    	movk	x6, #0x6e6f, lsl #32
10052a300: f2ecae66    	movk	x6, #0x6573, lsl #48
10052a304: eb06009f    	cmp	x4, x6
10052a308: 9a9f17e4    	cset	x4, eq
10052a30c: d28c65c6    	mov	x6, #0x632e             ; =25390
10052a310: f2adcc26    	movk	x6, #0x6e61, lsl #16
10052a314: f2ccac66    	movk	x6, #0x6563, lsl #32
10052a318: f2ed8d86    	movk	x6, #0x6c6c, lsl #48
10052a31c: eb0600bf    	cmp	x5, x6
10052a320: 9a9f17e6    	cset	x6, eq
10052a324: 8a0400c6    	and	x6, x6, x4
10052a328: 8a0300c6    	and	x6, x6, x3
10052a32c: 37000446    	tbnz	w6, #0x0, 0x10052a3b4 <__text+0x5293b4>
10052a330: d28c65c6    	mov	x6, #0x632e             ; =25390
10052a334: f2adade6    	movk	x6, #0x6d6f, lsl #16
10052a338: f2cd8e06    	movk	x6, #0x6c70, lsl #32
10052a33c: f2ee8ca6    	movk	x6, #0x7465, lsl #48
10052a340: eb0600bf    	cmp	x5, x6
10052a344: 9a9f17e5    	cset	x5, eq
10052a348: 8a0400a4    	and	x4, x5, x4
10052a34c: 8a030083    	and	x3, x4, x3
10052a350: 37000323    	tbnz	w3, #0x0, 0x10052a3b4 <__text+0x5293b4>
10052a354: 14000060    	b	0x10052a4d4 <__text+0x5294d4>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
10052a358: f1004c3f    	cmp	x1, #0x13
10052a35c: 54000bc1    	b.ne	0x10052a4d4 <__text+0x5294d4>
10052a360: b880f003    	ldursw	x3, [x0, #0xf]
10052a364: a9401404    	ldp	x4, x5, [x0]
10052a368: d28cae46    	mov	x6, #0x6572             ; =25970
10052a36c: f2ae0e66    	movk	x6, #0x7073, lsl #16
10052a370: f2cdcde6    	movk	x6, #0x6e6f, lsl #32
10052a374: f2ecae66    	movk	x6, #0x6573, lsl #48
10052a378: eb06009f    	cmp	x4, x6
10052a37c: 9a9f17e4    	cset	x4, eq
10052a380: d28d25c6    	mov	x6, #0x692e             ; =26926
10052a384: f2ac6dc6    	movk	x6, #0x636e, lsl #16
10052a388: f2cdade6    	movk	x6, #0x6d6f, lsl #32
10052a38c: f2ed8e06    	movk	x6, #0x6c70, lsl #48
10052a390: eb0600bf    	cmp	x5, x6
10052a394: 9a9f17e5    	cset	x5, eq
10052a398: 8a0400a4    	and	x4, x5, x4
10052a39c: d28cad85    	mov	x5, #0x656c             ; =25964
10052a3a0: f2acae85    	movk	x5, #0x6574, lsl #16
10052a3a4: 6b05007f    	cmp	w3, w5
10052a3a8: 9a9f17e3    	cset	x3, eq
10052a3ac: 8a040063    	and	x3, x3, x4
10052a3b0: 36000923    	tbz	w3, #0x0, 0x10052a4d4 <__text+0x5294d4>
10052a3b4: b24003e3    	orr	x3, xzr, #0x1
10052a3b8: 3901dbe3    	strb	w3, [sp, #0x76]
10052a3bc: f94067e3    	ldr	x3, [sp, #0xc8]
10052a3c0: f100487f    	cmp	x3, #0x12
10052a3c4: 54000301    	b.ne	0x10052a424 <__text+0x529424>
10052a3c8: f940cfe4    	ldr	x4, [sp, #0x198]
10052a3cc: a9401885    	ldp	x5, x6, [x4]
10052a3d0: 79802087    	ldrsh	x7, [x4, #0x10]
10052a3d4: d3403ce7    	ubfx	x7, x7, #0, #16
10052a3d8: d28c8ca8    	mov	x8, #0x6465             ; =25701
10052a3dc: 6b0800ff    	cmp	w7, w8
10052a3e0: 9a9f17e7    	cset	x7, eq
10052a3e4: d28c65c8    	mov	x8, #0x632e             ; =25390
10052a3e8: f2adade8    	movk	x8, #0x6d6f, lsl #16
10052a3ec: f2cd8e08    	movk	x8, #0x6c70, lsl #32
10052a3f0: f2ee8ca8    	movk	x8, #0x7465, lsl #48
10052a3f4: eb0800df    	cmp	x6, x8
10052a3f8: 9a9f17e6    	cset	x6, eq
10052a3fc: d28cae48    	mov	x8, #0x6572             ; =25970
10052a400: f2ae0e68    	movk	x8, #0x7073, lsl #16
10052a404: f2cdcde8    	movk	x8, #0x6e6f, lsl #32
10052a408: f2ecae68    	movk	x8, #0x6573, lsl #48
10052a40c: eb0800bf    	cmp	x5, x8
10052a410: 9a9f17e5    	cset	x5, eq
10052a414: 8a0600a5    	and	x5, x5, x6
10052a418: 8a0700a5    	and	x5, x5, x7
10052a41c: 37000285    	tbnz	w5, #0x0, 0x10052a46c <__text+0x52946c>
10052a420: 14000002    	b	0x10052a428 <__text+0x529428>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
10052a424: f940cfe4    	ldr	x4, [sp, #0x198]
10052a428: f100347f    	cmp	x3, #0xd
10052a42c: 540002a1    	b.ne	0x10052a480 <__text+0x529480>
10052a430: f9400083    	ldr	x3, [x4]
10052a434: d28cae45    	mov	x5, #0x6572             ; =25970
10052a438: f2ae0e65    	movk	x5, #0x7073, lsl #16
10052a43c: f2cdcde5    	movk	x5, #0x6e6f, lsl #32
10052a440: f2ecae65    	movk	x5, #0x6573, lsl #48
10052a444: eb05007f    	cmp	x3, x5
10052a448: 540001c1    	b.ne	0x10052a480 <__text+0x529480>
10052a44c: b9400883    	ldr	w3, [x4, #0x8]
10052a450: d28c85c5    	mov	x5, #0x642e             ; =25646
10052a454: f2adcde5    	movk	x5, #0x6e6f, lsl #16
10052a458: 6b05007f    	cmp	w3, w5
10052a45c: 54000121    	b.ne	0x10052a480 <__text+0x529480>
10052a460: 39403083    	ldrb	w3, [x4, #0xc]
10052a464: 7101947f    	cmp	w3, #0x65
10052a468: 540000c1    	b.ne	0x10052a480 <__text+0x529480>
10052a46c: f940bfe0    	ldr	x0, [sp, #0x178]
10052a470: f940d3e1    	ldr	x1, [sp, #0x1a0]
10052a474: f9406be2    	ldr	x2, [sp, #0xd0]
10052a478: 97fff442    	bl	0x100527580 <__text+0x526580>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Lease).Release
10052a47c: 14000003    	b	0x10052a488 <__text+0x529488>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
10052a480: f940bfe0    	ldr	x0, [sp, #0x178]
10052a484: 97fff45f    	bl	0x100527600 <__text+0x526600>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Lease).MarkBroken
10052a488: f9404fe2    	ldr	x2, [sp, #0x98]
10052a48c: f94327e0    	ldr	x0, [sp, #0x648]
10052a490: f9432be1    	ldr	x1, [sp, #0x650]
10052a494: f9408fe3    	ldr	x3, [sp, #0x118]
10052a498: f9408be4    	ldr	x4, [sp, #0x110]
10052a49c: f940f7e5    	ldr	x5, [sp, #0x1e8]
10052a4a0: 940006c4    	bl	0x10052bfb0 <__text+0x52afb0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.sendEnd
10052a4a4: b24003e6    	orr	x6, xzr, #0x1
10052a4a8: 3901d7e6    	strb	w6, [sp, #0x75]
10052a4ac: a91287e0    	stp	x0, x1, [sp, #0x128]
10052a4b0: 3901dfff    	strb	wzr, [sp, #0x77]
10052a4b4: f942c3fa    	ldr	x26, [sp, #0x580]
10052a4b8: f9400346    	ldr	x6, [x26]
10052a4bc: d63f00c0    	blr	x6
10052a4c0: a9528be1    	ldp	x1, x2, [sp, #0x128]
10052a4c4: 3941d7e0    	ldrb	w0, [sp, #0x75]
10052a4c8: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
10052a4cc: 911643ff    	add	sp, sp, #0x590
10052a4d0: d65f03c0    	ret
10052a4d4: f9406be0    	ldr	x0, [sp, #0xd0]
10052a4d8: f940d3e1    	ldr	x1, [sp, #0x1a0]
10052a4dc: 1400001a    	b	0x10052a544 <__text+0x529544>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
10052a4e0: b24003e2    	orr	x2, xzr, #0x1
10052a4e4: 3901d7e2    	strb	w2, [sp, #0x75]
10052a4e8: a91287e0    	stp	x0, x1, [sp, #0x128]
10052a4ec: 3901dfff    	strb	wzr, [sp, #0x77]
10052a4f0: f942c3fa    	ldr	x26, [sp, #0x580]
10052a4f4: f9400340    	ldr	x0, [x26]
10052a4f8: d63f0000    	blr	x0
10052a4fc: a9528be1    	ldp	x1, x2, [sp, #0x128]
10052a500: 3941d7e0    	ldrb	w0, [sp, #0x75]
10052a504: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
10052a508: 911643ff    	add	sp, sp, #0x590
10052a50c: d65f03c0    	ret
10052a510: 3901d7ff    	strb	wzr, [sp, #0x75]
10052a514: a91287e0    	stp	x0, x1, [sp, #0x128]
10052a518: 3901dfff    	strb	wzr, [sp, #0x77]
10052a51c: f942c3fa    	ldr	x26, [sp, #0x580]
10052a520: f9400340    	ldr	x0, [x26]
10052a524: d63f0000    	blr	x0
10052a528: a9528be1    	ldp	x1, x2, [sp, #0x128]
10052a52c: 3941d7e0    	ldrb	w0, [sp, #0x75]
10052a530: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
10052a534: 911643ff    	add	sp, sp, #0x590
10052a538: d65f03c0    	ret
10052a53c: f9404be0    	ldr	x0, [sp, #0x90]
10052a540: f940abe1    	ldr	x1, [sp, #0x150]
10052a544: f9004be0    	str	x0, [sp, #0x90]
10052a548: f900abe1    	str	x1, [sp, #0x150]
10052a54c: f94327e1    	ldr	x1, [sp, #0x648]
10052a550: f9400c21    	ldr	x1, [x1, #0x18]
10052a554: f9432be0    	ldr	x0, [sp, #0x650]
10052a558: d63f0020    	blr	x1
10052a55c: f942dbe2    	ldr	x2, [sp, #0x5b0]
10052a560: f100005f    	cmp	x2, #0x0
10052a564: 5400008c    	b.gt	0x10052a574 <__text+0x529574>
10052a568: f0003aa2    	adrp	x2, 0x100c81000 <_xpc_date_create_from_current+0x100c81000>
10052a56c: 9102a042    	add	x2, x2, #0xa8
10052a570: 1400000a    	b	0x10052a598 <__text+0x529598>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
10052a574: f94327e1    	ldr	x1, [sp, #0x648]
10052a578: f9400c21    	ldr	x1, [x1, #0x18]
10052a57c: f9432be0    	ldr	x0, [sp, #0x650]
10052a580: d63f0020    	blr	x1
10052a584: f942dbe2    	ldr	x2, [sp, #0x5b0]
10052a588: d2994003    	mov	x3, #0xca00             ; =51712
10052a58c: f2a77343    	movk	x3, #0x3b9a, lsl #16
10052a590: 9b027c62    	mul	x2, x3, x2
10052a594: 97f3c85f    	bl	0x10021c710 <__text+0x21b710>    ; -> context.WithTimeout
10052a598: f900ebe2    	str	x2, [sp, #0x1d0]
10052a59c: aa0103e2    	mov	x2, x1
10052a5a0: aa0003e1    	mov	x1, x0
10052a5a4: f940bfe0    	ldr	x0, [sp, #0x178]
10052a5a8: 97fff3a6    	bl	0x100527440 <__text+0x526440>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Lease).Read
10052a5ac: f900dfe0    	str	x0, [sp, #0x1b8]
10052a5b0: f90053e3    	str	x3, [sp, #0xa0]
10052a5b4: f9007be1    	str	x1, [sp, #0xf0]
10052a5b8: f9007fe2    	str	x2, [sp, #0xf8]
10052a5bc: f900afe4    	str	x4, [sp, #0x158]
10052a5c0: f940ebfa    	ldr	x26, [sp, #0x1d0]
10052a5c4: f9400343    	ldr	x3, [x26]
10052a5c8: d63f0060    	blr	x3
10052a5cc: f94053e0    	ldr	x0, [sp, #0xa0]
10052a5d0: b5001ee0    	cbnz	x0, 0x10052a9ac <__text+0x5299ac>
10052a5d4: f940dfe0    	ldr	x0, [sp, #0x1b8]
10052a5d8: f9407be1    	ldr	x1, [sp, #0xf0]
10052a5dc: f9407fe2    	ldr	x2, [sp, #0xf8]
10052a5e0: 94000594    	bl	0x10052bc30 <__text+0x52ac30>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.parseEvent
10052a5e4: b5001cc4    	cbnz	x4, 0x10052a97c <__text+0x52997c>
10052a5e8: f90077e1    	str	x1, [sp, #0xe8]
10052a5ec: f900dbe0    	str	x0, [sp, #0x1b0]
10052a5f0: f9404be4    	ldr	x4, [sp, #0x90]
10052a5f4: b50000a4    	cbnz	x4, 0x10052a608 <__text+0x529608>
10052a5f8: b50000c3    	cbnz	x3, 0x10052a610 <__text+0x529610>
10052a5fc: aa0403e3    	mov	x3, x4
10052a600: f940abe2    	ldr	x2, [sp, #0x150]
10052a604: 14000003    	b	0x10052a610 <__text+0x529610>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
10052a608: aa0403e3    	mov	x3, x4
10052a60c: f940abe2    	ldr	x2, [sp, #0x150]
10052a610: f9004be3    	str	x3, [sp, #0x90]
10052a614: f900abe2    	str	x2, [sp, #0x150]
10052a618: f94327e0    	ldr	x0, [sp, #0x648]
10052a61c: f9432be1    	ldr	x1, [sp, #0x650]
10052a620: f940dfe2    	ldr	x2, [sp, #0x1b8]
10052a624: f9407be3    	ldr	x3, [sp, #0xf0]
10052a628: f9407fe4    	ldr	x4, [sp, #0xf8]
10052a62c: 910263e5    	add	x5, sp, #0x98
10052a630: 940005e8    	bl	0x10052bdd0 <__text+0x52add0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.sendSSEEvent
10052a634: b50018c0    	cbnz	x0, 0x10052a94c <__text+0x52994c>
10052a638: d503201f    	nop
10052a63c: f940dbe0    	ldr	x0, [sp, #0x1b0]
10052a640: f94077e1    	ldr	x1, [sp, #0xe8]
10052a644: 97ef7157    	bl	0x100106ba0 <__text+0x105ba0>    ; -> strings.TrimSpace
10052a648: f1003c3f    	cmp	x1, #0xf
10052a64c: 5400052c    	b.gt	0x10052a6f0 <__text+0x5296f0>
10052a650: f100343f    	cmp	x1, #0xd
10052a654: 54000221    	b.ne	0x10052a698 <__text+0x529698>
10052a658: f9400003    	ldr	x3, [x0]
10052a65c: d28cae44    	mov	x4, #0x6572             ; =25970
10052a660: f2ae0e64    	movk	x4, #0x7073, lsl #16
10052a664: f2cdcde4    	movk	x4, #0x6e6f, lsl #32
10052a668: f2ecae64    	movk	x4, #0x6573, lsl #48
10052a66c: eb04007f    	cmp	x3, x4
10052a670: 54fff661    	b.ne	0x10052a53c <__text+0x52953c>
10052a674: b9400803    	ldr	w3, [x0, #0x8]
10052a678: d28c85c4    	mov	x4, #0x642e             ; =25646
10052a67c: f2adcde4    	movk	x4, #0x6e6f, lsl #16
10052a680: 6b04007f    	cmp	w3, w4
10052a684: 54fff5c1    	b.ne	0x10052a53c <__text+0x52953c>
10052a688: 39403003    	ldrb	w3, [x0, #0xc]
10052a68c: 7101947f    	cmp	w3, #0x65
10052a690: 54fff561    	b.ne	0x10052a53c <__text+0x52953c>
10052a694: 14000066    	b	0x10052a82c <__text+0x52982c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
10052a698: f1003c3f    	cmp	x1, #0xf
10052a69c: 54fff501    	b.ne	0x10052a53c <__text+0x52953c>
10052a6a0: f9400003    	ldr	x3, [x0]
10052a6a4: d28cae44    	mov	x4, #0x6572             ; =25970
10052a6a8: f2ae0e64    	movk	x4, #0x7073, lsl #16
10052a6ac: f2cdcde4    	movk	x4, #0x6e6f, lsl #32
10052a6b0: f2ecae64    	movk	x4, #0x6573, lsl #48
10052a6b4: eb04007f    	cmp	x3, x4
10052a6b8: 54fff421    	b.ne	0x10052a53c <__text+0x52953c>
10052a6bc: b9400803    	ldr	w3, [x0, #0x8]
10052a6c0: d28cc5c4    	mov	x4, #0x662e             ; =26158
10052a6c4: f2ad2c24    	movk	x4, #0x6961, lsl #16
10052a6c8: 6b04007f    	cmp	w3, w4
10052a6cc: 54fff381    	b.ne	0x10052a53c <__text+0x52953c>
10052a6d0: 79401803    	ldrh	w3, [x0, #0xc]
10052a6d4: d28cad84    	mov	x4, #0x656c             ; =25964
10052a6d8: 6b04007f    	cmp	w3, w4
10052a6dc: 54fff301    	b.ne	0x10052a53c <__text+0x52953c>
10052a6e0: 39403803    	ldrb	w3, [x0, #0xe]
10052a6e4: 7101907f    	cmp	w3, #0x64
10052a6e8: 54fff2a1    	b.ne	0x10052a53c <__text+0x52953c>
10052a6ec: 14000050    	b	0x10052a82c <__text+0x52982c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
10052a6f0: f100443f    	cmp	x1, #0x11
10052a6f4: 540002c1    	b.ne	0x10052a74c <__text+0x52974c>
10052a6f8: 39804003    	ldrsb	x3, [x0, #0x10]
10052a6fc: d3401c63    	ubfx	x3, x3, #0, #8
10052a700: a9401404    	ldp	x4, x5, [x0]
10052a704: d28cae46    	mov	x6, #0x6572             ; =25970
10052a708: f2ae0e66    	movk	x6, #0x7073, lsl #16
10052a70c: f2cdcde6    	movk	x6, #0x6e6f, lsl #32
10052a710: f2ecae66    	movk	x6, #0x6573, lsl #48
10052a714: eb06009f    	cmp	x4, x6
10052a718: 9a9f17e4    	cset	x4, eq
10052a71c: d28c65c6    	mov	x6, #0x632e             ; =25390
10052a720: f2adcc26    	movk	x6, #0x6e61, lsl #16
10052a724: f2ccac66    	movk	x6, #0x6563, lsl #32
10052a728: f2ecad86    	movk	x6, #0x656c, lsl #48
10052a72c: eb0600bf    	cmp	x5, x6
10052a730: 9a9f17e5    	cset	x5, eq
10052a734: 8a0400a4    	and	x4, x5, x4
10052a738: 7101907f    	cmp	w3, #0x64
10052a73c: 9a9f17e3    	cset	x3, eq
10052a740: 8a040063    	and	x3, x3, x4
10052a744: 3607efc3    	tbz	w3, #0x0, 0x10052a53c <__text+0x52953c>
10052a748: 14000039    	b	0x10052a82c <__text+0x52982c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
10052a74c: f100483f    	cmp	x1, #0x12
10052a750: 54000401    	b.ne	0x10052a7d0 <__text+0x5297d0>
10052a754: 79802003    	ldrsh	x3, [x0, #0x10]
10052a758: d3403c63    	ubfx	x3, x3, #0, #16
10052a75c: a9401404    	ldp	x4, x5, [x0]
10052a760: d28cae46    	mov	x6, #0x6572             ; =25970
10052a764: f2ae0e66    	movk	x6, #0x7073, lsl #16
10052a768: f2cdcde6    	movk	x6, #0x6e6f, lsl #32
10052a76c: f2ecae66    	movk	x6, #0x6573, lsl #48
10052a770: eb06009f    	cmp	x4, x6
10052a774: 9a9f17e4    	cset	x4, eq
10052a778: d28c65c6    	mov	x6, #0x632e             ; =25390
10052a77c: f2adcc26    	movk	x6, #0x6e61, lsl #16
10052a780: f2ccac66    	movk	x6, #0x6563, lsl #32
10052a784: f2ed8d86    	movk	x6, #0x6c6c, lsl #48
10052a788: eb0600bf    	cmp	x5, x6
10052a78c: 9a9f17e6    	cset	x6, eq
10052a790: 8a0400c6    	and	x6, x6, x4
10052a794: d28c8ca7    	mov	x7, #0x6465             ; =25701
10052a798: 6b07007f    	cmp	w3, w7
10052a79c: 9a9f17e3    	cset	x3, eq
10052a7a0: 8a0300c6    	and	x6, x6, x3
10052a7a4: 37000446    	tbnz	w6, #0x0, 0x10052a82c <__text+0x52982c>
10052a7a8: d28c65c6    	mov	x6, #0x632e             ; =25390
10052a7ac: f2adade6    	movk	x6, #0x6d6f, lsl #16
10052a7b0: f2cd8e06    	movk	x6, #0x6c70, lsl #32
10052a7b4: f2ee8ca6    	movk	x6, #0x7465, lsl #48
10052a7b8: eb0600bf    	cmp	x5, x6
10052a7bc: 9a9f17e5    	cset	x5, eq
10052a7c0: 8a0400a4    	and	x4, x5, x4
10052a7c4: 8a030083    	and	x3, x4, x3
10052a7c8: 3607eba3    	tbz	w3, #0x0, 0x10052a53c <__text+0x52953c>
10052a7cc: 14000018    	b	0x10052a82c <__text+0x52982c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
10052a7d0: f1004c3f    	cmp	x1, #0x13
10052a7d4: 54ffeb41    	b.ne	0x10052a53c <__text+0x52953c>
10052a7d8: b880f003    	ldursw	x3, [x0, #0xf]
10052a7dc: a9401404    	ldp	x4, x5, [x0]
10052a7e0: d28cad86    	mov	x6, #0x656c             ; =25964
10052a7e4: f2acae86    	movk	x6, #0x6574, lsl #16
10052a7e8: 6b06007f    	cmp	w3, w6
10052a7ec: 9a9f17e3    	cset	x3, eq
10052a7f0: d28d25c6    	mov	x6, #0x692e             ; =26926
10052a7f4: f2ac6dc6    	movk	x6, #0x636e, lsl #16
10052a7f8: f2cdade6    	movk	x6, #0x6d6f, lsl #32
10052a7fc: f2ed8e06    	movk	x6, #0x6c70, lsl #48
10052a800: eb0600bf    	cmp	x5, x6
10052a804: 9a9f17e5    	cset	x5, eq
10052a808: d28cae46    	mov	x6, #0x6572             ; =25970
10052a80c: f2ae0e66    	movk	x6, #0x7073, lsl #16
10052a810: f2cdcde6    	movk	x6, #0x6e6f, lsl #32
10052a814: f2ecae66    	movk	x6, #0x6573, lsl #48
10052a818: eb06009f    	cmp	x4, x6
10052a81c: 9a9f17e4    	cset	x4, eq
10052a820: 8a0400a4    	and	x4, x5, x4
10052a824: 8a040063    	and	x3, x3, x4
10052a828: 3607e8a3    	tbz	w3, #0x0, 0x10052a53c <__text+0x52953c>
10052a82c: b24003e3    	orr	x3, xzr, #0x1
10052a830: 3901dbe3    	strb	w3, [sp, #0x76]
10052a834: f94077e3    	ldr	x3, [sp, #0xe8]
10052a838: f100487f    	cmp	x3, #0x12
10052a83c: 54000301    	b.ne	0x10052a89c <__text+0x52989c>
10052a840: f940dbe4    	ldr	x4, [sp, #0x1b0]
10052a844: a9401885    	ldp	x5, x6, [x4]
10052a848: 79802087    	ldrsh	x7, [x4, #0x10]
10052a84c: d3403ce7    	ubfx	x7, x7, #0, #16
10052a850: d28c8ca8    	mov	x8, #0x6465             ; =25701
10052a854: 6b0800ff    	cmp	w7, w8
10052a858: 9a9f17e7    	cset	x7, eq
10052a85c: d28cae48    	mov	x8, #0x6572             ; =25970
10052a860: f2ae0e68    	movk	x8, #0x7073, lsl #16
10052a864: f2cdcde8    	movk	x8, #0x6e6f, lsl #32
10052a868: f2ecae68    	movk	x8, #0x6573, lsl #48
10052a86c: eb0800bf    	cmp	x5, x8
10052a870: 9a9f17e5    	cset	x5, eq
10052a874: d28c65c8    	mov	x8, #0x632e             ; =25390
10052a878: f2adade8    	movk	x8, #0x6d6f, lsl #16
10052a87c: f2cd8e08    	movk	x8, #0x6c70, lsl #32
10052a880: f2ee8ca8    	movk	x8, #0x7465, lsl #48
10052a884: eb0800df    	cmp	x6, x8
10052a888: 9a9f17e6    	cset	x6, eq
10052a88c: 8a0600a5    	and	x5, x5, x6
10052a890: 8a0500e5    	and	x5, x7, x5
10052a894: 37000285    	tbnz	w5, #0x0, 0x10052a8e4 <__text+0x5298e4>
10052a898: 14000002    	b	0x10052a8a0 <__text+0x5298a0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
10052a89c: f940dbe4    	ldr	x4, [sp, #0x1b0]
10052a8a0: f100347f    	cmp	x3, #0xd
10052a8a4: 540002a1    	b.ne	0x10052a8f8 <__text+0x5298f8>
10052a8a8: f9400083    	ldr	x3, [x4]
10052a8ac: d28cae45    	mov	x5, #0x6572             ; =25970
10052a8b0: f2ae0e65    	movk	x5, #0x7073, lsl #16
10052a8b4: f2cdcde5    	movk	x5, #0x6e6f, lsl #32
10052a8b8: f2ecae65    	movk	x5, #0x6573, lsl #48
10052a8bc: eb05007f    	cmp	x3, x5
10052a8c0: 540001c1    	b.ne	0x10052a8f8 <__text+0x5298f8>
10052a8c4: b9400883    	ldr	w3, [x4, #0x8]
10052a8c8: d28c85c5    	mov	x5, #0x642e             ; =25646
10052a8cc: f2adcde5    	movk	x5, #0x6e6f, lsl #16
10052a8d0: 6b05007f    	cmp	w3, w5
10052a8d4: 54000121    	b.ne	0x10052a8f8 <__text+0x5298f8>
10052a8d8: 39403083    	ldrb	w3, [x4, #0xc]
10052a8dc: 7101947f    	cmp	w3, #0x65
10052a8e0: 540000c1    	b.ne	0x10052a8f8 <__text+0x5298f8>
10052a8e4: f940bfe0    	ldr	x0, [sp, #0x178]
10052a8e8: f940abe1    	ldr	x1, [sp, #0x150]
10052a8ec: f9404be2    	ldr	x2, [sp, #0x90]
10052a8f0: 97fff324    	bl	0x100527580 <__text+0x526580>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Lease).Release
10052a8f4: 14000003    	b	0x10052a900 <__text+0x529900>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
10052a8f8: f940bfe0    	ldr	x0, [sp, #0x178]
10052a8fc: 97fff341    	bl	0x100527600 <__text+0x526600>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Lease).MarkBroken
10052a900: f9404fe2    	ldr	x2, [sp, #0x98]
10052a904: f94327e0    	ldr	x0, [sp, #0x648]
10052a908: f9432be1    	ldr	x1, [sp, #0x650]
10052a90c: f9408fe3    	ldr	x3, [sp, #0x118]
10052a910: f9408be4    	ldr	x4, [sp, #0x110]
10052a914: f940f7e5    	ldr	x5, [sp, #0x1e8]
10052a918: 940005a6    	bl	0x10052bfb0 <__text+0x52afb0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.sendEnd
10052a91c: b24003e6    	orr	x6, xzr, #0x1
10052a920: 3901d7e6    	strb	w6, [sp, #0x75]
10052a924: a91287e0    	stp	x0, x1, [sp, #0x128]
10052a928: 3901dfff    	strb	wzr, [sp, #0x77]
10052a92c: f942c3fa    	ldr	x26, [sp, #0x580]
10052a930: f9400346    	ldr	x6, [x26]
10052a934: d63f00c0    	blr	x6
10052a938: a9528be1    	ldp	x1, x2, [sp, #0x128]
10052a93c: 3941d7e0    	ldrb	w0, [sp, #0x75]
10052a940: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
10052a944: 911643ff    	add	sp, sp, #0x590
10052a948: d65f03c0    	ret
10052a94c: b24003e2    	orr	x2, xzr, #0x1
10052a950: 3901d7e2    	strb	w2, [sp, #0x75]
10052a954: a91287e0    	stp	x0, x1, [sp, #0x128]
10052a958: 3901dfff    	strb	wzr, [sp, #0x77]
10052a95c: f942c3fa    	ldr	x26, [sp, #0x580]
10052a960: f9400340    	ldr	x0, [x26]
10052a964: d63f0000    	blr	x0
10052a968: a9528be1    	ldp	x1, x2, [sp, #0x128]
10052a96c: 3941d7e0    	ldrb	w0, [sp, #0x75]
10052a970: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
10052a974: 911643ff    	add	sp, sp, #0x590
10052a978: d65f03c0    	ret
10052a97c: b24003e0    	orr	x0, xzr, #0x1
10052a980: 3901d7e0    	strb	w0, [sp, #0x75]
10052a984: a91297e4    	stp	x4, x5, [sp, #0x128]
10052a988: 3901dfff    	strb	wzr, [sp, #0x77]
10052a98c: f942c3fa    	ldr	x26, [sp, #0x580]
10052a990: f9400340    	ldr	x0, [x26]
10052a994: d63f0000    	blr	x0
10052a998: a9528be1    	ldp	x1, x2, [sp, #0x128]
10052a99c: 3941d7e0    	ldrb	w0, [sp, #0x75]
10052a9a0: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
10052a9a4: 911643ff    	add	sp, sp, #0x590
10052a9a8: d65f03c0    	ret
10052a9ac: b24003e1    	orr	x1, xzr, #0x1
10052a9b0: 3901d7e1    	strb	w1, [sp, #0x75]
10052a9b4: f940afe1    	ldr	x1, [sp, #0x158]
10052a9b8: a91287e0    	stp	x0, x1, [sp, #0x128]
10052a9bc: 3901dfff    	strb	wzr, [sp, #0x77]
10052a9c0: f942c3fa    	ldr	x26, [sp, #0x580]
10052a9c4: f9400340    	ldr	x0, [x26]
10052a9c8: d63f0000    	blr	x0
10052a9cc: a9528be1    	ldp	x1, x2, [sp, #0x128]
10052a9d0: 3941d7e0    	ldrb	w0, [sp, #0x75]
10052a9d4: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
10052a9d8: 911643ff    	add	sp, sp, #0x590
10052a9dc: d65f03c0    	ret
10052a9e0: f9000002    	str	x2, [x0]
10052a9e4: 911483e0    	add	x0, sp, #0x520
10052a9e8: 97ebdd92    	bl	0x100022030 <__text+0x21030>    ; -> runtime.mapIterNext
10052a9ec: 911483fb    	add	x27, sp, #0x520
10052a9f0: a9401b65    	ldp	x5, x6, [x27]
10052a9f4: b4000625    	cbz	x5, 0x10052aab8 <__text+0x529ab8>
10052a9f8: a9401ca5    	ldp	x5, x7, [x5]
10052a9fc: f90063e7    	str	x7, [sp, #0xc0]
10052aa00: f900bbe5    	str	x5, [sp, #0x170]
10052aa04: a94004c3    	ldp	x3, x1, [x6]
10052aa08: b50000a1    	cbnz	x1, 0x10052aa1c <__text+0x529a1c>
10052aa0c: aa1f03e0    	mov	x0, xzr
10052aa10: aa1f03e2    	mov	x2, xzr
10052aa14: aa1f03e4    	mov	x4, xzr
10052aa18: 1400000d    	b	0x10052aa4c <__text+0x529a4c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
10052aa1c: f90043e1    	str	x1, [sp, #0x80]
10052aa20: f900a3e3    	str	x3, [sp, #0x140]
10052aa24: aa1f03e0    	mov	x0, xzr
10052aa28: aa1f03e2    	mov	x2, xzr
10052aa2c: aa0103e3    	mov	x3, x1
10052aa30: f0003504    	adrp	x4, 0x100bcd000 <_xpc_date_create_from_current+0x100bcd000>
10052aa34: 91114084    	add	x4, x4, #0x450
10052aa38: 97ed6282    	bl	0x100083440 <__text+0x82440>    ; -> runtime.growslice
10052aa3c: f940a3e3    	ldr	x3, [sp, #0x140]
10052aa40: aa0203e4    	mov	x4, x2
10052aa44: aa0103e2    	mov	x2, x1
10052aa48: f94043e1    	ldr	x1, [sp, #0x80]
10052aa4c: f90093e4    	str	x4, [sp, #0x120]
10052aa50: f90087e2    	str	x2, [sp, #0x108]
10052aa54: f900f3e0    	str	x0, [sp, #0x1e0]
10052aa58: aa0103e4    	mov	x4, x1
10052aa5c: aa0003e1    	mov	x1, x0
10052aa60: f0003500    	adrp	x0, 0x100bcd000 <_xpc_date_create_from_current+0x100bcd000>
10052aa64: 91114000    	add	x0, x0, #0x450
10052aa68: 97ed527a    	bl	0x10007f450 <__text+0x7e450>    ; -> runtime.typedslicecopy
10052aa6c: b00039a0    	adrp	x0, 0x100c5f000 <_xpc_date_create_from_current+0x100c5f000>
10052aa70: 912aa000    	add	x0, x0, #0xaa8
10052aa74: f94103e1    	ldr	x1, [sp, #0x200]
10052aa78: f940bbe2    	ldr	x2, [sp, #0x170]
10052aa7c: f94063e3    	ldr	x3, [sp, #0xc0]
10052aa80: 97eb862c    	bl	0x10000c330 <__text+0xb330>    ; -> runtime.mapassign_faststr
10052aa84: f94087e5    	ldr	x5, [sp, #0x108]
10052aa88: f94093e6    	ldr	x6, [sp, #0x120]
10052aa8c: a9009805    	stp	x5, x6, [x0, #0x8]
10052aa90: b000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052aa94: b94c2365    	ldr	w5, [x27, #0xc20]
10052aa98: 35000065    	cbnz	w5, 0x10052aaa4 <__text+0x529aa4>
10052aa9c: f940f3e2    	ldr	x2, [sp, #0x1e0]
10052aaa0: 17ffffd0    	b	0x10052a9e0 <__text+0x5299e0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
10052aaa4: f9400001    	ldr	x1, [x0]
10052aaa8: 97ed74b2    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
10052aaac: f940f3e2    	ldr	x2, [sp, #0x1e0]
10052aab0: a9000722    	stp	x2, x1, [x25]
10052aab4: 17ffffcb    	b	0x10052a9e0 <__text+0x5299e0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
10052aab8: f940cfe0    	ldr	x0, [sp, #0x198]
10052aabc: f94067e1    	ldr	x1, [sp, #0xc8]
10052aac0: f940d3e2    	ldr	x2, [sp, #0x1a0]
10052aac4: f9406be3    	ldr	x3, [sp, #0xd0]
10052aac8: f94103e4    	ldr	x4, [sp, #0x200]
10052aacc: 17fffca7    	b	0x100529d68 <__text+0x528d68>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
10052aad0: 97ec7420    	bl	0x100047b50 <__text+0x46b50>    ; -> runtime.deferreturn
10052aad4: 3941d7e0    	ldrb	w0, [sp, #0x75]
10052aad8: f94097e1    	ldr	x1, [sp, #0x128]
10052aadc: f9409be2    	ldr	x2, [sp, #0x130]
10052aae0: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
10052aae4: 911643ff    	add	sp, sp, #0x590
10052aae8: d65f03c0    	ret
10052aaec: a90b07e0    	stp	x0, x1, [sp, #0xb0]
10052aaf0: a90c0fe2    	stp	x2, x3, [sp, #0xc0]
10052aaf4: a90d17e4    	stp	x4, x5, [sp, #0xd0]
10052aaf8: f90073e6    	str	x6, [sp, #0xe0]
10052aafc: aa1e03e3    	mov	x3, x30
10052ab00: 97ed6d0c    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
10052ab04: a94b07e0    	ldp	x0, x1, [sp, #0xb0]
10052ab08: a94c0fe2    	ldp	x2, x3, [sp, #0xc0]
10052ab0c: a94d17e4    	ldp	x4, x5, [sp, #0xd0]
10052ab10: f94073e6    	ldr	x6, [sp, #0xe0]
10052ab14: 17fffb17    	b	0x100529770 <__text+0x528770>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket
		...
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardHTTP
RANGE: 0x10052ab20-0x10052b460
===============================================================

0000000100001000 <__text>:
10052ab20: f9400b90    	ldr	x16, [x28, #0x10]
10052ab24: d10743f1    	sub	x17, sp, #0x1d0
10052ab28: eb10023f    	cmp	x17, x16
10052ab2c: 54004809    	b.ls	0x10052b42c <__text+0x52a42c>
10052ab30: d10943f4    	sub	x20, sp, #0x250
10052ab34: a93ffa9d    	stp	x29, x30, [x20, #-0x8]
10052ab38: 9100029f    	mov	sp, x20
10052ab3c: d10023fd    	sub	x29, sp, #0x8
10052ab40: f90183e0    	str	x0, [sp, #0x300]
10052ab44: f9018fe3    	str	x3, [sp, #0x318]
10052ab48: f90197e5    	str	x5, [sp, #0x328]
10052ab4c: f9019be6    	str	x6, [sp, #0x330]
10052ab50: f90193e4    	str	x4, [sp, #0x320]
10052ab54: f9018be2    	str	x2, [sp, #0x310]
10052ab58: f90187e1    	str	x1, [sp, #0x308]
10052ab5c: a91b7fff    	stp	xzr, xzr, [sp, #0x1b0]
10052ab60: f9400c21    	ldr	x1, [x1, #0x18]
10052ab64: aa0203e0    	mov	x0, x2
10052ab68: d63f0020    	blr	x1
10052ab6c: 910023e2    	add	x2, sp, #0x8
10052ab70: 910963e3    	add	x3, sp, #0x258
10052ab74: ad404470    	ldp	q16, q17, [x3]
10052ab78: ad004450    	stp	q16, q17, [x2]
10052ab7c: ad414470    	ldp	q16, q17, [x3, #0x20]
10052ab80: ad014450    	stp	q16, q17, [x2, #0x20]
10052ab84: ad424470    	ldp	q16, q17, [x3, #0x40]
10052ab88: ad024450    	stp	q16, q17, [x2, #0x40]
10052ab8c: ad434470    	ldp	q16, q17, [x3, #0x60]
10052ab90: ad034450    	stp	q16, q17, [x2, #0x60]
10052ab94: ad444470    	ldp	q16, q17, [x3, #0x80]
10052ab98: ad044450    	stp	q16, q17, [x2, #0x80]
10052ab9c: f9405079    	ldr	x25, [x3, #0xa0]
10052aba0: f9005059    	str	x25, [x2, #0xa0]
10052aba4: f9418fe2    	ldr	x2, [sp, #0x318]
10052aba8: f94193e3    	ldr	x3, [sp, #0x320]
10052abac: f94197e4    	ldr	x4, [sp, #0x328]
10052abb0: f9419be5    	ldr	x5, [sp, #0x330]
10052abb4: 9400022b    	bl	0x10052b460 <__text+0x52a460>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.buildHTTPRequest
10052abb8: b50024c1    	cbnz	x1, 0x10052b050 <__text+0x52a050>
10052abbc: f9418fe1    	ldr	x1, [sp, #0x318]
10052abc0: b4000061    	cbz	x1, 0x10052abcc <__text+0x529bcc>
10052abc4: f9403025    	ldr	x5, [x1, #0x60]
10052abc8: 14000002    	b	0x10052abd0 <__text+0x529bd0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardHTTP
10052abcc: aa1f03e5    	mov	x5, xzr
10052abd0: b4000061    	cbz	x1, 0x10052abdc <__text+0x529bdc>
10052abd4: b9806822    	ldrsw	x2, [x1, #0x68]
10052abd8: 14000002    	b	0x10052abe0 <__text+0x529be0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardHTTP
10052abdc: aa1f03e2    	mov	x2, xzr
10052abe0: f900e3e0    	str	x0, [sp, #0x1c0]
10052abe4: b4000061    	cbz	x1, 0x10052abf0 <__text+0x529bf0>
10052abe8: a9451023    	ldp	x3, x4, [x1, #0x50]
10052abec: 14000003    	b	0x10052abf8 <__text+0x529bf8>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardHTTP
10052abf0: aa1f03e4    	mov	x4, xzr
10052abf4: aa1f03e3    	mov	x3, xzr
10052abf8: f94183e6    	ldr	x6, [sp, #0x300]
10052abfc: f94060c0    	ldr	x0, [x6, #0xc0]
10052ac00: aa0503e1    	mov	x1, x5
10052ac04: 97ffb6ff    	bl	0x100518800 <__text+0x517800>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*Pool).Acquire
10052ac08: b4000844    	cbz	x4, 0x10052ad10 <__text+0x529d10>
10052ac0c: aa0403e0    	mov	x0, x4
10052ac10: aa0503e1    	mov	x1, x5
10052ac14: 940008d7    	bl	0x10052cf70 <__text+0x52bf70>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.publicError
10052ac18: f9008be1    	str	x1, [sp, #0x110]
10052ac1c: f900f3e0    	str	x0, [sp, #0x1e0]
10052ac20: b27d03e0    	orr	x0, xzr, #0x8
10052ac24: f0003601    	adrp	x1, 0x100bed000 <_xpc_date_create_from_current+0x100bed000>
10052ac28: 91366021    	add	x1, x1, #0xd98
10052ac2c: b24003e2    	orr	x2, xzr, #0x1
10052ac30: 97ebcf50    	bl	0x10001e970 <__text+0x1d970>    ; -> runtime.mallocgcSmallScanNoHeaderSC1
10052ac34: f90123e0    	str	x0, [sp, #0x240]
10052ac38: d2800a00    	mov	x0, #0x50               ; =80
10052ac3c: 90003901    	adrp	x1, 0x100c4a000 <_xpc_date_create_from_current+0x100c4a000>
10052ac40: 913ee021    	add	x1, x1, #0xfb8
10052ac44: b24003e2    	orr	x2, xzr, #0x1
10052ac48: 97ebd44e    	bl	0x10001fd80 <__text+0x1ed80>    ; -> runtime.mallocgcSmallScanNoHeaderSC7
10052ac4c: f0000302    	adrp	x2, 0x10058d000 <_xpc_date_create_from_current+0x10058d000>
10052ac50: 910be442    	add	x2, x2, #0x2f9
10052ac54: b27e07e3    	orr	x3, xzr, #0xc
10052ac58: a9008c02    	stp	x2, x3, [x0, #0x8]
10052ac5c: f9408be2    	ldr	x2, [sp, #0x110]
10052ac60: f9001002    	str	x2, [x0, #0x20]
10052ac64: b000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052ac68: b94c2362    	ldr	w2, [x27, #0xc20]
10052ac6c: 35000082    	cbnz	w2, 0x10052ac7c <__text+0x529c7c>
10052ac70: f94123e3    	ldr	x3, [sp, #0x240]
10052ac74: f940f3e5    	ldr	x5, [sp, #0x1e0]
10052ac78: 14000007    	b	0x10052ac94 <__text+0x529c94>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardHTTP
10052ac7c: f94123e3    	ldr	x3, [sp, #0x240]
10052ac80: f9400064    	ldr	x4, [x3]
10052ac84: 97ed743f    	bl	0x100087d80 <__text+0x86d80>    ; -> runtime.gcWriteBarrier3
10052ac88: f940f3e5    	ldr	x5, [sp, #0x1e0]
10052ac8c: a9000325    	stp	x5, x0, [x25]
10052ac90: f9000b24    	str	x4, [x25, #0x10]
10052ac94: f9000c05    	str	x5, [x0, #0x18]
10052ac98: 3900a01f    	strb	wzr, [x0, #0x28]
10052ac9c: f9000060    	str	x0, [x3]
10052aca0: b27d0be0    	orr	x0, xzr, #0x38
10052aca4: d0003841    	adrp	x1, 0x100c34000 <_xpc_date_create_from_current+0x100c34000>
10052aca8: 91264021    	add	x1, x1, #0x990
10052acac: b24003e2    	orr	x2, xzr, #0x1
10052acb0: 97ebd35c    	bl	0x10001fa20 <__text+0x1ea20>    ; -> runtime.mallocgcSmallScanNoHeaderSC6
10052acb4: 90003a63    	adrp	x3, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
10052acb8: 91260063    	add	x3, x3, #0x980
10052acbc: f9000403    	str	x3, [x0, #0x8]
10052acc0: b000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052acc4: b94c2363    	ldr	w3, [x27, #0xc20]
10052acc8: 35000063    	cbnz	w3, 0x10052acd4 <__text+0x529cd4>
10052accc: f94123e2    	ldr	x2, [sp, #0x240]
10052acd0: 14000004    	b	0x10052ace0 <__text+0x529ce0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardHTTP
10052acd4: 97ed7423    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
10052acd8: f94123e2    	ldr	x2, [sp, #0x240]
10052acdc: f9000322    	str	x2, [x25]
10052ace0: f9000802    	str	x2, [x0, #0x10]
10052ace4: f94187e2    	ldr	x2, [sp, #0x308]
10052ace8: f9401842    	ldr	x2, [x2, #0x30]
10052acec: aa0003e1    	mov	x1, x0
10052acf0: f9418be0    	ldr	x0, [sp, #0x310]
10052acf4: d63f0040    	blr	x2
10052acf8: a91b07e0    	stp	x0, x1, [sp, #0x1b0]
10052acfc: 97ec7395    	bl	0x100047b50 <__text+0x46b50>    ; -> runtime.deferreturn
10052ad00: a95b07e0    	ldp	x0, x1, [sp, #0x1b0]
10052ad04: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
10052ad08: 910943ff    	add	sp, sp, #0x250
10052ad0c: d65f03c0    	ret
10052ad10: f900ffe0    	str	x0, [sp, #0x1f8]
10052ad14: f900cbe1    	str	x1, [sp, #0x190]
10052ad18: 9105e3e0    	add	x0, sp, #0x178
10052ad1c: 97ec7249    	bl	0x100047640 <__text+0x46640>    ; -> runtime.deferprocStack
10052ad20: 97eebe2c    	bl	0x1000da5d0 <__text+0xd95d0>    ; -> time.Now
10052ad24: f900a3e0    	str	x0, [sp, #0x140]
10052ad28: f9009fe1    	str	x1, [sp, #0x138]
10052ad2c: f9011fe2    	str	x2, [sp, #0x238]
10052ad30: d503201f    	nop
10052ad34: f940ffe0    	ldr	x0, [sp, #0x1f8]
10052ad38: f940e3e1    	ldr	x1, [sp, #0x1c0]
10052ad3c: 97fa4b11    	bl	0x1003bd980 <__text+0x3bc980>    ; -> net/http.(*Client).do
10052ad40: b5000fc1    	cbnz	x1, 0x10052af38 <__text+0x529f38>
10052ad44: b4000880    	cbz	x0, 0x10052ae54 <__text+0x529e54>
10052ad48: f900d7e0    	str	x0, [sp, #0x1a8]
10052ad4c: a9440801    	ldp	x1, x2, [x0, #0x40]
10052ad50: 3980003b    	ldrsb	x27, [x1]
10052ad54: f0000003    	adrp	x3, 0x10052d000 <__text+0x52c000>
10052ad58: 9102c063    	add	x3, x3, #0xb0
10052ad5c: f90103e3    	str	x3, [sp, #0x200]
10052ad60: f90107e1    	str	x1, [sp, #0x208]
10052ad64: f9010be2    	str	x2, [sp, #0x210]
10052ad68: 910803e1    	add	x1, sp, #0x200
10052ad6c: f900b3e1    	str	x1, [sp, #0x160]
10052ad70: 910523e0    	add	x0, sp, #0x148
10052ad74: 97ec7233    	bl	0x100047640 <__text+0x46640>    ; -> runtime.deferprocStack
10052ad78: f940d7e0    	ldr	x0, [sp, #0x1a8]
10052ad7c: 94000595    	bl	0x10052c3d0 <__text+0x52b3d0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.responseStart
10052ad80: f9011be0    	str	x0, [sp, #0x230]
10052ad84: b27d03e0    	orr	x0, xzr, #0x8
10052ad88: f0003601    	adrp	x1, 0x100bed000 <_xpc_date_create_from_current+0x100bed000>
10052ad8c: 913c0021    	add	x1, x1, #0xf00
10052ad90: b24003e2    	orr	x2, xzr, #0x1
10052ad94: 97ebcef7    	bl	0x10001e970 <__text+0x1d970>    ; -> runtime.mallocgcSmallScanNoHeaderSC1
10052ad98: b000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052ad9c: b94c2361    	ldr	w1, [x27, #0xc20]
10052ada0: 35000061    	cbnz	w1, 0x10052adac <__text+0x529dac>
10052ada4: f9411be3    	ldr	x3, [sp, #0x230]
10052ada8: 14000004    	b	0x10052adb8 <__text+0x529db8>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardHTTP
10052adac: 97ed73ed    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
10052adb0: f9411be3    	ldr	x3, [sp, #0x230]
10052adb4: f9000323    	str	x3, [x25]
10052adb8: f90117e0    	str	x0, [sp, #0x228]
10052adbc: f9000003    	str	x3, [x0]
10052adc0: b27d0be0    	orr	x0, xzr, #0x38
10052adc4: d0003841    	adrp	x1, 0x100c34000 <_xpc_date_create_from_current+0x100c34000>
10052adc8: 91264021    	add	x1, x1, #0x990
10052adcc: b24003e2    	orr	x2, xzr, #0x1
10052add0: 97ebd314    	bl	0x10001fa20 <__text+0x1ea20>    ; -> runtime.mallocgcSmallScanNoHeaderSC6
10052add4: 90003a63    	adrp	x3, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
10052add8: 91278063    	add	x3, x3, #0x9e0
10052addc: f9000403    	str	x3, [x0, #0x8]
10052ade0: b000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052ade4: b94c2363    	ldr	w3, [x27, #0xc20]
10052ade8: 35000063    	cbnz	w3, 0x10052adf4 <__text+0x529df4>
10052adec: f94117e2    	ldr	x2, [sp, #0x228]
10052adf0: 14000004    	b	0x10052ae00 <__text+0x529e00>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardHTTP
10052adf4: 97ed73db    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
10052adf8: f94117e2    	ldr	x2, [sp, #0x228]
10052adfc: f9000322    	str	x2, [x25]
10052ae00: f9000802    	str	x2, [x0, #0x10]
10052ae04: f94187e2    	ldr	x2, [sp, #0x308]
10052ae08: f9401842    	ldr	x2, [x2, #0x30]
10052ae0c: aa0003e1    	mov	x1, x0
10052ae10: f9418be0    	ldr	x0, [sp, #0x310]
10052ae14: d63f0040    	blr	x2
10052ae18: b5000120    	cbnz	x0, 0x10052ae3c <__text+0x529e3c>
10052ae1c: f0003500    	adrp	x0, 0x100bcd000 <_xpc_date_create_from_current+0x100bcd000>
10052ae20: 91134000    	add	x0, x0, #0x4d0
10052ae24: b27103e1    	orr	x1, xzr, #0x8000
10052ae28: aa0103e2    	mov	x2, x1
10052ae2c: 97ed6151    	bl	0x100083370 <__text+0x82370>    ; -> runtime.makeslice
10052ae30: f90113e0    	str	x0, [sp, #0x220]
10052ae34: aa1f03e1    	mov	x1, xzr
10052ae38: 140000c9    	b	0x10052b15c <__text+0x52a15c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardHTTP
10052ae3c: a91b07e0    	stp	x0, x1, [sp, #0x1b0]
10052ae40: 97ec7344    	bl	0x100047b50 <__text+0x46b50>    ; -> runtime.deferreturn
10052ae44: a95b07e0    	ldp	x0, x1, [sp, #0x1b0]
10052ae48: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
10052ae4c: 910943ff    	add	sp, sp, #0x250
10052ae50: d65f03c0    	ret
10052ae54: b27d03e0    	orr	x0, xzr, #0x8
10052ae58: f0003601    	adrp	x1, 0x100bed000 <_xpc_date_create_from_current+0x100bed000>
10052ae5c: 91366021    	add	x1, x1, #0xd98
10052ae60: b24003e2    	orr	x2, xzr, #0x1
10052ae64: 97ebcec3    	bl	0x10001e970 <__text+0x1d970>    ; -> runtime.mallocgcSmallScanNoHeaderSC1
10052ae68: f90123e0    	str	x0, [sp, #0x240]
10052ae6c: d2800a00    	mov	x0, #0x50               ; =80
10052ae70: 90003901    	adrp	x1, 0x100c4a000 <_xpc_date_create_from_current+0x100c4a000>
10052ae74: 913ee021    	add	x1, x1, #0xfb8
10052ae78: b24003e2    	orr	x2, xzr, #0x1
10052ae7c: 97ebd3c1    	bl	0x10001fd80 <__text+0x1ed80>    ; -> runtime.mallocgcSmallScanNoHeaderSC7
10052ae80: b0000343    	adrp	x3, 0x100593000 <_xpc_date_create_from_current+0x100593000>
10052ae84: 91276c63    	add	x3, x3, #0x9db
10052ae88: d28002a4    	mov	x4, #0x15               ; =21
10052ae8c: a9009003    	stp	x3, x4, [x0, #0x8]
10052ae90: b0000343    	adrp	x3, 0x100593000 <_xpc_date_create_from_current+0x100593000>
10052ae94: 9127c063    	add	x3, x3, #0x9f0
10052ae98: a9019003    	stp	x3, x4, [x0, #0x18]
10052ae9c: b24003e2    	orr	x2, xzr, #0x1
10052aea0: 3900a002    	strb	w2, [x0, #0x28]
10052aea4: b000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052aea8: b94c2363    	ldr	w3, [x27, #0xc20]
10052aeac: 35000063    	cbnz	w3, 0x10052aeb8 <__text+0x529eb8>
10052aeb0: f94123e3    	ldr	x3, [sp, #0x240]
10052aeb4: 14000005    	b	0x10052aec8 <__text+0x529ec8>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardHTTP
10052aeb8: f94123e3    	ldr	x3, [sp, #0x240]
10052aebc: f9400064    	ldr	x4, [x3]
10052aec0: 97ed73ac    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
10052aec4: a9001320    	stp	x0, x4, [x25]
10052aec8: f9000060    	str	x0, [x3]
10052aecc: b27d0be0    	orr	x0, xzr, #0x38
10052aed0: d0003841    	adrp	x1, 0x100c34000 <_xpc_date_create_from_current+0x100c34000>
10052aed4: 91264021    	add	x1, x1, #0x990
10052aed8: 97ebd2d2    	bl	0x10001fa20 <__text+0x1ea20>    ; -> runtime.mallocgcSmallScanNoHeaderSC6
10052aedc: 90003a63    	adrp	x3, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
10052aee0: 91260063    	add	x3, x3, #0x980
10052aee4: f9000403    	str	x3, [x0, #0x8]
10052aee8: b000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052aeec: b94c2363    	ldr	w3, [x27, #0xc20]
10052aef0: 35000063    	cbnz	w3, 0x10052aefc <__text+0x529efc>
10052aef4: f94123e2    	ldr	x2, [sp, #0x240]
10052aef8: 14000004    	b	0x10052af08 <__text+0x529f08>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardHTTP
10052aefc: 97ed7399    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
10052af00: f94123e2    	ldr	x2, [sp, #0x240]
10052af04: f9000322    	str	x2, [x25]
10052af08: f9000802    	str	x2, [x0, #0x10]
10052af0c: f94187e2    	ldr	x2, [sp, #0x308]
10052af10: f9401842    	ldr	x2, [x2, #0x30]
10052af14: aa0003e1    	mov	x1, x0
10052af18: f9418be0    	ldr	x0, [sp, #0x310]
10052af1c: d63f0040    	blr	x2
10052af20: a91b07e0    	stp	x0, x1, [sp, #0x1b0]
10052af24: 97ec730b    	bl	0x100047b50 <__text+0x46b50>    ; -> runtime.deferreturn
10052af28: a95b07e0    	ldp	x0, x1, [sp, #0x1b0]
10052af2c: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
10052af30: 910943ff    	add	sp, sp, #0x250
10052af34: d65f03c0    	ret
10052af38: aa0103e0    	mov	x0, x1
10052af3c: aa0203e1    	mov	x1, x2
10052af40: 9400080c    	bl	0x10052cf70 <__text+0x52bf70>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.publicError
10052af44: f90087e1    	str	x1, [sp, #0x108]
10052af48: f900efe0    	str	x0, [sp, #0x1d8]
10052af4c: b27d03e0    	orr	x0, xzr, #0x8
10052af50: f0003601    	adrp	x1, 0x100bed000 <_xpc_date_create_from_current+0x100bed000>
10052af54: 91366021    	add	x1, x1, #0xd98
10052af58: b24003e2    	orr	x2, xzr, #0x1
10052af5c: 97ebce85    	bl	0x10001e970 <__text+0x1d970>    ; -> runtime.mallocgcSmallScanNoHeaderSC1
10052af60: f90123e0    	str	x0, [sp, #0x240]
10052af64: d2800a00    	mov	x0, #0x50               ; =80
10052af68: 90003901    	adrp	x1, 0x100c4a000 <_xpc_date_create_from_current+0x100c4a000>
10052af6c: 913ee021    	add	x1, x1, #0xfb8
10052af70: b24003e2    	orr	x2, xzr, #0x1
10052af74: 97ebd383    	bl	0x10001fd80 <__text+0x1ed80>    ; -> runtime.mallocgcSmallScanNoHeaderSC7
10052af78: 90000362    	adrp	x2, 0x100596000 <_xpc_date_create_from_current+0x100596000>
10052af7c: 912b5442    	add	x2, x2, #0xad5
10052af80: d2800323    	mov	x3, #0x19               ; =25
10052af84: a9008c02    	stp	x2, x3, [x0, #0x8]
10052af88: f94087e2    	ldr	x2, [sp, #0x108]
10052af8c: f9001002    	str	x2, [x0, #0x20]
10052af90: b000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052af94: b94c2362    	ldr	w2, [x27, #0xc20]
10052af98: 35000082    	cbnz	w2, 0x10052afa8 <__text+0x529fa8>
10052af9c: f94123e3    	ldr	x3, [sp, #0x240]
10052afa0: f940efe5    	ldr	x5, [sp, #0x1d8]
10052afa4: 14000007    	b	0x10052afc0 <__text+0x529fc0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardHTTP
10052afa8: f94123e3    	ldr	x3, [sp, #0x240]
10052afac: f9400064    	ldr	x4, [x3]
10052afb0: 97ed7374    	bl	0x100087d80 <__text+0x86d80>    ; -> runtime.gcWriteBarrier3
10052afb4: f940efe5    	ldr	x5, [sp, #0x1d8]
10052afb8: a9000325    	stp	x5, x0, [x25]
10052afbc: f9000b24    	str	x4, [x25, #0x10]
10052afc0: f9000c05    	str	x5, [x0, #0x18]
10052afc4: b24003e2    	orr	x2, xzr, #0x1
10052afc8: 3900a002    	strb	w2, [x0, #0x28]
10052afcc: f9000060    	str	x0, [x3]
10052afd0: b27d0be0    	orr	x0, xzr, #0x38
10052afd4: d0003841    	adrp	x1, 0x100c34000 <_xpc_date_create_from_current+0x100c34000>
10052afd8: 91264021    	add	x1, x1, #0x990
10052afdc: 97ebd291    	bl	0x10001fa20 <__text+0x1ea20>    ; -> runtime.mallocgcSmallScanNoHeaderSC6
10052afe0: 90003a63    	adrp	x3, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
10052afe4: 91260063    	add	x3, x3, #0x980
10052afe8: f9000403    	str	x3, [x0, #0x8]
10052afec: b000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052aff0: b94c2363    	ldr	w3, [x27, #0xc20]
10052aff4: 35000063    	cbnz	w3, 0x10052b000 <__text+0x52a000>
10052aff8: f94123e2    	ldr	x2, [sp, #0x240]
10052affc: 14000004    	b	0x10052b00c <__text+0x52a00c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardHTTP
10052b000: 97ed7358    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
10052b004: f94123e2    	ldr	x2, [sp, #0x240]
10052b008: f9000322    	str	x2, [x25]
10052b00c: f9000802    	str	x2, [x0, #0x10]
10052b010: f94187e2    	ldr	x2, [sp, #0x308]
10052b014: f9401842    	ldr	x2, [x2, #0x30]
10052b018: aa0003e1    	mov	x1, x0
10052b01c: f9418be0    	ldr	x0, [sp, #0x310]
10052b020: d63f0040    	blr	x2
10052b024: a91b07e0    	stp	x0, x1, [sp, #0x1b0]
10052b028: 97ec72ca    	bl	0x100047b50 <__text+0x46b50>    ; -> runtime.deferreturn
10052b02c: a95b07e0    	ldp	x0, x1, [sp, #0x1b0]
10052b030: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
10052b034: 910943ff    	add	sp, sp, #0x250
10052b038: d65f03c0    	ret
10052b03c: 97ec72c5    	bl	0x100047b50 <__text+0x46b50>    ; -> runtime.deferreturn
10052b040: a95b07e0    	ldp	x0, x1, [sp, #0x1b0]
10052b044: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
10052b048: 910943ff    	add	sp, sp, #0x250
10052b04c: d65f03c0    	ret
10052b050: aa0103e0    	mov	x0, x1
10052b054: aa0203e1    	mov	x1, x2
10052b058: 940007c6    	bl	0x10052cf70 <__text+0x52bf70>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.publicError
10052b05c: f9008fe1    	str	x1, [sp, #0x118]
10052b060: f900f7e0    	str	x0, [sp, #0x1e8]
10052b064: b27d03e0    	orr	x0, xzr, #0x8
10052b068: d0003601    	adrp	x1, 0x100bed000 <_xpc_date_create_from_current+0x100bed000>
10052b06c: 91366021    	add	x1, x1, #0xd98
10052b070: b24003e2    	orr	x2, xzr, #0x1
10052b074: 97ebce3f    	bl	0x10001e970 <__text+0x1d970>    ; -> runtime.mallocgcSmallScanNoHeaderSC1
10052b078: f90123e0    	str	x0, [sp, #0x240]
10052b07c: d2800a00    	mov	x0, #0x50               ; =80
10052b080: f00038e1    	adrp	x1, 0x100c4a000 <_xpc_date_create_from_current+0x100c4a000>
10052b084: 913ee021    	add	x1, x1, #0xfb8
10052b088: b24003e2    	orr	x2, xzr, #0x1
10052b08c: 97ebd33d    	bl	0x10001fd80 <__text+0x1ed80>    ; -> runtime.mallocgcSmallScanNoHeaderSC7
10052b090: b0000342    	adrp	x2, 0x100594000 <_xpc_date_create_from_current+0x100594000>
10052b094: 9112bc42    	add	x2, x2, #0x4af
10052b098: d28002c3    	mov	x3, #0x16               ; =22
10052b09c: a9008c02    	stp	x2, x3, [x0, #0x8]
10052b0a0: f9408fe2    	ldr	x2, [sp, #0x118]
10052b0a4: f9001002    	str	x2, [x0, #0x20]
10052b0a8: 9000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052b0ac: b94c2362    	ldr	w2, [x27, #0xc20]
10052b0b0: 35000082    	cbnz	w2, 0x10052b0c0 <__text+0x52a0c0>
10052b0b4: f94123e3    	ldr	x3, [sp, #0x240]
10052b0b8: f940f7e5    	ldr	x5, [sp, #0x1e8]
10052b0bc: 14000007    	b	0x10052b0d8 <__text+0x52a0d8>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardHTTP
10052b0c0: f94123e3    	ldr	x3, [sp, #0x240]
10052b0c4: f9400064    	ldr	x4, [x3]
10052b0c8: 97ed732e    	bl	0x100087d80 <__text+0x86d80>    ; -> runtime.gcWriteBarrier3
10052b0cc: f940f7e5    	ldr	x5, [sp, #0x1e8]
10052b0d0: a9000325    	stp	x5, x0, [x25]
10052b0d4: f9000b24    	str	x4, [x25, #0x10]
10052b0d8: f9000c05    	str	x5, [x0, #0x18]
10052b0dc: 3900a01f    	strb	wzr, [x0, #0x28]
10052b0e0: f9000060    	str	x0, [x3]
10052b0e4: b27d0be0    	orr	x0, xzr, #0x38
10052b0e8: b0003841    	adrp	x1, 0x100c34000 <_xpc_date_create_from_current+0x100c34000>
10052b0ec: 91264021    	add	x1, x1, #0x990
10052b0f0: b24003e2    	orr	x2, xzr, #0x1
10052b0f4: 97ebd24b    	bl	0x10001fa20 <__text+0x1ea20>    ; -> runtime.mallocgcSmallScanNoHeaderSC6
10052b0f8: f0003a43    	adrp	x3, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
10052b0fc: 91260063    	add	x3, x3, #0x980
10052b100: f9000403    	str	x3, [x0, #0x8]
10052b104: 9000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052b108: b94c2363    	ldr	w3, [x27, #0xc20]
10052b10c: 35000063    	cbnz	w3, 0x10052b118 <__text+0x52a118>
10052b110: f94123e2    	ldr	x2, [sp, #0x240]
10052b114: 14000004    	b	0x10052b124 <__text+0x52a124>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardHTTP
10052b118: 97ed7312    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
10052b11c: f94123e2    	ldr	x2, [sp, #0x240]
10052b120: f9000322    	str	x2, [x25]
10052b124: f9000802    	str	x2, [x0, #0x10]
10052b128: f94187e2    	ldr	x2, [sp, #0x308]
10052b12c: f9401842    	ldr	x2, [x2, #0x30]
10052b130: aa0003e1    	mov	x1, x0
10052b134: f9418be0    	ldr	x0, [sp, #0x310]
10052b138: d63f0040    	blr	x2
10052b13c: a91b07e0    	stp	x0, x1, [sp, #0x1b0]
10052b140: 97ec7284    	bl	0x100047b50 <__text+0x46b50>    ; -> runtime.deferreturn
10052b144: a95b07e0    	ldp	x0, x1, [sp, #0x1b0]
10052b148: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
10052b14c: 910943ff    	add	sp, sp, #0x250
10052b150: d65f03c0    	ret
10052b154: aa0003e1    	mov	x1, x0
10052b158: f94113e0    	ldr	x0, [sp, #0x220]
10052b15c: f90077e1    	str	x1, [sp, #0xe8]
10052b160: f940d7e4    	ldr	x4, [sp, #0x1a8]
10052b164: a9441484    	ldp	x4, x5, [x4, #0x40]
10052b168: f9401084    	ldr	x4, [x4, #0x20]
10052b16c: aa0003e1    	mov	x1, x0
10052b170: b27103e2    	orr	x2, xzr, #0x8000
10052b174: aa0203e3    	mov	x3, x2
10052b178: aa0503e0    	mov	x0, x5
10052b17c: d63f0080    	blr	x4
10052b180: f9007be1    	str	x1, [sp, #0xf0]
10052b184: f900e7e2    	str	x2, [sp, #0x1c8]
10052b188: f100001f    	cmp	x0, #0x0
10052b18c: 5400006c    	b.gt	0x10052b198 <__text+0x52a198>
10052b190: f94077e0    	ldr	x0, [sp, #0xe8]
10052b194: 14000040    	b	0x10052b294 <__text+0x52a294>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardHTTP
10052b198: f140201f    	cmp	x0, #0x8, lsl #12       ; =0x8000
10052b19c: 54001428    	b.hi	0x10052b420 <__text+0x52a420>
10052b1a0: f9007fe0    	str	x0, [sp, #0xf8]
10052b1a4: aa0003e1    	mov	x1, x0
10052b1a8: aa1f03e2    	mov	x2, xzr
10052b1ac: aa0103e3    	mov	x3, x1
10052b1b0: d0003504    	adrp	x4, 0x100bcd000 <_xpc_date_create_from_current+0x100bcd000>
10052b1b4: 91134084    	add	x4, x4, #0x4d0
10052b1b8: aa1f03e0    	mov	x0, xzr
10052b1bc: 97ed60a1    	bl	0x100083440 <__text+0x82440>    ; -> runtime.growslice
10052b1c0: f900fbe0    	str	x0, [sp, #0x1f0]
10052b1c4: f90093e1    	str	x1, [sp, #0x120]
10052b1c8: f90097e2    	str	x2, [sp, #0x128]
10052b1cc: f94113e1    	ldr	x1, [sp, #0x220]
10052b1d0: f9407fe2    	ldr	x2, [sp, #0xf8]
10052b1d4: 97ed741f    	bl	0x100088250 <__text+0x87250>    ; -> runtime.memmove
10052b1d8: b27d07e0    	orr	x0, xzr, #0x18
10052b1dc: d0003601    	adrp	x1, 0x100bed000 <_xpc_date_create_from_current+0x100bed000>
10052b1e0: 913a2021    	add	x1, x1, #0xe88
10052b1e4: b24003e2    	orr	x2, xzr, #0x1
10052b1e8: 97ebcf4a    	bl	0x10001ef10 <__text+0x1df10>    ; -> runtime.mallocgcSmallScanNoHeaderSC3
10052b1ec: f94093e5    	ldr	x5, [sp, #0x120]
10052b1f0: f94097e6    	ldr	x6, [sp, #0x128]
10052b1f4: a9009805    	stp	x5, x6, [x0, #0x8]
10052b1f8: 9000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052b1fc: b94c2365    	ldr	w5, [x27, #0xc20]
10052b200: 35000065    	cbnz	w5, 0x10052b20c <__text+0x52a20c>
10052b204: f940fbe3    	ldr	x3, [sp, #0x1f0]
10052b208: 14000004    	b	0x10052b218 <__text+0x52a218>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardHTTP
10052b20c: 97ed72d5    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
10052b210: f940fbe3    	ldr	x3, [sp, #0x1f0]
10052b214: f9000323    	str	x3, [x25]
10052b218: f9010fe0    	str	x0, [sp, #0x218]
10052b21c: f9000003    	str	x3, [x0]
10052b220: b27d0be0    	orr	x0, xzr, #0x38
10052b224: b0003841    	adrp	x1, 0x100c34000 <_xpc_date_create_from_current+0x100c34000>
10052b228: 91264021    	add	x1, x1, #0x990
10052b22c: b24003e2    	orr	x2, xzr, #0x1
10052b230: 97ebd1fc    	bl	0x10001fa20 <__text+0x1ea20>    ; -> runtime.mallocgcSmallScanNoHeaderSC6
10052b234: f0003a43    	adrp	x3, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
10052b238: 91270063    	add	x3, x3, #0x9c0
10052b23c: f9000403    	str	x3, [x0, #0x8]
10052b240: 9000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052b244: b94c2363    	ldr	w3, [x27, #0xc20]
10052b248: 35000063    	cbnz	w3, 0x10052b254 <__text+0x52a254>
10052b24c: f9410fe2    	ldr	x2, [sp, #0x218]
10052b250: 14000004    	b	0x10052b260 <__text+0x52a260>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardHTTP
10052b254: 97ed72c3    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
10052b258: f9410fe2    	ldr	x2, [sp, #0x218]
10052b25c: f9000322    	str	x2, [x25]
10052b260: f9000802    	str	x2, [x0, #0x10]
10052b264: f94187e2    	ldr	x2, [sp, #0x308]
10052b268: f9401842    	ldr	x2, [x2, #0x30]
10052b26c: aa0003e1    	mov	x1, x0
10052b270: f9418be0    	ldr	x0, [sp, #0x310]
10052b274: d63f0040    	blr	x2
10052b278: b5000c80    	cbnz	x0, 0x10052b408 <__text+0x52a408>
10052b27c: f94077e4    	ldr	x4, [sp, #0xe8]
10052b280: f9407fe5    	ldr	x5, [sp, #0xf8]
10052b284: 8b050081    	add	x1, x4, x5
10052b288: f940e7e2    	ldr	x2, [sp, #0x1c8]
10052b28c: aa0103e0    	mov	x0, x1
10052b290: f9407be1    	ldr	x1, [sp, #0xf0]
10052b294: f0003dbb    	adrp	x27, 0x100ce2000 <_xpc_date_create_from_current+0x100ce2000>
10052b298: 9101037b    	add	x27, x27, #0x40
10052b29c: a9401764    	ldp	x4, x5, [x27]
10052b2a0: eb04003f    	cmp	x1, x4
10052b2a4: 54000141    	b.ne	0x10052b2cc <__text+0x52a2cc>
10052b2a8: f9009be0    	str	x0, [sp, #0x130]
10052b2ac: aa0103e0    	mov	x0, x1
10052b2b0: aa0203e1    	mov	x1, x2
10052b2b4: aa0503e2    	mov	x2, x5
10052b2b8: 97eba73e    	bl	0x100014fb0 <__text+0x13fb0>    ; -> runtime.ifaceeq
10052b2bc: 370008c0    	tbnz	w0, #0x0, 0x10052b3d4 <__text+0x52a3d4>
10052b2c0: f9409be0    	ldr	x0, [sp, #0x130]
10052b2c4: f9407be1    	ldr	x1, [sp, #0xf0]
10052b2c8: f940e7e2    	ldr	x2, [sp, #0x1c8]
10052b2cc: b4fff441    	cbz	x1, 0x10052b154 <__text+0x52a154>
10052b2d0: aa0103e0    	mov	x0, x1
10052b2d4: aa0203e1    	mov	x1, x2
10052b2d8: 94000726    	bl	0x10052cf70 <__text+0x52bf70>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.publicError
10052b2dc: f90083e1    	str	x1, [sp, #0x100]
10052b2e0: f900ebe0    	str	x0, [sp, #0x1d0]
10052b2e4: b27d03e0    	orr	x0, xzr, #0x8
10052b2e8: d0003601    	adrp	x1, 0x100bed000 <_xpc_date_create_from_current+0x100bed000>
10052b2ec: 91366021    	add	x1, x1, #0xd98
10052b2f0: b24003e2    	orr	x2, xzr, #0x1
10052b2f4: 97ebcd9f    	bl	0x10001e970 <__text+0x1d970>    ; -> runtime.mallocgcSmallScanNoHeaderSC1
10052b2f8: f90123e0    	str	x0, [sp, #0x240]
10052b2fc: d2800a00    	mov	x0, #0x50               ; =80
10052b300: f00038e1    	adrp	x1, 0x100c4a000 <_xpc_date_create_from_current+0x100c4a000>
10052b304: 913ee021    	add	x1, x1, #0xfb8
10052b308: b24003e2    	orr	x2, xzr, #0x1
10052b30c: 97ebd29d    	bl	0x10001fd80 <__text+0x1ed80>    ; -> runtime.mallocgcSmallScanNoHeaderSC7
10052b310: f0000322    	adrp	x2, 0x100592000 <_xpc_date_create_from_current+0x100592000>
10052b314: 91388042    	add	x2, x2, #0xe20
10052b318: d2800283    	mov	x3, #0x14               ; =20
10052b31c: a9008c02    	stp	x2, x3, [x0, #0x8]
10052b320: f94083e2    	ldr	x2, [sp, #0x100]
10052b324: f9001002    	str	x2, [x0, #0x20]
10052b328: 9000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052b32c: b94c2362    	ldr	w2, [x27, #0xc20]
10052b330: 35000082    	cbnz	w2, 0x10052b340 <__text+0x52a340>
10052b334: f94123e3    	ldr	x3, [sp, #0x240]
10052b338: f940ebe5    	ldr	x5, [sp, #0x1d0]
10052b33c: 14000007    	b	0x10052b358 <__text+0x52a358>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardHTTP
10052b340: f94123e3    	ldr	x3, [sp, #0x240]
10052b344: f9400064    	ldr	x4, [x3]
10052b348: 97ed728e    	bl	0x100087d80 <__text+0x86d80>    ; -> runtime.gcWriteBarrier3
10052b34c: f940ebe5    	ldr	x5, [sp, #0x1d0]
10052b350: a9000325    	stp	x5, x0, [x25]
10052b354: f9000b24    	str	x4, [x25, #0x10]
10052b358: f9000c05    	str	x5, [x0, #0x18]
10052b35c: b24003e2    	orr	x2, xzr, #0x1
10052b360: 3900a002    	strb	w2, [x0, #0x28]
10052b364: f9000060    	str	x0, [x3]
10052b368: b27d0be0    	orr	x0, xzr, #0x38
10052b36c: b0003841    	adrp	x1, 0x100c34000 <_xpc_date_create_from_current+0x100c34000>
10052b370: 91264021    	add	x1, x1, #0x990
10052b374: 97ebd1ab    	bl	0x10001fa20 <__text+0x1ea20>    ; -> runtime.mallocgcSmallScanNoHeaderSC6
10052b378: f0003a43    	adrp	x3, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
10052b37c: 91260063    	add	x3, x3, #0x980
10052b380: f9000403    	str	x3, [x0, #0x8]
10052b384: 9000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052b388: b94c2363    	ldr	w3, [x27, #0xc20]
10052b38c: 35000063    	cbnz	w3, 0x10052b398 <__text+0x52a398>
10052b390: f94123e2    	ldr	x2, [sp, #0x240]
10052b394: 14000004    	b	0x10052b3a4 <__text+0x52a3a4>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardHTTP
10052b398: 97ed7272    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
10052b39c: f94123e2    	ldr	x2, [sp, #0x240]
10052b3a0: f9000322    	str	x2, [x25]
10052b3a4: f9000802    	str	x2, [x0, #0x10]
10052b3a8: f94187e2    	ldr	x2, [sp, #0x308]
10052b3ac: f9401842    	ldr	x2, [x2, #0x30]
10052b3b0: aa0003e1    	mov	x1, x0
10052b3b4: f9418be0    	ldr	x0, [sp, #0x310]
10052b3b8: d63f0040    	blr	x2
10052b3bc: a91b07e0    	stp	x0, x1, [sp, #0x1b0]
10052b3c0: 97ec71e4    	bl	0x100047b50 <__text+0x46b50>    ; -> runtime.deferreturn
10052b3c4: a95b07e0    	ldp	x0, x1, [sp, #0x1b0]
10052b3c8: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
10052b3cc: 910943ff    	add	sp, sp, #0x250
10052b3d0: d65f03c0    	ret
10052b3d4: f94187e0    	ldr	x0, [sp, #0x308]
10052b3d8: f9418be1    	ldr	x1, [sp, #0x310]
10052b3dc: f9409be2    	ldr	x2, [sp, #0x130]
10052b3e0: f940a3e3    	ldr	x3, [sp, #0x140]
10052b3e4: f9409fe4    	ldr	x4, [sp, #0x138]
10052b3e8: f9411fe5    	ldr	x5, [sp, #0x238]
10052b3ec: 940002f1    	bl	0x10052bfb0 <__text+0x52afb0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.sendEnd
10052b3f0: a91b07e0    	stp	x0, x1, [sp, #0x1b0]
10052b3f4: 97ec71d7    	bl	0x100047b50 <__text+0x46b50>    ; -> runtime.deferreturn
10052b3f8: a95b07e0    	ldp	x0, x1, [sp, #0x1b0]
10052b3fc: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
10052b400: 910943ff    	add	sp, sp, #0x250
10052b404: d65f03c0    	ret
10052b408: a91b07e0    	stp	x0, x1, [sp, #0x1b0]
10052b40c: 97ec71d1    	bl	0x100047b50 <__text+0x46b50>    ; -> runtime.deferreturn
10052b410: a95b07e0    	ldp	x0, x1, [sp, #0x1b0]
10052b414: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
10052b418: 910943ff    	add	sp, sp, #0x250
10052b41c: d65f03c0    	ret
10052b420: b27103e1    	orr	x1, xzr, #0x8000
10052b424: 97ed7307    	bl	0x100088040 <__text+0x87040>    ; -> runtime.panicBounds
10052b428: d503201f    	nop
10052b42c: a90b07e0    	stp	x0, x1, [sp, #0xb0]
10052b430: a90c0fe2    	stp	x2, x3, [sp, #0xc0]
10052b434: a90d17e4    	stp	x4, x5, [sp, #0xd0]
10052b438: f90073e6    	str	x6, [sp, #0xe0]
10052b43c: aa1e03e3    	mov	x3, x30
10052b440: 97ed6abc    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
10052b444: a94b07e0    	ldp	x0, x1, [sp, #0xb0]
10052b448: a94c0fe2    	ldp	x2, x3, [sp, #0xc0]
10052b44c: a94d17e4    	ldp	x4, x5, [sp, #0xd0]
10052b450: f94073e6    	ldr	x6, [sp, #0xe0]
10052b454: 17fffdb3    	b	0x10052ab20 <__text+0x529b20>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardHTTP
		...
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.buildHTTPRequest
RANGE: 0x10052b460-0x10052b9f0
===============================================================

0000000100001000 <__text>:
10052b460: f9400b90    	ldr	x16, [x28, #0x10]
10052b464: d10443f1    	sub	x17, sp, #0x110
10052b468: eb10023f    	cmp	x17, x16
10052b46c: 54002aa9    	b.ls	0x10052b9c0 <__text+0x52a9c0>
10052b470: d10643f4    	sub	x20, sp, #0x190
10052b474: a93ffa9d    	stp	x29, x30, [x20, #-0x8]
10052b478: 9100029f    	mov	sp, x20
10052b47c: d10023fd    	sub	x29, sp, #0x8
10052b480: f90123e0    	str	x0, [sp, #0x240]
10052b484: f90127e1    	str	x1, [sp, #0x248]
10052b488: f9012fe3    	str	x3, [sp, #0x258]
10052b48c: b4000062    	cbz	x2, 0x10052b498 <__text+0x52a498>
10052b490: f9401046    	ldr	x6, [x2, #0x20]
10052b494: 14000002    	b	0x10052b49c <__text+0x52a49c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.buildHTTPRequest
10052b498: aa1f03e6    	mov	x6, xzr
10052b49c: b40000c6    	cbz	x6, 0x10052b4b4 <__text+0x52a4b4>
10052b4a0: b4000062    	cbz	x2, 0x10052b4ac <__text+0x52a4ac>
10052b4a4: f9401846    	ldr	x6, [x2, #0x30]
10052b4a8: 14000002    	b	0x10052b4b0 <__text+0x52a4b0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.buildHTTPRequest
10052b4ac: aa1f03e6    	mov	x6, xzr
10052b4b0: b5000226    	cbnz	x6, 0x10052b4f4 <__text+0x52a4f4>
10052b4b4: b27c03e0    	orr	x0, xzr, #0x10
10052b4b8: f0003601    	adrp	x1, 0x100bee000 <_xpc_date_create_from_current+0x100bee000>
10052b4bc: 91326021    	add	x1, x1, #0xc98
10052b4c0: b24003e2    	orr	x2, xzr, #0x1
10052b4c4: 97ebcdbf    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
10052b4c8: b0000383    	adrp	x3, 0x10059c000 <_xpc_date_create_from_current+0x10059c000>
10052b4cc: 91365063    	add	x3, x3, #0xd94
10052b4d0: b27b03e4    	orr	x4, xzr, #0x20
10052b4d4: a9001003    	stp	x3, x4, [x0]
10052b4d8: f0003a41    	adrp	x1, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
10052b4dc: 91328021    	add	x1, x1, #0xca0
10052b4e0: aa0003e2    	mov	x2, x0
10052b4e4: aa1f03e0    	mov	x0, xzr
10052b4e8: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
10052b4ec: 910643ff    	add	sp, sp, #0x190
10052b4f0: d65f03c0    	ret
10052b4f4: f9012be2    	str	x2, [sp, #0x250]
10052b4f8: f90137e5    	str	x5, [sp, #0x268]
10052b4fc: f90133e4    	str	x4, [sp, #0x260]
10052b500: f9012fe3    	str	x3, [sp, #0x258]
10052b504: f90127e1    	str	x1, [sp, #0x248]
10052b508: f90123e0    	str	x0, [sp, #0x240]
10052b50c: b4000062    	cbz	x2, 0x10052b518 <__text+0x52a518>
10052b510: a9429c46    	ldp	x6, x7, [x2, #0x28]
10052b514: 14000003    	b	0x10052b520 <__text+0x52a520>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.buildHTTPRequest
10052b518: aa1f03e7    	mov	x7, xzr
10052b51c: aa1f03e6    	mov	x6, xzr
10052b520: aa0603e0    	mov	x0, x6
10052b524: aa0703e1    	mov	x1, x7
10052b528: 97f63fe2    	bl	0x1002bb4b0 <__text+0x2ba4b0>    ; -> net/url.Parse
10052b52c: f9007fe0    	str	x0, [sp, #0xf8]
10052b530: b4000061    	cbz	x1, 0x10052b53c <__text+0x52a53c>
10052b534: b24003e2    	orr	x2, xzr, #0x1
10052b538: 14000006    	b	0x10052b550 <__text+0x52a550>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.buildHTTPRequest
10052b53c: a9428400    	ldp	x0, x1, [x0, #0x28]
10052b540: 97f64e84    	bl	0x1002bef50 <__text+0x2bdf50>    ; -> net/url.splitHostPort
10052b544: f100003f    	cmp	x1, #0x0
10052b548: 9a9f17e2    	cset	x2, eq
10052b54c: f9407fe0    	ldr	x0, [sp, #0xf8]
10052b550: 37000262    	tbnz	w2, #0x0, 0x10052b59c <__text+0x52a59c>
10052b554: a9401003    	ldp	x3, x4, [x0]
10052b558: f100109f    	cmp	x4, #0x4
10052b55c: 540000c1    	b.ne	0x10052b574 <__text+0x52a574>
10052b560: b9400065    	ldr	w5, [x3]
10052b564: d28e8d06    	mov	x6, #0x7468             ; =29800
10052b568: f2ae0e86    	movk	x6, #0x7074, lsl #16
10052b56c: 6b0600bf    	cmp	w5, w6
10052b570: 54000360    	b.eq	0x10052b5dc <__text+0x52a5dc>
10052b574: f100149f    	cmp	x4, #0x5
10052b578: 54000121    	b.ne	0x10052b59c <__text+0x52a59c>
10052b57c: b9400064    	ldr	w4, [x3]
10052b580: d28e8d05    	mov	x5, #0x7468             ; =29800
10052b584: f2ae0e85    	movk	x5, #0x7074, lsl #16
10052b588: 6b05009f    	cmp	w4, w5
10052b58c: 54000081    	b.ne	0x10052b59c <__text+0x52a59c>
10052b590: 39401063    	ldrb	w3, [x3, #0x4]
10052b594: 7101cc7f    	cmp	w3, #0x73
10052b598: 54000220    	b.eq	0x10052b5dc <__text+0x52a5dc>
10052b59c: b27c03e0    	orr	x0, xzr, #0x10
10052b5a0: f0003601    	adrp	x1, 0x100bee000 <_xpc_date_create_from_current+0x100bee000>
10052b5a4: 91326021    	add	x1, x1, #0xc98
10052b5a8: b24003e2    	orr	x2, xzr, #0x1
10052b5ac: 97ebcd85    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
10052b5b0: b0000323    	adrp	x3, 0x100590000 <_xpc_date_create_from_current+0x100590000>
10052b5b4: 9120a863    	add	x3, x3, #0x82a
10052b5b8: d2800224    	mov	x4, #0x11               ; =17
10052b5bc: a9001003    	stp	x3, x4, [x0]
10052b5c0: f0003a41    	adrp	x1, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
10052b5c4: 91328021    	add	x1, x1, #0xca0
10052b5c8: aa0003e2    	mov	x2, x0
10052b5cc: aa1f03e0    	mov	x0, xzr
10052b5d0: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
10052b5d4: 910643ff    	add	sp, sp, #0x190
10052b5d8: d65f03c0    	ret
10052b5dc: f9412be1    	ldr	x1, [sp, #0x250]
10052b5e0: b4000381    	cbz	x1, 0x10052b650 <__text+0x52a650>
10052b5e4: 39426023    	ldrb	w3, [x1, #0x98]
10052b5e8: 36000303    	tbz	w3, #0x0, 0x10052b648 <__text+0x52a648>
10052b5ec: f9404823    	ldr	x3, [x1, #0x90]
10052b5f0: b7f80283    	tbnz	x3, #0x3f, 0x10052b640 <__text+0x52a640>
10052b5f4: f94133e4    	ldr	x4, [sp, #0x260]
10052b5f8: eb03009f    	cmp	x4, x3
10052b5fc: 540002c0    	b.eq	0x10052b654 <__text+0x52a654>
10052b600: b27c03e0    	orr	x0, xzr, #0x10
10052b604: f0003601    	adrp	x1, 0x100bee000 <_xpc_date_create_from_current+0x100bee000>
10052b608: 91326021    	add	x1, x1, #0xc98
10052b60c: b24003e2    	orr	x2, xzr, #0x1
10052b610: 97ebcd6c    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
10052b614: f00003c3    	adrp	x3, 0x1005a6000 <_xpc_date_create_from_current+0x1005a6000>
10052b618: 91197063    	add	x3, x3, #0x65c
10052b61c: d2800564    	mov	x4, #0x2b               ; =43
10052b620: a9001003    	stp	x3, x4, [x0]
10052b624: f0003a41    	adrp	x1, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
10052b628: 91328021    	add	x1, x1, #0xca0
10052b62c: aa0003e2    	mov	x2, x0
10052b630: aa1f03e0    	mov	x0, xzr
10052b634: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
10052b638: 910643ff    	add	sp, sp, #0x190
10052b63c: d65f03c0    	ret
10052b640: f94133e4    	ldr	x4, [sp, #0x260]
10052b644: 14000004    	b	0x10052b654 <__text+0x52a654>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.buildHTTPRequest
10052b648: f94133e4    	ldr	x4, [sp, #0x260]
10052b64c: 14000002    	b	0x10052b654 <__text+0x52a654>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.buildHTTPRequest
10052b650: f94133e4    	ldr	x4, [sp, #0x260]
10052b654: b40003e1    	cbz	x1, 0x10052b6d0 <__text+0x52a6d0>
10052b658: 39426023    	ldrb	w3, [x1, #0x98]
10052b65c: 37000083    	tbnz	w3, #0x0, 0x10052b66c <__text+0x52a66c>
10052b660: aa1f03e2    	mov	x2, xzr
10052b664: aa1f03e3    	mov	x3, xzr
10052b668: 1400001c    	b	0x10052b6d8 <__text+0x52a6d8>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.buildHTTPRequest
10052b66c: d2800500    	mov	x0, #0x28               ; =40
10052b670: b00037c1    	adrp	x1, 0x100c24000 <_xpc_date_create_from_current+0x100c24000>
10052b674: 91180021    	add	x1, x1, #0x600
10052b678: b24003e2    	orr	x2, xzr, #0x1
10052b67c: 97ebcff1    	bl	0x10001f640 <__text+0x1e640>    ; -> runtime.mallocgcSmallScanNoHeaderSC5
10052b680: f94133e3    	ldr	x3, [sp, #0x260]
10052b684: f94137e4    	ldr	x4, [sp, #0x268]
10052b688: a9009003    	stp	x3, x4, [x0, #0x8]
10052b68c: 9000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052b690: b94c2363    	ldr	w3, [x27, #0xc20]
10052b694: 35000063    	cbnz	w3, 0x10052b6a0 <__text+0x52a6a0>
10052b698: f9412fe1    	ldr	x1, [sp, #0x258]
10052b69c: 14000004    	b	0x10052b6ac <__text+0x52a6ac>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.buildHTTPRequest
10052b6a0: 97ed71b0    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
10052b6a4: f9412fe1    	ldr	x1, [sp, #0x258]
10052b6a8: f9000321    	str	x1, [x25]
10052b6ac: f9000001    	str	x1, [x0]
10052b6b0: 92800001    	mov	x1, #-0x1               ; =-1
10052b6b4: a901841f    	stp	xzr, x1, [x0, #0x18]
10052b6b8: f9412be1    	ldr	x1, [sp, #0x250]
10052b6bc: f0003a42    	adrp	x2, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
10052b6c0: 91330042    	add	x2, x2, #0xcc0
10052b6c4: aa0003e3    	mov	x3, x0
10052b6c8: f9407fe0    	ldr	x0, [sp, #0xf8]
10052b6cc: 14000003    	b	0x10052b6d8 <__text+0x52a6d8>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.buildHTTPRequest
10052b6d0: aa1f03e2    	mov	x2, xzr
10052b6d4: aa1f03e3    	mov	x3, xzr
10052b6d8: f90087e3    	str	x3, [sp, #0x108]
10052b6dc: f9006be2    	str	x2, [sp, #0xd0]
10052b6e0: b4000061    	cbz	x1, 0x10052b6ec <__text+0x52a6ec>
10052b6e4: a9419424    	ldp	x4, x5, [x1, #0x18]
10052b6e8: 14000003    	b	0x10052b6f4 <__text+0x52a6f4>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.buildHTTPRequest
10052b6ec: aa1f03e5    	mov	x5, xzr
10052b6f0: aa1f03e4    	mov	x4, xzr
10052b6f4: f90073e4    	str	x4, [sp, #0xe0]
10052b6f8: f90063e5    	str	x5, [sp, #0xc0]
10052b6fc: 97f64515    	bl	0x1002bcb50 <__text+0x2bbb50>    ; -> net/url.(*URL).String
10052b700: f94073e2    	ldr	x2, [sp, #0xe0]
10052b704: f94063e3    	ldr	x3, [sp, #0xc0]
10052b708: aa0003e4    	mov	x4, x0
10052b70c: aa0103e5    	mov	x5, x1
10052b710: f9406be6    	ldr	x6, [sp, #0xd0]
10052b714: f94087e7    	ldr	x7, [sp, #0x108]
10052b718: f94123e0    	ldr	x0, [sp, #0x240]
10052b71c: f94127e1    	ldr	x1, [sp, #0x248]
10052b720: 97fa7f10    	bl	0x1003cb360 <__text+0x3ca360>    ; -> net/http.NewRequestWithContext
10052b724: b50009c1    	cbnz	x1, 0x10052b85c <__text+0x52a85c>
10052b728: f9412be1    	ldr	x1, [sp, #0x250]
10052b72c: b4000061    	cbz	x1, 0x10052b738 <__text+0x52a738>
10052b730: f9404822    	ldr	x2, [x1, #0x90]
10052b734: 14000002    	b	0x10052b73c <__text+0x52a73c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.buildHTTPRequest
10052b738: aa1f03e2    	mov	x2, xzr
10052b73c: f9007be0    	str	x0, [sp, #0xf0]
10052b740: f9002c02    	str	x2, [x0, #0x58]
10052b744: b4000061    	cbz	x1, 0x10052b750 <__text+0x52a750>
10052b748: a9438c22    	ldp	x2, x3, [x1, #0x38]
10052b74c: 14000003    	b	0x10052b758 <__text+0x52a758>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.buildHTTPRequest
10052b750: aa1f03e3    	mov	x3, xzr
10052b754: aa1f03e2    	mov	x2, xzr
10052b758: aa0203e0    	mov	x0, x2
10052b75c: aa0303e1    	mov	x1, x3
10052b760: 97ef6d10    	bl	0x100106ba0 <__text+0x105ba0>    ; -> strings.TrimSpace
10052b764: f9407be2    	ldr	x2, [sp, #0xf0]
10052b768: f9004441    	str	x1, [x2, #0x88]
10052b76c: 9000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052b770: b94c2363    	ldr	w3, [x27, #0xc20]
10052b774: 34000083    	cbz	w3, 0x10052b784 <__text+0x52a784>
10052b778: f9404043    	ldr	x3, [x2, #0x80]
10052b77c: 97ed717d    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
10052b780: a9000f20    	stp	x0, x3, [x25]
10052b784: f9004040    	str	x0, [x2, #0x80]
10052b788: b5000161    	cbnz	x1, 0x10052b7b4 <__text+0x52a7b4>
10052b78c: f9407fe1    	ldr	x1, [sp, #0xf8]
10052b790: a9428c21    	ldp	x1, x3, [x1, #0x28]
10052b794: f9004443    	str	x3, [x2, #0x88]
10052b798: 9000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052b79c: b94c2363    	ldr	w3, [x27, #0xc20]
10052b7a0: 34000083    	cbz	w3, 0x10052b7b0 <__text+0x52a7b0>
10052b7a4: f9404043    	ldr	x3, [x2, #0x80]
10052b7a8: 97ed7172    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
10052b7ac: a9000f21    	stp	x1, x3, [x25]
10052b7b0: f9004041    	str	x1, [x2, #0x80]
10052b7b4: f9412be0    	ldr	x0, [sp, #0x250]
10052b7b8: b4000060    	cbz	x0, 0x10052b7c4 <__text+0x52a7c4>
10052b7bc: f9402401    	ldr	x1, [x0, #0x48]
10052b7c0: 14000002    	b	0x10052b7c8 <__text+0x52a7c8>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.buildHTTPRequest
10052b7c4: aa1f03e1    	mov	x1, xzr
10052b7c8: aa0103e0    	mov	x0, x1
10052b7cc: 94000339    	bl	0x10052c4b0 <__text+0x52b4b0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.headersFromProto
10052b7d0: 9000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052b7d4: b94c2361    	ldr	w1, [x27, #0xc20]
10052b7d8: 35000061    	cbnz	w1, 0x10052b7e4 <__text+0x52a7e4>
10052b7dc: f9407be2    	ldr	x2, [sp, #0xf0]
10052b7e0: 14000005    	b	0x10052b7f4 <__text+0x52a7f4>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.buildHTTPRequest
10052b7e4: f9407be2    	ldr	x2, [sp, #0xf0]
10052b7e8: f9401c43    	ldr	x3, [x2, #0x38]
10052b7ec: 97ed7161    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
10052b7f0: a9000f20    	stp	x0, x3, [x25]
10052b7f4: f900c3e0    	str	x0, [sp, #0x180]
10052b7f8: f9001c40    	str	x0, [x2, #0x38]
10052b7fc: d503201f    	nop
10052b800: d503201f    	nop
10052b804: f00002c0    	adrp	x0, 0x100586000 <__text+0x585000>
10052b808: 9136dc00    	add	x0, x0, #0xdb7
10052b80c: b27e03e1    	orr	x1, xzr, #0x4
10052b810: 97f95f14    	bl	0x100383460 <__text+0x382460>    ; -> net/textproto.CanonicalMIMEHeaderKey
10052b814: aa0003e2    	mov	x2, x0
10052b818: aa0103e3    	mov	x3, x1
10052b81c: f00038e0    	adrp	x0, 0x100c4a000 <_xpc_date_create_from_current+0x100c4a000>
10052b820: 91292000    	add	x0, x0, #0xa48
10052b824: f940c3e1    	ldr	x1, [sp, #0x180]
10052b828: 97eb83fa    	bl	0x10000c810 <__text+0xb810>    ; -> runtime.mapdelete_faststr
10052b82c: f9411fe1    	ldr	x1, [sp, #0x238]
10052b830: 910443e2    	add	x2, sp, #0x110
10052b834: a9007c5f    	stp	xzr, xzr, [x2]
10052b838: a9017c5f    	stp	xzr, xzr, [x2, #0x10]
10052b83c: a9027c5f    	stp	xzr, xzr, [x2, #0x20]
10052b840: a9037c5f    	stp	xzr, xzr, [x2, #0x30]
10052b844: a9047c5f    	stp	xzr, xzr, [x2, #0x40]
10052b848: a9057c5f    	stp	xzr, xzr, [x2, #0x50]
10052b84c: f00032c0    	adrp	x0, 0x100b86000 <_xpc_date_create_from_current+0x100b86000>
10052b850: 91002000    	add	x0, x0, #0x8
10052b854: 97ebd9db    	bl	0x100021fc0 <__text+0x20fc0>    ; -> runtime.mapIterStart
10052b858: 14000008    	b	0x10052b878 <__text+0x52a878>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.buildHTTPRequest
10052b85c: aa1f03e0    	mov	x0, xzr
10052b860: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
10052b864: 910643ff    	add	sp, sp, #0x190
10052b868: d65f03c0    	ret
10052b86c: f9000002    	str	x2, [x0]
10052b870: 910443e0    	add	x0, sp, #0x110
10052b874: 97ebd9ef    	bl	0x100022030 <__text+0x21030>    ; -> runtime.mapIterNext
10052b878: a9510fe2    	ldp	x2, x3, [sp, #0x110]
10052b87c: b40005e2    	cbz	x2, 0x10052b938 <__text+0x52a938>
10052b880: a9401063    	ldp	x3, x4, [x3]
10052b884: f90067e4    	str	x4, [sp, #0xc8]
10052b888: f90077e3    	str	x3, [sp, #0xe8]
10052b88c: a9400440    	ldp	x0, x1, [x2]
10052b890: f9407be2    	ldr	x2, [sp, #0xf0]
10052b894: f9401c42    	ldr	x2, [x2, #0x38]
10052b898: f90083e2    	str	x2, [sp, #0x100]
10052b89c: d503201f    	nop
10052b8a0: 97f95ef0    	bl	0x100383460 <__text+0x382460>    ; -> net/textproto.CanonicalMIMEHeaderKey
10052b8a4: f900bfe0    	str	x0, [sp, #0x178]
10052b8a8: f9006fe1    	str	x1, [sp, #0xd8]
10052b8ac: b27c03e0    	orr	x0, xzr, #0x10
10052b8b0: f0003141    	adrp	x1, 0x100b56000 <_xpc_date_create_from_current+0x100b56000>
10052b8b4: 9126c021    	add	x1, x1, #0x9b0
10052b8b8: b24003e2    	orr	x2, xzr, #0x1
10052b8bc: 97ebccc1    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
10052b8c0: f94067e2    	ldr	x2, [sp, #0xc8]
10052b8c4: f9000402    	str	x2, [x0, #0x8]
10052b8c8: 9000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052b8cc: b94c2362    	ldr	w2, [x27, #0xc20]
10052b8d0: 35000062    	cbnz	w2, 0x10052b8dc <__text+0x52a8dc>
10052b8d4: f94077e4    	ldr	x4, [sp, #0xe8]
10052b8d8: 14000004    	b	0x10052b8e8 <__text+0x52a8e8>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.buildHTTPRequest
10052b8dc: 97ed7121    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
10052b8e0: f94077e4    	ldr	x4, [sp, #0xe8]
10052b8e4: f9000324    	str	x4, [x25]
10052b8e8: f900bbe0    	str	x0, [sp, #0x170]
10052b8ec: f9000004    	str	x4, [x0]
10052b8f0: f00038e0    	adrp	x0, 0x100c4a000 <_xpc_date_create_from_current+0x100c4a000>
10052b8f4: 91292000    	add	x0, x0, #0xa48
10052b8f8: f94083e1    	ldr	x1, [sp, #0x100]
10052b8fc: f940bfe2    	ldr	x2, [sp, #0x178]
10052b900: f9406fe3    	ldr	x3, [sp, #0xd8]
10052b904: 97eb828b    	bl	0x10000c330 <__text+0xb330>    ; -> runtime.mapassign_faststr
10052b908: b24003e4    	orr	x4, xzr, #0x1
10052b90c: a9009004    	stp	x4, x4, [x0, #0x8]
10052b910: 9000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052b914: b94c2364    	ldr	w4, [x27, #0xc20]
10052b918: 35000064    	cbnz	w4, 0x10052b924 <__text+0x52a924>
10052b91c: f940bbe2    	ldr	x2, [sp, #0x170]
10052b920: 17ffffd3    	b	0x10052b86c <__text+0x52a86c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.buildHTTPRequest
10052b924: f9400001    	ldr	x1, [x0]
10052b928: 97ed7112    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
10052b92c: f940bbe2    	ldr	x2, [sp, #0x170]
10052b930: a9000722    	stp	x2, x1, [x25]
10052b934: 17ffffce    	b	0x10052b86c <__text+0x52a86c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.buildHTTPRequest
10052b938: f9412be0    	ldr	x0, [sp, #0x250]
10052b93c: b4000060    	cbz	x0, 0x10052b948 <__text+0x52a948>
10052b940: a9450400    	ldp	x0, x1, [x0, #0x50]
10052b944: 14000003    	b	0x10052b950 <__text+0x52a950>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.buildHTTPRequest
10052b948: aa1f03e1    	mov	x1, xzr
10052b94c: aa1f03e0    	mov	x0, xzr
10052b950: 910023e2    	add	x2, sp, #0x8
10052b954: 910663e3    	add	x3, sp, #0x198
10052b958: ad404470    	ldp	q16, q17, [x3]
10052b95c: ad004450    	stp	q16, q17, [x2]
10052b960: ad414470    	ldp	q16, q17, [x3, #0x20]
10052b964: ad014450    	stp	q16, q17, [x2, #0x20]
10052b968: ad424470    	ldp	q16, q17, [x3, #0x40]
10052b96c: ad024450    	stp	q16, q17, [x2, #0x40]
10052b970: ad434470    	ldp	q16, q17, [x3, #0x60]
10052b974: ad034450    	stp	q16, q17, [x2, #0x60]
10052b978: ad444470    	ldp	q16, q17, [x3, #0x80]
10052b97c: ad044450    	stp	q16, q17, [x2, #0x80]
10052b980: f9405079    	ldr	x25, [x3, #0xa0]
10052b984: f9005059    	str	x25, [x2, #0xa0]
10052b988: 97ffa076    	bl	0x100513b60 <__text+0x512b60>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.Config.ResolveProxy
10052b98c: b40000e3    	cbz	x3, 0x10052b9a8 <__text+0x52a9a8>
10052b990: aa1f03e0    	mov	x0, xzr
10052b994: aa0303e1    	mov	x1, x3
10052b998: aa0403e2    	mov	x2, x4
10052b99c: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
10052b9a0: 910643ff    	add	sp, sp, #0x190
10052b9a4: d65f03c0    	ret
10052b9a8: f9407be0    	ldr	x0, [sp, #0xf0]
10052b9ac: aa1f03e1    	mov	x1, xzr
10052b9b0: aa1f03e2    	mov	x2, xzr
10052b9b4: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
10052b9b8: 910643ff    	add	sp, sp, #0x190
10052b9bc: d65f03c0    	ret
10052b9c0: a90b07e0    	stp	x0, x1, [sp, #0xb0]
10052b9c4: a90c0fe2    	stp	x2, x3, [sp, #0xc0]
10052b9c8: a90d17e4    	stp	x4, x5, [sp, #0xd0]
10052b9cc: aa1e03e3    	mov	x3, x30
10052b9d0: 97ed6958    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
10052b9d4: a94b07e0    	ldp	x0, x1, [sp, #0xb0]
10052b9d8: a94c0fe2    	ldp	x2, x3, [sp, #0xc0]
10052b9dc: a94d17e4    	ldp	x4, x5, [sp, #0xd0]
10052b9e0: 17fffea0    	b	0x10052b460 <__text+0x52a460>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.buildHTTPRequest
		...
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.websocketURL
RANGE: 0x10052b9f0-0x10052bc30
===============================================================

0000000100001000 <__text>:
10052b9f0: f9400b90    	ldr	x16, [x28, #0x10]
10052b9f4: eb3063ff    	cmp	sp, x16
10052b9f8: 540010e9    	b.ls	0x10052bc14 <__text+0x52ac14>
10052b9fc: f81b0ffe    	str	x30, [sp, #-0x50]!
10052ba00: f81f83fd    	stur	x29, [sp, #-0x8]
10052ba04: d10023fd    	sub	x29, sp, #0x8
10052ba08: f9002fe0    	str	x0, [sp, #0x58]
10052ba0c: 97ef6c65    	bl	0x100106ba0 <__text+0x105ba0>    ; -> strings.TrimSpace
10052ba10: 97f63ea8    	bl	0x1002bb4b0 <__text+0x2ba4b0>    ; -> net/url.Parse
10052ba14: b50000a1    	cbnz	x1, 0x10052ba28 <__text+0x52aa28>
10052ba18: f9001be0    	str	x0, [sp, #0x30]
10052ba1c: a9428400    	ldp	x0, x1, [x0, #0x28]
10052ba20: 97f64d4c    	bl	0x1002bef50 <__text+0x2bdf50>    ; -> net/url.splitHostPort
10052ba24: b5000241    	cbnz	x1, 0x10052ba6c <__text+0x52aa6c>
10052ba28: b27c03e0    	orr	x0, xzr, #0x10
10052ba2c: f0003601    	adrp	x1, 0x100bee000 <_xpc_date_create_from_current+0x100bee000>
10052ba30: 91326021    	add	x1, x1, #0xc98
10052ba34: b24003e2    	orr	x2, xzr, #0x1
10052ba38: 97ebcc62    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
10052ba3c: f0000323    	adrp	x3, 0x100592000 <_xpc_date_create_from_current+0x100592000>
10052ba40: 9138d063    	add	x3, x3, #0xe34
10052ba44: d2800284    	mov	x4, #0x14               ; =20
10052ba48: a9001003    	stp	x3, x4, [x0]
10052ba4c: aa1f03e1    	mov	x1, xzr
10052ba50: f0003a42    	adrp	x2, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
10052ba54: 91328042    	add	x2, x2, #0xca0
10052ba58: aa0003e3    	mov	x3, x0
10052ba5c: aa1f03e0    	mov	x0, xzr
10052ba60: f85f83fd    	ldur	x29, [sp, #-0x8]
10052ba64: f84507fe    	ldr	x30, [sp], #0x50
10052ba68: d65f03c0    	ret
10052ba6c: f9401be2    	ldr	x2, [sp, #0x30]
10052ba70: a9400440    	ldp	x0, x1, [x2]
10052ba74: 97ef6933    	bl	0x100105f40 <__text+0x104f40>    ; -> strings.ToLower
10052ba78: f1000c3f    	cmp	x1, #0x3
10052ba7c: 5400026c    	b.gt	0x10052bac8 <__text+0x52aac8>
10052ba80: f100083f    	cmp	x1, #0x2
10052ba84: 540000c1    	b.ne	0x10052ba9c <__text+0x52aa9c>
10052ba88: 79400002    	ldrh	w2, [x0]
10052ba8c: d28e6ee3    	mov	x3, #0x7377             ; =29559
10052ba90: 6b03005f    	cmp	w2, w3
10052ba94: 54000160    	b.eq	0x10052bac0 <__text+0x52aac0>
10052ba98: 1400003c    	b	0x10052bb88 <__text+0x52ab88>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.websocketURL
10052ba9c: f1000c3f    	cmp	x1, #0x3
10052baa0: 54000741    	b.ne	0x10052bb88 <__text+0x52ab88>
10052baa4: 79400002    	ldrh	w2, [x0]
10052baa8: d28e6ee3    	mov	x3, #0x7377             ; =29559
10052baac: 6b03005f    	cmp	w2, w3
10052bab0: 540006c1    	b.ne	0x10052bb88 <__text+0x52ab88>
10052bab4: 39400802    	ldrb	w2, [x0, #0x2]
10052bab8: 7101cc5f    	cmp	w2, #0x73
10052babc: 54000661    	b.ne	0x10052bb88 <__text+0x52ab88>
10052bac0: f9401be0    	ldr	x0, [sp, #0x30]
10052bac4: 1400002b    	b	0x10052bb70 <__text+0x52ab70>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.websocketURL
10052bac8: f100103f    	cmp	x1, #0x4
10052bacc: 54000261    	b.ne	0x10052bb18 <__text+0x52ab18>
10052bad0: b9400002    	ldr	w2, [x0]
10052bad4: d28e8d03    	mov	x3, #0x7468             ; =29800
10052bad8: f2ae0e83    	movk	x3, #0x7074, lsl #16
10052badc: 6b03005f    	cmp	w2, w3
10052bae0: 54000541    	b.ne	0x10052bb88 <__text+0x52ab88>
10052bae4: b27f03e1    	orr	x1, xzr, #0x2
10052bae8: f9401be0    	ldr	x0, [sp, #0x30]
10052baec: f9000401    	str	x1, [x0, #0x8]
10052baf0: 9000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052baf4: b94c2361    	ldr	w1, [x27, #0xc20]
10052baf8: 34000081    	cbz	w1, 0x10052bb08 <__text+0x52ab08>
10052bafc: f9400001    	ldr	x1, [x0]
10052bb00: 97ed7098    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
10052bb04: f9000321    	str	x1, [x25]
10052bb08: f00002c1    	adrp	x1, 0x100586000 <__text+0x585000>
10052bb0c: 91242021    	add	x1, x1, #0x908
10052bb10: f9000001    	str	x1, [x0]
10052bb14: 14000017    	b	0x10052bb70 <__text+0x52ab70>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.websocketURL
10052bb18: f100143f    	cmp	x1, #0x5
10052bb1c: 54000361    	b.ne	0x10052bb88 <__text+0x52ab88>
10052bb20: b9400002    	ldr	w2, [x0]
10052bb24: d28e8d03    	mov	x3, #0x7468             ; =29800
10052bb28: f2ae0e83    	movk	x3, #0x7074, lsl #16
10052bb2c: 6b03005f    	cmp	w2, w3
10052bb30: 540002c1    	b.ne	0x10052bb88 <__text+0x52ab88>
10052bb34: 39401002    	ldrb	w2, [x0, #0x4]
10052bb38: 7101cc5f    	cmp	w2, #0x73
10052bb3c: 54000261    	b.ne	0x10052bb88 <__text+0x52ab88>
10052bb40: b24007e1    	orr	x1, xzr, #0x3
10052bb44: f9401be0    	ldr	x0, [sp, #0x30]
10052bb48: f9000401    	str	x1, [x0, #0x8]
10052bb4c: 9000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052bb50: b94c2361    	ldr	w1, [x27, #0xc20]
10052bb54: 34000081    	cbz	w1, 0x10052bb64 <__text+0x52ab64>
10052bb58: f9400001    	ldr	x1, [x0]
10052bb5c: 97ed7081    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
10052bb60: f9000321    	str	x1, [x25]
10052bb64: f00002c1    	adrp	x1, 0x100586000 <__text+0x585000>
10052bb68: 912b4021    	add	x1, x1, #0xad0
10052bb6c: f9000001    	str	x1, [x0]
10052bb70: 97f643f8    	bl	0x1002bcb50 <__text+0x2bbb50>    ; -> net/url.(*URL).String
10052bb74: aa1f03e2    	mov	x2, xzr
10052bb78: aa1f03e3    	mov	x3, xzr
10052bb7c: f85f83fd    	ldur	x29, [sp, #-0x8]
10052bb80: f84507fe    	ldr	x30, [sp], #0x50
10052bb84: d65f03c0    	ret
10052bb88: a903ffff    	stp	xzr, xzr, [sp, #0x38]
10052bb8c: f9401be2    	ldr	x2, [sp, #0x30]
10052bb90: a9400440    	ldp	x0, x1, [x2]
10052bb94: 97ed4af3    	bl	0x10007e760 <__text+0x7d760>    ; -> runtime.convTstring
10052bb98: d0003502    	adrp	x2, 0x100bcd000 <_xpc_date_create_from_current+0x100bcd000>
10052bb9c: 91114042    	add	x2, x2, #0x450
10052bba0: a90383e2    	stp	x2, x0, [sp, #0x38]
10052bba4: b00003a0    	adrp	x0, 0x1005a0000 <_xpc_date_create_from_current+0x1005a0000>
10052bba8: 911e0800    	add	x0, x0, #0x782
10052bbac: d2800481    	mov	x1, #0x24               ; =36
10052bbb0: 9100e3e2    	add	x2, sp, #0x38
10052bbb4: b24003e3    	orr	x3, xzr, #0x1
10052bbb8: aa0303e4    	mov	x4, x3
10052bbbc: 97ef1ab1    	bl	0x1000f2680 <__text+0xf1680>    ; -> fmt.errorf
10052bbc0: b50001c0    	cbnz	x0, 0x10052bbf8 <__text+0x52abf8>
10052bbc4: d503201f    	nop
10052bbc8: b27c03e0    	orr	x0, xzr, #0x10
10052bbcc: f0003601    	adrp	x1, 0x100bee000 <_xpc_date_create_from_current+0x100bee000>
10052bbd0: 91326021    	add	x1, x1, #0xc98
10052bbd4: b24003e2    	orr	x2, xzr, #0x1
10052bbd8: 97ebcbfa    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
10052bbdc: b00003a3    	adrp	x3, 0x1005a0000 <_xpc_date_create_from_current+0x1005a0000>
10052bbe0: 911e0863    	add	x3, x3, #0x782
10052bbe4: d2800484    	mov	x4, #0x24               ; =36
10052bbe8: a9001003    	stp	x3, x4, [x0]
10052bbec: aa0003e1    	mov	x1, x0
10052bbf0: f0003a40    	adrp	x0, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
10052bbf4: 91328000    	add	x0, x0, #0xca0
10052bbf8: aa0003e2    	mov	x2, x0
10052bbfc: aa0103e3    	mov	x3, x1
10052bc00: aa1f03e0    	mov	x0, xzr
10052bc04: aa1f03e1    	mov	x1, xzr
10052bc08: f85f83fd    	ldur	x29, [sp, #-0x8]
10052bc0c: f84507fe    	ldr	x30, [sp], #0x50
10052bc10: d65f03c0    	ret
10052bc14: a90087e0    	stp	x0, x1, [sp, #0x8]
10052bc18: aa1e03e3    	mov	x3, x30
10052bc1c: 97ed68c5    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
10052bc20: a94087e0    	ldp	x0, x1, [sp, #0x8]
10052bc24: 17ffff73    	b	0x10052b9f0 <__text+0x52a9f0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.websocketURL
		...
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.parseEvent
RANGE: 0x10052bc30-0x10052bdd0
===============================================================

0000000100001000 <__text>:
10052bc30: f9400b90    	ldr	x16, [x28, #0x10]
10052bc34: eb3063ff    	cmp	sp, x16
10052bc38: 54000be9    	b.ls	0x10052bdb4 <__text+0x52adb4>
10052bc3c: f8190ffe    	str	x30, [sp, #-0x70]!
10052bc40: f81f83fd    	stur	x29, [sp, #-0x8]
10052bc44: d10023fd    	sub	x29, sp, #0x8
10052bc48: f90047e2    	str	x2, [sp, #0x88]
10052bc4c: f90043e1    	str	x1, [sp, #0x80]
10052bc50: f9003fe0    	str	x0, [sp, #0x78]
10052bc54: b27b03e0    	orr	x0, xzr, #0x20
10052bc58: 900032e1    	adrp	x1, 0x100b87000 <_xpc_date_create_from_current+0x100b87000>
10052bc5c: 91140021    	add	x1, x1, #0x500
10052bc60: b24003e2    	orr	x2, xzr, #0x1
10052bc64: 97ebcda3    	bl	0x10001f2f0 <__text+0x1e2f0>    ; -> runtime.mallocgcSmallScanNoHeaderSC4
10052bc68: f90033e0    	str	x0, [sp, #0x60]
10052bc6c: f0003a43    	adrp	x3, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
10052bc70: 91338063    	add	x3, x3, #0xce0
10052bc74: 90003e44    	adrp	x4, 0x100cf3000 <_xpc_date_create_from_current+0x100cf3000>
10052bc78: 91218084    	add	x4, x4, #0x860
10052bc7c: a90513e3    	stp	x3, x4, [sp, #0x50]
10052bc80: f94043e1    	ldr	x1, [sp, #0x80]
10052bc84: f94047e2    	ldr	x2, [sp, #0x88]
10052bc88: 900030e3    	adrp	x3, 0x100b47000 <_xpc_date_create_from_current+0x100b47000>
10052bc8c: 9121e063    	add	x3, x3, #0x878
10052bc90: aa0003e4    	mov	x4, x0
10052bc94: 910143e5    	add	x5, sp, #0x50
10052bc98: b24003e6    	orr	x6, xzr, #0x1
10052bc9c: aa0603e7    	mov	x7, x6
10052bca0: f9403fe0    	ldr	x0, [sp, #0x78]
10052bca4: 97f135af    	bl	0x100179360 <__text+0x178360>    ; -> encoding/json/v2.Unmarshal
10052bca8: b5000600    	cbnz	x0, 0x10052bd68 <__text+0x52ad68>
10052bcac: f94033e2    	ldr	x2, [sp, #0x60]
10052bcb0: a9400440    	ldp	x0, x1, [x2]
10052bcb4: 97ef6bbb    	bl	0x100106ba0 <__text+0x105ba0>    ; -> strings.TrimSpace
10052bcb8: f94033e2    	ldr	x2, [sp, #0x60]
10052bcbc: f9000441    	str	x1, [x2, #0x8]
10052bcc0: 9000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052bcc4: b94c2363    	ldr	w3, [x27, #0xc20]
10052bcc8: 34000083    	cbz	w3, 0x10052bcd8 <__text+0x52acd8>
10052bccc: f9400043    	ldr	x3, [x2]
10052bcd0: 97ed7028    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
10052bcd4: a9000f20    	stp	x0, x3, [x25]
10052bcd8: f9000040    	str	x0, [x2]
10052bcdc: b5000281    	cbnz	x1, 0x10052bd2c <__text+0x52ad2c>
10052bce0: b27c03e0    	orr	x0, xzr, #0x10
10052bce4: f0003601    	adrp	x1, 0x100bee000 <_xpc_date_create_from_current+0x100bee000>
10052bce8: 91326021    	add	x1, x1, #0xc98
10052bcec: b24003e2    	orr	x2, xzr, #0x1
10052bcf0: 97ebcbb4    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
10052bcf4: f0000383    	adrp	x3, 0x10059e000 <_xpc_date_create_from_current+0x10059e000>
10052bcf8: 9138d863    	add	x3, x3, #0xe36
10052bcfc: d2800444    	mov	x4, #0x22               ; =34
10052bd00: a9001003    	stp	x3, x4, [x0]
10052bd04: aa1f03e1    	mov	x1, xzr
10052bd08: aa1f03e2    	mov	x2, xzr
10052bd0c: aa1f03e3    	mov	x3, xzr
10052bd10: f0003a44    	adrp	x4, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
10052bd14: 91328084    	add	x4, x4, #0xca0
10052bd18: aa0003e5    	mov	x5, x0
10052bd1c: aa1f03e0    	mov	x0, xzr
10052bd20: f85f83fd    	ldur	x29, [sp, #-0x8]
10052bd24: f84707fe    	ldr	x30, [sp], #0x70
10052bd28: d65f03c0    	ret
10052bd2c: a9410440    	ldp	x0, x1, [x2, #0x10]
10052bd30: 97ef6b9c    	bl	0x100106ba0 <__text+0x105ba0>    ; -> strings.TrimSpace
10052bd34: f94033e2    	ldr	x2, [sp, #0x60]
10052bd38: a9400c42    	ldp	x2, x3, [x2]
10052bd3c: aa1f03e4    	mov	x4, xzr
10052bd40: aa1f03e5    	mov	x5, xzr
10052bd44: aa0003e6    	mov	x6, x0
10052bd48: aa0203e0    	mov	x0, x2
10052bd4c: aa0103e7    	mov	x7, x1
10052bd50: aa0303e1    	mov	x1, x3
10052bd54: aa0603e2    	mov	x2, x6
10052bd58: aa0703e3    	mov	x3, x7
10052bd5c: f85f83fd    	ldur	x29, [sp, #-0x8]
10052bd60: f84707fe    	ldr	x30, [sp], #0x70
10052bd64: d65f03c0    	ret
10052bd68: b27c03e0    	orr	x0, xzr, #0x10
10052bd6c: f0003601    	adrp	x1, 0x100bee000 <_xpc_date_create_from_current+0x100bee000>
10052bd70: 91326021    	add	x1, x1, #0xc98
10052bd74: b24003e2    	orr	x2, xzr, #0x1
10052bd78: 97ebcb92    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
10052bd7c: 900003c3    	adrp	x3, 0x1005a3000 <_xpc_date_create_from_current+0x1005a3000>
10052bd80: 913f0863    	add	x3, x3, #0xfc2
10052bd84: d2800504    	mov	x4, #0x28               ; =40
10052bd88: a9001003    	stp	x3, x4, [x0]
10052bd8c: aa1f03e1    	mov	x1, xzr
10052bd90: aa1f03e2    	mov	x2, xzr
10052bd94: aa1f03e3    	mov	x3, xzr
10052bd98: f0003a44    	adrp	x4, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
10052bd9c: 91328084    	add	x4, x4, #0xca0
10052bda0: aa0003e5    	mov	x5, x0
10052bda4: aa1f03e0    	mov	x0, xzr
10052bda8: f85f83fd    	ldur	x29, [sp, #-0x8]
10052bdac: f84707fe    	ldr	x30, [sp], #0x70
10052bdb0: d65f03c0    	ret
10052bdb4: a90087e0    	stp	x0, x1, [sp, #0x8]
10052bdb8: f9000fe2    	str	x2, [sp, #0x18]
10052bdbc: aa1e03e3    	mov	x3, x30
10052bdc0: 97ed685c    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
10052bdc4: a94087e0    	ldp	x0, x1, [sp, #0x8]
10052bdc8: f9400fe2    	ldr	x2, [sp, #0x18]
10052bdcc: 17ffff99    	b	0x10052bc30 <__text+0x52ac30>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.parseEvent
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.sendSSEEvent
RANGE: 0x10052bdd0-0x10052bfb0
===============================================================

0000000100001000 <__text>:
10052bdd0: f9400b90    	ldr	x16, [x28, #0x10]
10052bdd4: eb3063ff    	cmp	sp, x16
10052bdd8: 54000d89    	b.ls	0x10052bf88 <__text+0x52af88>
10052bddc: f8180ffe    	str	x30, [sp, #-0x80]!
10052bde0: f81f83fd    	stur	x29, [sp, #-0x8]
10052bde4: d10023fd    	sub	x29, sp, #0x8
10052bde8: f9005be5    	str	x5, [sp, #0xb0]
10052bdec: f90047e0    	str	x0, [sp, #0x88]
10052bdf0: f90053e3    	str	x3, [sp, #0xa0]
10052bdf4: f9004fe2    	str	x2, [sp, #0x98]
10052bdf8: f9004be1    	str	x1, [sp, #0x90]
10052bdfc: 91002062    	add	x2, x3, #0x8
10052be00: f90033e2    	str	x2, [sp, #0x60]
10052be04: d0003500    	adrp	x0, 0x100bcd000 <_xpc_date_create_from_current+0x100bcd000>
10052be08: 91134000    	add	x0, x0, #0x4d0
10052be0c: aa1f03e1    	mov	x1, xzr
10052be10: 97ed5d58    	bl	0x100083370 <__text+0x82370>    ; -> runtime.makeslice
10052be14: d28c2c83    	mov	x3, #0x6164             ; =24932
10052be18: f2ac2e83    	movk	x3, #0x6174, lsl #16
10052be1c: b9000003    	str	w3, [x0]
10052be20: d2840743    	mov	x3, #0x203a             ; =8250
10052be24: 79000803    	strh	w3, [x0, #0x4]
10052be28: f94053e3    	ldr	x3, [sp, #0xa0]
10052be2c: 91001861    	add	x1, x3, #0x6
10052be30: f94033e2    	ldr	x2, [sp, #0x60]
10052be34: eb02003f    	cmp	x1, x2
10052be38: 540000a9    	b.ls	0x10052be4c <__text+0x52ae4c>
10052be3c: d0003504    	adrp	x4, 0x100bcd000 <_xpc_date_create_from_current+0x100bcd000>
10052be40: 91134084    	add	x4, x4, #0x4d0
10052be44: 97ed5d7f    	bl	0x100083440 <__text+0x82440>    ; -> runtime.growslice
10052be48: f94053e3    	ldr	x3, [sp, #0xa0]
10052be4c: f9002fe1    	str	x1, [sp, #0x58]
10052be50: f90037e0    	str	x0, [sp, #0x68]
10052be54: f90033e2    	str	x2, [sp, #0x60]
10052be58: 91001800    	add	x0, x0, #0x6
10052be5c: f9404fe1    	ldr	x1, [sp, #0x98]
10052be60: aa0303e2    	mov	x2, x3
10052be64: 97ed70fb    	bl	0x100088250 <__text+0x87250>    ; -> runtime.memmove
10052be68: f9402fe3    	ldr	x3, [sp, #0x58]
10052be6c: 91000861    	add	x1, x3, #0x2
10052be70: f94033e2    	ldr	x2, [sp, #0x60]
10052be74: eb01005f    	cmp	x2, x1
10052be78: 54000063    	b.lo	0x10052be84 <__text+0x52ae84>
10052be7c: f94037e0    	ldr	x0, [sp, #0x68]
10052be80: 14000006    	b	0x10052be98 <__text+0x52ae98>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.sendSSEEvent
10052be84: f94037e0    	ldr	x0, [sp, #0x68]
10052be88: b27f03e3    	orr	x3, xzr, #0x2
10052be8c: d0003504    	adrp	x4, 0x100bcd000 <_xpc_date_create_from_current+0x100bcd000>
10052be90: 91134084    	add	x4, x4, #0x4d0
10052be94: 97ed5d6b    	bl	0x100083440 <__text+0x82440>    ; -> runtime.growslice
10052be98: f90037e0    	str	x0, [sp, #0x68]
10052be9c: f9002fe1    	str	x1, [sp, #0x58]
10052bea0: f90033e2    	str	x2, [sp, #0x60]
10052bea4: d1000823    	sub	x3, x1, #0x2
10052bea8: d2814144    	mov	x4, #0xa0a              ; =2570
10052beac: 78236804    	strh	w4, [x0, x3]
10052beb0: b27d07e0    	orr	x0, xzr, #0x18
10052beb4: d0003601    	adrp	x1, 0x100bed000 <_xpc_date_create_from_current+0x100bed000>
10052beb8: 913a2021    	add	x1, x1, #0xe88
10052bebc: b24003e2    	orr	x2, xzr, #0x1
10052bec0: 97ebcc14    	bl	0x10001ef10 <__text+0x1df10>    ; -> runtime.mallocgcSmallScanNoHeaderSC3
10052bec4: f9402fe3    	ldr	x3, [sp, #0x58]
10052bec8: f94033e4    	ldr	x4, [sp, #0x60]
10052becc: a9009003    	stp	x3, x4, [x0, #0x8]
10052bed0: 9000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052bed4: b94c2364    	ldr	w4, [x27, #0xc20]
10052bed8: 35000064    	cbnz	w4, 0x10052bee4 <__text+0x52aee4>
10052bedc: f94037e4    	ldr	x4, [sp, #0x68]
10052bee0: 14000004    	b	0x10052bef0 <__text+0x52aef0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.sendSSEEvent
10052bee4: 97ed6f9f    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
10052bee8: f94037e4    	ldr	x4, [sp, #0x68]
10052beec: f9000324    	str	x4, [x25]
10052bef0: f9003be0    	str	x0, [sp, #0x70]
10052bef4: f9000004    	str	x4, [x0]
10052bef8: b27d0be0    	orr	x0, xzr, #0x38
10052befc: b0003841    	adrp	x1, 0x100c34000 <_xpc_date_create_from_current+0x100c34000>
10052bf00: 91264021    	add	x1, x1, #0x990
10052bf04: b24003e2    	orr	x2, xzr, #0x1
10052bf08: 97ebcec6    	bl	0x10001fa20 <__text+0x1ea20>    ; -> runtime.mallocgcSmallScanNoHeaderSC6
10052bf0c: f0003a43    	adrp	x3, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
10052bf10: 91270063    	add	x3, x3, #0x9c0
10052bf14: f9000403    	str	x3, [x0, #0x8]
10052bf18: 9000401b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052bf1c: b94c2363    	ldr	w3, [x27, #0xc20]
10052bf20: 35000063    	cbnz	w3, 0x10052bf2c <__text+0x52af2c>
10052bf24: f9403be2    	ldr	x2, [sp, #0x70]
10052bf28: 14000004    	b	0x10052bf38 <__text+0x52af38>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.sendSSEEvent
10052bf2c: 97ed6f8d    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
10052bf30: f9403be2    	ldr	x2, [sp, #0x70]
10052bf34: f9000322    	str	x2, [x25]
10052bf38: f9000802    	str	x2, [x0, #0x10]
10052bf3c: f94047e2    	ldr	x2, [sp, #0x88]
10052bf40: f9401842    	ldr	x2, [x2, #0x30]
10052bf44: aa0003e1    	mov	x1, x0
10052bf48: f9404be0    	ldr	x0, [sp, #0x90]
10052bf4c: d63f0040    	blr	x2
10052bf50: b4000080    	cbz	x0, 0x10052bf60 <__text+0x52af60>
10052bf54: f85f83fd    	ldur	x29, [sp, #-0x8]
10052bf58: f84807fe    	ldr	x30, [sp], #0x80
10052bf5c: d65f03c0    	ret
10052bf60: f9405be2    	ldr	x2, [sp, #0xb0]
10052bf64: f9400043    	ldr	x3, [x2]
10052bf68: f9402fe4    	ldr	x4, [sp, #0x58]
10052bf6c: 8b040063    	add	x3, x3, x4
10052bf70: f9000043    	str	x3, [x2]
10052bf74: aa1f03e0    	mov	x0, xzr
10052bf78: aa1f03e1    	mov	x1, xzr
10052bf7c: f85f83fd    	ldur	x29, [sp, #-0x8]
10052bf80: f84807fe    	ldr	x30, [sp], #0x80
10052bf84: d65f03c0    	ret
10052bf88: a90087e0    	stp	x0, x1, [sp, #0x8]
10052bf8c: a9018fe2    	stp	x2, x3, [sp, #0x18]
10052bf90: a90297e4    	stp	x4, x5, [sp, #0x28]
10052bf94: aa1e03e3    	mov	x3, x30
10052bf98: 97ed67e6    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
10052bf9c: a94087e0    	ldp	x0, x1, [sp, #0x8]
10052bfa0: a9418fe2    	ldp	x2, x3, [sp, #0x18]
10052bfa4: a94297e4    	ldp	x4, x5, [sp, #0x28]
10052bfa8: 17ffff8a    	b	0x10052bdd0 <__text+0x52add0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.sendSSEEvent
10052bfac: 00000000    	udf	#0x0
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.sendEnd
RANGE: 0x10052bfb0-0x10052c0f0
===============================================================

0000000100001000 <__text>:
10052bfb0: f9400b90    	ldr	x16, [x28, #0x10]
10052bfb4: eb3063ff    	cmp	sp, x16
10052bfb8: 540008a9    	b.ls	0x10052c0cc <__text+0x52b0cc>
10052bfbc: f81b0ffe    	str	x30, [sp, #-0x50]!
10052bfc0: f81f83fd    	stur	x29, [sp, #-0x8]
10052bfc4: d10023fd    	sub	x29, sp, #0x8
10052bfc8: f90043e5    	str	x5, [sp, #0x80]
10052bfcc: f90037e2    	str	x2, [sp, #0x68]
10052bfd0: f9002fe0    	str	x0, [sp, #0x58]
10052bfd4: f90033e1    	str	x1, [sp, #0x60]
10052bfd8: aa0303e0    	mov	x0, x3
10052bfdc: aa0403e1    	mov	x1, x4
10052bfe0: aa0503e2    	mov	x2, x5
10052bfe4: 97ee9ddf    	bl	0x1000d3760 <__text+0xd2760>    ; -> time.Since
10052bfe8: d2869b63    	mov	x3, #0x34db             ; =13531
10052bfec: f2baf6c3    	movk	x3, #0xd7b6, lsl #16
10052bff0: f2dbd043    	movk	x3, #0xde82, lsl #32
10052bff4: f2e86363    	movk	x3, #0x431b, lsl #48
10052bff8: 9b437c03    	smulh	x3, x0, x3
10052bffc: 9352fc63    	asr	x3, x3, #18
10052c000: cb80fc63    	sub	x3, x3, x0, asr #63
10052c004: f9001fe3    	str	x3, [sp, #0x38]
10052c008: b27d03e0    	orr	x0, xzr, #0x8
10052c00c: b0003601    	adrp	x1, 0x100bed000 <_xpc_date_create_from_current+0x100bed000>
10052c010: 91384021    	add	x1, x1, #0xe10
10052c014: b24003e2    	orr	x2, xzr, #0x1
10052c018: 97ebca56    	bl	0x10001e970 <__text+0x1d970>    ; -> runtime.mallocgcSmallScanNoHeaderSC1
10052c01c: f90023e0    	str	x0, [sp, #0x40]
10052c020: b27d0be0    	orr	x0, xzr, #0x38
10052c024: 900038a1    	adrp	x1, 0x100c40000 <_xpc_date_create_from_current+0x100c40000>
10052c028: 91050021    	add	x1, x1, #0x140
10052c02c: b24003e2    	orr	x2, xzr, #0x1
10052c030: 97ebce7c    	bl	0x10001fa20 <__text+0x1ea20>    ; -> runtime.mallocgcSmallScanNoHeaderSC6
10052c034: f94037e3    	ldr	x3, [sp, #0x68]
10052c038: f9401fe4    	ldr	x4, [sp, #0x38]
10052c03c: a9009003    	stp	x3, x4, [x0, #0x8]
10052c040: f0003ffb    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052c044: b94c2363    	ldr	w3, [x27, #0xc20]
10052c048: 35000063    	cbnz	w3, 0x10052c054 <__text+0x52b054>
10052c04c: f94023e3    	ldr	x3, [sp, #0x40]
10052c050: 14000005    	b	0x10052c064 <__text+0x52b064>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.sendEnd
10052c054: f94023e3    	ldr	x3, [sp, #0x40]
10052c058: f9400064    	ldr	x4, [x3]
10052c05c: 97ed6f45    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
10052c060: a9001320    	stp	x0, x4, [x25]
10052c064: f9000060    	str	x0, [x3]
10052c068: b27d0be0    	orr	x0, xzr, #0x38
10052c06c: 90003841    	adrp	x1, 0x100c34000 <_xpc_date_create_from_current+0x100c34000>
10052c070: 91264021    	add	x1, x1, #0x990
10052c074: b24003e2    	orr	x2, xzr, #0x1
10052c078: 97ebce6a    	bl	0x10001fa20 <__text+0x1ea20>    ; -> runtime.mallocgcSmallScanNoHeaderSC6
10052c07c: d0003a43    	adrp	x3, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
10052c080: 91268063    	add	x3, x3, #0x9a0
10052c084: f9000403    	str	x3, [x0, #0x8]
10052c088: f0003ffb    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052c08c: b94c2363    	ldr	w3, [x27, #0xc20]
10052c090: 35000063    	cbnz	w3, 0x10052c09c <__text+0x52b09c>
10052c094: f94023e2    	ldr	x2, [sp, #0x40]
10052c098: 14000004    	b	0x10052c0a8 <__text+0x52b0a8>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.sendEnd
10052c09c: 97ed6f31    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
10052c0a0: f94023e2    	ldr	x2, [sp, #0x40]
10052c0a4: f9000322    	str	x2, [x25]
10052c0a8: f9000802    	str	x2, [x0, #0x10]
10052c0ac: f9402fe2    	ldr	x2, [sp, #0x58]
10052c0b0: f9401842    	ldr	x2, [x2, #0x30]
10052c0b4: aa0003e1    	mov	x1, x0
10052c0b8: f94033e0    	ldr	x0, [sp, #0x60]
10052c0bc: d63f0040    	blr	x2
10052c0c0: f85f83fd    	ldur	x29, [sp, #-0x8]
10052c0c4: f84507fe    	ldr	x30, [sp], #0x50
10052c0c8: d65f03c0    	ret
10052c0cc: a90087e0    	stp	x0, x1, [sp, #0x8]
10052c0d0: a9018fe2    	stp	x2, x3, [sp, #0x18]
10052c0d4: a90297e4    	stp	x4, x5, [sp, #0x28]
10052c0d8: aa1e03e3    	mov	x3, x30
10052c0dc: 97ed6795    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
10052c0e0: a94087e0    	ldp	x0, x1, [sp, #0x8]
10052c0e4: a9418fe2    	ldp	x2, x3, [sp, #0x18]
10052c0e8: a94297e4    	ldp	x4, x5, [sp, #0x28]
10052c0ec: 17ffffb1    	b	0x10052bfb0 <__text+0x52afb0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.sendEnd
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.receiveRequestBody
RANGE: 0x10052c0f0-0x10052c3d0
===============================================================

0000000100001000 <__text>:
10052c0f0: f9400b90    	ldr	x16, [x28, #0x10]
10052c0f4: eb3063ff    	cmp	sp, x16
10052c0f8: 54001589    	b.ls	0x10052c3a8 <__text+0x52b3a8>
10052c0fc: f8190ffe    	str	x30, [sp, #-0x70]!
10052c100: f81f83fd    	stur	x29, [sp, #-0x8]
10052c104: d10023fd    	sub	x29, sp, #0x8
10052c108: 390223e2    	strb	w2, [sp, #0x88]
10052c10c: f9004be3    	str	x3, [sp, #0x90]
10052c110: f90043e1    	str	x1, [sp, #0x80]
10052c114: f9003fe0    	str	x0, [sp, #0x78]
10052c118: 910103e4    	add	x4, sp, #0x40
10052c11c: a9007c9f    	stp	xzr, xzr, [x4]
10052c120: a9017c9f    	stp	xzr, xzr, [x4, #0x10]
10052c124: f900109f    	str	xzr, [x4, #0x20]
10052c128: 14000003    	b	0x10052c134 <__text+0x52b134>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.receiveRequestBody
10052c12c: f9403fe0    	ldr	x0, [sp, #0x78]
10052c130: f94043e1    	ldr	x1, [sp, #0x80]
10052c134: f9401002    	ldr	x2, [x0, #0x20]
10052c138: aa0103e0    	mov	x0, x1
10052c13c: d63f0040    	blr	x2
10052c140: b5000ee1    	cbnz	x1, 0x10052c31c <__text+0x52b31c>
10052c144: b4000160    	cbz	x0, 0x10052c170 <__text+0x52b170>
10052c148: a9409805    	ldp	x5, x6, [x0, #0x8]
10052c14c: d0003a47    	adrp	x7, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
10052c150: 912a80e7    	add	x7, x7, #0xaa0
10052c154: eb0700bf    	cmp	x5, x7
10052c158: 54000040    	b.eq	0x10052c160 <__text+0x52b160>
10052c15c: aa1f03e6    	mov	x6, xzr
10052c160: 54000081    	b.ne	0x10052c170 <__text+0x52b170>
10052c164: a94008c1    	ldp	x1, x2, [x6]
10052c168: f94008c3    	ldr	x3, [x6, #0x10]
10052c16c: 14000004    	b	0x10052c17c <__text+0x52b17c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.receiveRequestBody
10052c170: aa1f03e2    	mov	x2, xzr
10052c174: aa1f03e3    	mov	x3, xzr
10052c178: aa1f03e1    	mov	x1, xzr
10052c17c: b5000302    	cbnz	x2, 0x10052c1dc <__text+0x52b1dc>
10052c180: b4000140    	cbz	x0, 0x10052c1a8 <__text+0x52b1a8>
10052c184: a9409805    	ldp	x5, x6, [x0, #0x8]
10052c188: d0003a47    	adrp	x7, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
10052c18c: 912a00e7    	add	x7, x7, #0xa80
10052c190: eb0700bf    	cmp	x5, x7
10052c194: 54000040    	b.eq	0x10052c19c <__text+0x52b19c>
10052c198: aa1f03e6    	mov	x6, xzr
10052c19c: 54000061    	b.ne	0x10052c1a8 <__text+0x52b1a8>
10052c1a0: 394000c5    	ldrb	w5, [x6]
10052c1a4: 37000345    	tbnz	w5, #0x0, 0x10052c20c <__text+0x52b20c>
10052c1a8: b4000140    	cbz	x0, 0x10052c1d0 <__text+0x52b1d0>
10052c1ac: a9409003    	ldp	x3, x4, [x0, #0x8]
10052c1b0: d0003a45    	adrp	x5, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
10052c1b4: 912b00a5    	add	x5, x5, #0xac0
10052c1b8: eb05007f    	cmp	x3, x5
10052c1bc: 54000040    	b.eq	0x10052c1c4 <__text+0x52b1c4>
10052c1c0: aa1f03e4    	mov	x4, xzr
10052c1c4: 54000061    	b.ne	0x10052c1d0 <__text+0x52b1d0>
10052c1c8: f9400083    	ldr	x3, [x4]
10052c1cc: 14000002    	b	0x10052c1d4 <__text+0x52b1d4>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.receiveRequestBody
10052c1d0: aa1f03e3    	mov	x3, xzr
10052c1d4: b4fffac3    	cbz	x3, 0x10052c12c <__text+0x52b12c>
10052c1d8: 1400001b    	b	0x10052c244 <__text+0x52b244>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.receiveRequestBody
10052c1dc: 394223e0    	ldrb	w0, [sp, #0x88]
10052c1e0: 360007a0    	tbz	w0, #0x0, 0x10052c2d4 <__text+0x52b2d4>
10052c1e4: f94027e4    	ldr	x4, [sp, #0x48]
10052c1e8: f9402fe5    	ldr	x5, [sp, #0x58]
10052c1ec: cb050084    	sub	x4, x4, x5
10052c1f0: 8b020084    	add	x4, x4, x2
10052c1f4: f9404be5    	ldr	x5, [sp, #0x90]
10052c1f8: eb0400bf    	cmp	x5, x4
10052c1fc: 5400048b    	b.lt	0x10052c28c <__text+0x52b28c>
10052c200: 910103e0    	add	x0, sp, #0x40
10052c204: 97ef841f    	bl	0x10010d280 <__text+0x10c280>    ; -> bytes.(*Buffer).Write
10052c208: 17ffffc9    	b	0x10052c12c <__text+0x52b12c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.receiveRequestBody
10052c20c: a9441be5    	ldp	x5, x6, [sp, #0x40]
10052c210: a94523e7    	ldp	x7, x8, [sp, #0x50]
10052c214: eb06011f    	cmp	x8, x6
10052c218: 54000c48    	b.hi	0x10052c3a0 <__text+0x52b3a0>
10052c21c: cb070109    	sub	x9, x8, x7
10052c220: cb0800c1    	sub	x1, x6, x8
10052c224: cb0800e2    	sub	x2, x7, x8
10052c228: 8a89fd06    	and	x6, x8, x9, asr #63
10052c22c: 8b0600a0    	add	x0, x5, x6
10052c230: aa1f03e3    	mov	x3, xzr
10052c234: aa1f03e4    	mov	x4, xzr
10052c238: f85f83fd    	ldur	x29, [sp, #-0x8]
10052c23c: f84707fe    	ldr	x30, [sp], #0x70
10052c240: d65f03c0    	ret
10052c244: b27c03e0    	orr	x0, xzr, #0x10
10052c248: d0003601    	adrp	x1, 0x100bee000 <_xpc_date_create_from_current+0x100bee000>
10052c24c: 91326021    	add	x1, x1, #0xc98
10052c250: b24003e2    	orr	x2, xzr, #0x1
10052c254: 97ebca5b    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
10052c258: f0000323    	adrp	x3, 0x100593000 <_xpc_date_create_from_current+0x100593000>
10052c25c: 91281463    	add	x3, x3, #0xa05
10052c260: d28002a4    	mov	x4, #0x15               ; =21
10052c264: a9001003    	stp	x3, x4, [x0]
10052c268: aa1f03e1    	mov	x1, xzr
10052c26c: aa1f03e2    	mov	x2, xzr
10052c270: d0003a43    	adrp	x3, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
10052c274: 91328063    	add	x3, x3, #0xca0
10052c278: aa0003e4    	mov	x4, x0
10052c27c: aa1f03e0    	mov	x0, xzr
10052c280: f85f83fd    	ldur	x29, [sp, #-0x8]
10052c284: f84707fe    	ldr	x30, [sp], #0x70
10052c288: d65f03c0    	ret
10052c28c: b27c03e0    	orr	x0, xzr, #0x10
10052c290: d0003601    	adrp	x1, 0x100bee000 <_xpc_date_create_from_current+0x100bee000>
10052c294: 91326021    	add	x1, x1, #0xc98
10052c298: b24003e2    	orr	x2, xzr, #0x1
10052c29c: 97ebca49    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
10052c2a0: b0000383    	adrp	x3, 0x10059d000 <_xpc_date_create_from_current+0x10059d000>
10052c2a4: 9138e063    	add	x3, x3, #0xe38
10052c2a8: d2800424    	mov	x4, #0x21               ; =33
10052c2ac: a9001003    	stp	x3, x4, [x0]
10052c2b0: aa1f03e1    	mov	x1, xzr
10052c2b4: aa1f03e2    	mov	x2, xzr
10052c2b8: d0003a43    	adrp	x3, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
10052c2bc: 91328063    	add	x3, x3, #0xca0
10052c2c0: aa0003e4    	mov	x4, x0
10052c2c4: aa1f03e0    	mov	x0, xzr
10052c2c8: f85f83fd    	ldur	x29, [sp, #-0x8]
10052c2cc: f84707fe    	ldr	x30, [sp], #0x70
10052c2d0: d65f03c0    	ret
10052c2d4: b27c03e0    	orr	x0, xzr, #0x10
10052c2d8: d0003601    	adrp	x1, 0x100bee000 <_xpc_date_create_from_current+0x100bee000>
10052c2dc: 91326021    	add	x1, x1, #0xc98
10052c2e0: b24003e2    	orr	x2, xzr, #0x1
10052c2e4: 97ebca37    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
10052c2e8: 90000383    	adrp	x3, 0x10059c000 <_xpc_date_create_from_current+0x10059c000>
10052c2ec: 9136d063    	add	x3, x3, #0xdb4
10052c2f0: b27b03e4    	orr	x4, xzr, #0x20
10052c2f4: a9001003    	stp	x3, x4, [x0]
10052c2f8: aa1f03e1    	mov	x1, xzr
10052c2fc: aa1f03e2    	mov	x2, xzr
10052c300: d0003a43    	adrp	x3, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
10052c304: 91328063    	add	x3, x3, #0xca0
10052c308: aa0003e4    	mov	x4, x0
10052c30c: aa1f03e0    	mov	x0, xzr
10052c310: f85f83fd    	ldur	x29, [sp, #-0x8]
10052c314: f84707fe    	ldr	x30, [sp], #0x70
10052c318: d65f03c0    	ret
10052c31c: f9001fe2    	str	x2, [sp, #0x38]
10052c320: f9001be1    	str	x1, [sp, #0x30]
10052c324: d0003dbb    	adrp	x27, 0x100ce2000 <_xpc_date_create_from_current+0x100ce2000>
10052c328: 9101037b    	add	x27, x27, #0x40
10052c32c: a9400f64    	ldp	x4, x3, [x27]
10052c330: aa0103e0    	mov	x0, x1
10052c334: aa0203e1    	mov	x1, x2
10052c338: aa0403e2    	mov	x2, x4
10052c33c: 97eda3e5    	bl	0x1000952d0 <__text+0x942d0>    ; -> errors.Is
10052c340: 360001e0    	tbz	w0, #0x0, 0x10052c37c <__text+0x52b37c>
10052c344: a9441be5    	ldp	x5, x6, [sp, #0x40]
10052c348: a94523e7    	ldp	x7, x8, [sp, #0x50]
10052c34c: eb0800df    	cmp	x6, x8
10052c350: 54000263    	b.lo	0x10052c39c <__text+0x52b39c>
10052c354: cb0800c1    	sub	x1, x6, x8
10052c358: cb0800e2    	sub	x2, x7, x8
10052c35c: cb070106    	sub	x6, x8, x7
10052c360: 8a86fd06    	and	x6, x8, x6, asr #63
10052c364: 8b0600a0    	add	x0, x5, x6
10052c368: aa1f03e3    	mov	x3, xzr
10052c36c: aa1f03e4    	mov	x4, xzr
10052c370: f85f83fd    	ldur	x29, [sp, #-0x8]
10052c374: f84707fe    	ldr	x30, [sp], #0x70
10052c378: d65f03c0    	ret
10052c37c: aa1f03e0    	mov	x0, xzr
10052c380: aa1f03e1    	mov	x1, xzr
10052c384: aa1f03e2    	mov	x2, xzr
10052c388: f9401be3    	ldr	x3, [sp, #0x30]
10052c38c: f9401fe4    	ldr	x4, [sp, #0x38]
10052c390: f85f83fd    	ldur	x29, [sp, #-0x8]
10052c394: f84707fe    	ldr	x30, [sp], #0x70
10052c398: d65f03c0    	ret
10052c39c: 97ed6f29    	bl	0x100088040 <__text+0x87040>    ; -> runtime.panicBounds
10052c3a0: 97ed6f28    	bl	0x100088040 <__text+0x87040>    ; -> runtime.panicBounds
10052c3a4: d503201f    	nop
10052c3a8: a90087e0    	stp	x0, x1, [sp, #0x8]
10052c3ac: 390063e2    	strb	w2, [sp, #0x18]
10052c3b0: f90013e3    	str	x3, [sp, #0x20]
10052c3b4: aa1e03e3    	mov	x3, x30
10052c3b8: 97ed66de    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
10052c3bc: a94087e0    	ldp	x0, x1, [sp, #0x8]
10052c3c0: 394063e2    	ldrb	w2, [sp, #0x18]
10052c3c4: f94013e3    	ldr	x3, [sp, #0x20]
10052c3c8: 17ffff4a    	b	0x10052c0f0 <__text+0x52b0f0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.receiveRequestBody
10052c3cc: 00000000    	udf	#0x0
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.responseStart
RANGE: 0x10052c3d0-0x10052c4b0
===============================================================

0000000100001000 <__text>:
10052c3d0: f9400b90    	ldr	x16, [x28, #0x10]
10052c3d4: eb3063ff    	cmp	sp, x16
10052c3d8: 54000609    	b.ls	0x10052c498 <__text+0x52b498>
10052c3dc: f81d0ffe    	str	x30, [sp, #-0x30]!
10052c3e0: f81f83fd    	stur	x29, [sp, #-0x8]
10052c3e4: d10023fd    	sub	x29, sp, #0x8
10052c3e8: f9001fe0    	str	x0, [sp, #0x38]
10052c3ec: f9401c00    	ldr	x0, [x0, #0x38]
10052c3f0: 94000138    	bl	0x10052c8d0 <__text+0x52b8d0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.headersToProto
10052c3f4: f90013e0    	str	x0, [sp, #0x20]
10052c3f8: b0003980    	adrp	x0, 0x100c5d000 <_xpc_date_create_from_current+0x100c5d000>
10052c3fc: 912a0000    	add	x0, x0, #0xa80
10052c400: 97ebc7b0    	bl	0x10001e2c0 <__text+0x1d2c0>    ; -> runtime.newobject
10052c404: f9401fe1    	ldr	x1, [sp, #0x38]
10052c408: f9400822    	ldr	x2, [x1, #0x10]
10052c40c: b9000802    	str	w2, [x0, #0x8]
10052c410: a9400c22    	ldp	x2, x3, [x1]
10052c414: f9000c03    	str	x3, [x0, #0x18]
10052c418: f0003ffb    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052c41c: b94c2363    	ldr	w3, [x27, #0xc20]
10052c420: 34000063    	cbz	w3, 0x10052c42c <__text+0x52b42c>
10052c424: 97ed6e4f    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
10052c428: f9000322    	str	x2, [x25]
10052c42c: f9000802    	str	x2, [x0, #0x10]
10052c430: a9418c22    	ldp	x2, x3, [x1, #0x18]
10052c434: f9001403    	str	x3, [x0, #0x28]
10052c438: f0003ffb    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052c43c: b94c2363    	ldr	w3, [x27, #0xc20]
10052c440: 34000063    	cbz	w3, 0x10052c44c <__text+0x52b44c>
10052c444: 97ed6e47    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
10052c448: f9000322    	str	x2, [x25]
10052c44c: f9001002    	str	x2, [x0, #0x20]
10052c450: f9401422    	ldr	x2, [x1, #0x28]
10052c454: b9003002    	str	w2, [x0, #0x30]
10052c458: f9401822    	ldr	x2, [x1, #0x30]
10052c45c: b9003402    	str	w2, [x0, #0x34]
10052c460: f0003ffb    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052c464: b94c2362    	ldr	w2, [x27, #0xc20]
10052c468: 35000062    	cbnz	w2, 0x10052c474 <__text+0x52b474>
10052c46c: f94013e2    	ldr	x2, [sp, #0x20]
10052c470: 14000004    	b	0x10052c480 <__text+0x52b480>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.responseStart
10052c474: 97ed6e3b    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
10052c478: f94013e2    	ldr	x2, [sp, #0x20]
10052c47c: f9000322    	str	x2, [x25]
10052c480: f9001c02    	str	x2, [x0, #0x38]
10052c484: f9402821    	ldr	x1, [x1, #0x50]
10052c488: f9002001    	str	x1, [x0, #0x40]
10052c48c: f85f83fd    	ldur	x29, [sp, #-0x8]
10052c490: f84307fe    	ldr	x30, [sp], #0x30
10052c494: d65f03c0    	ret
10052c498: f90007e0    	str	x0, [sp, #0x8]
10052c49c: aa1e03e3    	mov	x3, x30
10052c4a0: 97ed66a4    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
10052c4a4: f94007e0    	ldr	x0, [sp, #0x8]
10052c4a8: 17ffffca    	b	0x10052c3d0 <__text+0x52b3d0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.responseStart
10052c4ac: 00000000    	udf	#0x0
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.headersFromProto
RANGE: 0x10052c4b0-0x10052c8d0
===============================================================

0000000100001000 <__text>:
10052c4b0: f9400b90    	ldr	x16, [x28, #0x10]
10052c4b4: d10203f1    	sub	x17, sp, #0x80
10052c4b8: eb10023f    	cmp	x17, x16
10052c4bc: 54002009    	b.ls	0x10052c8bc <__text+0x52b8bc>
10052c4c0: d10403f4    	sub	x20, sp, #0x100
10052c4c4: a93ffa9d    	stp	x29, x30, [x20, #-0x8]
10052c4c8: 9100029f    	mov	sp, x20
10052c4cc: d10023fd    	sub	x29, sp, #0x8
10052c4d0: f90087e0    	str	x0, [sp, #0x108]
10052c4d4: b4000060    	cbz	x0, 0x10052c4e0 <__text+0x52b4e0>
10052c4d8: f9400001    	ldr	x1, [x0]
10052c4dc: 14000002    	b	0x10052c4e4 <__text+0x52b4e4>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.headersFromProto
10052c4e0: aa1f03e1    	mov	x1, xzr
10052c4e4: f0003980    	adrp	x0, 0x100c5f000 <_xpc_date_create_from_current+0x100c5f000>
10052c4e8: 912aa000    	add	x0, x0, #0xaa8
10052c4ec: aa1f03e2    	mov	x2, xzr
10052c4f0: 97ed4a70    	bl	0x10007eeb0 <__text+0x7deb0>    ; -> runtime.makemap
10052c4f4: f9004be0    	str	x0, [sp, #0x90]
10052c4f8: 910263e2    	add	x2, sp, #0x98
10052c4fc: a9007c5f    	stp	xzr, xzr, [x2]
10052c500: a9017c5f    	stp	xzr, xzr, [x2, #0x10]
10052c504: a9027c5f    	stp	xzr, xzr, [x2, #0x20]
10052c508: a9037c5f    	stp	xzr, xzr, [x2, #0x30]
10052c50c: a9047c5f    	stp	xzr, xzr, [x2, #0x40]
10052c510: a9057c5f    	stp	xzr, xzr, [x2, #0x50]
10052c514: 900032c0    	adrp	x0, 0x100b84000 <_xpc_date_create_from_current+0x100b84000>
10052c518: 91092000    	add	x0, x0, #0x248
10052c51c: f94087e1    	ldr	x1, [sp, #0x108]
10052c520: 97ebd6a8    	bl	0x100021fc0 <__text+0x20fc0>    ; -> runtime.mapIterStart
10052c524: 14000003    	b	0x10052c530 <__text+0x52b530>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.headersFromProto
10052c528: 910263e0    	add	x0, sp, #0x98
10052c52c: 97ebd6c1    	bl	0x100022030 <__text+0x21030>    ; -> runtime.mapIterNext
10052c530: a9498fe2    	ldp	x2, x3, [sp, #0x98]
10052c534: b4001bc2    	cbz	x2, 0x10052c8ac <__text+0x52b8ac>
10052c538: a9400440    	ldp	x0, x1, [x2]
10052c53c: f9400062    	ldr	x2, [x3]
10052c540: f9003be2    	str	x2, [sp, #0x70]
10052c544: 97ef6997    	bl	0x100106ba0 <__text+0x105ba0>    ; -> strings.TrimSpace
10052c548: 97f95bc6    	bl	0x100383460 <__text+0x382460>    ; -> net/textproto.CanonicalMIMEHeaderKey
10052c54c: f90037e0    	str	x0, [sp, #0x68]
10052c550: f9002be1    	str	x1, [sp, #0x50]
10052c554: b5000061    	cbnz	x1, 0x10052c560 <__text+0x52b560>
10052c558: b24003e2    	orr	x2, xzr, #0x1
10052c55c: 14000089    	b	0x10052c780 <__text+0x52b780>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.headersFromProto
10052c560: 97f95bc0    	bl	0x100383460 <__text+0x382460>    ; -> net/textproto.CanonicalMIMEHeaderKey
10052c564: f100283f    	cmp	x1, #0xa
10052c568: 5400074c    	b.gt	0x10052c650 <__text+0x52b650>
10052c56c: f100083f    	cmp	x1, #0x2
10052c570: 540000c1    	b.ne	0x10052c588 <__text+0x52b588>
10052c574: 79400004    	ldrh	w4, [x0]
10052c578: d28caa85    	mov	x5, #0x6554             ; =25940
10052c57c: 6b05009f    	cmp	w4, w5
10052c580: 54000f40    	b.eq	0x10052c768 <__text+0x52b768>
10052c584: 1400007b    	b	0x10052c770 <__text+0x52b770>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.headersFromProto
10052c588: f1001c3f    	cmp	x1, #0x7
10052c58c: 54000321    	b.ne	0x10052c5f0 <__text+0x52b5f0>
10052c590: b9400004    	ldr	w4, [x0]
10052c594: d28e4a85    	mov	x5, #0x7254             ; =29268
10052c598: f2ad2c25    	movk	x5, #0x6961, lsl #16
10052c59c: 6b05009f    	cmp	w4, w5
10052c5a0: 54000101    	b.ne	0x10052c5c0 <__text+0x52b5c0>
10052c5a4: 79400805    	ldrh	w5, [x0, #0x4]
10052c5a8: d28cad86    	mov	x6, #0x656c             ; =25964
10052c5ac: 6b0600bf    	cmp	w5, w6
10052c5b0: 54000081    	b.ne	0x10052c5c0 <__text+0x52b5c0>
10052c5b4: 39401805    	ldrb	w5, [x0, #0x6]
10052c5b8: 7101c8bf    	cmp	w5, #0x72
10052c5bc: 54000d60    	b.eq	0x10052c768 <__text+0x52b768>
10052c5c0: d28e0aa5    	mov	x5, #0x7055             ; =28757
10052c5c4: f2ae4ce5    	movk	x5, #0x7267, lsl #16
10052c5c8: 6b05009f    	cmp	w4, w5
10052c5cc: 54000d21    	b.ne	0x10052c770 <__text+0x52b770>
10052c5d0: 79400804    	ldrh	w4, [x0, #0x4]
10052c5d4: d28c8c25    	mov	x5, #0x6461             ; =25697
10052c5d8: 6b05009f    	cmp	w4, w5
10052c5dc: 54000ca1    	b.ne	0x10052c770 <__text+0x52b770>
10052c5e0: 39401804    	ldrb	w4, [x0, #0x6]
10052c5e4: 7101949f    	cmp	w4, #0x65
10052c5e8: 54000c00    	b.eq	0x10052c768 <__text+0x52b768>
10052c5ec: 14000061    	b	0x10052c770 <__text+0x52b770>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.headersFromProto
10052c5f0: f100283f    	cmp	x1, #0xa
10052c5f4: 54000be1    	b.ne	0x10052c770 <__text+0x52b770>
10052c5f8: f9400004    	ldr	x4, [x0]
10052c5fc: d28de865    	mov	x5, #0x6f43             ; =28483
10052c600: f2adcdc5    	movk	x5, #0x6e6e, lsl #16
10052c604: f2cc6ca5    	movk	x5, #0x6365, lsl #32
10052c608: f2ed2e85    	movk	x5, #0x6974, lsl #48
10052c60c: eb05009f    	cmp	x4, x5
10052c610: 540000a1    	b.ne	0x10052c624 <__text+0x52b624>
10052c614: 79401005    	ldrh	w5, [x0, #0x8]
10052c618: d28dcde6    	mov	x6, #0x6e6f             ; =28271
10052c61c: 6b0600bf    	cmp	w5, w6
10052c620: 54000a40    	b.eq	0x10052c768 <__text+0x52b768>
10052c624: d28ca965    	mov	x5, #0x654b             ; =25931
10052c628: f2ae0ca5    	movk	x5, #0x7065, lsl #16
10052c62c: f2c825a5    	movk	x5, #0x412d, lsl #32
10052c630: f2ed2d85    	movk	x5, #0x696c, lsl #48
10052c634: eb05009f    	cmp	x4, x5
10052c638: 540009c1    	b.ne	0x10052c770 <__text+0x52b770>
10052c63c: 79401004    	ldrh	w4, [x0, #0x8]
10052c640: d28caec5    	mov	x5, #0x6576             ; =25974
10052c644: 6b05009f    	cmp	w4, w5
10052c648: 54000900    	b.eq	0x10052c768 <__text+0x52b768>
10052c64c: 14000049    	b	0x10052c770 <__text+0x52b770>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.headersFromProto
10052c650: f100443f    	cmp	x1, #0x11
10052c654: 540002c1    	b.ne	0x10052c6ac <__text+0x52b6ac>
10052c658: 39804004    	ldrsb	x4, [x0, #0x10]
10052c65c: d3401c84    	ubfx	x4, x4, #0, #8
10052c660: a9401805    	ldp	x5, x6, [x0]
10052c664: d28e4a87    	mov	x7, #0x7254             ; =29268
10052c668: f2adcc27    	movk	x7, #0x6e61, lsl #16
10052c66c: f2ccce67    	movk	x7, #0x6673, lsl #32
10052c670: f2ee4ca7    	movk	x7, #0x7265, lsl #48
10052c674: eb0700bf    	cmp	x5, x7
10052c678: 9a9f17e5    	cset	x5, eq
10052c67c: d288a5a7    	mov	x7, #0x452d             ; =17709
10052c680: f2ac6dc7    	movk	x7, #0x636e, lsl #16
10052c684: f2cc8de7    	movk	x7, #0x646f, lsl #32
10052c688: f2edcd27    	movk	x7, #0x6e69, lsl #48
10052c68c: eb0700df    	cmp	x6, x7
10052c690: 9a9f17e6    	cset	x6, eq
10052c694: 8a0600a5    	and	x5, x5, x6
10052c698: 71019c9f    	cmp	w4, #0x67
10052c69c: 9a9f17e4    	cset	x4, eq
10052c6a0: 8a0400a4    	and	x4, x5, x4
10052c6a4: 37000624    	tbnz	w4, #0x0, 0x10052c768 <__text+0x52b768>
10052c6a8: 14000032    	b	0x10052c770 <__text+0x52b770>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.headersFromProto
10052c6ac: f100483f    	cmp	x1, #0x12
10052c6b0: 540002e1    	b.ne	0x10052c70c <__text+0x52b70c>
10052c6b4: 79802004    	ldrsh	x4, [x0, #0x10]
10052c6b8: d3403c84    	ubfx	x4, x4, #0, #16
10052c6bc: a9401805    	ldp	x5, x6, [x0]
10052c6c0: d28cae87    	mov	x7, #0x6574             ; =25972
10052c6c4: 6b07009f    	cmp	w4, w7
10052c6c8: 9a9f17e4    	cset	x4, eq
10052c6cc: d28d0e87    	mov	x7, #0x6874             ; =26740
10052c6d0: f2adcca7    	movk	x7, #0x6e65, lsl #16
10052c6d4: f2cd2e87    	movk	x7, #0x6974, lsl #32
10052c6d8: f2ec2c67    	movk	x7, #0x6163, lsl #48
10052c6dc: eb0700df    	cmp	x6, x7
10052c6e0: 9a9f17e6    	cset	x6, eq
10052c6e4: d28e4a07    	mov	x7, #0x7250             ; =29264
10052c6e8: f2af0de7    	movk	x7, #0x786f, lsl #16
10052c6ec: f2c5af27    	movk	x7, #0x2d79, lsl #32
10052c6f0: f2eea827    	movk	x7, #0x7541, lsl #48
10052c6f4: eb0700bf    	cmp	x5, x7
10052c6f8: 9a9f17e5    	cset	x5, eq
10052c6fc: 8a0500c5    	and	x5, x6, x5
10052c700: 8a0400a4    	and	x4, x5, x4
10052c704: 37000324    	tbnz	w4, #0x0, 0x10052c768 <__text+0x52b768>
10052c708: 1400001a    	b	0x10052c770 <__text+0x52b770>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.headersFromProto
10052c70c: f1004c3f    	cmp	x1, #0x13
10052c710: 54000301    	b.ne	0x10052c770 <__text+0x52b770>
10052c714: b880f004    	ldursw	x4, [x0, #0xf]
10052c718: a9401805    	ldp	x5, x6, [x0]
10052c71c: d28d2e87    	mov	x7, #0x6974             ; =26996
10052c720: f2adcde7    	movk	x7, #0x6e6f, lsl #16
10052c724: 6b07009f    	cmp	w4, w7
10052c728: 9a9f17e4    	cset	x4, eq
10052c72c: d28d0e87    	mov	x7, #0x6874             ; =26740
10052c730: f2ae4de7    	movk	x7, #0x726f, lsl #16
10052c734: f2cf4d27    	movk	x7, #0x7a69, lsl #32
10052c738: f2ee8c27    	movk	x7, #0x7461, lsl #48
10052c73c: eb0700df    	cmp	x6, x7
10052c740: 9a9f17e6    	cset	x6, eq
10052c744: d28e4a07    	mov	x7, #0x7250             ; =29264
10052c748: f2af0de7    	movk	x7, #0x786f, lsl #16
10052c74c: f2c5af27    	movk	x7, #0x2d79, lsl #32
10052c750: f2eea827    	movk	x7, #0x7541, lsl #48
10052c754: eb0700bf    	cmp	x5, x7
10052c758: 9a9f17e5    	cset	x5, eq
10052c75c: 8a0500c5    	and	x5, x6, x5
10052c760: 8a050084    	and	x4, x4, x5
10052c764: 36000064    	tbz	w4, #0x0, 0x10052c770 <__text+0x52b770>
10052c768: b24003e0    	orr	x0, xzr, #0x1
10052c76c: 14000002    	b	0x10052c774 <__text+0x52b774>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.headersFromProto
10052c770: aa1f03e0    	mov	x0, xzr
10052c774: f9402be1    	ldr	x1, [sp, #0x50]
10052c778: aa0003e2    	mov	x2, x0
10052c77c: f94037e0    	ldr	x0, [sp, #0x68]
10052c780: 3707ed42    	tbnz	w2, #0x0, 0x10052c528 <__text+0x52b528>
10052c784: f9403be2    	ldr	x2, [sp, #0x70]
10052c788: b4000062    	cbz	x2, 0x10052c794 <__text+0x52b794>
10052c78c: a9409444    	ldp	x4, x5, [x2, #0x8]
10052c790: 1400000a    	b	0x10052c7b8 <__text+0x52b7b8>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.headersFromProto
10052c794: aa1f03e4    	mov	x4, xzr
10052c798: aa1f03e5    	mov	x5, xzr
10052c79c: 14000007    	b	0x10052c7b8 <__text+0x52b7b8>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.headersFromProto
10052c7a0: f94047e6    	ldr	x6, [sp, #0x88]
10052c7a4: 910040c4    	add	x4, x6, #0x10
10052c7a8: f94033e6    	ldr	x6, [sp, #0x60]
10052c7ac: d10004c5    	sub	x5, x6, #0x1
10052c7b0: f94037e0    	ldr	x0, [sp, #0x68]
10052c7b4: f9402be1    	ldr	x1, [sp, #0x50]
10052c7b8: f10000bf    	cmp	x5, #0x0
10052c7bc: 54ffeb6d    	b.le	0x10052c528 <__text+0x52b528>
10052c7c0: f90033e5    	str	x5, [sp, #0x60]
10052c7c4: f90047e4    	str	x4, [sp, #0x88]
10052c7c8: a9400480    	ldp	x0, x1, [x4]
10052c7cc: f9003fe0    	str	x0, [sp, #0x78]
10052c7d0: f9002fe1    	str	x1, [sp, #0x58]
10052c7d4: d00002c2    	adrp	x2, 0x100586000 <__text+0x585000>
10052c7d8: 91242842    	add	x2, x2, #0x90a
10052c7dc: b27f03e3    	orr	x3, xzr, #0x2
10052c7e0: 97ef6078    	bl	0x1001049c0 <__text+0x1039c0>    ; -> strings.IndexAny
10052c7e4: b6fffde0    	tbz	x0, #0x3f, 0x10052c7a0 <__text+0x52b7a0>
10052c7e8: d503201f    	nop
10052c7ec: f94037e0    	ldr	x0, [sp, #0x68]
10052c7f0: f9402be1    	ldr	x1, [sp, #0x50]
10052c7f4: 97f95b1b    	bl	0x100383460 <__text+0x382460>    ; -> net/textproto.CanonicalMIMEHeaderKey
10052c7f8: aa0003e2    	mov	x2, x0
10052c7fc: aa0103e3    	mov	x3, x1
10052c800: d00038e0    	adrp	x0, 0x100c4a000 <_xpc_date_create_from_current+0x100c4a000>
10052c804: 91292000    	add	x0, x0, #0xa48
10052c808: f9404be1    	ldr	x1, [sp, #0x90]
10052c80c: 97eb7ec9    	bl	0x10000c330 <__text+0xb330>    ; -> runtime.mapassign_faststr
10052c810: a9400c02    	ldp	x2, x3, [x0]
10052c814: f9400804    	ldr	x4, [x0, #0x10]
10052c818: 91000461    	add	x1, x3, #0x1
10052c81c: eb01009f    	cmp	x4, x1
10052c820: 54000262    	b.hs	0x10052c86c <__text+0x52b86c>
10052c824: f90043e0    	str	x0, [sp, #0x80]
10052c828: aa0203e0    	mov	x0, x2
10052c82c: aa0403e2    	mov	x2, x4
10052c830: b24003e3    	orr	x3, xzr, #0x1
10052c834: b0003504    	adrp	x4, 0x100bcd000 <_xpc_date_create_from_current+0x100bcd000>
10052c838: 91114084    	add	x4, x4, #0x450
10052c83c: 97ed5b01    	bl	0x100083440 <__text+0x82440>    ; -> runtime.growslice
10052c840: f94043e5    	ldr	x5, [sp, #0x80]
10052c844: f90008a2    	str	x2, [x5, #0x10]
10052c848: f0003ffb    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052c84c: b94c2366    	ldr	w6, [x27, #0xc20]
10052c850: 34000086    	cbz	w6, 0x10052c860 <__text+0x52b860>
10052c854: f94000a4    	ldr	x4, [x5]
10052c858: 97ed6d46    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
10052c85c: a9001320    	stp	x0, x4, [x25]
10052c860: f90000a0    	str	x0, [x5]
10052c864: aa0003e2    	mov	x2, x0
10052c868: aa0503e0    	mov	x0, x5
10052c86c: f9000401    	str	x1, [x0, #0x8]
10052c870: d1000424    	sub	x4, x1, #0x1
10052c874: 8b041044    	add	x4, x2, x4, lsl #4
10052c878: f9402fe5    	ldr	x5, [sp, #0x58]
10052c87c: f9000485    	str	x5, [x4, #0x8]
10052c880: f0003ffb    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052c884: b94c2365    	ldr	w5, [x27, #0xc20]
10052c888: 35000065    	cbnz	w5, 0x10052c894 <__text+0x52b894>
10052c88c: f9403fe6    	ldr	x6, [sp, #0x78]
10052c890: 14000005    	b	0x10052c8a4 <__text+0x52b8a4>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.headersFromProto
10052c894: f9400085    	ldr	x5, [x4]
10052c898: 97ed6d36    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
10052c89c: f9403fe6    	ldr	x6, [sp, #0x78]
10052c8a0: a9001726    	stp	x6, x5, [x25]
10052c8a4: f9000086    	str	x6, [x4]
10052c8a8: 17ffffbe    	b	0x10052c7a0 <__text+0x52b7a0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.headersFromProto
10052c8ac: f9404be0    	ldr	x0, [sp, #0x90]
10052c8b0: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
10052c8b4: 910403ff    	add	sp, sp, #0x100
10052c8b8: d65f03c0    	ret
10052c8bc: f90007e0    	str	x0, [sp, #0x8]
10052c8c0: aa1e03e3    	mov	x3, x30
10052c8c4: 97ed659b    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
10052c8c8: f94007e0    	ldr	x0, [sp, #0x8]
10052c8cc: 17fffef9    	b	0x10052c4b0 <__text+0x52b4b0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.headersFromProto
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.headersToProto
RANGE: 0x10052c8d0-0x10052cca0
===============================================================

0000000100001000 <__text>:
10052c8d0: f9400b90    	ldr	x16, [x28, #0x10]
10052c8d4: d10183f1    	sub	x17, sp, #0x60
10052c8d8: eb10023f    	cmp	x17, x16
10052c8dc: 54001d29    	b.ls	0x10052cc80 <__text+0x52bc80>
10052c8e0: f8120ffe    	str	x30, [sp, #-0xe0]!
10052c8e4: f81f83fd    	stur	x29, [sp, #-0x8]
10052c8e8: d10023fd    	sub	x29, sp, #0x8
10052c8ec: f90077e0    	str	x0, [sp, #0xe8]
10052c8f0: b4000060    	cbz	x0, 0x10052c8fc <__text+0x52b8fc>
10052c8f4: f9400001    	ldr	x1, [x0]
10052c8f8: 14000002    	b	0x10052c900 <__text+0x52b900>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.headersToProto
10052c8fc: aa1f03e1    	mov	x1, xzr
10052c900: 900032c0    	adrp	x0, 0x100b84000 <_xpc_date_create_from_current+0x100b84000>
10052c904: 91092000    	add	x0, x0, #0x248
10052c908: aa1f03e2    	mov	x2, xzr
10052c90c: 97ed4969    	bl	0x10007eeb0 <__text+0x7deb0>    ; -> runtime.makemap
10052c910: f90033e0    	str	x0, [sp, #0x60]
10052c914: 9101e3e2    	add	x2, sp, #0x78
10052c918: a9007c5f    	stp	xzr, xzr, [x2]
10052c91c: a9017c5f    	stp	xzr, xzr, [x2, #0x10]
10052c920: a9027c5f    	stp	xzr, xzr, [x2, #0x20]
10052c924: a9037c5f    	stp	xzr, xzr, [x2, #0x30]
10052c928: a9047c5f    	stp	xzr, xzr, [x2, #0x40]
10052c92c: a9057c5f    	stp	xzr, xzr, [x2, #0x50]
10052c930: f0003980    	adrp	x0, 0x100c5f000 <_xpc_date_create_from_current+0x100c5f000>
10052c934: 912aa000    	add	x0, x0, #0xaa8
10052c938: f94077e1    	ldr	x1, [sp, #0xe8]
10052c93c: 97ebd5a1    	bl	0x100021fc0 <__text+0x20fc0>    ; -> runtime.mapIterStart
10052c940: 14000003    	b	0x10052c94c <__text+0x52b94c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.headersToProto
10052c944: 9101e3e0    	add	x0, sp, #0x78
10052c948: 97ebd5ba    	bl	0x100022030 <__text+0x21030>    ; -> runtime.mapIterNext
10052c94c: a9478fe2    	ldp	x2, x3, [sp, #0x78]
10052c950: b4001902    	cbz	x2, 0x10052cc70 <__text+0x52bc70>
10052c954: a9400440    	ldp	x0, x1, [x2]
10052c958: a9400c62    	ldp	x2, x3, [x3]
10052c95c: f9001fe3    	str	x3, [sp, #0x38]
10052c960: f9002fe2    	str	x2, [sp, #0x58]
10052c964: d503201f    	nop
10052c968: 97f95abe    	bl	0x100383460 <__text+0x382460>    ; -> net/textproto.CanonicalMIMEHeaderKey
10052c96c: b4fffec1    	cbz	x1, 0x10052c944 <__text+0x52b944>
10052c970: f9002be0    	str	x0, [sp, #0x50]
10052c974: f9001be1    	str	x1, [sp, #0x30]
10052c978: 97f95aba    	bl	0x100383460 <__text+0x382460>    ; -> net/textproto.CanonicalMIMEHeaderKey
10052c97c: f100283f    	cmp	x1, #0xa
10052c980: 5400074c    	b.gt	0x10052ca68 <__text+0x52ba68>
10052c984: f100083f    	cmp	x1, #0x2
10052c988: 540000c1    	b.ne	0x10052c9a0 <__text+0x52b9a0>
10052c98c: 79400005    	ldrh	w5, [x0]
10052c990: d28caa86    	mov	x6, #0x6554             ; =25940
10052c994: 6b0600bf    	cmp	w5, w6
10052c998: 54fffd60    	b.eq	0x10052c944 <__text+0x52b944>
10052c99c: 14000079    	b	0x10052cb80 <__text+0x52bb80>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.headersToProto
10052c9a0: f1001c3f    	cmp	x1, #0x7
10052c9a4: 54000321    	b.ne	0x10052ca08 <__text+0x52ba08>
10052c9a8: b9400005    	ldr	w5, [x0]
10052c9ac: d28e4a86    	mov	x6, #0x7254             ; =29268
10052c9b0: f2ad2c26    	movk	x6, #0x6961, lsl #16
10052c9b4: 6b0600bf    	cmp	w5, w6
10052c9b8: 54000101    	b.ne	0x10052c9d8 <__text+0x52b9d8>
10052c9bc: 79400806    	ldrh	w6, [x0, #0x4]
10052c9c0: d28cad87    	mov	x7, #0x656c             ; =25964
10052c9c4: 6b0700df    	cmp	w6, w7
10052c9c8: 54000081    	b.ne	0x10052c9d8 <__text+0x52b9d8>
10052c9cc: 39401806    	ldrb	w6, [x0, #0x6]
10052c9d0: 7101c8df    	cmp	w6, #0x72
10052c9d4: 54fffb80    	b.eq	0x10052c944 <__text+0x52b944>
10052c9d8: d28e0aa6    	mov	x6, #0x7055             ; =28757
10052c9dc: f2ae4ce6    	movk	x6, #0x7267, lsl #16
10052c9e0: 6b0600bf    	cmp	w5, w6
10052c9e4: 54000ce1    	b.ne	0x10052cb80 <__text+0x52bb80>
10052c9e8: 79400805    	ldrh	w5, [x0, #0x4]
10052c9ec: d28c8c26    	mov	x6, #0x6461             ; =25697
10052c9f0: 6b0600bf    	cmp	w5, w6
10052c9f4: 54000c61    	b.ne	0x10052cb80 <__text+0x52bb80>
10052c9f8: 39401805    	ldrb	w5, [x0, #0x6]
10052c9fc: 710194bf    	cmp	w5, #0x65
10052ca00: 54fffa20    	b.eq	0x10052c944 <__text+0x52b944>
10052ca04: 1400005f    	b	0x10052cb80 <__text+0x52bb80>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.headersToProto
10052ca08: f100283f    	cmp	x1, #0xa
10052ca0c: 54000ba1    	b.ne	0x10052cb80 <__text+0x52bb80>
10052ca10: f9400005    	ldr	x5, [x0]
10052ca14: d28de866    	mov	x6, #0x6f43             ; =28483
10052ca18: f2adcdc6    	movk	x6, #0x6e6e, lsl #16
10052ca1c: f2cc6ca6    	movk	x6, #0x6365, lsl #32
10052ca20: f2ed2e86    	movk	x6, #0x6974, lsl #48
10052ca24: eb0600bf    	cmp	x5, x6
10052ca28: 540000a1    	b.ne	0x10052ca3c <__text+0x52ba3c>
10052ca2c: 79401006    	ldrh	w6, [x0, #0x8]
10052ca30: d28dcde7    	mov	x7, #0x6e6f             ; =28271
10052ca34: 6b0700df    	cmp	w6, w7
10052ca38: 54fff860    	b.eq	0x10052c944 <__text+0x52b944>
10052ca3c: d28ca966    	mov	x6, #0x654b             ; =25931
10052ca40: f2ae0ca6    	movk	x6, #0x7065, lsl #16
10052ca44: f2c825a6    	movk	x6, #0x412d, lsl #32
10052ca48: f2ed2d86    	movk	x6, #0x696c, lsl #48
10052ca4c: eb0600bf    	cmp	x5, x6
10052ca50: 54000981    	b.ne	0x10052cb80 <__text+0x52bb80>
10052ca54: 79401005    	ldrh	w5, [x0, #0x8]
10052ca58: d28caec6    	mov	x6, #0x6576             ; =25974
10052ca5c: 6b0600bf    	cmp	w5, w6
10052ca60: 54fff720    	b.eq	0x10052c944 <__text+0x52b944>
10052ca64: 14000047    	b	0x10052cb80 <__text+0x52bb80>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.headersToProto
10052ca68: f100443f    	cmp	x1, #0x11
10052ca6c: 540002c1    	b.ne	0x10052cac4 <__text+0x52bac4>
10052ca70: 39804005    	ldrsb	x5, [x0, #0x10]
10052ca74: d3401ca5    	ubfx	x5, x5, #0, #8
10052ca78: a9401c06    	ldp	x6, x7, [x0]
10052ca7c: d28e4a88    	mov	x8, #0x7254             ; =29268
10052ca80: f2adcc28    	movk	x8, #0x6e61, lsl #16
10052ca84: f2ccce68    	movk	x8, #0x6673, lsl #32
10052ca88: f2ee4ca8    	movk	x8, #0x7265, lsl #48
10052ca8c: eb0800df    	cmp	x6, x8
10052ca90: 9a9f17e6    	cset	x6, eq
10052ca94: d288a5a8    	mov	x8, #0x452d             ; =17709
10052ca98: f2ac6dc8    	movk	x8, #0x636e, lsl #16
10052ca9c: f2cc8de8    	movk	x8, #0x646f, lsl #32
10052caa0: f2edcd28    	movk	x8, #0x6e69, lsl #48
10052caa4: eb0800ff    	cmp	x7, x8
10052caa8: 9a9f17e7    	cset	x7, eq
10052caac: 8a0700c6    	and	x6, x6, x7
10052cab0: 71019cbf    	cmp	w5, #0x67
10052cab4: 9a9f17e5    	cset	x5, eq
10052cab8: 8a0500c5    	and	x5, x6, x5
10052cabc: 3707f445    	tbnz	w5, #0x0, 0x10052c944 <__text+0x52b944>
10052cac0: 14000030    	b	0x10052cb80 <__text+0x52bb80>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.headersToProto
10052cac4: f100483f    	cmp	x1, #0x12
10052cac8: 540002e1    	b.ne	0x10052cb24 <__text+0x52bb24>
10052cacc: 79802005    	ldrsh	x5, [x0, #0x10]
10052cad0: d3403ca5    	ubfx	x5, x5, #0, #16
10052cad4: a9401c06    	ldp	x6, x7, [x0]
10052cad8: d28d0e88    	mov	x8, #0x6874             ; =26740
10052cadc: f2adcca8    	movk	x8, #0x6e65, lsl #16
10052cae0: f2cd2e88    	movk	x8, #0x6974, lsl #32
10052cae4: f2ec2c68    	movk	x8, #0x6163, lsl #48
10052cae8: eb0800ff    	cmp	x7, x8
10052caec: 9a9f17e7    	cset	x7, eq
10052caf0: d28e4a08    	mov	x8, #0x7250             ; =29264
10052caf4: f2af0de8    	movk	x8, #0x786f, lsl #16
10052caf8: f2c5af28    	movk	x8, #0x2d79, lsl #32
10052cafc: f2eea828    	movk	x8, #0x7541, lsl #48
10052cb00: eb0800df    	cmp	x6, x8
10052cb04: 9a9f17e6    	cset	x6, eq
10052cb08: 8a0600e6    	and	x6, x7, x6
10052cb0c: d28cae87    	mov	x7, #0x6574             ; =25972
10052cb10: 6b0700bf    	cmp	w5, w7
10052cb14: 9a9f17e5    	cset	x5, eq
10052cb18: 8a0500c5    	and	x5, x6, x5
10052cb1c: 3707f145    	tbnz	w5, #0x0, 0x10052c944 <__text+0x52b944>
10052cb20: 14000018    	b	0x10052cb80 <__text+0x52bb80>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.headersToProto
10052cb24: f1004c3f    	cmp	x1, #0x13
10052cb28: 540002c1    	b.ne	0x10052cb80 <__text+0x52bb80>
10052cb2c: b880f005    	ldursw	x5, [x0, #0xf]
10052cb30: a9401c06    	ldp	x6, x7, [x0]
10052cb34: d28d0e88    	mov	x8, #0x6874             ; =26740
10052cb38: f2ae4de8    	movk	x8, #0x726f, lsl #16
10052cb3c: f2cf4d28    	movk	x8, #0x7a69, lsl #32
10052cb40: f2ee8c28    	movk	x8, #0x7461, lsl #48
10052cb44: eb0800ff    	cmp	x7, x8
10052cb48: 9a9f17e7    	cset	x7, eq
10052cb4c: d28d2e88    	mov	x8, #0x6974             ; =26996
10052cb50: f2adcde8    	movk	x8, #0x6e6f, lsl #16
10052cb54: 6b0800bf    	cmp	w5, w8
10052cb58: 9a9f17e5    	cset	x5, eq
10052cb5c: d28e4a08    	mov	x8, #0x7250             ; =29264
10052cb60: f2af0de8    	movk	x8, #0x786f, lsl #16
10052cb64: f2c5af28    	movk	x8, #0x2d79, lsl #32
10052cb68: f2eea828    	movk	x8, #0x7541, lsl #48
10052cb6c: eb0800df    	cmp	x6, x8
10052cb70: 9a9f17e6    	cset	x6, eq
10052cb74: 8a0600e6    	and	x6, x7, x6
10052cb78: 8a0500c5    	and	x5, x6, x5
10052cb7c: 3707ee45    	tbnz	w5, #0x0, 0x10052c944 <__text+0x52b944>
10052cb80: f9401fe0    	ldr	x0, [sp, #0x38]
10052cb84: b50000a0    	cbnz	x0, 0x10052cb98 <__text+0x52bb98>
10052cb88: aa1f03e1    	mov	x1, xzr
10052cb8c: aa1f03e2    	mov	x2, xzr
10052cb90: aa1f03e3    	mov	x3, xzr
10052cb94: 1400000c    	b	0x10052cbc4 <__text+0x52bbc4>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.headersToProto
10052cb98: aa0003e1    	mov	x1, x0
10052cb9c: aa1f03e2    	mov	x2, xzr
10052cba0: aa0103e3    	mov	x3, x1
10052cba4: b0003504    	adrp	x4, 0x100bcd000 <_xpc_date_create_from_current+0x100bcd000>
10052cba8: 91114084    	add	x4, x4, #0x450
10052cbac: aa1f03e0    	mov	x0, xzr
10052cbb0: 97ed5a24    	bl	0x100083440 <__text+0x82440>    ; -> runtime.growslice
10052cbb4: aa0203e3    	mov	x3, x2
10052cbb8: aa0103e2    	mov	x2, x1
10052cbbc: aa0003e1    	mov	x1, x0
10052cbc0: f9401fe0    	ldr	x0, [sp, #0x38]
10052cbc4: f90027e3    	str	x3, [sp, #0x48]
10052cbc8: f9003be1    	str	x1, [sp, #0x70]
10052cbcc: f90023e2    	str	x2, [sp, #0x40]
10052cbd0: f9402fe3    	ldr	x3, [sp, #0x58]
10052cbd4: aa0003e4    	mov	x4, x0
10052cbd8: b0003500    	adrp	x0, 0x100bcd000 <_xpc_date_create_from_current+0x100bcd000>
10052cbdc: 91114000    	add	x0, x0, #0x450
10052cbe0: 97ed4a1c    	bl	0x10007f450 <__text+0x7e450>    ; -> runtime.typedslicecopy
10052cbe4: b27a03e0    	orr	x0, xzr, #0x40
10052cbe8: 90003841    	adrp	x1, 0x100c34000 <_xpc_date_create_from_current+0x100c34000>
10052cbec: 91234021    	add	x1, x1, #0x8d0
10052cbf0: b24003e2    	orr	x2, xzr, #0x1
10052cbf4: 97ebcb8b    	bl	0x10001fa20 <__text+0x1ea20>    ; -> runtime.mallocgcSmallScanNoHeaderSC6
10052cbf8: f94023e5    	ldr	x5, [sp, #0x40]
10052cbfc: f94027e6    	ldr	x6, [sp, #0x48]
10052cc00: a9011805    	stp	x5, x6, [x0, #0x10]
10052cc04: f0003ffb    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052cc08: b94c2365    	ldr	w5, [x27, #0xc20]
10052cc0c: 35000065    	cbnz	w5, 0x10052cc18 <__text+0x52bc18>
10052cc10: f9403be4    	ldr	x4, [sp, #0x70]
10052cc14: 14000004    	b	0x10052cc24 <__text+0x52bc24>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.headersToProto
10052cc18: 97ed6c52    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
10052cc1c: f9403be4    	ldr	x4, [sp, #0x70]
10052cc20: f9000324    	str	x4, [x25]
10052cc24: f90037e0    	str	x0, [sp, #0x68]
10052cc28: f9000404    	str	x4, [x0, #0x8]
10052cc2c: 900032c0    	adrp	x0, 0x100b84000 <_xpc_date_create_from_current+0x100b84000>
10052cc30: 91092000    	add	x0, x0, #0x248
10052cc34: f94033e1    	ldr	x1, [sp, #0x60]
10052cc38: f9402be2    	ldr	x2, [sp, #0x50]
10052cc3c: f9401be3    	ldr	x3, [sp, #0x30]
10052cc40: 97eb7dbc    	bl	0x10000c330 <__text+0xb330>    ; -> runtime.mapassign_faststr
10052cc44: f0003ffb    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052cc48: b94c2364    	ldr	w4, [x27, #0xc20]
10052cc4c: 35000064    	cbnz	w4, 0x10052cc58 <__text+0x52bc58>
10052cc50: f94037e2    	ldr	x2, [sp, #0x68]
10052cc54: 14000005    	b	0x10052cc68 <__text+0x52bc68>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.headersToProto
10052cc58: f9400001    	ldr	x1, [x0]
10052cc5c: 97ed6c45    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
10052cc60: f94037e2    	ldr	x2, [sp, #0x68]
10052cc64: a9000722    	stp	x2, x1, [x25]
10052cc68: f9000002    	str	x2, [x0]
10052cc6c: 17ffff36    	b	0x10052c944 <__text+0x52b944>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.headersToProto
10052cc70: f94033e0    	ldr	x0, [sp, #0x60]
10052cc74: f85f83fd    	ldur	x29, [sp, #-0x8]
10052cc78: f84e07fe    	ldr	x30, [sp], #0xe0
10052cc7c: d65f03c0    	ret
10052cc80: f90007e0    	str	x0, [sp, #0x8]
10052cc84: aa1e03e3    	mov	x3, x30
10052cc88: 97ed64aa    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
10052cc8c: f94007e0    	ldr	x0, [sp, #0x8]
10052cc90: 17ffff10    	b	0x10052c8d0 <__text+0x52b8d0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.headersToProto
		...
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.removeHopByHop
RANGE: 0x10052cca0-0x10052cf70
===============================================================

0000000100001000 <__text>:
10052cca0: f9400b90    	ldr	x16, [x28, #0x10]
10052cca4: d10083f1    	sub	x17, sp, #0x20
10052cca8: eb10023f    	cmp	x17, x16
10052ccac: 54001529    	b.ls	0x10052cf50 <__text+0x52bf50>
10052ccb0: f8160ffe    	str	x30, [sp, #-0xa0]!
10052ccb4: f81f83fd    	stur	x29, [sp, #-0x8]
10052ccb8: d10023fd    	sub	x29, sp, #0x8
10052ccbc: f90057e0    	str	x0, [sp, #0xa8]
10052ccc0: 9100e3e2    	add	x2, sp, #0x38
10052ccc4: a9007c5f    	stp	xzr, xzr, [x2]
10052ccc8: a9017c5f    	stp	xzr, xzr, [x2, #0x10]
10052cccc: a9027c5f    	stp	xzr, xzr, [x2, #0x20]
10052ccd0: a9037c5f    	stp	xzr, xzr, [x2, #0x30]
10052ccd4: a9047c5f    	stp	xzr, xzr, [x2, #0x40]
10052ccd8: a9057c5f    	stp	xzr, xzr, [x2, #0x50]
10052ccdc: aa0003e1    	mov	x1, x0
10052cce0: f0003980    	adrp	x0, 0x100c5f000 <_xpc_date_create_from_current+0x100c5f000>
10052cce4: 912aa000    	add	x0, x0, #0xaa8
10052cce8: 97ebd4b6    	bl	0x100021fc0 <__text+0x20fc0>    ; -> runtime.mapIterStart
10052ccec: 14000003    	b	0x10052ccf8 <__text+0x52bcf8>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.removeHopByHop
10052ccf0: 9100e3e0    	add	x0, sp, #0x38
10052ccf4: 97ebd4cf    	bl	0x100022030 <__text+0x21030>    ; -> runtime.mapIterNext
10052ccf8: f9401fe2    	ldr	x2, [sp, #0x38]
10052ccfc: b4001242    	cbz	x2, 0x10052cf44 <__text+0x52bf44>
10052cd00: a9400440    	ldp	x0, x1, [x2]
10052cd04: f90017e1    	str	x1, [sp, #0x28]
10052cd08: f9001be0    	str	x0, [sp, #0x30]
10052cd0c: d503201f    	nop
10052cd10: 97f959d4    	bl	0x100383460 <__text+0x382460>    ; -> net/textproto.CanonicalMIMEHeaderKey
10052cd14: f100283f    	cmp	x1, #0xa
10052cd18: 5400074c    	b.gt	0x10052ce00 <__text+0x52be00>
10052cd1c: f100083f    	cmp	x1, #0x2
10052cd20: 540000c1    	b.ne	0x10052cd38 <__text+0x52bd38>
10052cd24: 79400002    	ldrh	w2, [x0]
10052cd28: d28caa83    	mov	x3, #0x6554             ; =25940
10052cd2c: 6b03005f    	cmp	w2, w3
10052cd30: 54000f40    	b.eq	0x10052cf18 <__text+0x52bf18>
10052cd34: 17ffffef    	b	0x10052ccf0 <__text+0x52bcf0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.removeHopByHop
10052cd38: f1001c3f    	cmp	x1, #0x7
10052cd3c: 54000321    	b.ne	0x10052cda0 <__text+0x52bda0>
10052cd40: b9400002    	ldr	w2, [x0]
10052cd44: d28e4a83    	mov	x3, #0x7254             ; =29268
10052cd48: f2ad2c23    	movk	x3, #0x6961, lsl #16
10052cd4c: 6b03005f    	cmp	w2, w3
10052cd50: 54000101    	b.ne	0x10052cd70 <__text+0x52bd70>
10052cd54: 79400803    	ldrh	w3, [x0, #0x4]
10052cd58: d28cad84    	mov	x4, #0x656c             ; =25964
10052cd5c: 6b04007f    	cmp	w3, w4
10052cd60: 54000081    	b.ne	0x10052cd70 <__text+0x52bd70>
10052cd64: 39401803    	ldrb	w3, [x0, #0x6]
10052cd68: 7101c87f    	cmp	w3, #0x72
10052cd6c: 54000d60    	b.eq	0x10052cf18 <__text+0x52bf18>
10052cd70: d28e0aa3    	mov	x3, #0x7055             ; =28757
10052cd74: f2ae4ce3    	movk	x3, #0x7267, lsl #16
10052cd78: 6b03005f    	cmp	w2, w3
10052cd7c: 54fffba1    	b.ne	0x10052ccf0 <__text+0x52bcf0>
10052cd80: 79400802    	ldrh	w2, [x0, #0x4]
10052cd84: d28c8c23    	mov	x3, #0x6461             ; =25697
10052cd88: 6b03005f    	cmp	w2, w3
10052cd8c: 54fffb21    	b.ne	0x10052ccf0 <__text+0x52bcf0>
10052cd90: 39401802    	ldrb	w2, [x0, #0x6]
10052cd94: 7101945f    	cmp	w2, #0x65
10052cd98: 54000c00    	b.eq	0x10052cf18 <__text+0x52bf18>
10052cd9c: 17ffffd5    	b	0x10052ccf0 <__text+0x52bcf0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.removeHopByHop
10052cda0: f100283f    	cmp	x1, #0xa
10052cda4: 54fffa61    	b.ne	0x10052ccf0 <__text+0x52bcf0>
10052cda8: f9400002    	ldr	x2, [x0]
10052cdac: d28de863    	mov	x3, #0x6f43             ; =28483
10052cdb0: f2adcdc3    	movk	x3, #0x6e6e, lsl #16
10052cdb4: f2cc6ca3    	movk	x3, #0x6365, lsl #32
10052cdb8: f2ed2e83    	movk	x3, #0x6974, lsl #48
10052cdbc: eb03005f    	cmp	x2, x3
10052cdc0: 540000a1    	b.ne	0x10052cdd4 <__text+0x52bdd4>
10052cdc4: 79401003    	ldrh	w3, [x0, #0x8]
10052cdc8: d28dcde4    	mov	x4, #0x6e6f             ; =28271
10052cdcc: 6b04007f    	cmp	w3, w4
10052cdd0: 54000a40    	b.eq	0x10052cf18 <__text+0x52bf18>
10052cdd4: d28ca963    	mov	x3, #0x654b             ; =25931
10052cdd8: f2ae0ca3    	movk	x3, #0x7065, lsl #16
10052cddc: f2c825a3    	movk	x3, #0x412d, lsl #32
10052cde0: f2ed2d83    	movk	x3, #0x696c, lsl #48
10052cde4: eb03005f    	cmp	x2, x3
10052cde8: 54fff841    	b.ne	0x10052ccf0 <__text+0x52bcf0>
10052cdec: 79401002    	ldrh	w2, [x0, #0x8]
10052cdf0: d28caec3    	mov	x3, #0x6576             ; =25974
10052cdf4: 6b03005f    	cmp	w2, w3
10052cdf8: 54000900    	b.eq	0x10052cf18 <__text+0x52bf18>
10052cdfc: 17ffffbd    	b	0x10052ccf0 <__text+0x52bcf0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.removeHopByHop
10052ce00: f100443f    	cmp	x1, #0x11
10052ce04: 540002c1    	b.ne	0x10052ce5c <__text+0x52be5c>
10052ce08: 39804002    	ldrsb	x2, [x0, #0x10]
10052ce0c: d3401c42    	ubfx	x2, x2, #0, #8
10052ce10: a9401003    	ldp	x3, x4, [x0]
10052ce14: d28e4a85    	mov	x5, #0x7254             ; =29268
10052ce18: f2adcc25    	movk	x5, #0x6e61, lsl #16
10052ce1c: f2ccce65    	movk	x5, #0x6673, lsl #32
10052ce20: f2ee4ca5    	movk	x5, #0x7265, lsl #48
10052ce24: eb05007f    	cmp	x3, x5
10052ce28: 9a9f17e3    	cset	x3, eq
10052ce2c: d288a5a5    	mov	x5, #0x452d             ; =17709
10052ce30: f2ac6dc5    	movk	x5, #0x636e, lsl #16
10052ce34: f2cc8de5    	movk	x5, #0x646f, lsl #32
10052ce38: f2edcd25    	movk	x5, #0x6e69, lsl #48
10052ce3c: eb05009f    	cmp	x4, x5
10052ce40: 9a9f17e4    	cset	x4, eq
10052ce44: 8a040063    	and	x3, x3, x4
10052ce48: 71019c5f    	cmp	w2, #0x67
10052ce4c: 9a9f17e2    	cset	x2, eq
10052ce50: 8a020062    	and	x2, x3, x2
10052ce54: 37000622    	tbnz	w2, #0x0, 0x10052cf18 <__text+0x52bf18>
10052ce58: 17ffffa6    	b	0x10052ccf0 <__text+0x52bcf0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.removeHopByHop
10052ce5c: f100483f    	cmp	x1, #0x12
10052ce60: 540002e1    	b.ne	0x10052cebc <__text+0x52bebc>
10052ce64: 79802002    	ldrsh	x2, [x0, #0x10]
10052ce68: d3403c42    	ubfx	x2, x2, #0, #16
10052ce6c: a9401003    	ldp	x3, x4, [x0]
10052ce70: d28d0e85    	mov	x5, #0x6874             ; =26740
10052ce74: f2adcca5    	movk	x5, #0x6e65, lsl #16
10052ce78: f2cd2e85    	movk	x5, #0x6974, lsl #32
10052ce7c: f2ec2c65    	movk	x5, #0x6163, lsl #48
10052ce80: eb05009f    	cmp	x4, x5
10052ce84: 9a9f17e4    	cset	x4, eq
10052ce88: d28e4a05    	mov	x5, #0x7250             ; =29264
10052ce8c: f2af0de5    	movk	x5, #0x786f, lsl #16
10052ce90: f2c5af25    	movk	x5, #0x2d79, lsl #32
10052ce94: f2eea825    	movk	x5, #0x7541, lsl #48
10052ce98: eb05007f    	cmp	x3, x5
10052ce9c: 9a9f17e3    	cset	x3, eq
10052cea0: 8a030083    	and	x3, x4, x3
10052cea4: d28cae84    	mov	x4, #0x6574             ; =25972
10052cea8: 6b04005f    	cmp	w2, w4
10052ceac: 9a9f17e2    	cset	x2, eq
10052ceb0: 8a030042    	and	x2, x2, x3
10052ceb4: 37000322    	tbnz	w2, #0x0, 0x10052cf18 <__text+0x52bf18>
10052ceb8: 17ffff8e    	b	0x10052ccf0 <__text+0x52bcf0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.removeHopByHop
10052cebc: f1004c3f    	cmp	x1, #0x13
10052cec0: 54fff181    	b.ne	0x10052ccf0 <__text+0x52bcf0>
10052cec4: b880f002    	ldursw	x2, [x0, #0xf]
10052cec8: a9401003    	ldp	x3, x4, [x0]
10052cecc: d28d0e85    	mov	x5, #0x6874             ; =26740
10052ced0: f2ae4de5    	movk	x5, #0x726f, lsl #16
10052ced4: f2cf4d25    	movk	x5, #0x7a69, lsl #32
10052ced8: f2ee8c25    	movk	x5, #0x7461, lsl #48
10052cedc: eb05009f    	cmp	x4, x5
10052cee0: 9a9f17e4    	cset	x4, eq
10052cee4: d28e4a05    	mov	x5, #0x7250             ; =29264
10052cee8: f2af0de5    	movk	x5, #0x786f, lsl #16
10052ceec: f2c5af25    	movk	x5, #0x2d79, lsl #32
10052cef0: f2eea825    	movk	x5, #0x7541, lsl #48
10052cef4: eb05007f    	cmp	x3, x5
10052cef8: 9a9f17e3    	cset	x3, eq
10052cefc: 8a030083    	and	x3, x4, x3
10052cf00: d28d2e84    	mov	x4, #0x6974             ; =26996
10052cf04: f2adcde4    	movk	x4, #0x6e6f, lsl #16
10052cf08: 6b04005f    	cmp	w2, w4
10052cf0c: 9a9f17e2    	cset	x2, eq
10052cf10: 8a020062    	and	x2, x3, x2
10052cf14: 3607eee2    	tbz	w2, #0x0, 0x10052ccf0 <__text+0x52bcf0>
10052cf18: d503201f    	nop
10052cf1c: f9401be0    	ldr	x0, [sp, #0x30]
10052cf20: f94017e1    	ldr	x1, [sp, #0x28]
10052cf24: 97f9594f    	bl	0x100383460 <__text+0x382460>    ; -> net/textproto.CanonicalMIMEHeaderKey
10052cf28: aa0003e2    	mov	x2, x0
10052cf2c: aa0103e3    	mov	x3, x1
10052cf30: d00038e0    	adrp	x0, 0x100c4a000 <_xpc_date_create_from_current+0x100c4a000>
10052cf34: 91292000    	add	x0, x0, #0xa48
10052cf38: f94057e1    	ldr	x1, [sp, #0xa8]
10052cf3c: 97eb7e35    	bl	0x10000c810 <__text+0xb810>    ; -> runtime.mapdelete_faststr
10052cf40: 17ffff6c    	b	0x10052ccf0 <__text+0x52bcf0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.removeHopByHop
10052cf44: f85f83fd    	ldur	x29, [sp, #-0x8]
10052cf48: f84a07fe    	ldr	x30, [sp], #0xa0
10052cf4c: d65f03c0    	ret
10052cf50: f90007e0    	str	x0, [sp, #0x8]
10052cf54: aa1e03e3    	mov	x3, x30
10052cf58: 97ed63f6    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
10052cf5c: f94007e0    	ldr	x0, [sp, #0x8]
10052cf60: 17ffff50    	b	0x10052cca0 <__text+0x52bca0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.removeHopByHop
		...
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.publicError
RANGE: 0x10052cf70-0x10052cff0
===============================================================

0000000100001000 <__text>:
10052cf70: f9400b90    	ldr	x16, [x28, #0x10]
10052cf74: eb3063ff    	cmp	sp, x16
10052cf78: 540002c9    	b.ls	0x10052cfd0 <__text+0x52bfd0>
10052cf7c: f81e0ffe    	str	x30, [sp, #-0x20]!
10052cf80: f81f83fd    	stur	x29, [sp, #-0x8]
10052cf84: d10023fd    	sub	x29, sp, #0x8
10052cf88: f90017e0    	str	x0, [sp, #0x28]
10052cf8c: f9001be1    	str	x1, [sp, #0x30]
10052cf90: b4000160    	cbz	x0, 0x10052cfbc <__text+0x52bfbc>
10052cf94: f9400c02    	ldr	x2, [x0, #0x18]
10052cf98: aa0103e0    	mov	x0, x1
10052cf9c: d63f0040    	blr	x2
10052cfa0: 97ef6700    	bl	0x100106ba0 <__text+0x105ba0>    ; -> strings.TrimSpace
10052cfa4: f108003f    	cmp	x1, #0x200
10052cfa8: 5400004d    	b.le	0x10052cfb0 <__text+0x52bfb0>
10052cfac: b27703e1    	orr	x1, xzr, #0x200
10052cfb0: f85f83fd    	ldur	x29, [sp, #-0x8]
10052cfb4: f84207fe    	ldr	x30, [sp], #0x20
10052cfb8: d65f03c0    	ret
10052cfbc: aa1f03e0    	mov	x0, xzr
10052cfc0: aa1f03e1    	mov	x1, xzr
10052cfc4: f85f83fd    	ldur	x29, [sp, #-0x8]
10052cfc8: f84207fe    	ldr	x30, [sp], #0x20
10052cfcc: d65f03c0    	ret
10052cfd0: a90087e0    	stp	x0, x1, [sp, #0x8]
10052cfd4: aa1e03e3    	mov	x3, x30
10052cfd8: 97ed63d6    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
10052cfdc: a94087e0    	ldp	x0, x1, [sp, #0x8]
10052cfe0: 17ffffe4    	b	0x10052cf70 <__text+0x52bf70>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.publicError
		...
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).config.deferwrap1
RANGE: 0x10052cff0-0x10052d070
===============================================================

0000000100001000 <__text>:
10052cff0: f9400b90    	ldr	x16, [x28, #0x10]
10052cff4: eb3063ff    	cmp	sp, x16
10052cff8: 54000309    	b.ls	0x10052d058 <__text+0x52c058>
10052cffc: f81e0ffe    	str	x30, [sp, #-0x20]!
10052d000: f81f83fd    	stur	x29, [sp, #-0x8]
10052d004: d10023fd    	sub	x29, sp, #0x8
10052d008: f9400740    	ldr	x0, [x26, #0x8]
10052d00c: 3980001b    	ldrsb	x27, [x0]
10052d010: 91004002    	add	x2, x0, #0x10
10052d014: d0003ffb    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052d018: 39524363    	ldrb	w3, [x27, #0x490]
10052d01c: 360000a3    	tbz	w3, #0x0, 0x10052d030 <__text+0x52c030>
10052d020: 92800003    	mov	x3, #-0x1               ; =-1
10052d024: b8e30041    	ldaddal	w3, w1, [x2]
10052d028: 8b030021    	add	x1, x1, x3
10052d02c: 14000006    	b	0x10052d044 <__text+0x52c044>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).config.deferwrap1
10052d030: 92800003    	mov	x3, #-0x1               ; =-1
10052d034: 885ffc41    	ldaxr	w1, [x2]
10052d038: 8b030021    	add	x1, x1, x3
10052d03c: 881bfc41    	stlxr	w27, w1, [x2]
10052d040: b5ffffbb    	cbnz	x27, 0x10052d034 <__text+0x52c034>
10052d044: 36f80041    	tbz	w1, #0x1f, 0x10052d04c <__text+0x52c04c>
10052d048: 97ed808a    	bl	0x10008d270 <__text+0x8c270>    ; -> sync.(*RWMutex).rUnlockSlow
10052d04c: f85f83fd    	ldur	x29, [sp, #-0x8]
10052d050: f84207fe    	ldr	x30, [sp], #0x20
10052d054: d65f03c0    	ret
10052d058: aa1e03e3    	mov	x3, x30
10052d05c: 97ed6395    	bl	0x100085eb0 <__text+0x84eb0>    ; -> runtime.morestack
10052d060: 17ffffe4    	b	0x10052cff0 <__text+0x52bff0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).config.deferwrap1
		...
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket.func1
RANGE: 0x10052d070-0x10052d0b0
===============================================================

0000000100001000 <__text>:
10052d070: f9400b90    	ldr	x16, [x28, #0x10]
10052d074: eb3063ff    	cmp	sp, x16
10052d078: 54000169    	b.ls	0x10052d0a4 <__text+0x52c0a4>
10052d07c: f81e0ffe    	str	x30, [sp, #-0x20]!
10052d080: f81f83fd    	stur	x29, [sp, #-0x8]
10052d084: d10023fd    	sub	x29, sp, #0x8
10052d088: a9408341    	ldp	x1, x0, [x26, #0x8]
10052d08c: 39400021    	ldrb	w1, [x1]
10052d090: 37000041    	tbnz	w1, #0x0, 0x10052d098 <__text+0x52c098>
10052d094: 97ffe95b    	bl	0x100527600 <__text+0x526600>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Lease).MarkBroken
10052d098: f85f83fd    	ldur	x29, [sp, #-0x8]
10052d09c: f84207fe    	ldr	x30, [sp], #0x20
10052d0a0: d65f03c0    	ret
10052d0a4: aa1e03e3    	mov	x3, x30
10052d0a8: 97ed6382    	bl	0x100085eb0 <__text+0x84eb0>    ; -> runtime.morestack
10052d0ac: 17fffff1    	b	0x10052d070 <__text+0x52c070>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket.func1
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardHTTP.deferwrap1
RANGE: 0x10052d0b0-0x10052d0f0
===============================================================

0000000100001000 <__text>:
10052d0b0: f9400b90    	ldr	x16, [x28, #0x10]
10052d0b4: eb3063ff    	cmp	sp, x16
10052d0b8: 54000149    	b.ls	0x10052d0e0 <__text+0x52c0e0>
10052d0bc: f81e0ffe    	str	x30, [sp, #-0x20]!
10052d0c0: f81f83fd    	stur	x29, [sp, #-0x8]
10052d0c4: d10023fd    	sub	x29, sp, #0x8
10052d0c8: a9408341    	ldp	x1, x0, [x26, #0x8]
10052d0cc: f9400c21    	ldr	x1, [x1, #0x18]
10052d0d0: d63f0020    	blr	x1
10052d0d4: f85f83fd    	ldur	x29, [sp, #-0x8]
10052d0d8: f84207fe    	ldr	x30, [sp], #0x20
10052d0dc: d65f03c0    	ret
10052d0e0: aa1e03e3    	mov	x3, x30
10052d0e4: 97ed6373    	bl	0x100085eb0 <__text+0x84eb0>    ; -> runtime.morestack
10052d0e8: 17fffff2    	b	0x10052d0b0 <__text+0x52c0b0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardHTTP.deferwrap1
10052d0ec: 00000000    	udf	#0x0
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).forwardWebSocket.func2
RANGE: 0x10052d0f0-0x10052d100
===============================================================

0000000100001000 <__text>:
10052d0f0: d65f03c0    	ret
		...
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.Server.github.com/Wei-Shaw/sub2api/pkg/pluginapi/v1.testEmbeddedByValue
RANGE: 0x10052d100-0x10052d110
===============================================================

0000000100001000 <__text>:
10052d100: d65f03c0    	ret
		...
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.(*Server).github.com/Wei-Shaw/sub2api/pkg/pluginapi/v1.testEmbeddedByValue
RANGE: 0x10052d110-0x10052d120
===============================================================

0000000100001000 <__text>:
10052d110: 3980001b    	ldrsb	x27, [x0]
10052d114: d65f03c0    	ret
		...
