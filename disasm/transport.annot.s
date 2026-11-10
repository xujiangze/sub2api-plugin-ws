===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.New
RANGE: 0x100518490-0x1005185b0
===============================================================

0000000100001000 <__text>:
100518490: f9400b90    	ldr	x16, [x28, #0x10]
100518494: d10203f1    	sub	x17, sp, #0x80
100518498: eb10023f    	cmp	x17, x16
10051849c: 54000849    	b.ls	0x1005185a4 <__text+0x5175a4>
1005184a0: d10403f4    	sub	x20, sp, #0x100
1005184a4: a93ffa9d    	stp	x29, x30, [x20, #-0x8]
1005184a8: 9100029f    	mov	sp, x20
1005184ac: d10023fd    	sub	x29, sp, #0x8
1005184b0: b27d03e0    	orr	x0, xzr, #0x8
1005184b4: f00036a1    	adrp	x1, 0x100bef000 <_xpc_date_create_from_current+0x100bef000>
1005184b8: 91070021    	add	x1, x1, #0x1c0
1005184bc: b24003e2    	orr	x2, xzr, #0x1
1005184c0: 97ec192c    	bl	0x10001e970 <__text+0x1d970>    ; -> runtime.mallocgcSmallScanNoHeaderSC1
1005184c4: f90023e0    	str	x0, [sp, #0x40]
1005184c8: 910123e3    	add	x3, sp, #0x48
1005184cc: 910423e4    	add	x4, sp, #0x108
1005184d0: ad404490    	ldp	q16, q17, [x4]
1005184d4: ad004470    	stp	q16, q17, [x3]
1005184d8: ad414490    	ldp	q16, q17, [x4, #0x20]
1005184dc: ad014470    	stp	q16, q17, [x3, #0x20]
1005184e0: ad424490    	ldp	q16, q17, [x4, #0x40]
1005184e4: ad024470    	stp	q16, q17, [x3, #0x40]
1005184e8: ad434490    	ldp	q16, q17, [x4, #0x60]
1005184ec: ad034470    	stp	q16, q17, [x3, #0x60]
1005184f0: ad444490    	ldp	q16, q17, [x4, #0x80]
1005184f4: ad044470    	stp	q16, q17, [x3, #0x80]
1005184f8: f9405099    	ldr	x25, [x4, #0xa0]
1005184fc: f9005079    	str	x25, [x3, #0xa0]
100518500: 97ed9a58    	bl	0x10007ee60 <__text+0x7de60>    ; -> runtime.makemap_small
100518504: f9007be0    	str	x0, [sp, #0xf0]
100518508: b0003860    	adrp	x0, 0x100c25000 <_xpc_date_create_from_current+0x100c25000>
10051850c: 9109e000    	add	x0, x0, #0x278
100518510: 97ec176c    	bl	0x10001e2c0 <__text+0x1d2c0>    ; -> runtime.newobject
100518514: f000409b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100518518: b94c2363    	ldr	w3, [x27, #0xc20]
10051851c: 34000183    	cbz	w3, 0x10051854c <__text+0x51754c>
100518520: f9001fe0    	str	x0, [sp, #0x38]
100518524: f9405803    	ldr	x3, [x0, #0xb0]
100518528: 97edbe12    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
10051852c: f9407be4    	ldr	x4, [sp, #0xf0]
100518530: a9000f24    	stp	x4, x3, [x25]
100518534: aa0003e1    	mov	x1, x0
100518538: 910123e2    	add	x2, sp, #0x48
10051853c: f0003a80    	adrp	x0, 0x100c6b000 <_xpc_date_create_from_current+0x100c6b000>
100518540: 911d6000    	add	x0, x0, #0x758
100518544: 97ec26d7    	bl	0x1000220a0 <__text+0x210a0>    ; -> runtime.wbMove
100518548: f9401fe0    	ldr	x0, [sp, #0x38]
10051854c: 910123e2    	add	x2, sp, #0x48
100518550: ad404450    	ldp	q16, q17, [x2]
100518554: ad004410    	stp	q16, q17, [x0]
100518558: ad414450    	ldp	q16, q17, [x2, #0x20]
10051855c: ad014410    	stp	q16, q17, [x0, #0x20]
100518560: ad424450    	ldp	q16, q17, [x2, #0x40]
100518564: ad024410    	stp	q16, q17, [x0, #0x40]
100518568: ad434450    	ldp	q16, q17, [x2, #0x60]
10051856c: ad034410    	stp	q16, q17, [x0, #0x60]
100518570: ad444450    	ldp	q16, q17, [x2, #0x80]
100518574: ad044410    	stp	q16, q17, [x0, #0x80]
100518578: f9405059    	ldr	x25, [x2, #0xa0]
10051857c: f9005019    	str	x25, [x0, #0xa0]
100518580: f9407be2    	ldr	x2, [sp, #0xf0]
100518584: f9005802    	str	x2, [x0, #0xb0]
100518588: aa0003e1    	mov	x1, x0
10051858c: f94023e0    	ldr	x0, [sp, #0x40]
100518590: 97ed96e0    	bl	0x10007e110 <__text+0x7d110>    ; -> sync/atomic.StorePointer
100518594: f94023e0    	ldr	x0, [sp, #0x40]
100518598: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
10051859c: 910403ff    	add	sp, sp, #0x100
1005185a0: d65f03c0    	ret
1005185a4: aa1e03e3    	mov	x3, x30
1005185a8: 97edb662    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
1005185ac: 17ffffb9    	b	0x100518490 <__text+0x517490>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.New
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*Pool).Apply
RANGE: 0x1005185b0-0x1005186d0
===============================================================

0000000100001000 <__text>:
1005185b0: f9400b90    	ldr	x16, [x28, #0x10]
1005185b4: d10183f1    	sub	x17, sp, #0x60
1005185b8: eb10023f    	cmp	x17, x16
1005185bc: 540007e9    	b.ls	0x1005186b8 <__text+0x5176b8>
1005185c0: f8120ffe    	str	x30, [sp, #-0xe0]!
1005185c4: f81f83fd    	stur	x29, [sp, #-0x8]
1005185c8: d10023fd    	sub	x29, sp, #0x8
1005185cc: f900cbe0    	str	x0, [sp, #0x190]
1005185d0: 9100a3e0    	add	x0, sp, #0x28
1005185d4: 9103a3e1    	add	x1, sp, #0xe8
1005185d8: ad404430    	ldp	q16, q17, [x1]
1005185dc: ad004410    	stp	q16, q17, [x0]
1005185e0: ad414430    	ldp	q16, q17, [x1, #0x20]
1005185e4: ad014410    	stp	q16, q17, [x0, #0x20]
1005185e8: ad424430    	ldp	q16, q17, [x1, #0x40]
1005185ec: ad024410    	stp	q16, q17, [x0, #0x40]
1005185f0: ad434430    	ldp	q16, q17, [x1, #0x60]
1005185f4: ad034410    	stp	q16, q17, [x0, #0x60]
1005185f8: ad444430    	ldp	q16, q17, [x1, #0x80]
1005185fc: ad044410    	stp	q16, q17, [x0, #0x80]
100518600: f9405039    	ldr	x25, [x1, #0xa0]
100518604: f9005019    	str	x25, [x0, #0xa0]
100518608: 97ed9a16    	bl	0x10007ee60 <__text+0x7de60>    ; -> runtime.makemap_small
10051860c: f9006be0    	str	x0, [sp, #0xd0]
100518610: b0003860    	adrp	x0, 0x100c25000 <_xpc_date_create_from_current+0x100c25000>
100518614: 9109e000    	add	x0, x0, #0x278
100518618: 97ec172a    	bl	0x10001e2c0 <__text+0x1d2c0>    ; -> runtime.newobject
10051861c: f000409b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100518620: b94c2361    	ldr	w1, [x27, #0xc20]
100518624: 34000181    	cbz	w1, 0x100518654 <__text+0x517654>
100518628: f90013e0    	str	x0, [sp, #0x20]
10051862c: f9405803    	ldr	x3, [x0, #0xb0]
100518630: 97edbdd0    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
100518634: f9406be4    	ldr	x4, [sp, #0xd0]
100518638: a9000f24    	stp	x4, x3, [x25]
10051863c: aa0003e1    	mov	x1, x0
100518640: 9100a3e2    	add	x2, sp, #0x28
100518644: f0003a80    	adrp	x0, 0x100c6b000 <_xpc_date_create_from_current+0x100c6b000>
100518648: 911d6000    	add	x0, x0, #0x758
10051864c: 97ec2695    	bl	0x1000220a0 <__text+0x210a0>    ; -> runtime.wbMove
100518650: f94013e0    	ldr	x0, [sp, #0x20]
100518654: 9100a3e2    	add	x2, sp, #0x28
100518658: ad404450    	ldp	q16, q17, [x2]
10051865c: ad004410    	stp	q16, q17, [x0]
100518660: ad414450    	ldp	q16, q17, [x2, #0x20]
100518664: ad014410    	stp	q16, q17, [x0, #0x20]
100518668: ad424450    	ldp	q16, q17, [x2, #0x40]
10051866c: ad024410    	stp	q16, q17, [x0, #0x40]
100518670: ad434450    	ldp	q16, q17, [x2, #0x60]
100518674: ad034410    	stp	q16, q17, [x0, #0x60]
100518678: ad444450    	ldp	q16, q17, [x2, #0x80]
10051867c: ad044410    	stp	q16, q17, [x0, #0x80]
100518680: f9405059    	ldr	x25, [x2, #0xa0]
100518684: f9005019    	str	x25, [x0, #0xa0]
100518688: f9406be2    	ldr	x2, [sp, #0xd0]
10051868c: f9005802    	str	x2, [x0, #0xb0]
100518690: f940cbe2    	ldr	x2, [sp, #0x190]
100518694: 3980005b    	ldrsb	x27, [x2]
100518698: aa0003e1    	mov	x1, x0
10051869c: aa0203e0    	mov	x0, x2
1005186a0: 97ed96ac    	bl	0x10007e150 <__text+0x7d150>    ; -> sync/atomic.SwapPointer
1005186a4: b4000040    	cbz	x0, 0x1005186ac <__text+0x5176ac>
1005186a8: 94000256    	bl	0x100519000 <__text+0x518000>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*state).closeIdle
1005186ac: f85f83fd    	ldur	x29, [sp, #-0x8]
1005186b0: f84e07fe    	ldr	x30, [sp], #0xe0
1005186b4: d65f03c0    	ret
1005186b8: f9005be0    	str	x0, [sp, #0xb0]
1005186bc: aa1e03e3    	mov	x3, x30
1005186c0: 97edb61c    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
1005186c4: f9405be0    	ldr	x0, [sp, #0xb0]
1005186c8: 17ffffba    	b	0x1005185b0 <__text+0x5175b0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*Pool).Apply
1005186cc: 00000000    	udf	#0x0
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*Pool).Config
RANGE: 0x1005186d0-0x100518800
===============================================================

0000000100001000 <__text>:
1005186d0: f9400b90    	ldr	x16, [x28, #0x10]
1005186d4: d10103f1    	sub	x17, sp, #0x40
1005186d8: eb10023f    	cmp	x17, x16
1005186dc: 54000869    	b.ls	0x1005187e8 <__text+0x5177e8>
1005186e0: f8140ffe    	str	x30, [sp, #-0xc0]!
1005186e4: f81f83fd    	stur	x29, [sp, #-0x8]
1005186e8: d10023fd    	sub	x29, sp, #0x8
1005186ec: 910323e1    	add	x1, sp, #0xc8
1005186f0: a9007c3f    	stp	xzr, xzr, [x1]
1005186f4: a9017c3f    	stp	xzr, xzr, [x1, #0x10]
1005186f8: a9027c3f    	stp	xzr, xzr, [x1, #0x20]
1005186fc: a9037c3f    	stp	xzr, xzr, [x1, #0x30]
100518700: a9047c3f    	stp	xzr, xzr, [x1, #0x40]
100518704: a9057c3f    	stp	xzr, xzr, [x1, #0x50]
100518708: a9067c3f    	stp	xzr, xzr, [x1, #0x60]
10051870c: a9077c3f    	stp	xzr, xzr, [x1, #0x70]
100518710: a9087c3f    	stp	xzr, xzr, [x1, #0x80]
100518714: a9097c3f    	stp	xzr, xzr, [x1, #0x90]
100518718: f900503f    	str	xzr, [x1, #0xa0]
10051871c: c8dffc00    	ldar	x0, [x0]
100518720: b4000200    	cbz	x0, 0x100518760 <__text+0x517760>
100518724: ad404410    	ldp	q16, q17, [x0]
100518728: ad004430    	stp	q16, q17, [x1]
10051872c: ad414410    	ldp	q16, q17, [x0, #0x20]
100518730: ad014430    	stp	q16, q17, [x1, #0x20]
100518734: ad424410    	ldp	q16, q17, [x0, #0x40]
100518738: ad024430    	stp	q16, q17, [x1, #0x40]
10051873c: ad434410    	ldp	q16, q17, [x0, #0x60]
100518740: ad034430    	stp	q16, q17, [x1, #0x60]
100518744: ad444410    	ldp	q16, q17, [x0, #0x80]
100518748: ad044430    	stp	q16, q17, [x1, #0x80]
10051874c: f9405019    	ldr	x25, [x0, #0xa0]
100518750: f9005039    	str	x25, [x1, #0xa0]
100518754: f85f83fd    	ldur	x29, [sp, #-0x8]
100518758: f84c07fe    	ldr	x30, [sp], #0xc0
10051875c: d65f03c0    	ret
100518760: 910043e0    	add	x0, sp, #0x10
100518764: d0002ec1    	adrp	x1, 0x100af2000 <_xpc_date_create_from_current+0x100af2000>
100518768: 9128e021    	add	x1, x1, #0xa38
10051876c: ad404430    	ldp	q16, q17, [x1]
100518770: ad004410    	stp	q16, q17, [x0]
100518774: ad414430    	ldp	q16, q17, [x1, #0x20]
100518778: ad014410    	stp	q16, q17, [x0, #0x20]
10051877c: ad424430    	ldp	q16, q17, [x1, #0x40]
100518780: ad024410    	stp	q16, q17, [x0, #0x40]
100518784: ad434430    	ldp	q16, q17, [x1, #0x60]
100518788: ad034410    	stp	q16, q17, [x0, #0x60]
10051878c: ad444430    	ldp	q16, q17, [x1, #0x80]
100518790: ad044410    	stp	q16, q17, [x0, #0x80]
100518794: f9405039    	ldr	x25, [x1, #0xa0]
100518798: f9005019    	str	x25, [x0, #0xa0]
10051879c: 97ed99b1    	bl	0x10007ee60 <__text+0x7de60>    ; -> runtime.makemap_small
1005187a0: f9005be0    	str	x0, [sp, #0xb0]
1005187a4: 910323e0    	add	x0, sp, #0xc8
1005187a8: 910043e1    	add	x1, sp, #0x10
1005187ac: ad404430    	ldp	q16, q17, [x1]
1005187b0: ad004410    	stp	q16, q17, [x0]
1005187b4: ad414430    	ldp	q16, q17, [x1, #0x20]
1005187b8: ad014410    	stp	q16, q17, [x0, #0x20]
1005187bc: ad424430    	ldp	q16, q17, [x1, #0x40]
1005187c0: ad024410    	stp	q16, q17, [x0, #0x40]
1005187c4: ad434430    	ldp	q16, q17, [x1, #0x60]
1005187c8: ad034410    	stp	q16, q17, [x0, #0x60]
1005187cc: ad444430    	ldp	q16, q17, [x1, #0x80]
1005187d0: ad044410    	stp	q16, q17, [x0, #0x80]
1005187d4: f9405039    	ldr	x25, [x1, #0xa0]
1005187d8: f9005019    	str	x25, [x0, #0xa0]
1005187dc: f85f83fd    	ldur	x29, [sp, #-0x8]
1005187e0: f84c07fe    	ldr	x30, [sp], #0xc0
1005187e4: d65f03c0    	ret
1005187e8: f9005be0    	str	x0, [sp, #0xb0]
1005187ec: aa1e03e3    	mov	x3, x30
1005187f0: 97edb5d0    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
1005187f4: f9405be0    	ldr	x0, [sp, #0xb0]
1005187f8: 17ffffb6    	b	0x1005186d0 <__text+0x5176d0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*Pool).Config
1005187fc: 00000000    	udf	#0x0
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*Pool).Acquire
RANGE: 0x100518800-0x100518e00
===============================================================

0000000100001000 <__text>:
100518800: f9400b90    	ldr	x16, [x28, #0x10]
100518804: d10583f1    	sub	x17, sp, #0x160
100518808: eb10023f    	cmp	x17, x16
10051880c: 54002e69    	b.ls	0x100518dd8 <__text+0x517dd8>
100518810: d10783f4    	sub	x20, sp, #0x1e0
100518814: a93ffa9d    	stp	x29, x30, [x20, #-0x8]
100518818: 9100029f    	mov	sp, x20
10051881c: d10023fd    	sub	x29, sp, #0x8
100518820: f90103e3    	str	x3, [sp, #0x200]
100518824: c8dffc05    	ldar	x5, [x0]
100518828: b4002b25    	cbz	x5, 0x100518d8c <__text+0x517d8c>
10051882c: f900fbe1    	str	x1, [sp, #0x1f0]
100518830: b901fbe2    	str	w2, [sp, #0x1f8]
100518834: f900e7e5    	str	x5, [sp, #0x1c8]
100518838: 910443e2    	add	x2, sp, #0x110
10051883c: ad4044b0    	ldp	q16, q17, [x5]
100518840: ad004450    	stp	q16, q17, [x2]
100518844: ad4144b0    	ldp	q16, q17, [x5, #0x20]
100518848: ad014450    	stp	q16, q17, [x2, #0x20]
10051884c: ad4244b0    	ldp	q16, q17, [x5, #0x40]
100518850: ad024450    	stp	q16, q17, [x2, #0x40]
100518854: ad4344b0    	ldp	q16, q17, [x5, #0x60]
100518858: ad034450    	stp	q16, q17, [x2, #0x60]
10051885c: ad4444b0    	ldp	q16, q17, [x5, #0x80]
100518860: ad044450    	stp	q16, q17, [x2, #0x80]
100518864: f94050b9    	ldr	x25, [x5, #0xa0]
100518868: f9005059    	str	x25, [x2, #0xa0]
10051886c: 910023e5    	add	x5, sp, #0x8
100518870: ad404450    	ldp	q16, q17, [x2]
100518874: ad0044b0    	stp	q16, q17, [x5]
100518878: ad414450    	ldp	q16, q17, [x2, #0x20]
10051887c: ad0144b0    	stp	q16, q17, [x5, #0x20]
100518880: ad424450    	ldp	q16, q17, [x2, #0x40]
100518884: ad0244b0    	stp	q16, q17, [x5, #0x40]
100518888: ad434450    	ldp	q16, q17, [x2, #0x60]
10051888c: ad0344b0    	stp	q16, q17, [x5, #0x60]
100518890: ad444450    	ldp	q16, q17, [x2, #0x80]
100518894: ad0444b0    	stp	q16, q17, [x5, #0x80]
100518898: f9405059    	ldr	x25, [x2, #0xa0]
10051889c: f90050b9    	str	x25, [x5, #0xa0]
1005188a0: aa0303e0    	mov	x0, x3
1005188a4: aa0403e1    	mov	x1, x4
1005188a8: 97ffecae    	bl	0x100513b60 <__text+0x512b60>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.Config.ResolveProxy
1005188ac: b50025e3    	cbnz	x3, 0x100518d68 <__text+0x517d68>
1005188b0: f900e3e1    	str	x1, [sp, #0x1c0]
1005188b4: f90077e0    	str	x0, [sp, #0xe8]
1005188b8: f90067e2    	str	x2, [sp, #0xc8]
1005188bc: f940fbe0    	ldr	x0, [sp, #0x1f0]
1005188c0: d2800141    	mov	x1, #0xa                ; =10
1005188c4: 97ebe5bf    	bl	0x100011fc0 <__text+0x10fc0>    ; -> internal/strconv.FormatInt
1005188c8: aa0103e2    	mov	x2, x1
1005188cc: b0000563    	adrp	x3, 0x1005c5000 <_xpc_date_create_from_current+0x1005c5000>
1005188d0: 91384063    	add	x3, x3, #0xe10
1005188d4: b24003e4    	orr	x4, xzr, #0x1
1005188d8: f940e3e5    	ldr	x5, [sp, #0x1c0]
1005188dc: f94067e6    	ldr	x6, [sp, #0xc8]
1005188e0: aa0003e1    	mov	x1, x0
1005188e4: aa1f03e0    	mov	x0, xzr
1005188e8: 97ed3546    	bl	0x100065e00 <__text+0x64e00>    ; -> runtime.concatstring3
1005188ec: f9007fe0    	str	x0, [sp, #0xf8]
1005188f0: f9006be1    	str	x1, [sp, #0xd0]
1005188f4: 97ef0737    	bl	0x1000da5d0 <__text+0xd95d0>    ; -> time.Now
1005188f8: d503201f    	nop
1005188fc: b6f800c0    	tbz	x0, #0x3f, 0x100518914 <__text+0x517914>
100518900: d35ef804    	ubfx	x4, x0, #30, #33
100518904: d28ff005    	mov	x5, #0x7f80             ; =32640
100518908: f2baf625    	movk	x5, #0xd7b1, lsl #16
10051890c: f2c001a5    	movk	x5, #0xd, lsl #32
100518910: 8b050081    	add	x1, x4, x5
100518914: 92407404    	and	x4, x0, #0x3fffffff
100518918: d2994005    	mov	x5, #0xca00             ; =51712
10051891c: f2a77345    	movk	x5, #0x3b9a, lsl #16
100518920: 9b051024    	madd	x4, x1, x5, x4
100518924: d503201f    	nop
100518928: d2b85cc5    	mov	x5, #0xc2e60000         ; =3269853184
10051892c: f2df8285    	movk	x5, #0xfc14, lsl #32
100518930: f2ebc9a5    	movk	x5, #0x5e4d, lsl #48
100518934: cb050084    	sub	x4, x4, x5
100518938: f940e7e5    	ldr	x5, [sp, #0x1c8]
10051893c: 9102a0a6    	add	x6, x5, #0xa8
100518940: f000409b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100518944: 39524367    	ldrb	w7, [x27, #0x490]
100518948: 360000e7    	tbz	w7, #0x0, 0x100518964 <__text+0x517964>
10051894c: b24003e7    	orr	x7, xzr, #0x1
100518950: 2a1f03fb    	mov	w27, wzr
100518954: 88fbfcc7    	casal	w27, w7, [x6]
100518958: 6b1f037f    	cmp	w27, wzr
10051895c: 9a9f17e8    	cset	x8, eq
100518960: 14000008    	b	0x100518980 <__text+0x517980>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*Pool).Acquire
100518964: b24003e7    	orr	x7, xzr, #0x1
100518968: 885ffcdb    	ldaxr	w27, [x6]
10051896c: 6b1f037f    	cmp	w27, wzr
100518970: 54000061    	b.ne	0x10051897c <__text+0x51797c>
100518974: 881bfcc7    	stlxr	w27, w7, [x6]
100518978: b5ffff9b    	cbnz	x27, 0x100518968 <__text+0x517968>
10051897c: 9a9f17e8    	cset	x8, eq
100518980: f90063e4    	str	x4, [sp, #0xc0]
100518984: f900dfe6    	str	x6, [sp, #0x1b8]
100518988: 9102a0a0    	add	x0, x5, #0xa8
10051898c: f9007be0    	str	x0, [sp, #0xf0]
100518990: 37000068    	tbnz	w8, #0x0, 0x10051899c <__text+0x51799c>
100518994: 97edca8f    	bl	0x10008b3d0 <__text+0x8a3d0>    ; -> internal/sync.(*Mutex).lockSlow
100518998: f940e7e5    	ldr	x5, [sp, #0x1c8]
10051899c: f94058a1    	ldr	x1, [x5, #0xb0]
1005189a0: 90003360    	adrp	x0, 0x100b84000 <_xpc_date_create_from_current+0x100b84000>
1005189a4: 911e6000    	add	x0, x0, #0x798
1005189a8: f9407fe2    	ldr	x2, [sp, #0xf8]
1005189ac: f9406be3    	ldr	x3, [sp, #0xd0]
1005189b0: 97ebcda4    	bl	0x10000c040 <__text+0xb040>    ; -> runtime.mapaccess1_faststr
1005189b4: f9400004    	ldr	x4, [x0]
1005189b8: b4000064    	cbz	x4, 0x1005189c4 <__text+0x5179c4>
1005189bc: aa0403e3    	mov	x3, x4
1005189c0: 140000a3    	b	0x100518c4c <__text+0x517c4c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*Pool).Acquire
1005189c4: f940e7e0    	ldr	x0, [sp, #0x1c8]
1005189c8: f9405803    	ldr	x3, [x0, #0xb0]
1005189cc: b4000063    	cbz	x3, 0x1005189d8 <__text+0x5179d8>
1005189d0: f9400063    	ldr	x3, [x3]
1005189d4: 14000002    	b	0x1005189dc <__text+0x5179dc>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*Pool).Acquire
1005189d8: aa1f03e3    	mov	x3, xzr
1005189dc: f9402004    	ldr	x4, [x0, #0x40]
1005189e0: eb04007f    	cmp	x3, x4
1005189e4: 5400006a    	b.ge	0x1005189f0 <__text+0x5179f0>
1005189e8: aa1f03e1    	mov	x1, xzr
1005189ec: 14000004    	b	0x1005189fc <__text+0x5179fc>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*Pool).Acquire
1005189f0: 940001d0    	bl	0x100519130 <__text+0x518130>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*state).evictOldestIdleLocked
1005189f4: d2400001    	eor	x1, x0, #0x1
1005189f8: f940e7e0    	ldr	x0, [sp, #0x1c8]
1005189fc: 360004e1    	tbz	w1, #0x0, 0x100518a98 <__text+0x517a98>
100518a00: d503201f    	nop
100518a04: d503201f    	nop
100518a08: f000409b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100518a0c: 39524363    	ldrb	w3, [x27, #0x490]
100518a10: 360000c3    	tbz	w3, #0x0, 0x100518a28 <__text+0x517a28>
100518a14: 92800003    	mov	x3, #-0x1               ; =-1
100518a18: f940dfe4    	ldr	x4, [sp, #0x1b8]
100518a1c: b8e30081    	ldaddal	w3, w1, [x4]
100518a20: 8b030021    	add	x1, x1, x3
100518a24: 14000007    	b	0x100518a40 <__text+0x517a40>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*Pool).Acquire
100518a28: 92800003    	mov	x3, #-0x1               ; =-1
100518a2c: f940dfe4    	ldr	x4, [sp, #0x1b8]
100518a30: 885ffc81    	ldaxr	w1, [x4]
100518a34: 8b030021    	add	x1, x1, x3
100518a38: 881bfc81    	stlxr	w27, w1, [x4]
100518a3c: b5ffffbb    	cbnz	x27, 0x100518a30 <__text+0x517a30>
100518a40: 34000061    	cbz	w1, 0x100518a4c <__text+0x517a4c>
100518a44: f9407be0    	ldr	x0, [sp, #0xf0]
100518a48: 97edcb3e    	bl	0x10008b740 <__text+0x8a740>    ; -> internal/sync.(*Mutex).unlockSlow
100518a4c: b27c03e0    	orr	x0, xzr, #0x10
100518a50: d00036a1    	adrp	x1, 0x100bee000 <_xpc_date_create_from_current+0x100bee000>
100518a54: 91326021    	add	x1, x1, #0xc98
100518a58: b24003e2    	orr	x2, xzr, #0x1
100518a5c: 97ec1859    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
100518a60: f0000483    	adrp	x3, 0x1005ab000 <_xpc_date_create_from_current+0x1005ab000>
100518a64: 9125a063    	add	x3, x3, #0x968
100518a68: d2800664    	mov	x4, #0x33               ; =51
100518a6c: a9001003    	stp	x3, x4, [x0]
100518a70: aa1f03e1    	mov	x1, xzr
100518a74: aa1f03e2    	mov	x2, xzr
100518a78: aa1f03e3    	mov	x3, xzr
100518a7c: d0003ae4    	adrp	x4, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
100518a80: 91328084    	add	x4, x4, #0xca0
100518a84: aa0003e5    	mov	x5, x0
100518a88: aa1f03e0    	mov	x0, xzr
100518a8c: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100518a90: 910783ff    	add	sp, sp, #0x1e0
100518a94: d65f03c0    	ret
100518a98: 910443e2    	add	x2, sp, #0x110
100518a9c: ad404410    	ldp	q16, q17, [x0]
100518aa0: ad004450    	stp	q16, q17, [x2]
100518aa4: ad414410    	ldp	q16, q17, [x0, #0x20]
100518aa8: ad014450    	stp	q16, q17, [x2, #0x20]
100518aac: ad424410    	ldp	q16, q17, [x0, #0x40]
100518ab0: ad024450    	stp	q16, q17, [x2, #0x40]
100518ab4: ad434410    	ldp	q16, q17, [x0, #0x60]
100518ab8: ad034450    	stp	q16, q17, [x2, #0x60]
100518abc: ad444410    	ldp	q16, q17, [x0, #0x80]
100518ac0: ad044450    	stp	q16, q17, [x2, #0x80]
100518ac4: f9405019    	ldr	x25, [x0, #0xa0]
100518ac8: f9005059    	str	x25, [x2, #0xa0]
100518acc: 910023e3    	add	x3, sp, #0x8
100518ad0: ad404450    	ldp	q16, q17, [x2]
100518ad4: ad004470    	stp	q16, q17, [x3]
100518ad8: ad414450    	ldp	q16, q17, [x2, #0x20]
100518adc: ad014470    	stp	q16, q17, [x3, #0x20]
100518ae0: ad424450    	ldp	q16, q17, [x2, #0x40]
100518ae4: ad024470    	stp	q16, q17, [x3, #0x40]
100518ae8: ad434450    	ldp	q16, q17, [x2, #0x60]
100518aec: ad034470    	stp	q16, q17, [x3, #0x60]
100518af0: ad444450    	ldp	q16, q17, [x2, #0x80]
100518af4: ad044470    	stp	q16, q17, [x3, #0x80]
100518af8: f9405059    	ldr	x25, [x2, #0xa0]
100518afc: f9005079    	str	x25, [x3, #0xa0]
100518b00: f94077e0    	ldr	x0, [sp, #0xe8]
100518b04: b981fbe1    	ldrsw	x1, [sp, #0x1f8]
100518b08: 94000216    	bl	0x100519360 <__text+0x518360>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.buildTransport
100518b0c: b4000441    	cbz	x1, 0x100518b94 <__text+0x517b94>
100518b10: d503201f    	nop
100518b14: d503201f    	nop
100518b18: f000409b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100518b1c: 39524366    	ldrb	w6, [x27, #0x490]
100518b20: 360000c6    	tbz	w6, #0x0, 0x100518b38 <__text+0x517b38>
100518b24: 92800006    	mov	x6, #-0x1               ; =-1
100518b28: f940dfe7    	ldr	x7, [sp, #0x1b8]
100518b2c: b8e600e8    	ldaddal	w6, w8, [x7]
100518b30: 8b060108    	add	x8, x8, x6
100518b34: 14000007    	b	0x100518b50 <__text+0x517b50>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*Pool).Acquire
100518b38: 92800006    	mov	x6, #-0x1               ; =-1
100518b3c: f940dfe7    	ldr	x7, [sp, #0x1b8]
100518b40: 885ffce8    	ldaxr	w8, [x7]
100518b44: 8b060108    	add	x8, x8, x6
100518b48: 881bfce8    	stlxr	w27, w8, [x7]
100518b4c: b5ffffbb    	cbnz	x27, 0x100518b40 <__text+0x517b40>
100518b50: 34000108    	cbz	w8, 0x100518b70 <__text+0x517b70>
100518b54: f90087e2    	str	x2, [sp, #0x108]
100518b58: f9006fe1    	str	x1, [sp, #0xd8]
100518b5c: f9407be0    	ldr	x0, [sp, #0xf0]
100518b60: aa0803e1    	mov	x1, x8
100518b64: 97edcaf7    	bl	0x10008b740 <__text+0x8a740>    ; -> internal/sync.(*Mutex).unlockSlow
100518b68: f9406fe1    	ldr	x1, [sp, #0xd8]
100518b6c: f94087e2    	ldr	x2, [sp, #0x108]
100518b70: aa1f03e0    	mov	x0, xzr
100518b74: aa1f03e3    	mov	x3, xzr
100518b78: aa0103e4    	mov	x4, x1
100518b7c: aa0203e5    	mov	x5, x2
100518b80: aa1f03e1    	mov	x1, xzr
100518b84: aa1f03e2    	mov	x2, xzr
100518b88: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100518b8c: 910783ff    	add	sp, sp, #0x1e0
100518b90: d65f03c0    	ret
100518b94: f90073e0    	str	x0, [sp, #0xe0]
100518b98: b27b03e0    	orr	x0, xzr, #0x20
100518b9c: b00038e1    	adrp	x1, 0x100c35000 <_xpc_date_create_from_current+0x100c35000>
100518ba0: 911c4021    	add	x1, x1, #0x710
100518ba4: b24003e2    	orr	x2, xzr, #0x1
100518ba8: 97ec19d2    	bl	0x10001f2f0 <__text+0x1e2f0>    ; -> runtime.mallocgcSmallScanNoHeaderSC4
100518bac: f90083e0    	str	x0, [sp, #0x100]
100518bb0: b27c07e0    	orr	x0, xzr, #0x30
100518bb4: b00038e1    	adrp	x1, 0x100c35000 <_xpc_date_create_from_current+0x100c35000>
100518bb8: 91164021    	add	x1, x1, #0x590
100518bbc: b24003e2    	orr	x2, xzr, #0x1
100518bc0: 97ec1aa0    	bl	0x10001f640 <__text+0x1e640>    ; -> runtime.mallocgcSmallScanNoHeaderSC5
100518bc4: f0003ae3    	adrp	x3, 0x100c77000 <_xpc_date_create_from_current+0x100c77000>
100518bc8: 911d8063    	add	x3, x3, #0x760
100518bcc: f9000003    	str	x3, [x0]
100518bd0: f000409b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100518bd4: b94c2363    	ldr	w3, [x27, #0xc20]
100518bd8: 35000083    	cbnz	w3, 0x100518be8 <__text+0x517be8>
100518bdc: f94083e4    	ldr	x4, [sp, #0x100]
100518be0: f94073e7    	ldr	x7, [sp, #0xe0]
100518be4: 14000007    	b	0x100518c00 <__text+0x517c00>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*Pool).Acquire
100518be8: f94083e4    	ldr	x4, [sp, #0x100]
100518bec: a9401885    	ldp	x5, x6, [x4]
100518bf0: 97edbc68    	bl	0x100087d90 <__text+0x86d90>    ; -> runtime.gcWriteBarrier4
100518bf4: f94073e7    	ldr	x7, [sp, #0xe0]
100518bf8: a9000327    	stp	x7, x0, [x25]
100518bfc: a9011b25    	stp	x5, x6, [x25, #0x10]
100518c00: f9000407    	str	x7, [x0, #0x8]
100518c04: a9001c80    	stp	x0, x7, [x4]
100518c08: f940e7e4    	ldr	x4, [sp, #0x1c8]
100518c0c: f9405881    	ldr	x1, [x4, #0xb0]
100518c10: 90003360    	adrp	x0, 0x100b84000 <_xpc_date_create_from_current+0x100b84000>
100518c14: 911e6000    	add	x0, x0, #0x798
100518c18: f9407fe2    	ldr	x2, [sp, #0xf8]
100518c1c: f9406be3    	ldr	x3, [sp, #0xd0]
100518c20: 97ebcdc4    	bl	0x10000c330 <__text+0xb330>    ; -> runtime.mapassign_faststr
100518c24: f000409b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100518c28: b94c2364    	ldr	w4, [x27, #0xc20]
100518c2c: 35000064    	cbnz	w4, 0x100518c38 <__text+0x517c38>
100518c30: f94083e3    	ldr	x3, [sp, #0x100]
100518c34: 14000005    	b	0x100518c48 <__text+0x517c48>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*Pool).Acquire
100518c38: f9400002    	ldr	x2, [x0]
100518c3c: 97edbc4d    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
100518c40: f94083e3    	ldr	x3, [sp, #0x100]
100518c44: a9000b23    	stp	x3, x2, [x25]
100518c48: f9000003    	str	x3, [x0]
100518c4c: 3980007b    	ldrsb	x27, [x3]
100518c50: 91004062    	add	x2, x3, #0x10
100518c54: f94063e4    	ldr	x4, [sp, #0xc0]
100518c58: c89ffc44    	stlr	x4, [x2]
100518c5c: d503201f    	nop
100518c60: 91006062    	add	x2, x3, #0x18
100518c64: f000409b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100518c68: 39524364    	ldrb	w4, [x27, #0x490]
100518c6c: 360000a4    	tbz	w4, #0x0, 0x100518c80 <__text+0x517c80>
100518c70: b24003e4    	orr	x4, xzr, #0x1
100518c74: f8e40045    	ldaddal	x4, x5, [x2]
100518c78: 8b0400a5    	add	x5, x5, x4
100518c7c: 14000006    	b	0x100518c94 <__text+0x517c94>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*Pool).Acquire
100518c80: b24003e4    	orr	x4, xzr, #0x1
100518c84: c85ffc45    	ldaxr	x5, [x2]
100518c88: 8b0400a5    	add	x5, x5, x4
100518c8c: c81bfc45    	stlxr	w27, x5, [x2]
100518c90: b5ffffbb    	cbnz	x27, 0x100518c84 <__text+0x517c84>
100518c94: d503201f    	nop
100518c98: d503201f    	nop
100518c9c: f000409b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100518ca0: 39524362    	ldrb	w2, [x27, #0x490]
100518ca4: 360000c2    	tbz	w2, #0x0, 0x100518cbc <__text+0x517cbc>
100518ca8: 92800002    	mov	x2, #-0x1               ; =-1
100518cac: f940dfe4    	ldr	x4, [sp, #0x1b8]
100518cb0: b8e20081    	ldaddal	w2, w1, [x4]
100518cb4: 8b020021    	add	x1, x1, x2
100518cb8: 14000007    	b	0x100518cd4 <__text+0x517cd4>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*Pool).Acquire
100518cbc: 92800002    	mov	x2, #-0x1               ; =-1
100518cc0: f940dfe4    	ldr	x4, [sp, #0x1b8]
100518cc4: 885ffc81    	ldaxr	w1, [x4]
100518cc8: 8b020021    	add	x1, x1, x2
100518ccc: 881bfc81    	stlxr	w27, w1, [x4]
100518cd0: b5ffffbb    	cbnz	x27, 0x100518cc4 <__text+0x517cc4>
100518cd4: f90083e3    	str	x3, [sp, #0x100]
100518cd8: 34000061    	cbz	w1, 0x100518ce4 <__text+0x517ce4>
100518cdc: f9407be0    	ldr	x0, [sp, #0xf0]
100518ce0: 97edca98    	bl	0x10008b740 <__text+0x8a740>    ; -> internal/sync.(*Mutex).unlockSlow
100518ce4: f0003840    	adrp	x0, 0x100c23000 <_xpc_date_create_from_current+0x100c23000>
100518ce8: 913dc000    	add	x0, x0, #0xf70
100518cec: 97ec1575    	bl	0x10001e2c0 <__text+0x1d2c0>    ; -> runtime.newobject
100518cf0: f900ebe0    	str	x0, [sp, #0x1d0]
100518cf4: b27d07e0    	orr	x0, xzr, #0x18
100518cf8: 90003821    	adrp	x1, 0x100c1c000 <_xpc_date_create_from_current+0x100c1c000>
100518cfc: 913a0021    	add	x1, x1, #0xe80
100518d00: b24003e2    	orr	x2, xzr, #0x1
100518d04: 97ec1883    	bl	0x10001ef10 <__text+0x1df10>    ; -> runtime.mallocgcSmallScanNoHeaderSC3
100518d08: b0000001    	adrp	x1, 0x100519000 <__text+0x518000>
100518d0c: 911c0021    	add	x1, x1, #0x700
100518d10: f9000001    	str	x1, [x0]
100518d14: f000409b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100518d18: b94c2361    	ldr	w1, [x27, #0xc20]
100518d1c: 35000081    	cbnz	w1, 0x100518d2c <__text+0x517d2c>
100518d20: f940ebe6    	ldr	x6, [sp, #0x1d0]
100518d24: f94083e7    	ldr	x7, [sp, #0x100]
100518d28: 14000005    	b	0x100518d3c <__text+0x517d3c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*Pool).Acquire
100518d2c: 97edbc11    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
100518d30: f940ebe6    	ldr	x6, [sp, #0x1d0]
100518d34: f94083e7    	ldr	x7, [sp, #0x100]
100518d38: a9001f26    	stp	x6, x7, [x25]
100518d3c: a9009c06    	stp	x6, x7, [x0, #0x8]
100518d40: f94000e6    	ldr	x6, [x7]
100518d44: aa0003e1    	mov	x1, x0
100518d48: f940e3e2    	ldr	x2, [sp, #0x1c0]
100518d4c: f94067e3    	ldr	x3, [sp, #0xc8]
100518d50: aa1f03e4    	mov	x4, xzr
100518d54: aa1f03e5    	mov	x5, xzr
100518d58: aa0603e0    	mov	x0, x6
100518d5c: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100518d60: 910783ff    	add	sp, sp, #0x1e0
100518d64: d65f03c0    	ret
100518d68: aa1f03e0    	mov	x0, xzr
100518d6c: aa1f03e1    	mov	x1, xzr
100518d70: aa1f03e2    	mov	x2, xzr
100518d74: aa0403e5    	mov	x5, x4
100518d78: aa0303e4    	mov	x4, x3
100518d7c: aa1f03e3    	mov	x3, xzr
100518d80: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100518d84: 910783ff    	add	sp, sp, #0x1e0
100518d88: d65f03c0    	ret
100518d8c: b27c03e0    	orr	x0, xzr, #0x10
100518d90: d00036a1    	adrp	x1, 0x100bee000 <_xpc_date_create_from_current+0x100bee000>
100518d94: 91326021    	add	x1, x1, #0xc98
100518d98: b24003e2    	orr	x2, xzr, #0x1
100518d9c: 97ec1789    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
100518da0: d00003e3    	adrp	x3, 0x100596000 <_xpc_date_create_from_current+0x100596000>
100518da4: 9106f463    	add	x3, x3, #0x1bd
100518da8: b27d07e4    	orr	x4, xzr, #0x18
100518dac: a9001003    	stp	x3, x4, [x0]
100518db0: aa1f03e1    	mov	x1, xzr
100518db4: aa1f03e2    	mov	x2, xzr
100518db8: aa1f03e3    	mov	x3, xzr
100518dbc: d0003ae4    	adrp	x4, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
100518dc0: 91328084    	add	x4, x4, #0xca0
100518dc4: aa0003e5    	mov	x5, x0
100518dc8: aa1f03e0    	mov	x0, xzr
100518dcc: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100518dd0: 910783ff    	add	sp, sp, #0x1e0
100518dd4: d65f03c0    	ret
100518dd8: a90087e0    	stp	x0, x1, [sp, #0x8]
100518ddc: b9001be2    	str	w2, [sp, #0x18]
100518de0: a90213e3    	stp	x3, x4, [sp, #0x20]
100518de4: aa1e03e3    	mov	x3, x30
100518de8: 97edb452    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
100518dec: a94087e0    	ldp	x0, x1, [sp, #0x8]
100518df0: b9801be2    	ldrsw	x2, [sp, #0x18]
100518df4: a94213e3    	ldp	x3, x4, [sp, #0x20]
100518df8: 17fffe82    	b	0x100518800 <__text+0x517800>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*Pool).Acquire
100518dfc: 00000000    	udf	#0x0
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*Pool).Probe
RANGE: 0x100518e00-0x100519000
===============================================================

0000000100001000 <__text>:
100518e00: f9400b90    	ldr	x16, [x28, #0x10]
100518e04: d10403f1    	sub	x17, sp, #0x100
100518e08: eb10023f    	cmp	x17, x16
100518e0c: 54000ec9    	b.ls	0x100518fe4 <__text+0x517fe4>
100518e10: d10603f4    	sub	x20, sp, #0x180
100518e14: a93ffa9d    	stp	x29, x30, [x20, #-0x8]
100518e18: 9100029f    	mov	sp, x20
100518e1c: d10023fd    	sub	x29, sp, #0x8
100518e20: f900cbe1    	str	x1, [sp, #0x190]
100518e24: f900cfe2    	str	x2, [sp, #0x198]
100518e28: c8dffc03    	ldar	x3, [x0]
100518e2c: b4000be3    	cbz	x3, 0x100518fa8 <__text+0x517fa8>
100518e30: f90067e3    	str	x3, [sp, #0xc8]
100518e34: f900cfe2    	str	x2, [sp, #0x198]
100518e38: f900cbe1    	str	x1, [sp, #0x190]
100518e3c: 910343e2    	add	x2, sp, #0xd0
100518e40: ad404470    	ldp	q16, q17, [x3]
100518e44: ad004450    	stp	q16, q17, [x2]
100518e48: ad414470    	ldp	q16, q17, [x3, #0x20]
100518e4c: ad014450    	stp	q16, q17, [x2, #0x20]
100518e50: ad424470    	ldp	q16, q17, [x3, #0x40]
100518e54: ad024450    	stp	q16, q17, [x2, #0x40]
100518e58: ad434470    	ldp	q16, q17, [x3, #0x60]
100518e5c: ad034450    	stp	q16, q17, [x2, #0x60]
100518e60: ad444470    	ldp	q16, q17, [x3, #0x80]
100518e64: ad044450    	stp	q16, q17, [x2, #0x80]
100518e68: f9405079    	ldr	x25, [x3, #0xa0]
100518e6c: f9005059    	str	x25, [x2, #0xa0]
100518e70: 910023e3    	add	x3, sp, #0x8
100518e74: ad404450    	ldp	q16, q17, [x2]
100518e78: ad004470    	stp	q16, q17, [x3]
100518e7c: ad414450    	ldp	q16, q17, [x2, #0x20]
100518e80: ad014470    	stp	q16, q17, [x3, #0x20]
100518e84: ad424450    	ldp	q16, q17, [x2, #0x40]
100518e88: ad024470    	stp	q16, q17, [x3, #0x40]
100518e8c: ad434450    	ldp	q16, q17, [x2, #0x60]
100518e90: ad034470    	stp	q16, q17, [x3, #0x60]
100518e94: ad444450    	ldp	q16, q17, [x2, #0x80]
100518e98: ad044470    	stp	q16, q17, [x3, #0x80]
100518e9c: f9405059    	ldr	x25, [x2, #0xa0]
100518ea0: f9005079    	str	x25, [x3, #0xa0]
100518ea4: aa1f03e0    	mov	x0, xzr
100518ea8: aa1f03e1    	mov	x1, xzr
100518eac: 97ffeb2d    	bl	0x100513b60 <__text+0x512b60>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.Config.ResolveProxy
100518eb0: b5000723    	cbnz	x3, 0x100518f94 <__text+0x517f94>
100518eb4: 910343e2    	add	x2, sp, #0xd0
100518eb8: f94067e3    	ldr	x3, [sp, #0xc8]
100518ebc: ad404470    	ldp	q16, q17, [x3]
100518ec0: ad004450    	stp	q16, q17, [x2]
100518ec4: ad414470    	ldp	q16, q17, [x3, #0x20]
100518ec8: ad014450    	stp	q16, q17, [x2, #0x20]
100518ecc: ad424470    	ldp	q16, q17, [x3, #0x40]
100518ed0: ad024450    	stp	q16, q17, [x2, #0x40]
100518ed4: ad434470    	ldp	q16, q17, [x3, #0x60]
100518ed8: ad034450    	stp	q16, q17, [x2, #0x60]
100518edc: ad444470    	ldp	q16, q17, [x3, #0x80]
100518ee0: ad044450    	stp	q16, q17, [x2, #0x80]
100518ee4: f9405079    	ldr	x25, [x3, #0xa0]
100518ee8: f9005059    	str	x25, [x2, #0xa0]
100518eec: 910023e3    	add	x3, sp, #0x8
100518ef0: ad404450    	ldp	q16, q17, [x2]
100518ef4: ad004470    	stp	q16, q17, [x3]
100518ef8: ad414450    	ldp	q16, q17, [x2, #0x20]
100518efc: ad014470    	stp	q16, q17, [x3, #0x20]
100518f00: ad424450    	ldp	q16, q17, [x2, #0x40]
100518f04: ad024470    	stp	q16, q17, [x3, #0x40]
100518f08: ad434450    	ldp	q16, q17, [x2, #0x60]
100518f0c: ad034470    	stp	q16, q17, [x3, #0x60]
100518f10: ad444450    	ldp	q16, q17, [x2, #0x80]
100518f14: ad044470    	stp	q16, q17, [x3, #0x80]
100518f18: f9405059    	ldr	x25, [x2, #0xa0]
100518f1c: f9005079    	str	x25, [x3, #0xa0]
100518f20: b24003e1    	orr	x1, xzr, #0x1
100518f24: 9400010f    	bl	0x100519360 <__text+0x518360>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.buildTransport
100518f28: b50002c1    	cbnz	x1, 0x100518f80 <__text+0x517f80>
100518f2c: 97fb09e1    	bl	0x1003db6b0 <__text+0x3da6b0>    ; -> net/http.(*Transport).CloseIdleConnections
100518f30: f940cbe1    	ldr	x1, [sp, #0x190]
100518f34: f9401021    	ldr	x1, [x1, #0x20]
100518f38: f940cfe0    	ldr	x0, [sp, #0x198]
100518f3c: d63f0020    	blr	x1
100518f40: aa0003e1    	mov	x1, x0
100518f44: aa1f03e0    	mov	x0, xzr
100518f48: 97ebf796    	bl	0x100016da0 <__text+0x15da0>    ; -> runtime.selectnbrecv
100518f4c: 36000100    	tbz	w0, #0x0, 0x100518f6c <__text+0x517f6c>
100518f50: f940cbe1    	ldr	x1, [sp, #0x190]
100518f54: f9401421    	ldr	x1, [x1, #0x28]
100518f58: f940cfe0    	ldr	x0, [sp, #0x198]
100518f5c: d63f0020    	blr	x1
100518f60: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100518f64: 910603ff    	add	sp, sp, #0x180
100518f68: d65f03c0    	ret
100518f6c: aa1f03e0    	mov	x0, xzr
100518f70: aa1f03e1    	mov	x1, xzr
100518f74: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100518f78: 910603ff    	add	sp, sp, #0x180
100518f7c: d65f03c0    	ret
100518f80: aa0103e0    	mov	x0, x1
100518f84: aa0203e1    	mov	x1, x2
100518f88: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100518f8c: 910603ff    	add	sp, sp, #0x180
100518f90: d65f03c0    	ret
100518f94: aa0303e0    	mov	x0, x3
100518f98: aa0403e1    	mov	x1, x4
100518f9c: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100518fa0: 910603ff    	add	sp, sp, #0x180
100518fa4: d65f03c0    	ret
100518fa8: b27c03e0    	orr	x0, xzr, #0x10
100518fac: d00036a1    	adrp	x1, 0x100bee000 <_xpc_date_create_from_current+0x100bee000>
100518fb0: 91326021    	add	x1, x1, #0xc98
100518fb4: b24003e2    	orr	x2, xzr, #0x1
100518fb8: 97ec1702    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
100518fbc: d00003e3    	adrp	x3, 0x100596000 <_xpc_date_create_from_current+0x100596000>
100518fc0: 9106f463    	add	x3, x3, #0x1bd
100518fc4: b27d07e4    	orr	x4, xzr, #0x18
100518fc8: a9001003    	stp	x3, x4, [x0]
100518fcc: aa0003e1    	mov	x1, x0
100518fd0: d0003ae0    	adrp	x0, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
100518fd4: 91328000    	add	x0, x0, #0xca0
100518fd8: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100518fdc: 910603ff    	add	sp, sp, #0x180
100518fe0: d65f03c0    	ret
100518fe4: a90087e0    	stp	x0, x1, [sp, #0x8]
100518fe8: f9000fe2    	str	x2, [sp, #0x18]
100518fec: aa1e03e3    	mov	x3, x30
100518ff0: 97edb3d0    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
100518ff4: a94087e0    	ldp	x0, x1, [sp, #0x8]
100518ff8: f9400fe2    	ldr	x2, [sp, #0x18]
100518ffc: 17ffff81    	b	0x100518e00 <__text+0x517e00>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*Pool).Probe
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*state).closeIdle
RANGE: 0x100519000-0x100519130
===============================================================

0000000100001000 <__text>:
100519000: f9400b90    	ldr	x16, [x28, #0x10]
100519004: d100c3f1    	sub	x17, sp, #0x30
100519008: eb10023f    	cmp	x17, x16
10051900c: 54000869    	b.ls	0x100519118 <__text+0x518118>
100519010: f8150ffe    	str	x30, [sp, #-0xb0]!
100519014: f81f83fd    	stur	x29, [sp, #-0x8]
100519018: d10023fd    	sub	x29, sp, #0x8
10051901c: f90053ff    	str	xzr, [sp, #0xa0]
100519020: 3900bfff    	strb	wzr, [sp, #0x2f]
100519024: 3980001b    	ldrsb	x27, [x0]
100519028: 9102a003    	add	x3, x0, #0xa8
10051902c: d000409b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100519030: 39524364    	ldrb	w4, [x27, #0x490]
100519034: 360000e4    	tbz	w4, #0x0, 0x100519050 <__text+0x518050>
100519038: b24003e4    	orr	x4, xzr, #0x1
10051903c: 2a1f03fb    	mov	w27, wzr
100519040: 88fbfc64    	casal	w27, w4, [x3]
100519044: 6b1f037f    	cmp	w27, wzr
100519048: 9a9f17e5    	cset	x5, eq
10051904c: 14000008    	b	0x10051906c <__text+0x51806c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*state).closeIdle
100519050: b24003e4    	orr	x4, xzr, #0x1
100519054: 885ffc7b    	ldaxr	w27, [x3]
100519058: 6b1f037f    	cmp	w27, wzr
10051905c: 54000061    	b.ne	0x100519068 <__text+0x518068>
100519060: 881bfc64    	stlxr	w27, w4, [x3]
100519064: b5ffff9b    	cbnz	x27, 0x100519054 <__text+0x518054>
100519068: 9a9f17e5    	cset	x5, eq
10051906c: 370000a5    	tbnz	w5, #0x0, 0x100519080 <__text+0x518080>
100519070: f9005fe0    	str	x0, [sp, #0xb8]
100519074: 9102a000    	add	x0, x0, #0xa8
100519078: 97edc8d6    	bl	0x10008b3d0 <__text+0x8a3d0>    ; -> internal/sync.(*Mutex).lockSlow
10051907c: f9405fe0    	ldr	x0, [sp, #0xb8]
100519080: 9102a003    	add	x3, x0, #0xa8
100519084: 90000004    	adrp	x4, 0x100519000 <__text+0x518000>
100519088: 91204084    	add	x4, x4, #0x810
10051908c: a9090fe4    	stp	x4, x3, [sp, #0x90]
100519090: 910243e3    	add	x3, sp, #0x90
100519094: f90053e3    	str	x3, [sp, #0xa0]
100519098: b24003e3    	orr	x3, xzr, #0x1
10051909c: 3900bfe3    	strb	w3, [sp, #0x2f]
1005190a0: f9405801    	ldr	x1, [x0, #0xb0]
1005190a4: 9100c3e2    	add	x2, sp, #0x30
1005190a8: a9007c5f    	stp	xzr, xzr, [x2]
1005190ac: a9017c5f    	stp	xzr, xzr, [x2, #0x10]
1005190b0: a9027c5f    	stp	xzr, xzr, [x2, #0x20]
1005190b4: a9037c5f    	stp	xzr, xzr, [x2, #0x30]
1005190b8: a9047c5f    	stp	xzr, xzr, [x2, #0x40]
1005190bc: a9057c5f    	stp	xzr, xzr, [x2, #0x50]
1005190c0: f0003340    	adrp	x0, 0x100b84000 <_xpc_date_create_from_current+0x100b84000>
1005190c4: 911e6000    	add	x0, x0, #0x798
1005190c8: 97ec23be    	bl	0x100021fc0 <__text+0x20fc0>    ; -> runtime.mapIterStart
1005190cc: 14000006    	b	0x1005190e4 <__text+0x5180e4>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*state).closeIdle
1005190d0: f9400041    	ldr	x1, [x2]
1005190d4: f9400420    	ldr	x0, [x1, #0x8]
1005190d8: 97fb0976    	bl	0x1003db6b0 <__text+0x3da6b0>    ; -> net/http.(*Transport).CloseIdleConnections
1005190dc: 9100c3e0    	add	x0, sp, #0x30
1005190e0: 97ec23d4    	bl	0x100022030 <__text+0x21030>    ; -> runtime.mapIterNext
1005190e4: a9430be1    	ldp	x1, x2, [sp, #0x30]
1005190e8: b5ffff41    	cbnz	x1, 0x1005190d0 <__text+0x5180d0>
1005190ec: 3900bfff    	strb	wzr, [sp, #0x2f]
1005190f0: f94053fa    	ldr	x26, [sp, #0xa0]
1005190f4: f9400340    	ldr	x0, [x26]
1005190f8: d63f0000    	blr	x0
1005190fc: f85f83fd    	ldur	x29, [sp, #-0x8]
100519100: f84b07fe    	ldr	x30, [sp], #0xb0
100519104: d65f03c0    	ret
100519108: 97ecba92    	bl	0x100047b50 <__text+0x46b50>    ; -> runtime.deferreturn
10051910c: f85f83fd    	ldur	x29, [sp, #-0x8]
100519110: f84b07fe    	ldr	x30, [sp], #0xb0
100519114: d65f03c0    	ret
100519118: f90007e0    	str	x0, [sp, #0x8]
10051911c: aa1e03e3    	mov	x3, x30
100519120: 97edb384    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
100519124: f94007e0    	ldr	x0, [sp, #0x8]
100519128: 17ffffb6    	b	0x100519000 <__text+0x518000>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*state).closeIdle
10051912c: 00000000    	udf	#0x0
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*state).evictOldestIdleLocked
RANGE: 0x100519130-0x100519360
===============================================================

0000000100001000 <__text>:
100519130: f9400b90    	ldr	x16, [x28, #0x10]
100519134: d102c3f1    	sub	x17, sp, #0xb0
100519138: eb10023f    	cmp	x17, x16
10051913c: 54001089    	b.ls	0x10051934c <__text+0x51834c>
100519140: d104c3f4    	sub	x20, sp, #0x130
100519144: a93ffa9d    	stp	x29, x30, [x20, #-0x8]
100519148: 9100029f    	mov	sp, x20
10051914c: d10023fd    	sub	x29, sp, #0x8
100519150: f9009fe0    	str	x0, [sp, #0x138]
100519154: f9405803    	ldr	x3, [x0, #0xb0]
100519158: b4000063    	cbz	x3, 0x100519164 <__text+0x518164>
10051915c: f9400062    	ldr	x2, [x3]
100519160: 14000002    	b	0x100519168 <__text+0x518168>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*state).evictOldestIdleLocked
100519164: aa1f03e2    	mov	x2, xzr
100519168: f90033e2    	str	x2, [sp, #0x60]
10051916c: d00037a0    	adrp	x0, 0x100c0f000 <_xpc_date_create_from_current+0x100c0f000>
100519170: 91368000    	add	x0, x0, #0xda0
100519174: aa1f03e1    	mov	x1, xzr
100519178: 97eda87e    	bl	0x100083370 <__text+0x82370>    ; -> runtime.makeslice
10051917c: f90053e0    	str	x0, [sp, #0xa0]
100519180: f9409fe3    	ldr	x3, [sp, #0x138]
100519184: f9405861    	ldr	x1, [x3, #0xb0]
100519188: 910323e2    	add	x2, sp, #0xc8
10051918c: a9007c5f    	stp	xzr, xzr, [x2]
100519190: a9017c5f    	stp	xzr, xzr, [x2, #0x10]
100519194: a9027c5f    	stp	xzr, xzr, [x2, #0x20]
100519198: a9037c5f    	stp	xzr, xzr, [x2, #0x30]
10051919c: a9047c5f    	stp	xzr, xzr, [x2, #0x40]
1005191a0: a9057c5f    	stp	xzr, xzr, [x2, #0x50]
1005191a4: f0003340    	adrp	x0, 0x100b84000 <_xpc_date_create_from_current+0x100b84000>
1005191a8: 911e6000    	add	x0, x0, #0x798
1005191ac: 97ec2385    	bl	0x100021fc0 <__text+0x20fc0>    ; -> runtime.mapIterStart
1005191b0: f94053e0    	ldr	x0, [sp, #0xa0]
1005191b4: f94033e1    	ldr	x1, [sp, #0x60]
1005191b8: aa1f03e2    	mov	x2, xzr
1005191bc: 14000009    	b	0x1005191e0 <__text+0x5181e0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*state).evictOldestIdleLocked
1005191c0: f90033e1    	str	x1, [sp, #0x60]
1005191c4: f9004be0    	str	x0, [sp, #0x90]
1005191c8: f9002fe8    	str	x8, [sp, #0x58]
1005191cc: 910323e0    	add	x0, sp, #0xc8
1005191d0: 97ec2398    	bl	0x100022030 <__text+0x21030>    ; -> runtime.mapIterNext
1005191d4: f9404be0    	ldr	x0, [sp, #0x90]
1005191d8: f94033e1    	ldr	x1, [sp, #0x60]
1005191dc: f9402fe2    	ldr	x2, [sp, #0x58]
1005191e0: a94c9be5    	ldp	x5, x6, [sp, #0xc8]
1005191e4: b4000525    	cbz	x5, 0x100519288 <__text+0x518288>
1005191e8: a9401ca5    	ldp	x5, x7, [x5]
1005191ec: f94000c6    	ldr	x6, [x6]
1005191f0: 398000db    	ldrsb	x27, [x6]
1005191f4: 910060c8    	add	x8, x6, #0x18
1005191f8: c8dffd08    	ldar	x8, [x8]
1005191fc: b5000428    	cbnz	x8, 0x100519280 <__text+0x518280>
100519200: 91000448    	add	x8, x2, #0x1
100519204: 910040c6    	add	x6, x6, #0x10
100519208: c8dffcc6    	ldar	x6, [x6]
10051920c: eb08003f    	cmp	x1, x8
100519210: 540001e2    	b.hs	0x10051924c <__text+0x51824c>
100519214: f9003fe6    	str	x6, [sp, #0x78]
100519218: f90047e5    	str	x5, [sp, #0x88]
10051921c: f9002be7    	str	x7, [sp, #0x50]
100519220: aa0103e2    	mov	x2, x1
100519224: b24003e3    	orr	x3, xzr, #0x1
100519228: d00037a4    	adrp	x4, 0x100c0f000 <_xpc_date_create_from_current+0x100c0f000>
10051922c: 91368084    	add	x4, x4, #0xda0
100519230: aa0803e1    	mov	x1, x8
100519234: 97eda883    	bl	0x100083440 <__text+0x82440>    ; -> runtime.growslice
100519238: f94047e5    	ldr	x5, [sp, #0x88]
10051923c: f9403fe6    	ldr	x6, [sp, #0x78]
100519240: f9402be7    	ldr	x7, [sp, #0x50]
100519244: aa0103e8    	mov	x8, x1
100519248: aa0203e1    	mov	x1, x2
10051924c: d37df102    	lsl	x2, x8, #3
100519250: 8b020442    	add	x2, x2, x2, lsl #1
100519254: d1006042    	sub	x2, x2, #0x18
100519258: 8b020003    	add	x3, x0, x2
10051925c: a9009867    	stp	x7, x6, [x3, #0x8]
100519260: d000409b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100519264: b94c2363    	ldr	w3, [x27, #0xc20]
100519268: 34000083    	cbz	w3, 0x100519278 <__text+0x518278>
10051926c: f8626803    	ldr	x3, [x0, x2]
100519270: 97edbac0    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
100519274: a9000f25    	stp	x5, x3, [x25]
100519278: f8226805    	str	x5, [x0, x2]
10051927c: 17ffffd1    	b	0x1005191c0 <__text+0x5181c0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*state).evictOldestIdleLocked
100519280: aa0203e8    	mov	x8, x2
100519284: 17ffffcf    	b	0x1005191c0 <__text+0x5181c0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*state).evictOldestIdleLocked
100519288: b50000a2    	cbnz	x2, 0x10051929c <__text+0x51829c>
10051928c: aa1f03e0    	mov	x0, xzr
100519290: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100519294: 9104c3ff    	add	sp, sp, #0x130
100519298: d65f03c0    	ret
10051929c: f9003be2    	str	x2, [sp, #0x70]
1005192a0: f90037e1    	str	x1, [sp, #0x68]
1005192a4: f9004fe0    	str	x0, [sp, #0x98]
1005192a8: aa0103e3    	mov	x3, x1
1005192ac: aa0203e1    	mov	x1, x2
1005192b0: aa0303e2    	mov	x2, x3
1005192b4: 97ed9553    	bl	0x10007e800 <__text+0x7d800>    ; -> runtime.convTslice
1005192b8: 90000003    	adrp	x3, 0x100519000 <__text+0x518000>
1005192bc: 91220063    	add	x3, x3, #0x880
1005192c0: f90057e3    	str	x3, [sp, #0xa8]
1005192c4: f9403be3    	ldr	x3, [sp, #0x70]
1005192c8: f9005fe3    	str	x3, [sp, #0xb8]
1005192cc: f94037e3    	ldr	x3, [sp, #0x68]
1005192d0: f90063e3    	str	x3, [sp, #0xc0]
1005192d4: f9404fe3    	ldr	x3, [sp, #0x98]
1005192d8: f9005be3    	str	x3, [sp, #0xb0]
1005192dc: aa0003e1    	mov	x1, x0
1005192e0: 9102a3e2    	add	x2, sp, #0xa8
1005192e4: f0003220    	adrp	x0, 0x100b60000 <_xpc_date_create_from_current+0x100b60000>
1005192e8: 91354000    	add	x0, x0, #0xd50
1005192ec: 97f0582d    	bl	0x10012f3a0 <__text+0x12e3a0>    ; -> sort.Slice
1005192f0: f9409fe3    	ldr	x3, [sp, #0x138]
1005192f4: f9405861    	ldr	x1, [x3, #0xb0]
1005192f8: f9404fe3    	ldr	x3, [sp, #0x98]
1005192fc: a9400c62    	ldp	x2, x3, [x3]
100519300: f0003340    	adrp	x0, 0x100b84000 <_xpc_date_create_from_current+0x100b84000>
100519304: 911e6000    	add	x0, x0, #0x798
100519308: 97ebcb4e    	bl	0x10000c040 <__text+0xb040>    ; -> runtime.mapaccess1_faststr
10051930c: f9400003    	ldr	x3, [x0]
100519310: f90043e3    	str	x3, [sp, #0x80]
100519314: f9409fe3    	ldr	x3, [sp, #0x138]
100519318: f9405861    	ldr	x1, [x3, #0xb0]
10051931c: f9404fe3    	ldr	x3, [sp, #0x98]
100519320: a9400c62    	ldp	x2, x3, [x3]
100519324: f0003340    	adrp	x0, 0x100b84000 <_xpc_date_create_from_current+0x100b84000>
100519328: 911e6000    	add	x0, x0, #0x798
10051932c: 97ebcd39    	bl	0x10000c810 <__text+0xb810>    ; -> runtime.mapdelete_faststr
100519330: f94043e3    	ldr	x3, [sp, #0x80]
100519334: f9400460    	ldr	x0, [x3, #0x8]
100519338: 97fb08de    	bl	0x1003db6b0 <__text+0x3da6b0>    ; -> net/http.(*Transport).CloseIdleConnections
10051933c: b24003e0    	orr	x0, xzr, #0x1
100519340: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100519344: 9104c3ff    	add	sp, sp, #0x130
100519348: d65f03c0    	ret
10051934c: f90007e0    	str	x0, [sp, #0x8]
100519350: aa1e03e3    	mov	x3, x30
100519354: 97edb2f7    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
100519358: f94007e0    	ldr	x0, [sp, #0x8]
10051935c: 17ffff75    	b	0x100519130 <__text+0x518130>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*state).evictOldestIdleLocked
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.buildTransport
RANGE: 0x100519360-0x100519700
===============================================================

0000000100001000 <__text>:
100519360: f9400b90    	ldr	x16, [x28, #0x10]
100519364: eb3063ff    	cmp	sp, x16
100519368: 54001bc9    	b.ls	0x1005196e0 <__text+0x5186e0>
10051936c: f81a0ffe    	str	x30, [sp, #-0x60]!
100519370: f81f83fd    	stur	x29, [sp, #-0x8]
100519374: d10023fd    	sub	x29, sp, #0x8
100519378: f9008be0    	str	x0, [sp, #0x110]
10051937c: f94063e2    	ldr	x2, [sp, #0xc0]
100519380: 7100003f    	cmp	w1, #0x0
100519384: 540000ad    	b.le	0x100519398 <__text+0x518398>
100519388: 93407c23    	sxtw	x3, w1
10051938c: 937e7c21    	sbfiz	x1, x1, #2, #32
100519390: eb03085f    	cmp	x2, x3, lsl #2
100519394: 9a82b022    	csel	x2, x1, x2, lt
100519398: f9001be2    	str	x2, [sp, #0x30]
10051939c: b0003a40    	adrp	x0, 0x100c62000 <_xpc_date_create_from_current+0x100c62000>
1005193a0: 91360000    	add	x0, x0, #0xd80
1005193a4: 97ec13c7    	bl	0x10001e2c0 <__text+0x1d2c0>    ; -> runtime.newobject
1005193a8: f90023e0    	str	x0, [sp, #0x40]
1005193ac: f9403be1    	ldr	x1, [sp, #0x70]
1005193b0: d2994002    	mov	x2, #0xca00             ; =51712
1005193b4: f2a77342    	movk	x2, #0x3b9a, lsl #16
1005193b8: 9b017c41    	mul	x1, x2, x1
1005193bc: f9000001    	str	x1, [x0]
1005193c0: f9406fe1    	ldr	x1, [sp, #0xd8]
1005193c4: 9b027c21    	mul	x1, x1, x2
1005193c8: f9002001    	str	x1, [x0, #0x40]
1005193cc: 90003ac0    	adrp	x0, 0x100c71000 <_xpc_date_create_from_current+0x100c71000>
1005193d0: 91326000    	add	x0, x0, #0xc98
1005193d4: 97ec13bb    	bl	0x10001e2c0 <__text+0x1d2c0>    ; -> runtime.newobject
1005193d8: f9001fe0    	str	x0, [sp, #0x38]
1005193dc: b27c03e0    	orr	x0, xzr, #0x10
1005193e0: 90003721    	adrp	x1, 0x100bfd000 <_xpc_date_create_from_current+0x100bfd000>
1005193e4: 91006021    	add	x1, x1, #0x18
1005193e8: b24003e2    	orr	x2, xzr, #0x1
1005193ec: 97ec15f5    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
1005193f0: f0fff6a1    	adrp	x1, 0x1003f0000 <__text+0x3ef000>
1005193f4: 913e8021    	add	x1, x1, #0xfa0
1005193f8: f9000001    	str	x1, [x0]
1005193fc: d000409b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100519400: b94c2361    	ldr	w1, [x27, #0xc20]
100519404: 35000081    	cbnz	w1, 0x100519414 <__text+0x518414>
100519408: f9401fe1    	ldr	x1, [sp, #0x38]
10051940c: f94023e3    	ldr	x3, [sp, #0x40]
100519410: 14000007    	b	0x10051942c <__text+0x51842c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.buildTransport
100519414: f9401fe1    	ldr	x1, [sp, #0x38]
100519418: f9405c22    	ldr	x2, [x1, #0xb8]
10051941c: 97edba59    	bl	0x100087d80 <__text+0x86d80>    ; -> runtime.gcWriteBarrier3
100519420: f94023e3    	ldr	x3, [sp, #0x40]
100519424: a9000323    	stp	x3, x0, [x25]
100519428: f9000b22    	str	x2, [x25, #0x10]
10051942c: f9000403    	str	x3, [x0, #0x8]
100519430: f9005c20    	str	x0, [x1, #0xb8]
100519434: 394383e2    	ldrb	w2, [sp, #0xe0]
100519438: 39066422    	strb	w2, [x1, #0x199]
10051943c: f9405be2    	ldr	x2, [sp, #0xb0]
100519440: f9007822    	str	x2, [x1, #0xf0]
100519444: f9405fe2    	ldr	x2, [sp, #0xb8]
100519448: f9401be3    	ldr	x3, [sp, #0x30]
10051944c: a90f8c22    	stp	x2, x3, [x1, #0xf8]
100519450: f94067e2    	ldr	x2, [sp, #0xc8]
100519454: d2994003    	mov	x3, #0xca00             ; =51712
100519458: f2a77343    	movk	x3, #0x3b9a, lsl #16
10051945c: 9b037c42    	mul	x2, x2, x3
100519460: f9008422    	str	x2, [x1, #0x108]
100519464: f9406be2    	ldr	x2, [sp, #0xd0]
100519468: 9b037c42    	mul	x2, x2, x3
10051946c: f9007022    	str	x2, [x1, #0xe0]
100519470: 90003ac0    	adrp	x0, 0x100c71000 <_xpc_date_create_from_current+0x100c71000>
100519474: 9114e000    	add	x0, x0, #0x538
100519478: 97ec1392    	bl	0x10001e2c0 <__text+0x1d2c0>    ; -> runtime.newobject
10051947c: d2806061    	mov	x1, #0x303              ; =771
100519480: 79021001    	strh	w1, [x0, #0x108]
100519484: d000409b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100519488: b94c2361    	ldr	w1, [x27, #0xc20]
10051948c: 35000061    	cbnz	w1, 0x100519498 <__text+0x518498>
100519490: f9401fe3    	ldr	x3, [sp, #0x38]
100519494: 14000005    	b	0x1005194a8 <__text+0x5184a8>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.buildTransport
100519498: f9401fe3    	ldr	x3, [sp, #0x38]
10051949c: f9406c64    	ldr	x4, [x3, #0xd8]
1005194a0: 97edba34    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
1005194a4: a9001320    	stp	x0, x4, [x25]
1005194a8: f9006c60    	str	x0, [x3, #0xd8]
1005194ac: f9408be0    	ldr	x0, [sp, #0x110]
1005194b0: b4000e80    	cbz	x0, 0x100519680 <__text+0x518680>
1005194b4: a9401404    	ldp	x4, x5, [x0]
1005194b8: f10014bf    	cmp	x5, #0x5
1005194bc: 5400054c    	b.gt	0x100519564 <__text+0x518564>
1005194c0: f10010bf    	cmp	x5, #0x4
1005194c4: 540000e1    	b.ne	0x1005194e0 <__text+0x5184e0>
1005194c8: b9400084    	ldr	w4, [x4]
1005194cc: d28e8d05    	mov	x5, #0x7468             ; =29800
1005194d0: f2ae0e85    	movk	x5, #0x7074, lsl #16
1005194d4: 6b05009f    	cmp	w4, w5
1005194d8: 54000180    	b.eq	0x100519508 <__text+0x518508>
1005194dc: 14000048    	b	0x1005195fc <__text+0x5185fc>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.buildTransport
1005194e0: f10014bf    	cmp	x5, #0x5
1005194e4: 540008c1    	b.ne	0x1005195fc <__text+0x5185fc>
1005194e8: b9400085    	ldr	w5, [x4]
1005194ec: d28e8d06    	mov	x6, #0x7468             ; =29800
1005194f0: f2ae0e86    	movk	x6, #0x7074, lsl #16
1005194f4: 6b0600bf    	cmp	w5, w6
1005194f8: 54000821    	b.ne	0x1005195fc <__text+0x5185fc>
1005194fc: 39401084    	ldrb	w4, [x4, #0x4]
100519500: 7101cc9f    	cmp	w4, #0x73
100519504: 540007c1    	b.ne	0x1005195fc <__text+0x5185fc>
100519508: b27c03e0    	orr	x0, xzr, #0x10
10051950c: 90003721    	adrp	x1, 0x100bfd000 <_xpc_date_create_from_current+0x100bfd000>
100519510: 91106021    	add	x1, x1, #0x418
100519514: b24003e2    	orr	x2, xzr, #0x1
100519518: 97ec15aa    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
10051951c: f0fff663    	adrp	x3, 0x1003e8000 <__text+0x3e7000>
100519520: 911a0063    	add	x3, x3, #0x680
100519524: f9000003    	str	x3, [x0]
100519528: d000409b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10051952c: b94c2363    	ldr	w3, [x27, #0xc20]
100519530: 35000083    	cbnz	w3, 0x100519540 <__text+0x518540>
100519534: f9401fe3    	ldr	x3, [sp, #0x38]
100519538: f9408be5    	ldr	x5, [sp, #0x110]
10051953c: 14000007    	b	0x100519558 <__text+0x518558>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.buildTransport
100519540: f9401fe3    	ldr	x3, [sp, #0x38]
100519544: f9405464    	ldr	x4, [x3, #0xa8]
100519548: 97edba0e    	bl	0x100087d80 <__text+0x86d80>    ; -> runtime.gcWriteBarrier3
10051954c: f9408be5    	ldr	x5, [sp, #0x110]
100519550: a9000325    	stp	x5, x0, [x25]
100519554: f9000b24    	str	x4, [x25, #0x10]
100519558: f9000405    	str	x5, [x0, #0x8]
10051955c: f9005460    	str	x0, [x3, #0xa8]
100519560: 14000048    	b	0x100519680 <__text+0x518680>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.buildTransport
100519564: f10018bf    	cmp	x5, #0x6
100519568: 54000161    	b.ne	0x100519594 <__text+0x518594>
10051956c: b9400082    	ldr	w2, [x4]
100519570: d28dee65    	mov	x5, #0x6f73             ; =28531
100519574: f2ad6c65    	movk	x5, #0x6b63, lsl #16
100519578: 6b05005f    	cmp	w2, w5
10051957c: 54000401    	b.ne	0x1005195fc <__text+0x5185fc>
100519580: 79400882    	ldrh	w2, [x4, #0x4]
100519584: d286ae64    	mov	x4, #0x3573             ; =13683
100519588: 6b04005f    	cmp	w2, w4
10051958c: 54000200    	b.eq	0x1005195cc <__text+0x5185cc>
100519590: 1400001b    	b	0x1005195fc <__text+0x5185fc>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.buildTransport
100519594: f1001cbf    	cmp	x5, #0x7
100519598: 54000321    	b.ne	0x1005195fc <__text+0x5185fc>
10051959c: b9400082    	ldr	w2, [x4]
1005195a0: d28dee65    	mov	x5, #0x6f73             ; =28531
1005195a4: f2ad6c65    	movk	x5, #0x6b63, lsl #16
1005195a8: 6b05005f    	cmp	w2, w5
1005195ac: 54000281    	b.ne	0x1005195fc <__text+0x5185fc>
1005195b0: 79400882    	ldrh	w2, [x4, #0x4]
1005195b4: d286ae65    	mov	x5, #0x3573             ; =13683
1005195b8: 6b05005f    	cmp	w2, w5
1005195bc: 54000201    	b.ne	0x1005195fc <__text+0x5185fc>
1005195c0: 39401882    	ldrb	w2, [x4, #0x6]
1005195c4: 7101a05f    	cmp	w2, #0x68
1005195c8: 540001a1    	b.ne	0x1005195fc <__text+0x5185fc>
1005195cc: aa0003e1    	mov	x1, x0
1005195d0: aa0303e0    	mov	x0, x3
1005195d4: 97fffa73    	bl	0x100517fa0 <__text+0x516fa0>    ; -> github.com/Wei-Shaw/sub2api/internal/pkg/proxyutil.ConfigureTransportProxy
1005195d8: b5000060    	cbnz	x0, 0x1005195e4 <__text+0x5185e4>
1005195dc: f9401fe3    	ldr	x3, [sp, #0x38]
1005195e0: 14000028    	b	0x100519680 <__text+0x518680>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.buildTransport
1005195e4: aa0103e2    	mov	x2, x1
1005195e8: aa0003e1    	mov	x1, x0
1005195ec: aa1f03e0    	mov	x0, xzr
1005195f0: f85f83fd    	ldur	x29, [sp, #-0x8]
1005195f4: f84607fe    	ldr	x30, [sp], #0x60
1005195f8: d65f03c0    	ret
1005195fc: a904ffff    	stp	xzr, xzr, [sp, #0x48]
100519600: a9400400    	ldp	x0, x1, [x0]
100519604: 97ed9457    	bl	0x10007e760 <__text+0x7d760>    ; -> runtime.convTstring
100519608: 900035a2    	adrp	x2, 0x100bcd000 <_xpc_date_create_from_current+0x100bcd000>
10051960c: 91114042    	add	x2, x2, #0x450
100519610: a90483e2    	stp	x2, x0, [sp, #0x48]
100519614: f00003e0    	adrp	x0, 0x100598000 <_xpc_date_create_from_current+0x100598000>
100519618: 911c6800    	add	x0, x0, #0x71a
10051961c: d2800361    	mov	x1, #0x1b               ; =27
100519620: 910123e2    	add	x2, sp, #0x48
100519624: b24003e3    	orr	x3, xzr, #0x1
100519628: aa0303e4    	mov	x4, x3
10051962c: 97ef6415    	bl	0x1000f2680 <__text+0xf1680>    ; -> fmt.errorf
100519630: b50001c0    	cbnz	x0, 0x100519668 <__text+0x518668>
100519634: d503201f    	nop
100519638: b27c03e0    	orr	x0, xzr, #0x10
10051963c: b00036a1    	adrp	x1, 0x100bee000 <_xpc_date_create_from_current+0x100bee000>
100519640: 91326021    	add	x1, x1, #0xc98
100519644: b24003e2    	orr	x2, xzr, #0x1
100519648: 97ec155e    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
10051964c: f00003e3    	adrp	x3, 0x100598000 <_xpc_date_create_from_current+0x100598000>
100519650: 911c6863    	add	x3, x3, #0x71a
100519654: d2800364    	mov	x4, #0x1b               ; =27
100519658: a9001003    	stp	x3, x4, [x0]
10051965c: aa0003e1    	mov	x1, x0
100519660: b0003ae0    	adrp	x0, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
100519664: 91328000    	add	x0, x0, #0xca0
100519668: aa0103e2    	mov	x2, x1
10051966c: aa0003e1    	mov	x1, x0
100519670: aa1f03e0    	mov	x0, xzr
100519674: f85f83fd    	ldur	x29, [sp, #-0x8]
100519678: f84607fe    	ldr	x30, [sp], #0x60
10051967c: d65f03c0    	ret
100519680: 394383e4    	ldrb	w4, [sp, #0xe0]
100519684: 360001a4    	tbz	w4, #0x0, 0x1005196b8 <__text+0x5186b8>
100519688: d503201f    	nop
10051968c: aa0303e0    	mov	x0, x3
100519690: 97fb9c20    	bl	0x100400710 <__text+0x3ff710>    ; -> golang.org/x/net/http2.configureTransports
100519694: b50001e1    	cbnz	x1, 0x1005196d0 <__text+0x5186d0>
100519698: d29c8003    	mov	x3, #0xe400             ; =58368
10051969c: f2aa8163    	movk	x3, #0x540b, lsl #16
1005196a0: f2c00043    	movk	x3, #0x2, lsl #32
1005196a4: d29e4004    	mov	x4, #0xf200             ; =61952
1005196a8: f2a540a4    	movk	x4, #0x2a05, lsl #16
1005196ac: f2c00024    	movk	x4, #0x1, lsl #32
1005196b0: a9049003    	stp	x3, x4, [x0, #0x48]
1005196b4: f9401fe3    	ldr	x3, [sp, #0x38]
1005196b8: aa0303e0    	mov	x0, x3
1005196bc: aa1f03e1    	mov	x1, xzr
1005196c0: aa1f03e2    	mov	x2, xzr
1005196c4: f85f83fd    	ldur	x29, [sp, #-0x8]
1005196c8: f84607fe    	ldr	x30, [sp], #0x60
1005196cc: d65f03c0    	ret
1005196d0: aa1f03e0    	mov	x0, xzr
1005196d4: f85f83fd    	ldur	x29, [sp, #-0x8]
1005196d8: f84607fe    	ldr	x30, [sp], #0x60
1005196dc: d65f03c0    	ret
1005196e0: f9005be0    	str	x0, [sp, #0xb0]
1005196e4: b900bbe1    	str	w1, [sp, #0xb8]
1005196e8: aa1e03e3    	mov	x3, x30
1005196ec: 97edb211    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
1005196f0: f9405be0    	ldr	x0, [sp, #0xb0]
1005196f4: b980bbe1    	ldrsw	x1, [sp, #0xb8]
1005196f8: 17ffff1a    	b	0x100519360 <__text+0x518360>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.buildTransport
1005196fc: 00000000    	udf	#0x0
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*Pool).Acquire.func1
RANGE: 0x100519700-0x100519750
===============================================================

0000000100001000 <__text>:
100519700: f9400b90    	ldr	x16, [x28, #0x10]
100519704: eb3063ff    	cmp	sp, x16
100519708: 540001e9    	b.ls	0x100519744 <__text+0x518744>
10051970c: f81d0ffe    	str	x30, [sp, #-0x30]!
100519710: f81f83fd    	stur	x29, [sp, #-0x8]
100519714: d10023fd    	sub	x29, sp, #0x8
100519718: a9408b40    	ldp	x0, x2, [x26, #0x8]
10051971c: 90000003    	adrp	x3, 0x100519000 <__text+0x518000>
100519720: 911d4063    	add	x3, x3, #0x750
100519724: a9018be3    	stp	x3, x2, [sp, #0x18]
100519728: 88dffc02    	ldar	w2, [x0]
10051972c: 35000062    	cbnz	w2, 0x100519738 <__text+0x518738>
100519730: 910063e1    	add	x1, sp, #0x18
100519734: 97edcacf    	bl	0x10008c270 <__text+0x8b270>    ; -> sync.(*Once).doSlow
100519738: f85f83fd    	ldur	x29, [sp, #-0x8]
10051973c: f84307fe    	ldr	x30, [sp], #0x30
100519740: d65f03c0    	ret
100519744: aa1e03e3    	mov	x3, x30
100519748: 97edb1da    	bl	0x100085eb0 <__text+0x84eb0>    ; -> runtime.morestack
10051974c: 17ffffed    	b	0x100519700 <__text+0x518700>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*Pool).Acquire.func1
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*Pool).Acquire.func1.1
RANGE: 0x100519750-0x100519810
===============================================================

0000000100001000 <__text>:
100519750: f9400b90    	ldr	x16, [x28, #0x10]
100519754: eb3063ff    	cmp	sp, x16
100519758: 54000549    	b.ls	0x100519800 <__text+0x518800>
10051975c: f81e0ffe    	str	x30, [sp, #-0x20]!
100519760: f81f83fd    	stur	x29, [sp, #-0x8]
100519764: d10023fd    	sub	x29, sp, #0x8
100519768: f9400740    	ldr	x0, [x26, #0x8]
10051976c: f9000be0    	str	x0, [sp, #0x10]
100519770: 97ef0398    	bl	0x1000da5d0 <__text+0xd95d0>    ; -> time.Now
100519774: d503201f    	nop
100519778: b6f800c0    	tbz	x0, #0x3f, 0x100519790 <__text+0x518790>
10051977c: d35ef802    	ubfx	x2, x0, #30, #33
100519780: d28ff003    	mov	x3, #0x7f80             ; =32640
100519784: f2baf623    	movk	x3, #0xd7b1, lsl #16
100519788: f2c001a3    	movk	x3, #0xd, lsl #32
10051978c: 8b030041    	add	x1, x2, x3
100519790: f9400be2    	ldr	x2, [sp, #0x10]
100519794: 3980005b    	ldrsb	x27, [x2]
100519798: 92407400    	and	x0, x0, #0x3fffffff
10051979c: d2994003    	mov	x3, #0xca00             ; =51712
1005197a0: f2a77343    	movk	x3, #0x3b9a, lsl #16
1005197a4: 9b030020    	madd	x0, x1, x3, x0
1005197a8: d2b85cc1    	mov	x1, #0xc2e60000         ; =3269853184
1005197ac: f2df8281    	movk	x1, #0xfc14, lsl #32
1005197b0: f2ebc9a1    	movk	x1, #0x5e4d, lsl #48
1005197b4: cb010000    	sub	x0, x0, x1
1005197b8: 91004041    	add	x1, x2, #0x10
1005197bc: c89ffc20    	stlr	x0, [x1]
1005197c0: 91006040    	add	x0, x2, #0x18
1005197c4: d000409b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
1005197c8: 39524361    	ldrb	w1, [x27, #0x490]
1005197cc: 360000a1    	tbz	w1, #0x0, 0x1005197e0 <__text+0x5187e0>
1005197d0: 92800001    	mov	x1, #-0x1               ; =-1
1005197d4: f8e10002    	ldaddal	x1, x2, [x0]
1005197d8: 8b010042    	add	x2, x2, x1
1005197dc: 14000006    	b	0x1005197f4 <__text+0x5187f4>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*Pool).Acquire.func1.1
1005197e0: 92800001    	mov	x1, #-0x1               ; =-1
1005197e4: c85ffc02    	ldaxr	x2, [x0]
1005197e8: 8b010042    	add	x2, x2, x1
1005197ec: c81bfc02    	stlxr	w27, x2, [x0]
1005197f0: b5ffffbb    	cbnz	x27, 0x1005197e4 <__text+0x5187e4>
1005197f4: f85f83fd    	ldur	x29, [sp, #-0x8]
1005197f8: f84207fe    	ldr	x30, [sp], #0x20
1005197fc: d65f03c0    	ret
100519800: aa1e03e3    	mov	x3, x30
100519804: 97edb1ab    	bl	0x100085eb0 <__text+0x84eb0>    ; -> runtime.morestack
100519808: 17ffffd2    	b	0x100519750 <__text+0x518750>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*Pool).Acquire.func1.1
10051980c: 00000000    	udf	#0x0
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*state).closeIdle.deferwrap1
RANGE: 0x100519810-0x100519880
===============================================================

0000000100001000 <__text>:
100519810: f9400b90    	ldr	x16, [x28, #0x10]
100519814: eb3063ff    	cmp	sp, x16
100519818: 540002e9    	b.ls	0x100519874 <__text+0x518874>
10051981c: f81e0ffe    	str	x30, [sp, #-0x20]!
100519820: f81f83fd    	stur	x29, [sp, #-0x8]
100519824: d10023fd    	sub	x29, sp, #0x8
100519828: f9400740    	ldr	x0, [x26, #0x8]
10051982c: 3980001b    	ldrsb	x27, [x0]
100519830: d000409b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100519834: 39524362    	ldrb	w2, [x27, #0x490]
100519838: 360000a2    	tbz	w2, #0x0, 0x10051984c <__text+0x51884c>
10051983c: 92800002    	mov	x2, #-0x1               ; =-1
100519840: b8e20001    	ldaddal	w2, w1, [x0]
100519844: 8b020021    	add	x1, x1, x2
100519848: 14000006    	b	0x100519860 <__text+0x518860>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*state).closeIdle.deferwrap1
10051984c: 92800002    	mov	x2, #-0x1               ; =-1
100519850: 885ffc01    	ldaxr	w1, [x0]
100519854: 8b020021    	add	x1, x1, x2
100519858: 881bfc01    	stlxr	w27, w1, [x0]
10051985c: b5ffffbb    	cbnz	x27, 0x100519850 <__text+0x518850>
100519860: 34000041    	cbz	w1, 0x100519868 <__text+0x518868>
100519864: 97edc7b7    	bl	0x10008b740 <__text+0x8a740>    ; -> internal/sync.(*Mutex).unlockSlow
100519868: f85f83fd    	ldur	x29, [sp, #-0x8]
10051986c: f84207fe    	ldr	x30, [sp], #0x20
100519870: d65f03c0    	ret
100519874: aa1e03e3    	mov	x3, x30
100519878: 97edb18e    	bl	0x100085eb0 <__text+0x84eb0>    ; -> runtime.morestack
10051987c: 17ffffe5    	b	0x100519810 <__text+0x518810>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*state).closeIdle.deferwrap1
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*state).evictOldestIdleLocked.func1
RANGE: 0x100519880-0x100519900
===============================================================

0000000100001000 <__text>:
100519880: f9400b90    	ldr	x16, [x28, #0x10]
100519884: eb3063ff    	cmp	sp, x16
100519888: 54000329    	b.ls	0x1005198ec <__text+0x5188ec>
10051988c: f81f0ffe    	str	x30, [sp, #-0x10]!
100519890: f81f83fd    	stur	x29, [sp, #-0x8]
100519894: d10023fd    	sub	x29, sp, #0x8
100519898: a9408f42    	ldp	x2, x3, [x26, #0x8]
10051989c: eb03001f    	cmp	x0, x3
1005198a0: 54000222    	b.hs	0x1005198e4 <__text+0x5188e4>
1005198a4: d37df004    	lsl	x4, x0, #3
1005198a8: 8b040484    	add	x4, x4, x4, lsl #1
1005198ac: 8b020084    	add	x4, x4, x2
1005198b0: eb03003f    	cmp	x1, x3
1005198b4: 54000162    	b.hs	0x1005198e0 <__text+0x5188e0>
1005198b8: f9400883    	ldr	x3, [x4, #0x10]
1005198bc: d37df021    	lsl	x1, x1, #3
1005198c0: 8b010421    	add	x1, x1, x1, lsl #1
1005198c4: 8b010041    	add	x1, x2, x1
1005198c8: f9400821    	ldr	x1, [x1, #0x10]
1005198cc: eb03003f    	cmp	x1, x3
1005198d0: 9a9fd7e0    	cset	x0, gt
1005198d4: f85f83fd    	ldur	x29, [sp, #-0x8]
1005198d8: f84107fe    	ldr	x30, [sp], #0x10
1005198dc: d65f03c0    	ret
1005198e0: 97edb9d8    	bl	0x100088040 <__text+0x87040>    ; -> runtime.panicBounds
1005198e4: 97edb9d7    	bl	0x100088040 <__text+0x87040>    ; -> runtime.panicBounds
1005198e8: d503201f    	nop
1005198ec: a90087e0    	stp	x0, x1, [sp, #0x8]
1005198f0: aa1e03e3    	mov	x3, x30
1005198f4: 97edb16f    	bl	0x100085eb0 <__text+0x84eb0>    ; -> runtime.morestack
1005198f8: a94087e0    	ldp	x0, x1, [sp, #0x8]
1005198fc: 17ffffe1    	b	0x100519880 <__text+0x518880>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*state).evictOldestIdleLocked.func1
===============================================================
FUNC: sync/atomic.(*Pointer[github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.state]).CompareAndSwap
RANGE: 0x100519900-0x100519950
===============================================================

0000000100001000 <__text>:
100519900: f9400b90    	ldr	x16, [x28, #0x10]
100519904: eb3063ff    	cmp	sp, x16
100519908: 54000129    	b.ls	0x10051992c <__text+0x51892c>
10051990c: f81d0ffe    	str	x30, [sp, #-0x30]!
100519910: f81f83fd    	stur	x29, [sp, #-0x8]
100519914: d10023fd    	sub	x29, sp, #0x8
100519918: 3980001b    	ldrsb	x27, [x0]
10051991c: 97ed921d    	bl	0x10007e190 <__text+0x7d190>    ; -> sync/atomic.CompareAndSwapPointer
100519920: f85f83fd    	ldur	x29, [sp, #-0x8]
100519924: f84307fe    	ldr	x30, [sp], #0x30
100519928: d65f03c0    	ret
10051992c: a90087e0    	stp	x0, x1, [sp, #0x8]
100519930: f9000fe2    	str	x2, [sp, #0x18]
100519934: aa1e03e3    	mov	x3, x30
100519938: 97edb17e    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
10051993c: a94087e0    	ldp	x0, x1, [sp, #0x8]
100519940: f9400fe2    	ldr	x2, [sp, #0x18]
100519944: 17ffffef    	b	0x100519900 <__text+0x518900>    ; -> sync/atomic.(*Pointer[github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.state]).CompareAndSwap
		...
===============================================================
FUNC: sync/atomic.(*Pointer[github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.state]).Swap
RANGE: 0x100519950-0x100519990
===============================================================

0000000100001000 <__text>:
100519950: f9400b90    	ldr	x16, [x28, #0x10]
100519954: eb3063ff    	cmp	sp, x16
100519958: 54000129    	b.ls	0x10051997c <__text+0x51897c>
10051995c: f81e0ffe    	str	x30, [sp, #-0x20]!
100519960: f81f83fd    	stur	x29, [sp, #-0x8]
100519964: d10023fd    	sub	x29, sp, #0x8
100519968: 3980001b    	ldrsb	x27, [x0]
10051996c: 97ed91f9    	bl	0x10007e150 <__text+0x7d150>    ; -> sync/atomic.SwapPointer
100519970: f85f83fd    	ldur	x29, [sp, #-0x8]
100519974: f84207fe    	ldr	x30, [sp], #0x20
100519978: d65f03c0    	ret
10051997c: a90087e0    	stp	x0, x1, [sp, #0x8]
100519980: aa1e03e3    	mov	x3, x30
100519984: 97edb16b    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
100519988: a94087e0    	ldp	x0, x1, [sp, #0x8]
10051998c: 17fffff1    	b	0x100519950 <__text+0x518950>    ; -> sync/atomic.(*Pointer[github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.state]).Swap
===============================================================
FUNC: sync/atomic.(*Pointer[github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.state]).Store
RANGE: 0x100519990-0x1005199d0
===============================================================

0000000100001000 <__text>:
100519990: f9400b90    	ldr	x16, [x28, #0x10]
100519994: eb3063ff    	cmp	sp, x16
100519998: 54000129    	b.ls	0x1005199bc <__text+0x5189bc>
10051999c: f81e0ffe    	str	x30, [sp, #-0x20]!
1005199a0: f81f83fd    	stur	x29, [sp, #-0x8]
1005199a4: d10023fd    	sub	x29, sp, #0x8
1005199a8: 3980001b    	ldrsb	x27, [x0]
1005199ac: 97ed91d9    	bl	0x10007e110 <__text+0x7d110>    ; -> sync/atomic.StorePointer
1005199b0: f85f83fd    	ldur	x29, [sp, #-0x8]
1005199b4: f84207fe    	ldr	x30, [sp], #0x20
1005199b8: d65f03c0    	ret
1005199bc: a90087e0    	stp	x0, x1, [sp, #0x8]
1005199c0: aa1e03e3    	mov	x3, x30
1005199c4: 97edb15b    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
1005199c8: a94087e0    	ldp	x0, x1, [sp, #0x8]
1005199cc: 17fffff1    	b	0x100519990 <__text+0x518990>    ; -> sync/atomic.(*Pointer[github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.state]).Store
===============================================================
FUNC: sync/atomic.(*Pointer[github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.state]).Load
RANGE: 0x1005199d0-0x1005199e0
===============================================================

0000000100001000 <__text>:
1005199d0: d503201f    	nop
1005199d4: c8dffc00    	ldar	x0, [x0]
1005199d8: d65f03c0    	ret
1005199dc: 00000000    	udf	#0x0
