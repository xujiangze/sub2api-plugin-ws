===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Apply
RANGE: 0x100525730-0x100525ab0
===============================================================

0000000100001000 <__text>:
100525730: f9400b90    	ldr	x16, [x28, #0x10]
100525734: d10303f1    	sub	x17, sp, #0xc0
100525738: eb10023f    	cmp	x17, x16
10052573c: 54001b09    	b.ls	0x100525a9c <__text+0x524a9c>
100525740: d10503f4    	sub	x20, sp, #0x140
100525744: a93ffa9d    	stp	x29, x30, [x20, #-0x8]
100525748: 9100029f    	mov	sp, x20
10052574c: d10023fd    	sub	x29, sp, #0x8
100525750: 3980001b    	ldrsb	x27, [x0]
100525754: d503201f    	nop
100525758: d000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052575c: 39524363    	ldrb	w3, [x27, #0x490]
100525760: 360000e3    	tbz	w3, #0x0, 0x10052577c <__text+0x52477c>
100525764: b24003e3    	orr	x3, xzr, #0x1
100525768: 2a1f03fb    	mov	w27, wzr
10052576c: 88fbfc03    	casal	w27, w3, [x0]
100525770: 6b1f037f    	cmp	w27, wzr
100525774: 9a9f17e4    	cset	x4, eq
100525778: 14000008    	b	0x100525798 <__text+0x524798>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Apply
10052577c: b24003e3    	orr	x3, xzr, #0x1
100525780: 885ffc1b    	ldaxr	w27, [x0]
100525784: 6b1f037f    	cmp	w27, wzr
100525788: 54000061    	b.ne	0x100525794 <__text+0x524794>
10052578c: 881bfc03    	stlxr	w27, w3, [x0]
100525790: b5ffff9b    	cbnz	x27, 0x100525780 <__text+0x524780>
100525794: 9a9f17e4    	cset	x4, eq
100525798: f900fbe0    	str	x0, [sp, #0x1f0]
10052579c: 37000064    	tbnz	w4, #0x0, 0x1005257a8 <__text+0x5247a8>
1005257a0: 97ed970c    	bl	0x10008b3d0 <__text+0x8a3d0>    ; -> internal/sync.(*Mutex).lockSlow
1005257a4: f940fbe0    	ldr	x0, [sp, #0x1f0]
1005257a8: f9406403    	ldr	x3, [x0, #0xc8]
1005257ac: b4000063    	cbz	x3, 0x1005257b8 <__text+0x5247b8>
1005257b0: f9400062    	ldr	x2, [x3]
1005257b4: 14000002    	b	0x1005257bc <__text+0x5247bc>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Apply
1005257b8: aa1f03e2    	mov	x2, xzr
1005257bc: f9003be2    	str	x2, [sp, #0x70]
1005257c0: f100105f    	cmp	x2, #0x4
1005257c4: 540000c8    	b.hi	0x1005257dc <__text+0x5247dc>
1005257c8: 9102e3e3    	add	x3, sp, #0xb8
1005257cc: a9007c7f    	stp	xzr, xzr, [x3]
1005257d0: a9017c7f    	stp	xzr, xzr, [x3, #0x10]
1005257d4: 9102e3e1    	add	x1, sp, #0xb8
1005257d8: 14000007    	b	0x1005257f4 <__text+0x5247f4>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Apply
1005257dc: d0003160    	adrp	x0, 0x100b53000 <_xpc_date_create_from_current+0x100b53000>
1005257e0: 9102e000    	add	x0, x0, #0xb8
1005257e4: aa1f03e1    	mov	x1, xzr
1005257e8: 97ed76e2    	bl	0x100083370 <__text+0x82370>    ; -> runtime.makeslice
1005257ec: aa0003e1    	mov	x1, x0
1005257f0: f940fbe0    	ldr	x0, [sp, #0x1f0]
1005257f4: f9003fe1    	str	x1, [sp, #0x78]
1005257f8: f9406401    	ldr	x1, [x0, #0xc8]
1005257fc: 910363e2    	add	x2, sp, #0xd8
100525800: a9007c5f    	stp	xzr, xzr, [x2]
100525804: a9017c5f    	stp	xzr, xzr, [x2, #0x10]
100525808: a9027c5f    	stp	xzr, xzr, [x2, #0x20]
10052580c: a9037c5f    	stp	xzr, xzr, [x2, #0x30]
100525810: a9047c5f    	stp	xzr, xzr, [x2, #0x40]
100525814: a9057c5f    	stp	xzr, xzr, [x2, #0x50]
100525818: d00032c0    	adrp	x0, 0x100b7f000 <_xpc_date_create_from_current+0x100b7f000>
10052581c: 91392000    	add	x0, x0, #0xe48
100525820: 97ebf1e8    	bl	0x100021fc0 <__text+0x20fc0>    ; -> runtime.mapIterStart
100525824: aa1f03e0    	mov	x0, xzr
100525828: aa1f03e1    	mov	x1, xzr
10052582c: f9403fe2    	ldr	x2, [sp, #0x78]
100525830: f9403be3    	ldr	x3, [sp, #0x70]
100525834: 14000009    	b	0x100525858 <__text+0x524858>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Apply
100525838: f9003fe2    	str	x2, [sp, #0x78]
10052583c: f8217845    	str	x5, [x2, x1, lsl #3]
100525840: 910363e0    	add	x0, sp, #0xd8
100525844: 97ebf1fb    	bl	0x100022030 <__text+0x21030>    ; -> runtime.mapIterNext
100525848: 39417be0    	ldrb	w0, [sp, #0x5e]
10052584c: f94033e1    	ldr	x1, [sp, #0x60]
100525850: f9403fe2    	ldr	x2, [sp, #0x78]
100525854: f94037e3    	ldr	x3, [sp, #0x68]
100525858: f9406fe5    	ldr	x5, [sp, #0xd8]
10052585c: b4000505    	cbz	x5, 0x1005258fc <__text+0x5248fc>
100525860: 91000426    	add	x6, x1, #0x1
100525864: f94000a5    	ldr	x5, [x5]
100525868: eb06007f    	cmp	x3, x6
10052586c: 54000322    	b.hs	0x1005258d0 <__text+0x5248d0>
100525870: f90043e5    	str	x5, [sp, #0x80]
100525874: 39017fe0    	strb	w0, [sp, #0x5f]
100525878: f10010df    	cmp	x6, #0x4
10052587c: 5400012c    	b.gt	0x1005258a0 <__text+0x5248a0>
100525880: 37000100    	tbnz	w0, #0x0, 0x1005258a0 <__text+0x5248a0>
100525884: b50000e1    	cbnz	x1, 0x1005258a0 <__text+0x5248a0>
100525888: 910263e2    	add	x2, sp, #0x98
10052588c: a9007c5f    	stp	xzr, xzr, [x2]
100525890: a9017c5f    	stp	xzr, xzr, [x2, #0x10]
100525894: b27e03e3    	orr	x3, xzr, #0x4
100525898: b24003e0    	orr	x0, xzr, #0x1
10052589c: 1400000d    	b	0x1005258d0 <__text+0x5248d0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Apply
1005258a0: aa0203e0    	mov	x0, x2
1005258a4: aa0603e1    	mov	x1, x6
1005258a8: aa0303e2    	mov	x2, x3
1005258ac: b24003e3    	orr	x3, xzr, #0x1
1005258b0: d0003164    	adrp	x4, 0x100b53000 <_xpc_date_create_from_current+0x100b53000>
1005258b4: 9102e084    	add	x4, x4, #0xb8
1005258b8: 97ed76e2    	bl	0x100083440 <__text+0x82440>    ; -> runtime.growslice
1005258bc: f94043e5    	ldr	x5, [sp, #0x80]
1005258c0: aa0103e6    	mov	x6, x1
1005258c4: aa0203e3    	mov	x3, x2
1005258c8: aa0003e2    	mov	x2, x0
1005258cc: 39417fe0    	ldrb	w0, [sp, #0x5f]
1005258d0: f90033e6    	str	x6, [sp, #0x60]
1005258d4: f90037e3    	str	x3, [sp, #0x68]
1005258d8: 39017be0    	strb	w0, [sp, #0x5e]
1005258dc: d10004c1    	sub	x1, x6, #0x1
1005258e0: d000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
1005258e4: b94c2364    	ldr	w4, [x27, #0xc20]
1005258e8: 34fffa84    	cbz	w4, 0x100525838 <__text+0x524838>
1005258ec: f8617844    	ldr	x4, [x2, x1, lsl #3]
1005258f0: 97ed8920    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
1005258f4: a9001325    	stp	x5, x4, [x25]
1005258f8: 17ffffd0    	b	0x100525838 <__text+0x524838>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Apply
1005258fc: f9004be2    	str	x2, [sp, #0x90]
100525900: f90033e1    	str	x1, [sp, #0x60]
100525904: f940fbe3    	ldr	x3, [sp, #0x1f0]
100525908: 91002064    	add	x4, x3, #0x8
10052590c: d000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100525910: b94c2365    	ldr	w5, [x27, #0xc20]
100525914: 34000105    	cbz	w5, 0x100525934 <__text+0x524934>
100525918: f90047e4    	str	x4, [sp, #0x88]
10052591c: d0003a20    	adrp	x0, 0x100c6b000 <_xpc_date_create_from_current+0x100c6b000>
100525920: 911d6000    	add	x0, x0, #0x758
100525924: aa0403e1    	mov	x1, x4
100525928: 910523e2    	add	x2, sp, #0x148
10052592c: 97ebf1dd    	bl	0x1000220a0 <__text+0x210a0>    ; -> runtime.wbMove
100525930: f94047e4    	ldr	x4, [sp, #0x88]
100525934: 910523e0    	add	x0, sp, #0x148
100525938: ad404410    	ldp	q16, q17, [x0]
10052593c: ad004490    	stp	q16, q17, [x4]
100525940: ad414410    	ldp	q16, q17, [x0, #0x20]
100525944: ad014490    	stp	q16, q17, [x4, #0x20]
100525948: ad424410    	ldp	q16, q17, [x0, #0x40]
10052594c: ad024490    	stp	q16, q17, [x4, #0x40]
100525950: ad434410    	ldp	q16, q17, [x0, #0x60]
100525954: ad034490    	stp	q16, q17, [x4, #0x60]
100525958: ad444410    	ldp	q16, q17, [x0, #0x80]
10052595c: ad044490    	stp	q16, q17, [x4, #0x80]
100525960: f9405019    	ldr	x25, [x0, #0xa0]
100525964: f9005099    	str	x25, [x4, #0xa0]
100525968: 97ed653e    	bl	0x10007ee60 <__text+0x7de60>    ; -> runtime.makemap_small
10052596c: d000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100525970: b94c2361    	ldr	w1, [x27, #0xc20]
100525974: 35000061    	cbnz	w1, 0x100525980 <__text+0x524980>
100525978: f940fbe1    	ldr	x1, [sp, #0x1f0]
10052597c: 14000005    	b	0x100525990 <__text+0x524990>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Apply
100525980: f940fbe1    	ldr	x1, [sp, #0x1f0]
100525984: f9405c22    	ldr	x2, [x1, #0xb8]
100525988: 97ed88fa    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
10052598c: a9000b20    	stp	x0, x2, [x25]
100525990: f9005c20    	str	x0, [x1, #0xb8]
100525994: 97ed6533    	bl	0x10007ee60 <__text+0x7de60>    ; -> runtime.makemap_small
100525998: d000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052599c: b94c2361    	ldr	w1, [x27, #0xc20]
1005259a0: 35000061    	cbnz	w1, 0x1005259ac <__text+0x5249ac>
1005259a4: f940fbe1    	ldr	x1, [sp, #0x1f0]
1005259a8: 14000005    	b	0x1005259bc <__text+0x5249bc>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Apply
1005259ac: f940fbe1    	ldr	x1, [sp, #0x1f0]
1005259b0: f9406022    	ldr	x2, [x1, #0xc0]
1005259b4: 97ed88ef    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
1005259b8: a9000b20    	stp	x0, x2, [x25]
1005259bc: f9006020    	str	x0, [x1, #0xc0]
1005259c0: 97ed6528    	bl	0x10007ee60 <__text+0x7de60>    ; -> runtime.makemap_small
1005259c4: d000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
1005259c8: b94c2361    	ldr	w1, [x27, #0xc20]
1005259cc: 35000061    	cbnz	w1, 0x1005259d8 <__text+0x5249d8>
1005259d0: f940fbe2    	ldr	x2, [sp, #0x1f0]
1005259d4: 14000005    	b	0x1005259e8 <__text+0x5249e8>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Apply
1005259d8: f940fbe2    	ldr	x2, [sp, #0x1f0]
1005259dc: f9406443    	ldr	x3, [x2, #0xc8]
1005259e0: 97ed88e4    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
1005259e4: a9000f20    	stp	x0, x3, [x25]
1005259e8: f9006440    	str	x0, [x2, #0xc8]
1005259ec: aa1f03e3    	mov	x3, xzr
1005259f0: f94033e4    	ldr	x4, [sp, #0x60]
1005259f4: f9404be5    	ldr	x5, [sp, #0x90]
1005259f8: 14000005    	b	0x100525a0c <__text+0x524a0c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Apply
1005259fc: f86378a6    	ldr	x6, [x5, x3, lsl #3]
100525a00: b24003e7    	orr	x7, xzr, #0x1
100525a04: 390084c7    	strb	w7, [x6, #0x21]
100525a08: 91000463    	add	x3, x3, #0x1
100525a0c: eb04007f    	cmp	x3, x4
100525a10: 54ffff6b    	b.lt	0x1005259fc <__text+0x5249fc>
100525a14: d503201f    	nop
100525a18: d503201f    	nop
100525a1c: d000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100525a20: 39524363    	ldrb	w3, [x27, #0x490]
100525a24: 360000a3    	tbz	w3, #0x0, 0x100525a38 <__text+0x524a38>
100525a28: 92800003    	mov	x3, #-0x1               ; =-1
100525a2c: b8e30041    	ldaddal	w3, w1, [x2]
100525a30: 8b030021    	add	x1, x1, x3
100525a34: 14000006    	b	0x100525a4c <__text+0x524a4c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Apply
100525a38: 92800003    	mov	x3, #-0x1               ; =-1
100525a3c: 885ffc41    	ldaxr	w1, [x2]
100525a40: 8b030021    	add	x1, x1, x3
100525a44: 881bfc41    	stlxr	w27, w1, [x2]
100525a48: b5ffffbb    	cbnz	x27, 0x100525a3c <__text+0x524a3c>
100525a4c: 340000a1    	cbz	w1, 0x100525a60 <__text+0x524a60>
100525a50: aa0203e0    	mov	x0, x2
100525a54: 97ed973b    	bl	0x10008b740 <__text+0x8a740>    ; -> internal/sync.(*Mutex).unlockSlow
100525a58: f94033e4    	ldr	x4, [sp, #0x60]
100525a5c: f9404be5    	ldr	x5, [sp, #0x90]
100525a60: aa1f03e0    	mov	x0, xzr
100525a64: 14000009    	b	0x100525a88 <__text+0x524a88>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Apply
100525a68: f9003be0    	str	x0, [sp, #0x70]
100525a6c: f86078a1    	ldr	x1, [x5, x0, lsl #3]
100525a70: f9400020    	ldr	x0, [x1]
100525a74: 940007e7    	bl	0x100527a10 <__text+0x526a10>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.closeConn
100525a78: f9403be1    	ldr	x1, [sp, #0x70]
100525a7c: 91000420    	add	x0, x1, #0x1
100525a80: f94033e4    	ldr	x4, [sp, #0x60]
100525a84: f9404be5    	ldr	x5, [sp, #0x90]
100525a88: eb04001f    	cmp	x0, x4
100525a8c: 54fffeeb    	b.lt	0x100525a68 <__text+0x524a68>
100525a90: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100525a94: 910503ff    	add	sp, sp, #0x140
100525a98: d65f03c0    	ret
100525a9c: f9005be0    	str	x0, [sp, #0xb0]
100525aa0: aa1e03e3    	mov	x3, x30
100525aa4: 97ed8123    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
100525aa8: f9405be0    	ldr	x0, [sp, #0xb0]
100525aac: 17ffff21    	b	0x100525730 <__text+0x524730>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Apply
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Acquire
RANGE: 0x100525ab0-0x1005267c0
===============================================================

0000000100001000 <__text>:
100525ab0: f9400b90    	ldr	x16, [x28, #0x10]
100525ab4: d10bc3f1    	sub	x17, sp, #0x2f0
100525ab8: eb10023f    	cmp	x17, x16
100525abc: 540065c9    	b.ls	0x100526774 <__text+0x525774>
100525ac0: d10dc3f4    	sub	x20, sp, #0x370
100525ac4: a93ffa9d    	stp	x29, x30, [x20, #-0x8]
100525ac8: 9100029f    	mov	sp, x20
100525acc: d10023fd    	sub	x29, sp, #0x8
100525ad0: f901c3e1    	str	x1, [sp, #0x380]
100525ad4: f901c7e2    	str	x2, [sp, #0x388]
100525ad8: f901cbe3    	str	x3, [sp, #0x390]
100525adc: f901dfe8    	str	x8, [sp, #0x3b8]
100525ae0: f901e7ea    	str	x10, [sp, #0x3c8]
100525ae4: f901afff    	str	xzr, [sp, #0x358]
100525ae8: f901b3ff    	str	xzr, [sp, #0x360]
100525aec: 39031fff    	strb	wzr, [sp, #0xc7]
100525af0: f900a7ff    	str	xzr, [sp, #0x148]
100525af4: f900a3ff    	str	xzr, [sp, #0x140]
100525af8: a9137fff    	stp	xzr, xzr, [sp, #0x130]
100525afc: b4001b80    	cbz	x0, 0x100525e6c <__text+0x524e6c>
100525b00: f940580c    	ldr	x12, [x0, #0xb0]
100525b04: b4001b4c    	cbz	x12, 0x100525e6c <__text+0x524e6c>
100525b08: f901bfe0    	str	x0, [sp, #0x378]
100525b0c: f901d3e5    	str	x5, [sp, #0x3a0]
100525b10: f901d7e6    	str	x6, [sp, #0x3a8]
100525b14: f901ebeb    	str	x11, [sp, #0x3d0]
100525b18: f901cfe4    	str	x4, [sp, #0x398]
100525b1c: f901cbe3    	str	x3, [sp, #0x390]
100525b20: f901c3e1    	str	x1, [sp, #0x380]
100525b24: f901e7ea    	str	x10, [sp, #0x3c8]
100525b28: f901c7e2    	str	x2, [sp, #0x388]
100525b2c: aa0c03e0    	mov	x0, x12
100525b30: aa0603e1    	mov	x1, x6
100525b34: aa0703e2    	mov	x2, x7
100525b38: aa0803e3    	mov	x3, x8
100525b3c: aa0903e4    	mov	x4, x9
100525b40: 97ffcb30    	bl	0x100518800 <__text+0x517800>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/transport.(*Pool).Acquire
100525b44: b5001804    	cbnz	x4, 0x100525e44 <__text+0x524e44>
100525b48: f900dfe0    	str	x0, [sp, #0x1b8]
100525b4c: f901afe1    	str	x1, [sp, #0x358]
100525b50: b24003e6    	orr	x6, xzr, #0x1
100525b54: 39031fe6    	strb	w6, [sp, #0xc7]
100525b58: f941cbe0    	ldr	x0, [sp, #0x390]
100525b5c: f941cfe1    	ldr	x1, [sp, #0x398]
100525b60: f941d7e4    	ldr	x4, [sp, #0x3a8]
100525b64: f941d3e5    	ldr	x5, [sp, #0x3a0]
100525b68: 940006be    	bl	0x100527660 <__text+0x526660>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.connectionKey
100525b6c: d503201f    	nop
100525b70: d503201f    	nop
100525b74: d000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100525b78: 39524366    	ldrb	w6, [x27, #0x490]
100525b7c: 36000106    	tbz	w6, #0x0, 0x100525b9c <__text+0x524b9c>
100525b80: b24003e2    	orr	x2, xzr, #0x1
100525b84: f941bfe3    	ldr	x3, [sp, #0x378]
100525b88: 2a1f03fb    	mov	w27, wzr
100525b8c: 88fbfc62    	casal	w27, w2, [x3]
100525b90: 6b1f037f    	cmp	w27, wzr
100525b94: 9a9f17e4    	cset	x4, eq
100525b98: 14000009    	b	0x100525bbc <__text+0x524bbc>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Acquire
100525b9c: b24003e2    	orr	x2, xzr, #0x1
100525ba0: f941bfe3    	ldr	x3, [sp, #0x378]
100525ba4: 885ffc7b    	ldaxr	w27, [x3]
100525ba8: 6b1f037f    	cmp	w27, wzr
100525bac: 54000061    	b.ne	0x100525bb8 <__text+0x524bb8>
100525bb0: 881bfc62    	stlxr	w27, w2, [x3]
100525bb4: b5ffff9b    	cbnz	x27, 0x100525ba4 <__text+0x524ba4>
100525bb8: 9a9f17e4    	cset	x4, eq
100525bbc: f90097e1    	str	x1, [sp, #0x128]
100525bc0: f9014fe0    	str	x0, [sp, #0x298]
100525bc4: 37000064    	tbnz	w4, #0x0, 0x100525bd0 <__text+0x524bd0>
100525bc8: aa0303e0    	mov	x0, x3
100525bcc: 97ed9601    	bl	0x10008b3d0 <__text+0x8a3d0>    ; -> internal/sync.(*Mutex).lockSlow
100525bd0: 97eed280    	bl	0x1000da5d0 <__text+0xd95d0>    ; -> time.Now
100525bd4: aa0203e3    	mov	x3, x2
100525bd8: aa0103e2    	mov	x2, x1
100525bdc: aa0003e1    	mov	x1, x0
100525be0: f941bfe0    	ldr	x0, [sp, #0x378]
100525be4: 94000347    	bl	0x100526900 <__text+0x525900>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).cleanupExpiredLocked
100525be8: f941ebe0    	ldr	x0, [sp, #0x3d0]
100525bec: b5000060    	cbnz	x0, 0x100525bf8 <__text+0x524bf8>
100525bf0: f94097e5    	ldr	x5, [sp, #0x128]
100525bf4: 14000035    	b	0x100525cc8 <__text+0x524cc8>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Acquire
100525bf8: f941e7e1    	ldr	x1, [sp, #0x3c8]
100525bfc: aa0003e2    	mov	x2, x0
100525c00: f941d7e0    	ldr	x0, [sp, #0x3a8]
100525c04: 9400075f    	bl	0x100527980 <__text+0x526980>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.stickyKey
100525c08: f941bfe3    	ldr	x3, [sp, #0x378]
100525c0c: f9406063    	ldr	x3, [x3, #0xc0]
100525c10: aa0003e2    	mov	x2, x0
100525c14: f00032e0    	adrp	x0, 0x100b84000 <_xpc_date_create_from_current+0x100b84000>
100525c18: 9122a000    	add	x0, x0, #0x8a8
100525c1c: aa0103e4    	mov	x4, x1
100525c20: aa0303e1    	mov	x1, x3
100525c24: aa0403e3    	mov	x3, x4
100525c28: 97eb9906    	bl	0x10000c040 <__text+0xb040>    ; -> runtime.mapaccess1_faststr
100525c2c: f9400003    	ldr	x3, [x0]
100525c30: b40004a3    	cbz	x3, 0x100525cc4 <__text+0x524cc4>
100525c34: 39408064    	ldrb	w4, [x3, #0x20]
100525c38: 36000064    	tbz	w4, #0x0, 0x100525c44 <__text+0x524c44>
100525c3c: f94097e5    	ldr	x5, [sp, #0x128]
100525c40: 14000022    	b	0x100525cc8 <__text+0x524cc8>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Acquire
100525c44: 39408464    	ldrb	w4, [x3, #0x21]
100525c48: 36000064    	tbz	w4, #0x0, 0x100525c54 <__text+0x524c54>
100525c4c: f94097e5    	ldr	x5, [sp, #0x128]
100525c50: 1400001e    	b	0x100525cc8 <__text+0x524cc8>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Acquire
100525c54: a9408864    	ldp	x4, x2, [x3, #0x8]
100525c58: f94097e5    	ldr	x5, [sp, #0x128]
100525c5c: eb0200bf    	cmp	x5, x2
100525c60: 54000341    	b.ne	0x100525cc8 <__text+0x524cc8>
100525c64: f90093e2    	str	x2, [sp, #0x120]
100525c68: f900cbe3    	str	x3, [sp, #0x190]
100525c6c: f9014be4    	str	x4, [sp, #0x290]
100525c70: f9400460    	ldr	x0, [x3, #0x8]
100525c74: f9414fe1    	ldr	x1, [sp, #0x298]
100525c78: 97eb9d52    	bl	0x10000d1c0 <__text+0xc1c0>    ; -> runtime.memequal
100525c7c: 37000060    	tbnz	w0, #0x0, 0x100525c88 <__text+0x524c88>
100525c80: f94097e5    	ldr	x5, [sp, #0x128]
100525c84: 14000011    	b	0x100525cc8 <__text+0x524cc8>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Acquire
100525c88: d503201f    	nop
100525c8c: b24003e4    	orr	x4, xzr, #0x1
100525c90: f940cbe5    	ldr	x5, [sp, #0x190]
100525c94: 390080a4    	strb	w4, [x5, #0x20]
100525c98: f941bfe4    	ldr	x4, [sp, #0x378]
100525c9c: f9405c81    	ldr	x1, [x4, #0xb8]
100525ca0: f00032e0    	adrp	x0, 0x100b84000 <_xpc_date_create_from_current+0x100b84000>
100525ca4: 91318000    	add	x0, x0, #0xc60
100525ca8: f9414be2    	ldr	x2, [sp, #0x290]
100525cac: f94093e3    	ldr	x3, [sp, #0x120]
100525cb0: 97eb98e4    	bl	0x10000c040 <__text+0xb040>    ; -> runtime.mapaccess1_faststr
100525cb4: a9401404    	ldp	x4, x5, [x0]
100525cb8: aa1f03e6    	mov	x6, xzr
100525cbc: f940cbe7    	ldr	x7, [sp, #0x190]
100525cc0: 14000238    	b	0x1005265a0 <__text+0x5255a0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Acquire
100525cc4: f94097e5    	ldr	x5, [sp, #0x128]
100525cc8: f941bfe4    	ldr	x4, [sp, #0x378]
100525ccc: f9405c81    	ldr	x1, [x4, #0xb8]
100525cd0: f00032e0    	adrp	x0, 0x100b84000 <_xpc_date_create_from_current+0x100b84000>
100525cd4: 91318000    	add	x0, x0, #0xc60
100525cd8: f9414fe2    	ldr	x2, [sp, #0x298]
100525cdc: aa0503e3    	mov	x3, x5
100525ce0: 97eb98d8    	bl	0x10000c040 <__text+0xb040>    ; -> runtime.mapaccess1_faststr
100525ce4: a9401404    	ldp	x4, x5, [x0]
100525ce8: b50008e5    	cbnz	x5, 0x100525e04 <__text+0x524e04>
100525cec: d503201f    	nop
100525cf0: d503201f    	nop
100525cf4: d000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100525cf8: 39524362    	ldrb	w2, [x27, #0x490]
100525cfc: 360000c2    	tbz	w2, #0x0, 0x100525d14 <__text+0x524d14>
100525d00: 92800002    	mov	x2, #-0x1               ; =-1
100525d04: f941bfe0    	ldr	x0, [sp, #0x378]
100525d08: b8e20001    	ldaddal	w2, w1, [x0]
100525d0c: 8b020021    	add	x1, x1, x2
100525d10: 14000007    	b	0x100525d2c <__text+0x524d2c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Acquire
100525d14: 92800002    	mov	x2, #-0x1               ; =-1
100525d18: f941bfe0    	ldr	x0, [sp, #0x378]
100525d1c: 885ffc01    	ldaxr	w1, [x0]
100525d20: 8b020021    	add	x1, x1, x2
100525d24: 881bfc01    	stlxr	w27, w1, [x0]
100525d28: b5ffffbb    	cbnz	x27, 0x100525d1c <__text+0x524d1c>
100525d2c: 34000061    	cbz	w1, 0x100525d38 <__text+0x524d38>
100525d30: 97ed9684    	bl	0x10008b740 <__text+0x8a740>    ; -> internal/sync.(*Mutex).unlockSlow
100525d34: f941bfe0    	ldr	x0, [sp, #0x378]
100525d38: 940002a2    	bl	0x1005267c0 <__text+0x5257c0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).config
100525d3c: f9400be1    	ldr	x1, [sp, #0x10]
100525d40: 910703e2    	add	x2, sp, #0x1c0
100525d44: 910023e3    	add	x3, sp, #0x8
100525d48: ad404470    	ldp	q16, q17, [x3]
100525d4c: ad004450    	stp	q16, q17, [x2]
100525d50: ad414470    	ldp	q16, q17, [x3, #0x20]
100525d54: ad014450    	stp	q16, q17, [x2, #0x20]
100525d58: ad424470    	ldp	q16, q17, [x3, #0x40]
100525d5c: ad024450    	stp	q16, q17, [x2, #0x40]
100525d60: ad434470    	ldp	q16, q17, [x3, #0x60]
100525d64: ad034450    	stp	q16, q17, [x2, #0x60]
100525d68: ad444470    	ldp	q16, q17, [x3, #0x80]
100525d6c: ad044450    	stp	q16, q17, [x2, #0x80]
100525d70: f9405079    	ldr	x25, [x3, #0xa0]
100525d74: f9005059    	str	x25, [x2, #0xa0]
100525d78: d2994002    	mov	x2, #0xca00             ; =51712
100525d7c: f2a77342    	movk	x2, #0x3b9a, lsl #16
100525d80: 9b027c22    	mul	x2, x1, x2
100525d84: f941c3e0    	ldr	x0, [sp, #0x380]
100525d88: f941c7e1    	ldr	x1, [sp, #0x388]
100525d8c: 97f3da61    	bl	0x10021c710 <__text+0x21b710>    ; -> context.WithTimeout
100525d90: f90083e0    	str	x0, [sp, #0x100]
100525d94: f900d7e1    	str	x1, [sp, #0x1a8]
100525d98: f901b3e2    	str	x2, [sp, #0x360]
100525d9c: b24007e2    	orr	x2, xzr, #0x3
100525da0: 39031fe2    	strb	w2, [sp, #0xc7]
100525da4: d503201f    	nop
100525da8: f941d3e2    	ldr	x2, [sp, #0x3a0]
100525dac: b4000062    	cbz	x2, 0x100525db8 <__text+0x524db8>
100525db0: f9400043    	ldr	x3, [x2]
100525db4: 14000002    	b	0x100525dbc <__text+0x524dbc>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Acquire
100525db8: aa1f03e3    	mov	x3, xzr
100525dbc: d00039c0    	adrp	x0, 0x100c5f000 <_xpc_date_create_from_current+0x100c5f000>
100525dc0: 912aa000    	add	x0, x0, #0xaa8
100525dc4: aa0303e1    	mov	x1, x3
100525dc8: aa1f03e2    	mov	x2, xzr
100525dcc: 97ed6439    	bl	0x10007eeb0 <__text+0x7deb0>    ; -> runtime.makemap
100525dd0: f90147e0    	str	x0, [sp, #0x288]
100525dd4: 910be3e2    	add	x2, sp, #0x2f8
100525dd8: a9007c5f    	stp	xzr, xzr, [x2]
100525ddc: a9017c5f    	stp	xzr, xzr, [x2, #0x10]
100525de0: a9027c5f    	stp	xzr, xzr, [x2, #0x20]
100525de4: a9037c5f    	stp	xzr, xzr, [x2, #0x30]
100525de8: a9047c5f    	stp	xzr, xzr, [x2, #0x40]
100525dec: a9057c5f    	stp	xzr, xzr, [x2, #0x50]
100525df0: d00039c0    	adrp	x0, 0x100c5f000 <_xpc_date_create_from_current+0x100c5f000>
100525df4: 912aa000    	add	x0, x0, #0xaa8
100525df8: f941d3e1    	ldr	x1, [sp, #0x3a0]
100525dfc: 97ebf071    	bl	0x100021fc0 <__text+0x20fc0>    ; -> runtime.mapIterStart
100525e00: 140000a3    	b	0x10052608c <__text+0x52508c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Acquire
100525e04: d10004a5    	sub	x5, x5, #0x1
100525e08: f8657884    	ldr	x4, [x4, x5, lsl #3]
100525e0c: f900c7e4    	str	x4, [sp, #0x188]
100525e10: d503201f    	nop
100525e14: b24003e5    	orr	x5, xzr, #0x1
100525e18: 39008085    	strb	w5, [x4, #0x20]
100525e1c: f941bfe5    	ldr	x5, [sp, #0x378]
100525e20: f9405ca1    	ldr	x1, [x5, #0xb8]
100525e24: a9408c82    	ldp	x2, x3, [x4, #0x8]
100525e28: f00032e0    	adrp	x0, 0x100b84000 <_xpc_date_create_from_current+0x100b84000>
100525e2c: 91318000    	add	x0, x0, #0xc60
100525e30: 97eb9884    	bl	0x10000c040 <__text+0xb040>    ; -> runtime.mapaccess1_faststr
100525e34: a9401404    	ldp	x4, x5, [x0]
100525e38: aa1f03e6    	mov	x6, xzr
100525e3c: f940c7e7    	ldr	x7, [sp, #0x188]
100525e40: 14000023    	b	0x100525ecc <__text+0x524ecc>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Acquire
100525e44: f900a7ff    	str	xzr, [sp, #0x148]
100525e48: f900a3ff    	str	xzr, [sp, #0x140]
100525e4c: a91317e4    	stp	x4, x5, [sp, #0x130]
100525e50: f940a7e0    	ldr	x0, [sp, #0x148]
100525e54: f940a3e1    	ldr	x1, [sp, #0x140]
100525e58: aa0403e2    	mov	x2, x4
100525e5c: aa0503e3    	mov	x3, x5
100525e60: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100525e64: 910dc3ff    	add	sp, sp, #0x370
100525e68: d65f03c0    	ret
100525e6c: b27c03e0    	orr	x0, xzr, #0x10
100525e70: b0003641    	adrp	x1, 0x100bee000 <_xpc_date_create_from_current+0x100bee000>
100525e74: 91326021    	add	x1, x1, #0xc98
100525e78: b24003e2    	orr	x2, xzr, #0x1
100525e7c: 97ebe351    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
100525e80: f00003a3    	adrp	x3, 0x10059c000 <_xpc_date_create_from_current+0x10059c000>
100525e84: 9106d863    	add	x3, x3, #0x1b6
100525e88: b24013e4    	orr	x4, xzr, #0x1f
100525e8c: a9001003    	stp	x3, x4, [x0]
100525e90: f900a7ff    	str	xzr, [sp, #0x148]
100525e94: f900a3ff    	str	xzr, [sp, #0x140]
100525e98: b0003a83    	adrp	x3, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
100525e9c: 91328063    	add	x3, x3, #0xca0
100525ea0: a91303e3    	stp	x3, x0, [sp, #0x130]
100525ea4: f9409be2    	ldr	x2, [sp, #0x130]
100525ea8: f940a7e3    	ldr	x3, [sp, #0x148]
100525eac: f940a3e1    	ldr	x1, [sp, #0x140]
100525eb0: aa0003e4    	mov	x4, x0
100525eb4: aa0303e0    	mov	x0, x3
100525eb8: aa0403e3    	mov	x3, x4
100525ebc: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100525ec0: 910dc3ff    	add	sp, sp, #0x370
100525ec4: d65f03c0    	ret
100525ec8: 910004c6    	add	x6, x6, #0x1
100525ecc: eb0500df    	cmp	x6, x5
100525ed0: 540007aa    	b.ge	0x100525fc4 <__text+0x524fc4>
100525ed4: f8667888    	ldr	x8, [x4, x6, lsl #3]
100525ed8: eb07011f    	cmp	x8, x7
100525edc: 54ffff61    	b.ne	0x100525ec8 <__text+0x524ec8>
100525ee0: f9400802    	ldr	x2, [x0, #0x10]
100525ee4: d10004a1    	sub	x1, x5, #0x1
100525ee8: cb060048    	sub	x8, x2, x6
100525eec: cb0600a5    	sub	x5, x5, x6
100525ef0: d1000508    	sub	x8, x8, #0x1
100525ef4: cb0803e8    	neg	x8, x8
100525ef8: 910004c9    	add	x9, x6, #0x1
100525efc: 8a88fd28    	and	x8, x9, x8, asr #63
100525f00: 8b080c83    	add	x3, x4, x8, lsl #3
100525f04: d10004a5    	sub	x5, x5, #0x1
100525f08: eb01005f    	cmp	x2, x1
100525f0c: 540001a2    	b.hs	0x100525f40 <__text+0x524f40>
100525f10: f90077e6    	str	x6, [sp, #0xe8]
100525f14: f90097e5    	str	x5, [sp, #0x128]
100525f18: f90143e3    	str	x3, [sp, #0x280]
100525f1c: aa0403e0    	mov	x0, x4
100525f20: aa0503e3    	mov	x3, x5
100525f24: d0003164    	adrp	x4, 0x100b53000 <_xpc_date_create_from_current+0x100b53000>
100525f28: 9102e084    	add	x4, x4, #0xb8
100525f2c: 97ed7545    	bl	0x100083440 <__text+0x82440>    ; -> runtime.growslice
100525f30: f94143e3    	ldr	x3, [sp, #0x280]
100525f34: f94097e5    	ldr	x5, [sp, #0x128]
100525f38: f94077e6    	ldr	x6, [sp, #0xe8]
100525f3c: aa0003e4    	mov	x4, x0
100525f40: f90097e2    	str	x2, [sp, #0x128]
100525f44: f90093e1    	str	x1, [sp, #0x120]
100525f48: f90143e4    	str	x4, [sp, #0x280]
100525f4c: cb060027    	sub	x7, x1, x6
100525f50: cb0200c8    	sub	x8, x6, x2
100525f54: 8a88fcc6    	and	x6, x6, x8, asr #63
100525f58: 8b060c81    	add	x1, x4, x6, lsl #3
100525f5c: d0003160    	adrp	x0, 0x100b53000 <_xpc_date_create_from_current+0x100b53000>
100525f60: 9102e000    	add	x0, x0, #0xb8
100525f64: aa0703e2    	mov	x2, x7
100525f68: aa0503e4    	mov	x4, x5
100525f6c: 97ed6539    	bl	0x10007f450 <__text+0x7e450>    ; -> runtime.typedslicecopy
100525f70: f941bfe5    	ldr	x5, [sp, #0x378]
100525f74: f9405ca1    	ldr	x1, [x5, #0xb8]
100525f78: f940c7e5    	ldr	x5, [sp, #0x188]
100525f7c: a9408ca2    	ldp	x2, x3, [x5, #0x8]
100525f80: f00032e0    	adrp	x0, 0x100b84000 <_xpc_date_create_from_current+0x100b84000>
100525f84: 91318000    	add	x0, x0, #0xc60
100525f88: 97eb98ea    	bl	0x10000c330 <__text+0xb330>    ; -> runtime.mapassign_faststr
100525f8c: f94093e5    	ldr	x5, [sp, #0x120]
100525f90: f94097e6    	ldr	x6, [sp, #0x128]
100525f94: a9009805    	stp	x5, x6, [x0, #0x8]
100525f98: d000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100525f9c: b94c2365    	ldr	w5, [x27, #0xc20]
100525fa0: 35000065    	cbnz	w5, 0x100525fac <__text+0x524fac>
100525fa4: f94143e4    	ldr	x4, [sp, #0x280]
100525fa8: 14000005    	b	0x100525fbc <__text+0x524fbc>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Acquire
100525fac: f9400003    	ldr	x3, [x0]
100525fb0: 97ed8770    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
100525fb4: f94143e4    	ldr	x4, [sp, #0x280]
100525fb8: a9000f24    	stp	x4, x3, [x25]
100525fbc: f9000004    	str	x4, [x0]
100525fc0: f940c7e7    	ldr	x7, [sp, #0x188]
100525fc4: d503201f    	nop
100525fc8: d503201f    	nop
100525fcc: d000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100525fd0: 39524363    	ldrb	w3, [x27, #0x490]
100525fd4: 360000c3    	tbz	w3, #0x0, 0x100525fec <__text+0x524fec>
100525fd8: 92800003    	mov	x3, #-0x1               ; =-1
100525fdc: f941bfe0    	ldr	x0, [sp, #0x378]
100525fe0: b8e30001    	ldaddal	w3, w1, [x0]
100525fe4: 8b030021    	add	x1, x1, x3
100525fe8: 14000007    	b	0x100526004 <__text+0x525004>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Acquire
100525fec: 92800003    	mov	x3, #-0x1               ; =-1
100525ff0: f941bfe0    	ldr	x0, [sp, #0x378]
100525ff4: 885ffc01    	ldaxr	w1, [x0]
100525ff8: 8b030021    	add	x1, x1, x3
100525ffc: 881bfc01    	stlxr	w27, w1, [x0]
100526000: b5ffffbb    	cbnz	x27, 0x100525ff4 <__text+0x524ff4>
100526004: 34000041    	cbz	w1, 0x10052600c <__text+0x52500c>
100526008: 97ed95ce    	bl	0x10008b740 <__text+0x8a740>    ; -> internal/sync.(*Mutex).unlockSlow
10052600c: b27b03e0    	orr	x0, xzr, #0x20
100526010: f00037e1    	adrp	x1, 0x100c25000 <_xpc_date_create_from_current+0x100c25000>
100526014: 910c8021    	add	x1, x1, #0x320
100526018: b24003e2    	orr	x2, xzr, #0x1
10052601c: 97ebe4b5    	bl	0x10001f2f0 <__text+0x1e2f0>    ; -> runtime.mallocgcSmallScanNoHeaderSC4
100526020: b000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100526024: b94c2363    	ldr	w3, [x27, #0xc20]
100526028: 35000083    	cbnz	w3, 0x100526038 <__text+0x525038>
10052602c: f941bfe1    	ldr	x1, [sp, #0x378]
100526030: f940c7e2    	ldr	x2, [sp, #0x188]
100526034: 14000005    	b	0x100526048 <__text+0x525048>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Acquire
100526038: 97ed874e    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
10052603c: f941bfe1    	ldr	x1, [sp, #0x378]
100526040: f940c7e2    	ldr	x2, [sp, #0x188]
100526044: a9000b21    	stp	x1, x2, [x25]
100526048: a9000801    	stp	x1, x2, [x0]
10052604c: f900a7e0    	str	x0, [sp, #0x148]
100526050: f900a3ff    	str	xzr, [sp, #0x140]
100526054: a9137fff    	stp	xzr, xzr, [sp, #0x130]
100526058: 39031fff    	strb	wzr, [sp, #0xc7]
10052605c: f941affa    	ldr	x26, [sp, #0x358]
100526060: f9400340    	ldr	x0, [x26]
100526064: d63f0000    	blr	x0
100526068: a9530fe2    	ldp	x2, x3, [sp, #0x130]
10052606c: f940a7e0    	ldr	x0, [sp, #0x148]
100526070: f940a3e1    	ldr	x1, [sp, #0x140]
100526074: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100526078: 910dc3ff    	add	sp, sp, #0x370
10052607c: d65f03c0    	ret
100526080: f9000002    	str	x2, [x0]
100526084: 910be3e0    	add	x0, sp, #0x2f8
100526088: 97ebefea    	bl	0x100022030 <__text+0x21030>    ; -> runtime.mapIterNext
10052608c: 910be3fb    	add	x27, sp, #0x2f8
100526090: a9402367    	ldp	x7, x8, [x27]
100526094: b4000627    	cbz	x7, 0x100526158 <__text+0x525158>
100526098: a94018e5    	ldp	x5, x6, [x7]
10052609c: f90073e6    	str	x6, [sp, #0xe0]
1005260a0: f900bfe5    	str	x5, [sp, #0x178]
1005260a4: a9400503    	ldp	x3, x1, [x8]
1005260a8: b50000a1    	cbnz	x1, 0x1005260bc <__text+0x5250bc>
1005260ac: aa1f03e0    	mov	x0, xzr
1005260b0: aa1f03e2    	mov	x2, xzr
1005260b4: aa1f03e4    	mov	x4, xzr
1005260b8: 1400000d    	b	0x1005260ec <__text+0x5250ec>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Acquire
1005260bc: f9006be1    	str	x1, [sp, #0xd0]
1005260c0: f900afe3    	str	x3, [sp, #0x158]
1005260c4: aa1f03e0    	mov	x0, xzr
1005260c8: aa1f03e2    	mov	x2, xzr
1005260cc: aa0103e3    	mov	x3, x1
1005260d0: f0003524    	adrp	x4, 0x100bcd000 <_xpc_date_create_from_current+0x100bcd000>
1005260d4: 91114084    	add	x4, x4, #0x450
1005260d8: 97ed74da    	bl	0x100083440 <__text+0x82440>    ; -> runtime.growslice
1005260dc: f940afe3    	ldr	x3, [sp, #0x158]
1005260e0: aa0203e4    	mov	x4, x2
1005260e4: aa0103e2    	mov	x2, x1
1005260e8: f9406be1    	ldr	x1, [sp, #0xd0]
1005260ec: f9013fe0    	str	x0, [sp, #0x278]
1005260f0: f90093e4    	str	x4, [sp, #0x120]
1005260f4: f9008fe2    	str	x2, [sp, #0x118]
1005260f8: aa0103e4    	mov	x4, x1
1005260fc: aa0003e1    	mov	x1, x0
100526100: f0003520    	adrp	x0, 0x100bcd000 <_xpc_date_create_from_current+0x100bcd000>
100526104: 91114000    	add	x0, x0, #0x450
100526108: 97ed64d2    	bl	0x10007f450 <__text+0x7e450>    ; -> runtime.typedslicecopy
10052610c: b00039c0    	adrp	x0, 0x100c5f000 <_xpc_date_create_from_current+0x100c5f000>
100526110: 912aa000    	add	x0, x0, #0xaa8
100526114: f94147e1    	ldr	x1, [sp, #0x288]
100526118: f940bfe2    	ldr	x2, [sp, #0x178]
10052611c: f94073e3    	ldr	x3, [sp, #0xe0]
100526120: 97eb9884    	bl	0x10000c330 <__text+0xb330>    ; -> runtime.mapassign_faststr
100526124: f9408fe5    	ldr	x5, [sp, #0x118]
100526128: f94093e6    	ldr	x6, [sp, #0x120]
10052612c: a9009805    	stp	x5, x6, [x0, #0x8]
100526130: b000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100526134: b94c2365    	ldr	w5, [x27, #0xc20]
100526138: 35000065    	cbnz	w5, 0x100526144 <__text+0x525144>
10052613c: f9413fe2    	ldr	x2, [sp, #0x278]
100526140: 17ffffd0    	b	0x100526080 <__text+0x525080>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Acquire
100526144: f9400001    	ldr	x1, [x0]
100526148: 97ed870a    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
10052614c: f9413fe2    	ldr	x2, [sp, #0x278]
100526150: a9000722    	stp	x2, x1, [x25]
100526154: 17ffffcb    	b	0x100526080 <__text+0x525080>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Acquire
100526158: 910a83e4    	add	x4, sp, #0x2a0
10052615c: a9007c9f    	stp	xzr, xzr, [x4]
100526160: a9017c9f    	stp	xzr, xzr, [x4, #0x10]
100526164: a9027c9f    	stp	xzr, xzr, [x4, #0x20]
100526168: a9037c9f    	stp	xzr, xzr, [x4, #0x30]
10052616c: a9047c9f    	stp	xzr, xzr, [x4, #0x40]
100526170: f900289f    	str	xzr, [x4, #0x50]
100526174: f940dfe7    	ldr	x7, [sp, #0x1b8]
100526178: f94147e8    	ldr	x8, [sp, #0x288]
10052617c: 910a83fb    	add	x27, sp, #0x2a0
100526180: a9002367    	stp	x7, x8, [x27]
100526184: b24003e7    	orr	x7, xzr, #0x1
100526188: f9016fe7    	str	x7, [sp, #0x2d8]
10052618c: f94083e0    	ldr	x0, [sp, #0x100]
100526190: f940d7e1    	ldr	x1, [sp, #0x1a8]
100526194: f941cbe2    	ldr	x2, [sp, #0x390]
100526198: f941cfe3    	ldr	x3, [sp, #0x398]
10052619c: aa1f03e5    	mov	x5, xzr
1005261a0: aa1f03e6    	mov	x6, xzr
1005261a4: 97ffdbdb    	bl	0x10051d110 <__text+0x51c110>    ; -> github.com/coder/websocket.dial
1005261a8: f900dbe0    	str	x0, [sp, #0x1b0]
1005261ac: b4000381    	cbz	x1, 0x10052621c <__text+0x52521c>
1005261b0: f900d3e3    	str	x3, [sp, #0x1a0]
1005261b4: f9007fe2    	str	x2, [sp, #0xf8]
1005261b8: f900b7e1    	str	x1, [sp, #0x168]
1005261bc: f9401c24    	ldr	x4, [x1, #0x38]
1005261c0: f900cfe4    	str	x4, [sp, #0x198]
1005261c4: b4000064    	cbz	x4, 0x1005261d0 <__text+0x5251d0>
1005261c8: f9400085    	ldr	x5, [x4]
1005261cc: 14000002    	b	0x1005261d4 <__text+0x5251d4>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Acquire
1005261d0: aa1f03e5    	mov	x5, xzr
1005261d4: b00039c0    	adrp	x0, 0x100c5f000 <_xpc_date_create_from_current+0x100c5f000>
1005261d8: 912aa000    	add	x0, x0, #0xaa8
1005261dc: aa0503e1    	mov	x1, x5
1005261e0: aa1f03e2    	mov	x2, xzr
1005261e4: 97ed6333    	bl	0x10007eeb0 <__text+0x7deb0>    ; -> runtime.makemap
1005261e8: f90147e0    	str	x0, [sp, #0x288]
1005261ec: 910be3e2    	add	x2, sp, #0x2f8
1005261f0: a9007c5f    	stp	xzr, xzr, [x2]
1005261f4: a9017c5f    	stp	xzr, xzr, [x2, #0x10]
1005261f8: a9027c5f    	stp	xzr, xzr, [x2, #0x20]
1005261fc: a9037c5f    	stp	xzr, xzr, [x2, #0x30]
100526200: a9047c5f    	stp	xzr, xzr, [x2, #0x40]
100526204: a9057c5f    	stp	xzr, xzr, [x2, #0x50]
100526208: b00039c0    	adrp	x0, 0x100c5f000 <_xpc_date_create_from_current+0x100c5f000>
10052620c: 912aa000    	add	x0, x0, #0xaa8
100526210: f940cfe1    	ldr	x1, [sp, #0x198]
100526214: 97ebef6b    	bl	0x100021fc0 <__text+0x20fc0>    ; -> runtime.mapIterStart
100526218: 140000a0    	b	0x100526498 <__text+0x525498>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Acquire
10052621c: aa1f03e1    	mov	x1, xzr
100526220: b5001122    	cbnz	x2, 0x100526444 <__text+0x525444>
100526224: f900b3e1    	str	x1, [sp, #0x160]
100526228: f940fbe1    	ldr	x1, [sp, #0x1f0]
10052622c: f9407400    	ldr	x0, [x0, #0xe8]
100526230: f9402c00    	ldr	x0, [x0, #0x58]
100526234: 3980001b    	ldrsb	x27, [x0]
100526238: 91006000    	add	x0, x0, #0x18
10052623c: f100003f    	cmp	x1, #0x0
100526240: 9a81b421    	cinc	x1, x1, ge
100526244: c89ffc01    	stlr	x1, [x0]
100526248: 97eed0e2    	bl	0x1000da5d0 <__text+0xd95d0>    ; -> time.Now
10052624c: f9008be0    	str	x0, [sp, #0x110]
100526250: f9013be2    	str	x2, [sp, #0x270]
100526254: f90087e1    	str	x1, [sp, #0x108]
100526258: 97ed6302    	bl	0x10007ee60 <__text+0x7de60>    ; -> runtime.makemap_small
10052625c: f90137e0    	str	x0, [sp, #0x268]
100526260: d2800900    	mov	x0, #0x48               ; =72
100526264: 90003961    	adrp	x1, 0x100c52000 <_xpc_date_create_from_current+0x100c52000>
100526268: 9112a021    	add	x1, x1, #0x4a8
10052626c: b24003e2    	orr	x2, xzr, #0x1
100526270: 97ebe6c4    	bl	0x10001fd80 <__text+0x1ed80>    ; -> runtime.mallocgcSmallScanNoHeaderSC7
100526274: b000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100526278: b94c2361    	ldr	w1, [x27, #0xc20]
10052627c: 35000081    	cbnz	w1, 0x10052628c <__text+0x52528c>
100526280: f940dbe3    	ldr	x3, [sp, #0x1b0]
100526284: f9414fe4    	ldr	x4, [sp, #0x298]
100526288: 14000005    	b	0x10052629c <__text+0x52529c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Acquire
10052628c: 97ed86b9    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
100526290: f940dbe3    	ldr	x3, [sp, #0x1b0]
100526294: f9414fe4    	ldr	x4, [sp, #0x298]
100526298: a9001323    	stp	x3, x4, [x25]
10052629c: a9001003    	stp	x3, x4, [x0]
1005262a0: f94097e3    	ldr	x3, [sp, #0x128]
1005262a4: f9000803    	str	x3, [x0, #0x10]
1005262a8: f941d7e3    	ldr	x3, [sp, #0x3a8]
1005262ac: f9000c03    	str	x3, [x0, #0x18]
1005262b0: b24003e3    	orr	x3, xzr, #0x1
1005262b4: 39008003    	strb	w3, [x0, #0x20]
1005262b8: f9408be3    	ldr	x3, [sp, #0x110]
1005262bc: f94087e4    	ldr	x4, [sp, #0x108]
1005262c0: a9029003    	stp	x3, x4, [x0, #0x28]
1005262c4: b000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
1005262c8: b94c2363    	ldr	w3, [x27, #0xc20]
1005262cc: 35000083    	cbnz	w3, 0x1005262dc <__text+0x5252dc>
1005262d0: f9413be3    	ldr	x3, [sp, #0x270]
1005262d4: f94137e4    	ldr	x4, [sp, #0x268]
1005262d8: 14000005    	b	0x1005262ec <__text+0x5252ec>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Acquire
1005262dc: 97ed86a5    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
1005262e0: f9413be3    	ldr	x3, [sp, #0x270]
1005262e4: f94137e4    	ldr	x4, [sp, #0x268]
1005262e8: a9001323    	stp	x3, x4, [x25]
1005262ec: a9039003    	stp	x3, x4, [x0, #0x38]
1005262f0: d503201f    	nop
1005262f4: d503201f    	nop
1005262f8: b000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
1005262fc: 39524363    	ldrb	w3, [x27, #0x490]
100526300: 36000103    	tbz	w3, #0x0, 0x100526320 <__text+0x525320>
100526304: b24003e3    	orr	x3, xzr, #0x1
100526308: f941bfe4    	ldr	x4, [sp, #0x378]
10052630c: 2a1f03fb    	mov	w27, wzr
100526310: 88fbfc83    	casal	w27, w3, [x4]
100526314: 6b1f037f    	cmp	w27, wzr
100526318: 9a9f17e5    	cset	x5, eq
10052631c: 14000009    	b	0x100526340 <__text+0x525340>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Acquire
100526320: b24003e3    	orr	x3, xzr, #0x1
100526324: f941bfe4    	ldr	x4, [sp, #0x378]
100526328: 885ffc9b    	ldaxr	w27, [x4]
10052632c: 6b1f037f    	cmp	w27, wzr
100526330: 54000061    	b.ne	0x10052633c <__text+0x52533c>
100526334: 881bfc83    	stlxr	w27, w3, [x4]
100526338: b5ffff9b    	cbnz	x27, 0x100526328 <__text+0x525328>
10052633c: 9a9f17e5    	cset	x5, eq
100526340: f900c3e0    	str	x0, [sp, #0x180]
100526344: 370000a5    	tbnz	w5, #0x0, 0x100526358 <__text+0x525358>
100526348: aa0403e0    	mov	x0, x4
10052634c: 97ed9421    	bl	0x10008b3d0 <__text+0x8a3d0>    ; -> internal/sync.(*Mutex).lockSlow
100526350: f940c3e0    	ldr	x0, [sp, #0x180]
100526354: f941bfe4    	ldr	x4, [sp, #0x378]
100526358: f9406481    	ldr	x1, [x4, #0xc8]
10052635c: aa0003e2    	mov	x2, x0
100526360: b00032c0    	adrp	x0, 0x100b7f000 <_xpc_date_create_from_current+0x100b7f000>
100526364: 91392000    	add	x0, x0, #0xe48
100526368: 97eb9612    	bl	0x10000bbb0 <__text+0xabb0>    ; -> runtime.mapassign_fast64ptr
10052636c: 3980001b    	ldrsb	x27, [x0]
100526370: d503201f    	nop
100526374: d503201f    	nop
100526378: b000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052637c: 39524363    	ldrb	w3, [x27, #0x490]
100526380: 360000c3    	tbz	w3, #0x0, 0x100526398 <__text+0x525398>
100526384: 92800003    	mov	x3, #-0x1               ; =-1
100526388: f941bfe0    	ldr	x0, [sp, #0x378]
10052638c: b8e30001    	ldaddal	w3, w1, [x0]
100526390: 8b030021    	add	x1, x1, x3
100526394: 14000007    	b	0x1005263b0 <__text+0x5253b0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Acquire
100526398: 92800003    	mov	x3, #-0x1               ; =-1
10052639c: f941bfe0    	ldr	x0, [sp, #0x378]
1005263a0: 885ffc01    	ldaxr	w1, [x0]
1005263a4: 8b030021    	add	x1, x1, x3
1005263a8: 881bfc01    	stlxr	w27, w1, [x0]
1005263ac: b5ffffbb    	cbnz	x27, 0x1005263a0 <__text+0x5253a0>
1005263b0: 34000041    	cbz	w1, 0x1005263b8 <__text+0x5253b8>
1005263b4: 97ed94e3    	bl	0x10008b740 <__text+0x8a740>    ; -> internal/sync.(*Mutex).unlockSlow
1005263b8: b27b03e0    	orr	x0, xzr, #0x20
1005263bc: f00037e1    	adrp	x1, 0x100c25000 <_xpc_date_create_from_current+0x100c25000>
1005263c0: 910c8021    	add	x1, x1, #0x320
1005263c4: b24003e2    	orr	x2, xzr, #0x1
1005263c8: 97ebe3ca    	bl	0x10001f2f0 <__text+0x1e2f0>    ; -> runtime.mallocgcSmallScanNoHeaderSC4
1005263cc: b000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
1005263d0: b94c2363    	ldr	w3, [x27, #0xc20]
1005263d4: 35000083    	cbnz	w3, 0x1005263e4 <__text+0x5253e4>
1005263d8: f941bfe1    	ldr	x1, [sp, #0x378]
1005263dc: f940c3e2    	ldr	x2, [sp, #0x180]
1005263e0: 14000005    	b	0x1005263f4 <__text+0x5253f4>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Acquire
1005263e4: 97ed8663    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
1005263e8: f941bfe1    	ldr	x1, [sp, #0x378]
1005263ec: f940c3e2    	ldr	x2, [sp, #0x180]
1005263f0: a9000b21    	stp	x1, x2, [x25]
1005263f4: a9000801    	stp	x1, x2, [x0]
1005263f8: f900a7e0    	str	x0, [sp, #0x148]
1005263fc: f940b3e0    	ldr	x0, [sp, #0x160]
100526400: f900a3e0    	str	x0, [sp, #0x140]
100526404: a9137fff    	stp	xzr, xzr, [sp, #0x130]
100526408: b24003e0    	orr	x0, xzr, #0x1
10052640c: 39031fe0    	strb	w0, [sp, #0xc7]
100526410: f941b3fa    	ldr	x26, [sp, #0x360]
100526414: f9400340    	ldr	x0, [x26]
100526418: d63f0000    	blr	x0
10052641c: 39031fff    	strb	wzr, [sp, #0xc7]
100526420: f941affa    	ldr	x26, [sp, #0x358]
100526424: f9400340    	ldr	x0, [x26]
100526428: d63f0000    	blr	x0
10052642c: a9530fe2    	ldp	x2, x3, [sp, #0x130]
100526430: f940a7e0    	ldr	x0, [sp, #0x148]
100526434: f940a3e1    	ldr	x1, [sp, #0x140]
100526438: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
10052643c: 910dc3ff    	add	sp, sp, #0x370
100526440: d65f03c0    	ret
100526444: f900a7ff    	str	xzr, [sp, #0x148]
100526448: f900a3e1    	str	x1, [sp, #0x140]
10052644c: a9130fe2    	stp	x2, x3, [sp, #0x130]
100526450: b24003e0    	orr	x0, xzr, #0x1
100526454: 39031fe0    	strb	w0, [sp, #0xc7]
100526458: f941b3fa    	ldr	x26, [sp, #0x360]
10052645c: f9400340    	ldr	x0, [x26]
100526460: d63f0000    	blr	x0
100526464: 39031fff    	strb	wzr, [sp, #0xc7]
100526468: f941affa    	ldr	x26, [sp, #0x358]
10052646c: f9400340    	ldr	x0, [x26]
100526470: d63f0000    	blr	x0
100526474: a9530fe2    	ldp	x2, x3, [sp, #0x130]
100526478: f940a7e0    	ldr	x0, [sp, #0x148]
10052647c: f940a3e1    	ldr	x1, [sp, #0x140]
100526480: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100526484: 910dc3ff    	add	sp, sp, #0x370
100526488: d65f03c0    	ret
10052648c: f9000002    	str	x2, [x0]
100526490: 910be3e0    	add	x0, sp, #0x2f8
100526494: 97ebeee7    	bl	0x100022030 <__text+0x21030>    ; -> runtime.mapIterNext
100526498: 910be3fb    	add	x27, sp, #0x2f8
10052649c: a9401b65    	ldp	x5, x6, [x27]
1005264a0: b4000625    	cbz	x5, 0x100526564 <__text+0x525564>
1005264a4: a9401ca5    	ldp	x5, x7, [x5]
1005264a8: f9006fe7    	str	x7, [sp, #0xd8]
1005264ac: f900bbe5    	str	x5, [sp, #0x170]
1005264b0: a94004c3    	ldp	x3, x1, [x6]
1005264b4: b50000a1    	cbnz	x1, 0x1005264c8 <__text+0x5254c8>
1005264b8: aa1f03e0    	mov	x0, xzr
1005264bc: aa1f03e2    	mov	x2, xzr
1005264c0: aa1f03e4    	mov	x4, xzr
1005264c4: 1400000d    	b	0x1005264f8 <__text+0x5254f8>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Acquire
1005264c8: f90067e1    	str	x1, [sp, #0xc8]
1005264cc: f900abe3    	str	x3, [sp, #0x150]
1005264d0: aa1f03e0    	mov	x0, xzr
1005264d4: aa1f03e2    	mov	x2, xzr
1005264d8: aa0103e3    	mov	x3, x1
1005264dc: f0003524    	adrp	x4, 0x100bcd000 <_xpc_date_create_from_current+0x100bcd000>
1005264e0: 91114084    	add	x4, x4, #0x450
1005264e4: 97ed73d7    	bl	0x100083440 <__text+0x82440>    ; -> runtime.growslice
1005264e8: f940abe3    	ldr	x3, [sp, #0x150]
1005264ec: aa0203e4    	mov	x4, x2
1005264f0: aa0103e2    	mov	x2, x1
1005264f4: f94067e1    	ldr	x1, [sp, #0xc8]
1005264f8: f90093e4    	str	x4, [sp, #0x120]
1005264fc: f9008fe2    	str	x2, [sp, #0x118]
100526500: f9013fe0    	str	x0, [sp, #0x278]
100526504: aa0103e4    	mov	x4, x1
100526508: aa0003e1    	mov	x1, x0
10052650c: f0003520    	adrp	x0, 0x100bcd000 <_xpc_date_create_from_current+0x100bcd000>
100526510: 91114000    	add	x0, x0, #0x450
100526514: 97ed63cf    	bl	0x10007f450 <__text+0x7e450>    ; -> runtime.typedslicecopy
100526518: b00039c0    	adrp	x0, 0x100c5f000 <_xpc_date_create_from_current+0x100c5f000>
10052651c: 912aa000    	add	x0, x0, #0xaa8
100526520: f94147e1    	ldr	x1, [sp, #0x288]
100526524: f940bbe2    	ldr	x2, [sp, #0x170]
100526528: f9406fe3    	ldr	x3, [sp, #0xd8]
10052652c: 97eb9781    	bl	0x10000c330 <__text+0xb330>    ; -> runtime.mapassign_faststr
100526530: f9408fe5    	ldr	x5, [sp, #0x118]
100526534: f94093e6    	ldr	x6, [sp, #0x120]
100526538: a9009805    	stp	x5, x6, [x0, #0x8]
10052653c: b000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100526540: b94c2365    	ldr	w5, [x27, #0xc20]
100526544: 35000065    	cbnz	w5, 0x100526550 <__text+0x525550>
100526548: f9413fe2    	ldr	x2, [sp, #0x278]
10052654c: 17ffffd0    	b	0x10052648c <__text+0x52548c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Acquire
100526550: f9400001    	ldr	x1, [x0]
100526554: 97ed8607    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
100526558: f9413fe2    	ldr	x2, [sp, #0x278]
10052655c: a9000722    	stp	x2, x1, [x25]
100526560: 17ffffcb    	b	0x10052648c <__text+0x52548c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Acquire
100526564: f9407fe0    	ldr	x0, [sp, #0xf8]
100526568: b4000100    	cbz	x0, 0x100526588 <__text+0x525588>
10052656c: f940b7e1    	ldr	x1, [sp, #0x168]
100526570: a9440821    	ldp	x1, x2, [x1, #0x40]
100526574: b40000a1    	cbz	x1, 0x100526588 <__text+0x525588>
100526578: f9400c21    	ldr	x1, [x1, #0x18]
10052657c: aa0203e0    	mov	x0, x2
100526580: d63f0020    	blr	x1
100526584: f9407fe0    	ldr	x0, [sp, #0xf8]
100526588: aa0003e2    	mov	x2, x0
10052658c: f940d3e3    	ldr	x3, [sp, #0x1a0]
100526590: f94147e1    	ldr	x1, [sp, #0x288]
100526594: f940dbe0    	ldr	x0, [sp, #0x1b0]
100526598: 17ffff22    	b	0x100526220 <__text+0x525220>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Acquire
10052659c: 910004c6    	add	x6, x6, #0x1
1005265a0: eb0500df    	cmp	x6, x5
1005265a4: 540007aa    	b.ge	0x100526698 <__text+0x525698>
1005265a8: f8667888    	ldr	x8, [x4, x6, lsl #3]
1005265ac: eb07011f    	cmp	x8, x7
1005265b0: 54ffff61    	b.ne	0x10052659c <__text+0x52559c>
1005265b4: f9400802    	ldr	x2, [x0, #0x10]
1005265b8: d10004a1    	sub	x1, x5, #0x1
1005265bc: cb060048    	sub	x8, x2, x6
1005265c0: cb0600a5    	sub	x5, x5, x6
1005265c4: d1000508    	sub	x8, x8, #0x1
1005265c8: cb0803e8    	neg	x8, x8
1005265cc: 910004c9    	add	x9, x6, #0x1
1005265d0: 8a88fd28    	and	x8, x9, x8, asr #63
1005265d4: 8b080c83    	add	x3, x4, x8, lsl #3
1005265d8: d10004a5    	sub	x5, x5, #0x1
1005265dc: eb01005f    	cmp	x2, x1
1005265e0: 540001a2    	b.hs	0x100526614 <__text+0x525614>
1005265e4: f9007be6    	str	x6, [sp, #0xf0]
1005265e8: f90097e5    	str	x5, [sp, #0x128]
1005265ec: f90143e3    	str	x3, [sp, #0x280]
1005265f0: aa0403e0    	mov	x0, x4
1005265f4: aa0503e3    	mov	x3, x5
1005265f8: b0003164    	adrp	x4, 0x100b53000 <_xpc_date_create_from_current+0x100b53000>
1005265fc: 9102e084    	add	x4, x4, #0xb8
100526600: 97ed7390    	bl	0x100083440 <__text+0x82440>    ; -> runtime.growslice
100526604: f94143e3    	ldr	x3, [sp, #0x280]
100526608: f94097e5    	ldr	x5, [sp, #0x128]
10052660c: f9407be6    	ldr	x6, [sp, #0xf0]
100526610: aa0003e4    	mov	x4, x0
100526614: f90097e2    	str	x2, [sp, #0x128]
100526618: f90093e1    	str	x1, [sp, #0x120]
10052661c: f90143e4    	str	x4, [sp, #0x280]
100526620: cb060027    	sub	x7, x1, x6
100526624: cb0200c8    	sub	x8, x6, x2
100526628: 8a88fcc6    	and	x6, x6, x8, asr #63
10052662c: 8b060c81    	add	x1, x4, x6, lsl #3
100526630: b0003160    	adrp	x0, 0x100b53000 <_xpc_date_create_from_current+0x100b53000>
100526634: 9102e000    	add	x0, x0, #0xb8
100526638: aa0703e2    	mov	x2, x7
10052663c: aa0503e4    	mov	x4, x5
100526640: 97ed6384    	bl	0x10007f450 <__text+0x7e450>    ; -> runtime.typedslicecopy
100526644: f941bfe5    	ldr	x5, [sp, #0x378]
100526648: f9405ca1    	ldr	x1, [x5, #0xb8]
10052664c: f940cbe5    	ldr	x5, [sp, #0x190]
100526650: a9408ca2    	ldp	x2, x3, [x5, #0x8]
100526654: d00032e0    	adrp	x0, 0x100b84000 <_xpc_date_create_from_current+0x100b84000>
100526658: 91318000    	add	x0, x0, #0xc60
10052665c: 97eb9735    	bl	0x10000c330 <__text+0xb330>    ; -> runtime.mapassign_faststr
100526660: f94093e5    	ldr	x5, [sp, #0x120]
100526664: f94097e6    	ldr	x6, [sp, #0x128]
100526668: a9009805    	stp	x5, x6, [x0, #0x8]
10052666c: b000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100526670: b94c2365    	ldr	w5, [x27, #0xc20]
100526674: 35000065    	cbnz	w5, 0x100526680 <__text+0x525680>
100526678: f94143e4    	ldr	x4, [sp, #0x280]
10052667c: 14000005    	b	0x100526690 <__text+0x525690>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Acquire
100526680: f9400003    	ldr	x3, [x0]
100526684: 97ed85bb    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
100526688: f94143e4    	ldr	x4, [sp, #0x280]
10052668c: a9000f24    	stp	x4, x3, [x25]
100526690: f9000004    	str	x4, [x0]
100526694: f940cbe7    	ldr	x7, [sp, #0x190]
100526698: d503201f    	nop
10052669c: d503201f    	nop
1005266a0: b000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
1005266a4: 39524363    	ldrb	w3, [x27, #0x490]
1005266a8: 360000c3    	tbz	w3, #0x0, 0x1005266c0 <__text+0x5256c0>
1005266ac: 92800003    	mov	x3, #-0x1               ; =-1
1005266b0: f941bfe0    	ldr	x0, [sp, #0x378]
1005266b4: b8e30001    	ldaddal	w3, w1, [x0]
1005266b8: 8b030021    	add	x1, x1, x3
1005266bc: 14000007    	b	0x1005266d8 <__text+0x5256d8>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Acquire
1005266c0: 92800003    	mov	x3, #-0x1               ; =-1
1005266c4: f941bfe0    	ldr	x0, [sp, #0x378]
1005266c8: 885ffc01    	ldaxr	w1, [x0]
1005266cc: 8b030021    	add	x1, x1, x3
1005266d0: 881bfc01    	stlxr	w27, w1, [x0]
1005266d4: b5ffffbb    	cbnz	x27, 0x1005266c8 <__text+0x5256c8>
1005266d8: 34000041    	cbz	w1, 0x1005266e0 <__text+0x5256e0>
1005266dc: 97ed9419    	bl	0x10008b740 <__text+0x8a740>    ; -> internal/sync.(*Mutex).unlockSlow
1005266e0: b27b03e0    	orr	x0, xzr, #0x20
1005266e4: f00037e1    	adrp	x1, 0x100c25000 <_xpc_date_create_from_current+0x100c25000>
1005266e8: 910c8021    	add	x1, x1, #0x320
1005266ec: b24003e2    	orr	x2, xzr, #0x1
1005266f0: 97ebe300    	bl	0x10001f2f0 <__text+0x1e2f0>    ; -> runtime.mallocgcSmallScanNoHeaderSC4
1005266f4: b000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
1005266f8: b94c2363    	ldr	w3, [x27, #0xc20]
1005266fc: 35000083    	cbnz	w3, 0x10052670c <__text+0x52570c>
100526700: f941bfe1    	ldr	x1, [sp, #0x378]
100526704: f940cbe2    	ldr	x2, [sp, #0x190]
100526708: 14000005    	b	0x10052671c <__text+0x52571c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Acquire
10052670c: 97ed8599    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
100526710: f941bfe1    	ldr	x1, [sp, #0x378]
100526714: f940cbe2    	ldr	x2, [sp, #0x190]
100526718: a9000b21    	stp	x1, x2, [x25]
10052671c: a9000801    	stp	x1, x2, [x0]
100526720: f900a7e0    	str	x0, [sp, #0x148]
100526724: f900a3ff    	str	xzr, [sp, #0x140]
100526728: a9137fff    	stp	xzr, xzr, [sp, #0x130]
10052672c: 39031fff    	strb	wzr, [sp, #0xc7]
100526730: f941affa    	ldr	x26, [sp, #0x358]
100526734: f9400340    	ldr	x0, [x26]
100526738: d63f0000    	blr	x0
10052673c: a9530fe2    	ldp	x2, x3, [sp, #0x130]
100526740: f940a7e0    	ldr	x0, [sp, #0x148]
100526744: f940a3e1    	ldr	x1, [sp, #0x140]
100526748: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
10052674c: 910dc3ff    	add	sp, sp, #0x370
100526750: d65f03c0    	ret
100526754: 97ec84ff    	bl	0x100047b50 <__text+0x46b50>    ; -> runtime.deferreturn
100526758: f940a7e0    	ldr	x0, [sp, #0x148]
10052675c: f940a3e1    	ldr	x1, [sp, #0x140]
100526760: f9409be2    	ldr	x2, [sp, #0x130]
100526764: f9409fe3    	ldr	x3, [sp, #0x138]
100526768: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
10052676c: 910dc3ff    	add	sp, sp, #0x370
100526770: d65f03c0    	ret
100526774: a90087e0    	stp	x0, x1, [sp, #0x8]
100526778: a9018fe2    	stp	x2, x3, [sp, #0x18]
10052677c: a90297e4    	stp	x4, x5, [sp, #0x28]
100526780: f9001fe6    	str	x6, [sp, #0x38]
100526784: b90043e7    	str	w7, [sp, #0x40]
100526788: a904a7e8    	stp	x8, x9, [sp, #0x48]
10052678c: a905afea    	stp	x10, x11, [sp, #0x58]
100526790: aa1e03e3    	mov	x3, x30
100526794: 97ed7de7    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
100526798: a94087e0    	ldp	x0, x1, [sp, #0x8]
10052679c: a9418fe2    	ldp	x2, x3, [sp, #0x18]
1005267a0: a94297e4    	ldp	x4, x5, [sp, #0x28]
1005267a4: f9401fe6    	ldr	x6, [sp, #0x38]
1005267a8: b98043e7    	ldrsw	x7, [sp, #0x40]
1005267ac: a944a7e8    	ldp	x8, x9, [sp, #0x48]
1005267b0: a945afea    	ldp	x10, x11, [sp, #0x58]
1005267b4: 17fffcbf    	b	0x100525ab0 <__text+0x524ab0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).Acquire
		...
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).config
RANGE: 0x1005267c0-0x100526900
===============================================================

0000000100001000 <__text>:
1005267c0: f9400b90    	ldr	x16, [x28, #0x10]
1005267c4: eb3063ff    	cmp	sp, x16
1005267c8: 54000909    	b.ls	0x1005268e8 <__text+0x5258e8>
1005267cc: f81c0ffe    	str	x30, [sp, #-0x40]!
1005267d0: f81f83fd    	stur	x29, [sp, #-0x8]
1005267d4: d10023fd    	sub	x29, sp, #0x8
1005267d8: f9001bff    	str	xzr, [sp, #0x30]
1005267dc: 39007fff    	strb	wzr, [sp, #0x1f]
1005267e0: 910123e1    	add	x1, sp, #0x48
1005267e4: a9007c3f    	stp	xzr, xzr, [x1]
1005267e8: a9017c3f    	stp	xzr, xzr, [x1, #0x10]
1005267ec: a9027c3f    	stp	xzr, xzr, [x1, #0x20]
1005267f0: a9037c3f    	stp	xzr, xzr, [x1, #0x30]
1005267f4: a9047c3f    	stp	xzr, xzr, [x1, #0x40]
1005267f8: a9057c3f    	stp	xzr, xzr, [x1, #0x50]
1005267fc: a9067c3f    	stp	xzr, xzr, [x1, #0x60]
100526800: a9077c3f    	stp	xzr, xzr, [x1, #0x70]
100526804: a9087c3f    	stp	xzr, xzr, [x1, #0x80]
100526808: a9097c3f    	stp	xzr, xzr, [x1, #0x90]
10052680c: f900503f    	str	xzr, [x1, #0xa0]
100526810: 3980001b    	ldrsb	x27, [x0]
100526814: d503201f    	nop
100526818: b000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052681c: 39524362    	ldrb	w2, [x27, #0x490]
100526820: 360000e2    	tbz	w2, #0x0, 0x10052683c <__text+0x52583c>
100526824: b24003e2    	orr	x2, xzr, #0x1
100526828: 2a1f03fb    	mov	w27, wzr
10052682c: 88fbfc02    	casal	w27, w2, [x0]
100526830: 6b1f037f    	cmp	w27, wzr
100526834: 9a9f17e3    	cset	x3, eq
100526838: 14000008    	b	0x100526858 <__text+0x525858>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).config
10052683c: b24003e2    	orr	x2, xzr, #0x1
100526840: 885ffc1b    	ldaxr	w27, [x0]
100526844: 6b1f037f    	cmp	w27, wzr
100526848: 54000061    	b.ne	0x100526854 <__text+0x525854>
10052684c: 881bfc02    	stlxr	w27, w2, [x0]
100526850: b5ffff9b    	cbnz	x27, 0x100526840 <__text+0x525840>
100526854: 9a9f17e3    	cset	x3, eq
100526858: 370000a3    	tbnz	w3, #0x0, 0x10052686c <__text+0x52586c>
10052685c: f9007be0    	str	x0, [sp, #0xf0]
100526860: 97ed92dc    	bl	0x10008b3d0 <__text+0x8a3d0>    ; -> internal/sync.(*Mutex).lockSlow
100526864: f9407be0    	ldr	x0, [sp, #0xf0]
100526868: 910123e1    	add	x1, sp, #0x48
10052686c: b0000002    	adrp	x2, 0x100527000 <__text+0x526000>
100526870: 912a0042    	add	x2, x2, #0xa80
100526874: a90203e2    	stp	x2, x0, [sp, #0x20]
100526878: 910083e2    	add	x2, sp, #0x20
10052687c: f9001be2    	str	x2, [sp, #0x30]
100526880: b24003e2    	orr	x2, xzr, #0x1
100526884: 39007fe2    	strb	w2, [sp, #0x1f]
100526888: 91002000    	add	x0, x0, #0x8
10052688c: ad404410    	ldp	q16, q17, [x0]
100526890: ad004430    	stp	q16, q17, [x1]
100526894: ad414410    	ldp	q16, q17, [x0, #0x20]
100526898: ad014430    	stp	q16, q17, [x1, #0x20]
10052689c: ad424410    	ldp	q16, q17, [x0, #0x40]
1005268a0: ad024430    	stp	q16, q17, [x1, #0x40]
1005268a4: ad434410    	ldp	q16, q17, [x0, #0x60]
1005268a8: ad034430    	stp	q16, q17, [x1, #0x60]
1005268ac: ad444410    	ldp	q16, q17, [x0, #0x80]
1005268b0: ad044430    	stp	q16, q17, [x1, #0x80]
1005268b4: f9405019    	ldr	x25, [x0, #0xa0]
1005268b8: f9005039    	str	x25, [x1, #0xa0]
1005268bc: 39007fff    	strb	wzr, [sp, #0x1f]
1005268c0: f9401bfa    	ldr	x26, [sp, #0x30]
1005268c4: f9400340    	ldr	x0, [x26]
1005268c8: d63f0000    	blr	x0
1005268cc: f85f83fd    	ldur	x29, [sp, #-0x8]
1005268d0: f84407fe    	ldr	x30, [sp], #0x40
1005268d4: d65f03c0    	ret
1005268d8: 97ec849e    	bl	0x100047b50 <__text+0x46b50>    ; -> runtime.deferreturn
1005268dc: f85f83fd    	ldur	x29, [sp, #-0x8]
1005268e0: f84407fe    	ldr	x30, [sp], #0x40
1005268e4: d65f03c0    	ret
1005268e8: f9005be0    	str	x0, [sp, #0xb0]
1005268ec: aa1e03e3    	mov	x3, x30
1005268f0: 97ed7d90    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
1005268f4: f9405be0    	ldr	x0, [sp, #0xb0]
1005268f8: 17ffffb2    	b	0x1005267c0 <__text+0x5257c0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).config
1005268fc: 00000000    	udf	#0x0
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).cleanupExpiredLocked
RANGE: 0x100526900-0x100526bc0
===============================================================

0000000100001000 <__text>:
100526900: f9400b90    	ldr	x16, [x28, #0x10]
100526904: d10343f1    	sub	x17, sp, #0xd0
100526908: eb10023f    	cmp	x17, x16
10052690c: 540014a9    	b.ls	0x100526ba0 <__text+0x525ba0>
100526910: d10543f4    	sub	x20, sp, #0x150
100526914: a93ffa9d    	stp	x29, x30, [x20, #-0x8]
100526918: 9100029f    	mov	sp, x20
10052691c: d10023fd    	sub	x29, sp, #0x8
100526920: f900bbe3    	str	x3, [sp, #0x170]
100526924: f9401404    	ldr	x4, [x0, #0x28]
100526928: d2994005    	mov	x5, #0xca00             ; =51712
10052692c: f2a77345    	movk	x5, #0x3b9a, lsl #16
100526930: 9b057c84    	mul	x4, x4, x5
100526934: f100009f    	cmp	x4, #0x0
100526938: 540002cd    	b.le	0x100526990 <__text+0x525990>
10052693c: f900afe0    	str	x0, [sp, #0x158]
100526940: f90033e4    	str	x4, [sp, #0x60]
100526944: f9004be1    	str	x1, [sp, #0x90]
100526948: f90093e3    	str	x3, [sp, #0x120]
10052694c: f90047e2    	str	x2, [sp, #0x88]
100526950: f9406401    	ldr	x1, [x0, #0xc8]
100526954: 9102c3e2    	add	x2, sp, #0xb0
100526958: a9007c5f    	stp	xzr, xzr, [x2]
10052695c: a9017c5f    	stp	xzr, xzr, [x2, #0x10]
100526960: a9027c5f    	stp	xzr, xzr, [x2, #0x20]
100526964: a9037c5f    	stp	xzr, xzr, [x2, #0x30]
100526968: a9047c5f    	stp	xzr, xzr, [x2, #0x40]
10052696c: a9057c5f    	stp	xzr, xzr, [x2, #0x50]
100526970: b00032c0    	adrp	x0, 0x100b7f000 <_xpc_date_create_from_current+0x100b7f000>
100526974: 91392000    	add	x0, x0, #0xe48
100526978: 97ebed92    	bl	0x100021fc0 <__text+0x20fc0>    ; -> runtime.mapIterStart
10052697c: aa1f03e0    	mov	x0, xzr
100526980: aa1f03e1    	mov	x1, xzr
100526984: aa1f03e2    	mov	x2, xzr
100526988: aa1f03e3    	mov	x3, xzr
10052698c: 1400000e    	b	0x1005269c4 <__text+0x5259c4>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).cleanupExpiredLocked
100526990: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100526994: 910543ff    	add	sp, sp, #0x150
100526998: d65f03c0    	ret
10052699c: f90043e3    	str	x3, [sp, #0x80]
1005269a0: f9003fe5    	str	x5, [sp, #0x78]
1005269a4: f9008fe1    	str	x1, [sp, #0x118]
1005269a8: 39017fe0    	strb	w0, [sp, #0x5f]
1005269ac: 9102c3e0    	add	x0, sp, #0xb0
1005269b0: 97ebeda0    	bl	0x100022030 <__text+0x21030>    ; -> runtime.mapIterNext
1005269b4: 39417fe0    	ldrb	w0, [sp, #0x5f]
1005269b8: f9408fe1    	ldr	x1, [sp, #0x118]
1005269bc: f9403fe2    	ldr	x2, [sp, #0x78]
1005269c0: f94043e3    	ldr	x3, [sp, #0x80]
1005269c4: f9405be6    	ldr	x6, [sp, #0xb0]
1005269c8: b4000846    	cbz	x6, 0x100526ad0 <__text+0x525ad0>
1005269cc: 39017fe0    	strb	w0, [sp, #0x5f]
1005269d0: f94000c6    	ldr	x6, [x6]
1005269d4: f90053e6    	str	x6, [sp, #0xa0]
1005269d8: 394080c7    	ldrb	w7, [x6, #0x20]
1005269dc: 36000067    	tbz	w7, #0x0, 0x1005269e8 <__text+0x5259e8>
1005269e0: aa1f03e7    	mov	x7, xzr
1005269e4: 14000016    	b	0x100526a3c <__text+0x525a3c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).cleanupExpiredLocked
1005269e8: 394084c7    	ldrb	w7, [x6, #0x21]
1005269ec: 36000067    	tbz	w7, #0x0, 0x1005269f8 <__text+0x5259f8>
1005269f0: aa1f03e7    	mov	x7, xzr
1005269f4: 14000012    	b	0x100526a3c <__text+0x525a3c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).cleanupExpiredLocked
1005269f8: f9003be3    	str	x3, [sp, #0x70]
1005269fc: f90037e2    	str	x2, [sp, #0x68]
100526a00: f90057e1    	str	x1, [sp, #0xa8]
100526a04: a94290c3    	ldp	x3, x4, [x6, #0x28]
100526a08: f9401cc5    	ldr	x5, [x6, #0x38]
100526a0c: f9404be0    	ldr	x0, [sp, #0x90]
100526a10: f94047e1    	ldr	x1, [sp, #0x88]
100526a14: f94093e2    	ldr	x2, [sp, #0x120]
100526a18: 97eeb2fa    	bl	0x1000d3600 <__text+0xd2600>    ; -> time.Time.Sub
100526a1c: f94033e6    	ldr	x6, [sp, #0x60]
100526a20: eb06001f    	cmp	x0, x6
100526a24: 9a9fd7e7    	cset	x7, gt
100526a28: 39417fe0    	ldrb	w0, [sp, #0x5f]
100526a2c: f94057e1    	ldr	x1, [sp, #0xa8]
100526a30: f94037e2    	ldr	x2, [sp, #0x68]
100526a34: f9403be3    	ldr	x3, [sp, #0x70]
100526a38: f94053e6    	ldr	x6, [sp, #0xa0]
100526a3c: 36000467    	tbz	w7, #0x0, 0x100526ac8 <__text+0x525ac8>
100526a40: 91000445    	add	x5, x2, #0x1
100526a44: eb05007f    	cmp	x3, x5
100526a48: 540002e2    	b.hs	0x100526aa4 <__text+0x525aa4>
100526a4c: f10010bf    	cmp	x5, #0x4
100526a50: 5400012c    	b.gt	0x100526a74 <__text+0x525a74>
100526a54: 37000100    	tbnz	w0, #0x0, 0x100526a74 <__text+0x525a74>
100526a58: b50000e2    	cbnz	x2, 0x100526a74 <__text+0x525a74>
100526a5c: 9104a3e1    	add	x1, sp, #0x128
100526a60: a9007c3f    	stp	xzr, xzr, [x1]
100526a64: a9017c3f    	stp	xzr, xzr, [x1, #0x10]
100526a68: b27e03e3    	orr	x3, xzr, #0x4
100526a6c: b24003e0    	orr	x0, xzr, #0x1
100526a70: 1400000d    	b	0x100526aa4 <__text+0x525aa4>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).cleanupExpiredLocked
100526a74: aa0103e0    	mov	x0, x1
100526a78: aa0503e1    	mov	x1, x5
100526a7c: aa0303e2    	mov	x2, x3
100526a80: b24003e3    	orr	x3, xzr, #0x1
100526a84: b0003164    	adrp	x4, 0x100b53000 <_xpc_date_create_from_current+0x100b53000>
100526a88: 9102e084    	add	x4, x4, #0xb8
100526a8c: 97ed726d    	bl	0x100083440 <__text+0x82440>    ; -> runtime.growslice
100526a90: f94053e6    	ldr	x6, [sp, #0xa0]
100526a94: aa0103e5    	mov	x5, x1
100526a98: aa0003e1    	mov	x1, x0
100526a9c: aa0203e3    	mov	x3, x2
100526aa0: 39417fe0    	ldrb	w0, [sp, #0x5f]
100526aa4: d10004a2    	sub	x2, x5, #0x1
100526aa8: b000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100526aac: b94c2364    	ldr	w4, [x27, #0xc20]
100526ab0: 34000084    	cbz	w4, 0x100526ac0 <__text+0x525ac0>
100526ab4: f8627824    	ldr	x4, [x1, x2, lsl #3]
100526ab8: 97ed84ae    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
100526abc: a9001326    	stp	x6, x4, [x25]
100526ac0: f8227826    	str	x6, [x1, x2, lsl #3]
100526ac4: 17ffffb6    	b	0x10052699c <__text+0x52599c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).cleanupExpiredLocked
100526ac8: aa0203e5    	mov	x5, x2
100526acc: 17ffffb4    	b	0x10052699c <__text+0x52599c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).cleanupExpiredLocked
100526ad0: 910543e3    	add	x3, sp, #0x150
100526ad4: 910003e4    	mov	x4, sp
100526ad8: cb040063    	sub	x3, x3, x4
100526adc: aa0103e5    	mov	x5, x1
100526ae0: cb0400a4    	sub	x4, x5, x4
100526ae4: eb03009f    	cmp	x4, x3
100526ae8: 540000c2    	b.hs	0x100526b00 <__text+0x525b00>
100526aec: b0003160    	adrp	x0, 0x100b53000 <_xpc_date_create_from_current+0x100b53000>
100526af0: 9102e000    	add	x0, x0, #0xb8
100526af4: 97ecef87    	bl	0x100062910 <__text+0x61910>    ; -> runtime.moveSliceNoCap
100526af8: aa0103e2    	mov	x2, x1
100526afc: aa0003e1    	mov	x1, x0
100526b00: f90057e1    	str	x1, [sp, #0xa8]
100526b04: f90037e2    	str	x2, [sp, #0x68]
100526b08: aa1f03e0    	mov	x0, xzr
100526b0c: 14000007    	b	0x100526b28 <__text+0x525b28>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).cleanupExpiredLocked
100526b10: f9000401    	str	x1, [x0, #0x8]
100526b14: 97ecba13    	bl	0x100055360 <__text+0x54360>    ; -> runtime.newproc
100526b18: f94043e1    	ldr	x1, [sp, #0x80]
100526b1c: 91000420    	add	x0, x1, #0x1
100526b20: f94057e1    	ldr	x1, [sp, #0xa8]
100526b24: f94037e2    	ldr	x2, [sp, #0x68]
100526b28: eb02001f    	cmp	x0, x2
100526b2c: 5400034a    	b.ge	0x100526b94 <__text+0x525b94>
100526b30: f90043e0    	str	x0, [sp, #0x80]
100526b34: f8607821    	ldr	x1, [x1, x0, lsl #3]
100526b38: f9004fe1    	str	x1, [sp, #0x98]
100526b3c: f940afe0    	ldr	x0, [sp, #0x158]
100526b40: 94000020    	bl	0x100526bc0 <__text+0x525bc0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).removeLocked
100526b44: f9404fe2    	ldr	x2, [sp, #0x98]
100526b48: f9400042    	ldr	x2, [x2]
100526b4c: f9008be2    	str	x2, [sp, #0x110]
100526b50: b27c03e0    	orr	x0, xzr, #0x10
100526b54: f00036a1    	adrp	x1, 0x100bfd000 <_xpc_date_create_from_current+0x100bfd000>
100526b58: 91226021    	add	x1, x1, #0x898
100526b5c: b24003e2    	orr	x2, xzr, #0x1
100526b60: 97ebe018    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
100526b64: b0000002    	adrp	x2, 0x100527000 <__text+0x526000>
100526b68: 912bc042    	add	x2, x2, #0xaf0
100526b6c: f9000002    	str	x2, [x0]
100526b70: b000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100526b74: b94c2362    	ldr	w2, [x27, #0xc20]
100526b78: 35000062    	cbnz	w2, 0x100526b84 <__text+0x525b84>
100526b7c: f9408be1    	ldr	x1, [sp, #0x110]
100526b80: 17ffffe4    	b	0x100526b10 <__text+0x525b10>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).cleanupExpiredLocked
100526b84: 97ed8477    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
100526b88: f9408be1    	ldr	x1, [sp, #0x110]
100526b8c: f9000321    	str	x1, [x25]
100526b90: 17ffffe0    	b	0x100526b10 <__text+0x525b10>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).cleanupExpiredLocked
100526b94: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100526b98: 910543ff    	add	sp, sp, #0x150
100526b9c: d65f03c0    	ret
100526ba0: a90087e0    	stp	x0, x1, [sp, #0x8]
100526ba4: a9018fe2    	stp	x2, x3, [sp, #0x18]
100526ba8: aa1e03e3    	mov	x3, x30
100526bac: 97ed7ce1    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
100526bb0: a94087e0    	ldp	x0, x1, [sp, #0x8]
100526bb4: a9418fe2    	ldp	x2, x3, [sp, #0x18]
100526bb8: 17ffff52    	b	0x100526900 <__text+0x525900>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).cleanupExpiredLocked
100526bbc: 00000000    	udf	#0x0
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).removeLocked
RANGE: 0x100526bc0-0x100526e40
===============================================================

0000000100001000 <__text>:
100526bc0: f9400b90    	ldr	x16, [x28, #0x10]
100526bc4: d101c3f1    	sub	x17, sp, #0x70
100526bc8: eb10023f    	cmp	x17, x16
100526bcc: 540012c9    	b.ls	0x100526e24 <__text+0x525e24>
100526bd0: f8110ffe    	str	x30, [sp, #-0xf0]!
100526bd4: f81f83fd    	stur	x29, [sp, #-0x8]
100526bd8: d10023fd    	sub	x29, sp, #0x8
100526bdc: b4000301    	cbz	x1, 0x100526c3c <__text+0x525c3c>
100526be0: 39408423    	ldrb	w3, [x1, #0x21]
100526be4: 370002c3    	tbnz	w3, #0x0, 0x100526c3c <__text+0x525c3c>
100526be8: f9007fe0    	str	x0, [sp, #0xf8]
100526bec: f90083e1    	str	x1, [sp, #0x100]
100526bf0: b24003e3    	orr	x3, xzr, #0x1
100526bf4: 39008423    	strb	w3, [x1, #0x21]
100526bf8: aa0103e2    	mov	x2, x1
100526bfc: f9406401    	ldr	x1, [x0, #0xc8]
100526c00: b00032c0    	adrp	x0, 0x100b7f000 <_xpc_date_create_from_current+0x100b7f000>
100526c04: 91392000    	add	x0, x0, #0xe48
100526c08: 97eb94f2    	bl	0x10000bfd0 <__text+0xafd0>    ; -> runtime.mapdelete_fast64
100526c0c: f9407fe3    	ldr	x3, [sp, #0xf8]
100526c10: f9405c61    	ldr	x1, [x3, #0xb8]
100526c14: f94083e3    	ldr	x3, [sp, #0x100]
100526c18: a9408c62    	ldp	x2, x3, [x3, #0x8]
100526c1c: d00032e0    	adrp	x0, 0x100b84000 <_xpc_date_create_from_current+0x100b84000>
100526c20: 91318000    	add	x0, x0, #0xc60
100526c24: 97eb9507    	bl	0x10000c040 <__text+0xb040>    ; -> runtime.mapaccess1_faststr
100526c28: a9401003    	ldp	x3, x4, [x0]
100526c2c: f9400802    	ldr	x2, [x0, #0x10]
100526c30: d1000485    	sub	x5, x4, #0x1
100526c34: f94083e6    	ldr	x6, [sp, #0x100]
100526c38: 14000005    	b	0x100526c4c <__text+0x525c4c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).removeLocked
100526c3c: f85f83fd    	ldur	x29, [sp, #-0x8]
100526c40: f84f07fe    	ldr	x30, [sp], #0xf0
100526c44: d65f03c0    	ret
100526c48: d10004a5    	sub	x5, x5, #0x1
100526c4c: b7f805c5    	tbnz	x5, #0x3f, 0x100526d04 <__text+0x525d04>
100526c50: eb05009f    	cmp	x4, x5
100526c54: 54000e49    	b.ls	0x100526e1c <__text+0x525e1c>
100526c58: f8657867    	ldr	x7, [x3, x5, lsl #3]
100526c5c: eb0700df    	cmp	x6, x7
100526c60: 54ffff41    	b.ne	0x100526c48 <__text+0x525c48>
100526c64: f9001fe5    	str	x5, [sp, #0x38]
100526c68: d1000481    	sub	x1, x4, #0x1
100526c6c: cb050047    	sub	x7, x2, x5
100526c70: cb050088    	sub	x8, x4, x5
100526c74: d10004e7    	sub	x7, x7, #0x1
100526c78: cb0703e7    	neg	x7, x7
100526c7c: 910004a9    	add	x9, x5, #0x1
100526c80: 8a87fd27    	and	x7, x9, x7, asr #63
100526c84: 8b070c67    	add	x7, x3, x7, lsl #3
100526c88: d1000504    	sub	x4, x8, #0x1
100526c8c: eb01005f    	cmp	x2, x1
100526c90: 54000182    	b.hs	0x100526cc0 <__text+0x525cc0>
100526c94: f90033e4    	str	x4, [sp, #0x60]
100526c98: f90043e7    	str	x7, [sp, #0x80]
100526c9c: aa0303e0    	mov	x0, x3
100526ca0: aa0403e3    	mov	x3, x4
100526ca4: b0003164    	adrp	x4, 0x100b53000 <_xpc_date_create_from_current+0x100b53000>
100526ca8: 9102e084    	add	x4, x4, #0xb8
100526cac: 97ed71e5    	bl	0x100083440 <__text+0x82440>    ; -> runtime.growslice
100526cb0: f94033e4    	ldr	x4, [sp, #0x60]
100526cb4: f9401fe5    	ldr	x5, [sp, #0x38]
100526cb8: f94043e7    	ldr	x7, [sp, #0x80]
100526cbc: aa0003e3    	mov	x3, x0
100526cc0: f90027e2    	str	x2, [sp, #0x48]
100526cc4: f90023e1    	str	x1, [sp, #0x40]
100526cc8: f9003be3    	str	x3, [sp, #0x70]
100526ccc: cb0200a6    	sub	x6, x5, x2
100526cd0: cb050022    	sub	x2, x1, x5
100526cd4: 8a86fca5    	and	x5, x5, x6, asr #63
100526cd8: 8b050c61    	add	x1, x3, x5, lsl #3
100526cdc: b0003160    	adrp	x0, 0x100b53000 <_xpc_date_create_from_current+0x100b53000>
100526ce0: 9102e000    	add	x0, x0, #0xb8
100526ce4: aa0703e3    	mov	x3, x7
100526ce8: 97ed61da    	bl	0x10007f450 <__text+0x7e450>    ; -> runtime.typedslicecopy
100526cec: f9401fe5    	ldr	x5, [sp, #0x38]
100526cf0: f94083e6    	ldr	x6, [sp, #0x100]
100526cf4: f94027e2    	ldr	x2, [sp, #0x48]
100526cf8: f94023e4    	ldr	x4, [sp, #0x40]
100526cfc: f9403be3    	ldr	x3, [sp, #0x70]
100526d00: 17ffffd2    	b	0x100526c48 <__text+0x525c48>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).removeLocked
100526d04: b5000104    	cbnz	x4, 0x100526d24 <__text+0x525d24>
100526d08: f9407fe4    	ldr	x4, [sp, #0xf8]
100526d0c: f9405c81    	ldr	x1, [x4, #0xb8]
100526d10: a9408cc2    	ldp	x2, x3, [x6, #0x8]
100526d14: d00032e0    	adrp	x0, 0x100b84000 <_xpc_date_create_from_current+0x100b84000>
100526d18: 91318000    	add	x0, x0, #0xc60
100526d1c: 97eb96bd    	bl	0x10000c810 <__text+0xb810>    ; -> runtime.mapdelete_faststr
100526d20: 14000017    	b	0x100526d7c <__text+0x525d7c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).removeLocked
100526d24: f9002fe2    	str	x2, [sp, #0x58]
100526d28: f9002be4    	str	x4, [sp, #0x50]
100526d2c: f9003fe3    	str	x3, [sp, #0x78]
100526d30: f9407fe4    	ldr	x4, [sp, #0xf8]
100526d34: f9405c81    	ldr	x1, [x4, #0xb8]
100526d38: a9408cc2    	ldp	x2, x3, [x6, #0x8]
100526d3c: d00032e0    	adrp	x0, 0x100b84000 <_xpc_date_create_from_current+0x100b84000>
100526d40: 91318000    	add	x0, x0, #0xc60
100526d44: 97eb957b    	bl	0x10000c330 <__text+0xb330>    ; -> runtime.mapassign_faststr
100526d48: f9402be4    	ldr	x4, [sp, #0x50]
100526d4c: f9402fe5    	ldr	x5, [sp, #0x58]
100526d50: a9009404    	stp	x4, x5, [x0, #0x8]
100526d54: b000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100526d58: b94c2364    	ldr	w4, [x27, #0xc20]
100526d5c: 35000064    	cbnz	w4, 0x100526d68 <__text+0x525d68>
100526d60: f9403fe4    	ldr	x4, [sp, #0x78]
100526d64: 14000005    	b	0x100526d78 <__text+0x525d78>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).removeLocked
100526d68: f9400003    	ldr	x3, [x0]
100526d6c: 97ed8401    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
100526d70: f9403fe4    	ldr	x4, [sp, #0x78]
100526d74: a9000f24    	stp	x4, x3, [x25]
100526d78: f9000004    	str	x4, [x0]
100526d7c: f94083e3    	ldr	x3, [sp, #0x100]
100526d80: f9402061    	ldr	x1, [x3, #0x40]
100526d84: 910223e2    	add	x2, sp, #0x88
100526d88: a9007c5f    	stp	xzr, xzr, [x2]
100526d8c: a9017c5f    	stp	xzr, xzr, [x2, #0x10]
100526d90: a9027c5f    	stp	xzr, xzr, [x2, #0x20]
100526d94: a9037c5f    	stp	xzr, xzr, [x2, #0x30]
100526d98: a9047c5f    	stp	xzr, xzr, [x2, #0x40]
100526d9c: a9057c5f    	stp	xzr, xzr, [x2, #0x50]
100526da0: 90003300    	adrp	x0, 0x100b86000 <_xpc_date_create_from_current+0x100b86000>
100526da4: 91024000    	add	x0, x0, #0x90
100526da8: 97ebec86    	bl	0x100021fc0 <__text+0x20fc0>    ; -> runtime.mapIterStart
100526dac: 14000003    	b	0x100526db8 <__text+0x525db8>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).removeLocked
100526db0: 910223e0    	add	x0, sp, #0x88
100526db4: 97ebec9f    	bl	0x100022030 <__text+0x21030>    ; -> runtime.mapIterNext
100526db8: f94047e4    	ldr	x4, [sp, #0x88]
100526dbc: b40002a4    	cbz	x4, 0x100526e10 <__text+0x525e10>
100526dc0: a9400c82    	ldp	x2, x3, [x4]
100526dc4: f9001be3    	str	x3, [sp, #0x30]
100526dc8: f90037e2    	str	x2, [sp, #0x68]
100526dcc: f9407fe4    	ldr	x4, [sp, #0xf8]
100526dd0: f9406081    	ldr	x1, [x4, #0xc0]
100526dd4: d00032e0    	adrp	x0, 0x100b84000 <_xpc_date_create_from_current+0x100b84000>
100526dd8: 9122a000    	add	x0, x0, #0x8a8
100526ddc: 97eb9499    	bl	0x10000c040 <__text+0xb040>    ; -> runtime.mapaccess1_faststr
100526de0: f9400004    	ldr	x4, [x0]
100526de4: f94083e5    	ldr	x5, [sp, #0x100]
100526de8: eb0400bf    	cmp	x5, x4
100526dec: 54fffe21    	b.ne	0x100526db0 <__text+0x525db0>
100526df0: f9407fe4    	ldr	x4, [sp, #0xf8]
100526df4: f9406081    	ldr	x1, [x4, #0xc0]
100526df8: d00032e0    	adrp	x0, 0x100b84000 <_xpc_date_create_from_current+0x100b84000>
100526dfc: 9122a000    	add	x0, x0, #0x8a8
100526e00: f94037e2    	ldr	x2, [sp, #0x68]
100526e04: f9401be3    	ldr	x3, [sp, #0x30]
100526e08: 97eb9682    	bl	0x10000c810 <__text+0xb810>    ; -> runtime.mapdelete_faststr
100526e0c: 17ffffe9    	b	0x100526db0 <__text+0x525db0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).removeLocked
100526e10: f85f83fd    	ldur	x29, [sp, #-0x8]
100526e14: f84f07fe    	ldr	x30, [sp], #0xf0
100526e18: d65f03c0    	ret
100526e1c: 97ed8489    	bl	0x100088040 <__text+0x87040>    ; -> runtime.panicBounds
100526e20: d503201f    	nop
100526e24: a90087e0    	stp	x0, x1, [sp, #0x8]
100526e28: aa1e03e3    	mov	x3, x30
100526e2c: 97ed7c41    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
100526e30: a94087e0    	ldp	x0, x1, [sp, #0x8]
100526e34: 17ffff63    	b	0x100526bc0 <__text+0x525bc0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).removeLocked
		...
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).release
RANGE: 0x100526e40-0x1005271a0
===============================================================

0000000100001000 <__text>:
100526e40: f9400b90    	ldr	x16, [x28, #0x10]
100526e44: eb3063ff    	cmp	sp, x16
100526e48: 54001969    	b.ls	0x100527174 <__text+0x526174>
100526e4c: f8190ffe    	str	x30, [sp, #-0x70]!
100526e50: f81f83fd    	stur	x29, [sp, #-0x8]
100526e54: d10023fd    	sub	x29, sp, #0x8
100526e58: f90047e2    	str	x2, [sp, #0x88]
100526e5c: b4001860    	cbz	x0, 0x100527168 <__text+0x526168>
100526e60: b4001841    	cbz	x1, 0x100527168 <__text+0x526168>
100526e64: d503201f    	nop
100526e68: d503201f    	nop
100526e6c: b000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100526e70: 39524365    	ldrb	w5, [x27, #0x490]
100526e74: 360000e5    	tbz	w5, #0x0, 0x100526e90 <__text+0x525e90>
100526e78: b24003e5    	orr	x5, xzr, #0x1
100526e7c: 2a1f03fb    	mov	w27, wzr
100526e80: 88fbfc05    	casal	w27, w5, [x0]
100526e84: 6b1f037f    	cmp	w27, wzr
100526e88: 9a9f17e6    	cset	x6, eq
100526e8c: 14000008    	b	0x100526eac <__text+0x525eac>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).release
100526e90: b24003e5    	orr	x5, xzr, #0x1
100526e94: 885ffc1b    	ldaxr	w27, [x0]
100526e98: 6b1f037f    	cmp	w27, wzr
100526e9c: 54000061    	b.ne	0x100526ea8 <__text+0x525ea8>
100526ea0: 881bfc05    	stlxr	w27, w5, [x0]
100526ea4: b5ffff9b    	cbnz	x27, 0x100526e94 <__text+0x525e94>
100526ea8: 9a9f17e6    	cset	x6, eq
100526eac: f9003fe0    	str	x0, [sp, #0x78]
100526eb0: f90043e1    	str	x1, [sp, #0x80]
100526eb4: f9004be3    	str	x3, [sp, #0x90]
100526eb8: f90047e2    	str	x2, [sp, #0x88]
100526ebc: 37000106    	tbnz	w6, #0x0, 0x100526edc <__text+0x525edc>
100526ec0: 390263e4    	strb	w4, [sp, #0x98]
100526ec4: 97ed9143    	bl	0x10008b3d0 <__text+0x8a3d0>    ; -> internal/sync.(*Mutex).lockSlow
100526ec8: f9403fe0    	ldr	x0, [sp, #0x78]
100526ecc: f94043e1    	ldr	x1, [sp, #0x80]
100526ed0: f94047e2    	ldr	x2, [sp, #0x88]
100526ed4: f9404be3    	ldr	x3, [sp, #0x90]
100526ed8: 394263e4    	ldrb	w4, [sp, #0x98]
100526edc: 39408425    	ldrb	w5, [x1, #0x21]
100526ee0: 36000285    	tbz	w5, #0x0, 0x100526f30 <__text+0x525f30>
100526ee4: d503201f    	nop
100526ee8: d503201f    	nop
100526eec: b000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100526ef0: 39524362    	ldrb	w2, [x27, #0x490]
100526ef4: 360000a2    	tbz	w2, #0x0, 0x100526f08 <__text+0x525f08>
100526ef8: 92800002    	mov	x2, #-0x1               ; =-1
100526efc: b8e20001    	ldaddal	w2, w1, [x0]
100526f00: 8b020021    	add	x1, x1, x2
100526f04: 14000006    	b	0x100526f1c <__text+0x525f1c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).release
100526f08: 92800002    	mov	x2, #-0x1               ; =-1
100526f0c: 885ffc01    	ldaxr	w1, [x0]
100526f10: 8b020021    	add	x1, x1, x2
100526f14: 881bfc01    	stlxr	w27, w1, [x0]
100526f18: b5ffffbb    	cbnz	x27, 0x100526f0c <__text+0x525f0c>
100526f1c: 34000041    	cbz	w1, 0x100526f24 <__text+0x525f24>
100526f20: 97ed9208    	bl	0x10008b740 <__text+0x8a740>    ; -> internal/sync.(*Mutex).unlockSlow
100526f24: f85f83fd    	ldur	x29, [sp, #-0x8]
100526f28: f84707fe    	ldr	x30, [sp], #0x70
100526f2c: d65f03c0    	ret
100526f30: 37000064    	tbnz	w4, #0x0, 0x100526f3c <__text+0x525f3c>
100526f34: f9401804    	ldr	x4, [x0, #0x30]
100526f38: b5000344    	cbnz	x4, 0x100526fa0 <__text+0x525fa0>
100526f3c: 97ffff21    	bl	0x100526bc0 <__text+0x525bc0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).removeLocked
100526f40: d503201f    	nop
100526f44: d503201f    	nop
100526f48: b000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100526f4c: 39524362    	ldrb	w2, [x27, #0x490]
100526f50: 360000c2    	tbz	w2, #0x0, 0x100526f68 <__text+0x525f68>
100526f54: 92800002    	mov	x2, #-0x1               ; =-1
100526f58: f9403fe0    	ldr	x0, [sp, #0x78]
100526f5c: b8e20001    	ldaddal	w2, w1, [x0]
100526f60: 8b020021    	add	x1, x1, x2
100526f64: 14000007    	b	0x100526f80 <__text+0x525f80>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).release
100526f68: 92800002    	mov	x2, #-0x1               ; =-1
100526f6c: f9403fe0    	ldr	x0, [sp, #0x78]
100526f70: 885ffc01    	ldaxr	w1, [x0]
100526f74: 8b020021    	add	x1, x1, x2
100526f78: 881bfc01    	stlxr	w27, w1, [x0]
100526f7c: b5ffffbb    	cbnz	x27, 0x100526f70 <__text+0x525f70>
100526f80: 34000041    	cbz	w1, 0x100526f88 <__text+0x525f88>
100526f84: 97ed91ef    	bl	0x10008b740 <__text+0x8a740>    ; -> internal/sync.(*Mutex).unlockSlow
100526f88: f94043e1    	ldr	x1, [sp, #0x80]
100526f8c: f9400020    	ldr	x0, [x1]
100526f90: 940002a0    	bl	0x100527a10 <__text+0x526a10>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.closeConn
100526f94: f85f83fd    	ldur	x29, [sp, #-0x8]
100526f98: f84707fe    	ldr	x30, [sp], #0x70
100526f9c: d65f03c0    	ret
100526fa0: 3900803f    	strb	wzr, [x1, #0x20]
100526fa4: 97eecd8b    	bl	0x1000da5d0 <__text+0xd95d0>    ; -> time.Now
100526fa8: f94043e3    	ldr	x3, [sp, #0x80]
100526fac: a9028460    	stp	x0, x1, [x3, #0x28]
100526fb0: b000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100526fb4: b94c2360    	ldr	w0, [x27, #0xc20]
100526fb8: 34000080    	cbz	w0, 0x100526fc8 <__text+0x525fc8>
100526fbc: f9401c64    	ldr	x4, [x3, #0x38]
100526fc0: 97ed836c    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
100526fc4: a9001322    	stp	x2, x4, [x25]
100526fc8: f9001c62    	str	x2, [x3, #0x38]
100526fcc: f9403fe4    	ldr	x4, [sp, #0x78]
100526fd0: f9405c81    	ldr	x1, [x4, #0xb8]
100526fd4: a9408c62    	ldp	x2, x3, [x3, #0x8]
100526fd8: d00032e0    	adrp	x0, 0x100b84000 <_xpc_date_create_from_current+0x100b84000>
100526fdc: 91318000    	add	x0, x0, #0xc60
100526fe0: 97eb94d4    	bl	0x10000c330 <__text+0xb330>    ; -> runtime.mapassign_faststr
100526fe4: a9401404    	ldp	x4, x5, [x0]
100526fe8: f9400802    	ldr	x2, [x0, #0x10]
100526fec: 910004a1    	add	x1, x5, #0x1
100526ff0: eb01005f    	cmp	x2, x1
100526ff4: 54000242    	b.hs	0x10052703c <__text+0x52603c>
100526ff8: f90033e0    	str	x0, [sp, #0x60]
100526ffc: aa0403e0    	mov	x0, x4
100527000: b24003e3    	orr	x3, xzr, #0x1
100527004: 90003164    	adrp	x4, 0x100b53000 <_xpc_date_create_from_current+0x100b53000>
100527008: 9102e084    	add	x4, x4, #0xb8
10052700c: 97ed710d    	bl	0x100083440 <__text+0x82440>    ; -> runtime.growslice
100527010: f94033e5    	ldr	x5, [sp, #0x60]
100527014: f90008a2    	str	x2, [x5, #0x10]
100527018: 9000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052701c: b94c2366    	ldr	w6, [x27, #0xc20]
100527020: 34000086    	cbz	w6, 0x100527030 <__text+0x526030>
100527024: f94000a2    	ldr	x2, [x5]
100527028: 97ed8352    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
10052702c: a9000b20    	stp	x0, x2, [x25]
100527030: f90000a0    	str	x0, [x5]
100527034: aa0003e4    	mov	x4, x0
100527038: aa0503e0    	mov	x0, x5
10052703c: f9000401    	str	x1, [x0, #0x8]
100527040: d1000422    	sub	x2, x1, #0x1
100527044: 9000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100527048: b94c2363    	ldr	w3, [x27, #0xc20]
10052704c: 35000063    	cbnz	w3, 0x100527058 <__text+0x526058>
100527050: f94043e5    	ldr	x5, [sp, #0x80]
100527054: 14000005    	b	0x100527068 <__text+0x526068>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).release
100527058: f8627883    	ldr	x3, [x4, x2, lsl #3]
10052705c: 97ed8345    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
100527060: f94043e5    	ldr	x5, [sp, #0x80]
100527064: a9000f25    	stp	x5, x3, [x25]
100527068: f8227885    	str	x5, [x4, x2, lsl #3]
10052706c: f94047e0    	ldr	x0, [sp, #0x88]
100527070: f9404be1    	ldr	x1, [sp, #0x90]
100527074: 97ef7ecb    	bl	0x100106ba0 <__text+0x105ba0>    ; -> strings.TrimSpace
100527078: b4000461    	cbz	x1, 0x100527104 <__text+0x526104>
10052707c: f94043e3    	ldr	x3, [sp, #0x80]
100527080: f9400c63    	ldr	x3, [x3, #0x18]
100527084: aa0103e2    	mov	x2, x1
100527088: aa0003e1    	mov	x1, x0
10052708c: aa0303e0    	mov	x0, x3
100527090: 9400023c    	bl	0x100527980 <__text+0x526980>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.stickyKey
100527094: f9002fe0    	str	x0, [sp, #0x58]
100527098: f9002be1    	str	x1, [sp, #0x50]
10052709c: f9403fe3    	ldr	x3, [sp, #0x78]
1005270a0: f9406063    	ldr	x3, [x3, #0xc0]
1005270a4: aa0003e2    	mov	x2, x0
1005270a8: b00032e0    	adrp	x0, 0x100b84000 <_xpc_date_create_from_current+0x100b84000>
1005270ac: 9122a000    	add	x0, x0, #0x8a8
1005270b0: aa0103e4    	mov	x4, x1
1005270b4: aa0303e1    	mov	x1, x3
1005270b8: aa0403e3    	mov	x3, x4
1005270bc: 97eb949d    	bl	0x10000c330 <__text+0xb330>    ; -> runtime.mapassign_faststr
1005270c0: 9000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
1005270c4: b94c2363    	ldr	w3, [x27, #0xc20]
1005270c8: 35000063    	cbnz	w3, 0x1005270d4 <__text+0x5260d4>
1005270cc: f94043e5    	ldr	x5, [sp, #0x80]
1005270d0: 14000005    	b	0x1005270e4 <__text+0x5260e4>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).release
1005270d4: f9400004    	ldr	x4, [x0]
1005270d8: 97ed8326    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
1005270dc: f94043e5    	ldr	x5, [sp, #0x80]
1005270e0: a9001325    	stp	x5, x4, [x25]
1005270e4: f9000005    	str	x5, [x0]
1005270e8: f94020a1    	ldr	x1, [x5, #0x40]
1005270ec: f00032e0    	adrp	x0, 0x100b86000 <_xpc_date_create_from_current+0x100b86000>
1005270f0: 91024000    	add	x0, x0, #0x90
1005270f4: f9402fe2    	ldr	x2, [sp, #0x58]
1005270f8: f9402be3    	ldr	x3, [sp, #0x50]
1005270fc: 97eb948d    	bl	0x10000c330 <__text+0xb330>    ; -> runtime.mapassign_faststr
100527100: 3980001b    	ldrsb	x27, [x0]
100527104: f94043e3    	ldr	x3, [sp, #0x80]
100527108: a9408861    	ldp	x1, x2, [x3, #0x8]
10052710c: f9403fe0    	ldr	x0, [sp, #0x78]
100527110: 94000024    	bl	0x1005271a0 <__text+0x5261a0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).pruneKeyLocked
100527114: d503201f    	nop
100527118: d503201f    	nop
10052711c: 9000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100527120: 39524363    	ldrb	w3, [x27, #0x490]
100527124: 360000c3    	tbz	w3, #0x0, 0x10052713c <__text+0x52613c>
100527128: 92800002    	mov	x2, #-0x1               ; =-1
10052712c: f9403fe0    	ldr	x0, [sp, #0x78]
100527130: b8e20001    	ldaddal	w2, w1, [x0]
100527134: 8b020021    	add	x1, x1, x2
100527138: 14000007    	b	0x100527154 <__text+0x526154>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).release
10052713c: 92800002    	mov	x2, #-0x1               ; =-1
100527140: f9403fe0    	ldr	x0, [sp, #0x78]
100527144: 885ffc01    	ldaxr	w1, [x0]
100527148: 8b020021    	add	x1, x1, x2
10052714c: 881bfc01    	stlxr	w27, w1, [x0]
100527150: b5ffffbb    	cbnz	x27, 0x100527144 <__text+0x526144>
100527154: 34000041    	cbz	w1, 0x10052715c <__text+0x52615c>
100527158: 97ed917a    	bl	0x10008b740 <__text+0x8a740>    ; -> internal/sync.(*Mutex).unlockSlow
10052715c: f85f83fd    	ldur	x29, [sp, #-0x8]
100527160: f84707fe    	ldr	x30, [sp], #0x70
100527164: d65f03c0    	ret
100527168: f85f83fd    	ldur	x29, [sp, #-0x8]
10052716c: f84707fe    	ldr	x30, [sp], #0x70
100527170: d65f03c0    	ret
100527174: a90087e0    	stp	x0, x1, [sp, #0x8]
100527178: a9018fe2    	stp	x2, x3, [sp, #0x18]
10052717c: 3900a3e4    	strb	w4, [sp, #0x28]
100527180: aa1e03e3    	mov	x3, x30
100527184: 97ed7b6b    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
100527188: a94087e0    	ldp	x0, x1, [sp, #0x8]
10052718c: a9418fe2    	ldp	x2, x3, [sp, #0x18]
100527190: 3940a3e4    	ldrb	w4, [sp, #0x28]
100527194: 17ffff2b    	b	0x100526e40 <__text+0x525e40>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).release
		...
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).pruneKeyLocked
RANGE: 0x1005271a0-0x100527380
===============================================================

0000000100001000 <__text>:
1005271a0: f9400b90    	ldr	x16, [x28, #0x10]
1005271a4: d10083f1    	sub	x17, sp, #0x20
1005271a8: eb10023f    	cmp	x17, x16
1005271ac: 54000da9    	b.ls	0x100527360 <__text+0x526360>
1005271b0: f8160ffe    	str	x30, [sp, #-0xa0]!
1005271b4: f81f83fd    	stur	x29, [sp, #-0x8]
1005271b8: d10023fd    	sub	x29, sp, #0x8
1005271bc: f9005be1    	str	x1, [sp, #0xb0]
1005271c0: f90057e0    	str	x0, [sp, #0xa8]
1005271c4: f9405c04    	ldr	x4, [x0, #0xb8]
1005271c8: b00032e0    	adrp	x0, 0x100b84000 <_xpc_date_create_from_current+0x100b84000>
1005271cc: 91318000    	add	x0, x0, #0xc60
1005271d0: aa0203e3    	mov	x3, x2
1005271d4: aa0103e2    	mov	x2, x1
1005271d8: aa0403e1    	mov	x1, x4
1005271dc: 97eb9399    	bl	0x10000c040 <__text+0xb040>    ; -> runtime.mapaccess1_faststr
1005271e0: a9400404    	ldp	x4, x1, [x0]
1005271e4: f94057e5    	ldr	x5, [sp, #0xa8]
1005271e8: f94018a6    	ldr	x6, [x5, #0x30]
1005271ec: eb0100df    	cmp	x6, x1
1005271f0: 5400066a    	b.ge	0x1005272bc <__text+0x5262bc>
1005271f4: f9001fe6    	str	x6, [sp, #0x38]
1005271f8: f90023e1    	str	x1, [sp, #0x40]
1005271fc: f90037e4    	str	x4, [sp, #0x68]
100527200: f9400802    	ldr	x2, [x0, #0x10]
100527204: f90027e2    	str	x2, [sp, #0x48]
100527208: aa0403e0    	mov	x0, x4
10052720c: 97ed5d7d    	bl	0x10007e800 <__text+0x7d800>    ; -> runtime.convTslice
100527210: 90000003    	adrp	x3, 0x100527000 <__text+0x526000>
100527214: 912dc063    	add	x3, x3, #0xb70
100527218: f9003be3    	str	x3, [sp, #0x70]
10052721c: f94023e3    	ldr	x3, [sp, #0x40]
100527220: f90043e3    	str	x3, [sp, #0x80]
100527224: f94027e3    	ldr	x3, [sp, #0x48]
100527228: f90047e3    	str	x3, [sp, #0x88]
10052722c: f94037e3    	ldr	x3, [sp, #0x68]
100527230: f9003fe3    	str	x3, [sp, #0x78]
100527234: aa0003e1    	mov	x1, x0
100527238: 9101c3e2    	add	x2, sp, #0x70
10052723c: f0003180    	adrp	x0, 0x100b5a000 <_xpc_date_create_from_current+0x100b5a000>
100527240: 912d4000    	add	x0, x0, #0xb50
100527244: 97f02057    	bl	0x10012f3a0 <__text+0x12e3a0>    ; -> sort.Slice
100527248: f94023e3    	ldr	x3, [sp, #0x40]
10052724c: f9401fe4    	ldr	x4, [sp, #0x38]
100527250: cb040063    	sub	x3, x3, x4
100527254: f94027e4    	ldr	x4, [sp, #0x48]
100527258: eb03009f    	cmp	x4, x3
10052725c: 540007e3    	b.lo	0x100527358 <__text+0x526358>
100527260: b5000083    	cbnz	x3, 0x100527270 <__text+0x526270>
100527264: aa1f03e1    	mov	x1, xzr
100527268: aa1f03e0    	mov	x0, xzr
10052726c: 14000009    	b	0x100527290 <__text+0x526290>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).pruneKeyLocked
100527270: f9002be3    	str	x3, [sp, #0x50]
100527274: aa1f03e0    	mov	x0, xzr
100527278: aa0303e1    	mov	x1, x3
10052727c: aa1f03e2    	mov	x2, xzr
100527280: 90003164    	adrp	x4, 0x100b53000 <_xpc_date_create_from_current+0x100b53000>
100527284: 9102e084    	add	x4, x4, #0xb8
100527288: 97ed706e    	bl	0x100083440 <__text+0x82440>    ; -> runtime.growslice
10052728c: f9402be3    	ldr	x3, [sp, #0x50]
100527290: f9002fe0    	str	x0, [sp, #0x58]
100527294: f9001be1    	str	x1, [sp, #0x30]
100527298: aa0103e2    	mov	x2, x1
10052729c: aa0303e4    	mov	x4, x3
1005272a0: aa0003e1    	mov	x1, x0
1005272a4: f94037e3    	ldr	x3, [sp, #0x68]
1005272a8: 90003160    	adrp	x0, 0x100b53000 <_xpc_date_create_from_current+0x100b53000>
1005272ac: 9102e000    	add	x0, x0, #0xb8
1005272b0: 97ed6068    	bl	0x10007f450 <__text+0x7e450>    ; -> runtime.typedslicecopy
1005272b4: aa1f03e0    	mov	x0, xzr
1005272b8: 14000008    	b	0x1005272d8 <__text+0x5262d8>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).pruneKeyLocked
1005272bc: f85f83fd    	ldur	x29, [sp, #-0x8]
1005272c0: f84a07fe    	ldr	x30, [sp], #0xa0
1005272c4: d65f03c0    	ret
1005272c8: f9000401    	str	x1, [x0, #0x8]
1005272cc: 97ecb825    	bl	0x100055360 <__text+0x54360>    ; -> runtime.newproc
1005272d0: f9402be1    	ldr	x1, [sp, #0x50]
1005272d4: 91000420    	add	x0, x1, #0x1
1005272d8: f9401be2    	ldr	x2, [sp, #0x30]
1005272dc: eb02001f    	cmp	x0, x2
1005272e0: 5400036a    	b.ge	0x10052734c <__text+0x52634c>
1005272e4: f9002be0    	str	x0, [sp, #0x50]
1005272e8: f9402fe2    	ldr	x2, [sp, #0x58]
1005272ec: f8607841    	ldr	x1, [x2, x0, lsl #3]
1005272f0: f90033e1    	str	x1, [sp, #0x60]
1005272f4: f94057e0    	ldr	x0, [sp, #0xa8]
1005272f8: 97fffe32    	bl	0x100526bc0 <__text+0x525bc0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).removeLocked
1005272fc: f94033e2    	ldr	x2, [sp, #0x60]
100527300: f9400042    	ldr	x2, [x2]
100527304: f9004be2    	str	x2, [sp, #0x90]
100527308: b27c03e0    	orr	x0, xzr, #0x10
10052730c: d00036a1    	adrp	x1, 0x100bfd000 <_xpc_date_create_from_current+0x100bfd000>
100527310: 91226021    	add	x1, x1, #0x898
100527314: b24003e2    	orr	x2, xzr, #0x1
100527318: 97ebde2a    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
10052731c: 90000002    	adrp	x2, 0x100527000 <__text+0x526000>
100527320: 912cc042    	add	x2, x2, #0xb30
100527324: f9000002    	str	x2, [x0]
100527328: 9000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052732c: b94c2362    	ldr	w2, [x27, #0xc20]
100527330: 35000062    	cbnz	w2, 0x10052733c <__text+0x52633c>
100527334: f9404be1    	ldr	x1, [sp, #0x90]
100527338: 17ffffe4    	b	0x1005272c8 <__text+0x5262c8>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).pruneKeyLocked
10052733c: 97ed8289    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
100527340: f9404be1    	ldr	x1, [sp, #0x90]
100527344: f9000321    	str	x1, [x25]
100527348: 17ffffe0    	b	0x1005272c8 <__text+0x5262c8>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).pruneKeyLocked
10052734c: f85f83fd    	ldur	x29, [sp, #-0x8]
100527350: f84a07fe    	ldr	x30, [sp], #0xa0
100527354: d65f03c0    	ret
100527358: 97ed833a    	bl	0x100088040 <__text+0x87040>    ; -> runtime.panicBounds
10052735c: d503201f    	nop
100527360: a90087e0    	stp	x0, x1, [sp, #0x8]
100527364: f9000fe2    	str	x2, [sp, #0x18]
100527368: aa1e03e3    	mov	x3, x30
10052736c: 97ed7af1    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
100527370: a94087e0    	ldp	x0, x1, [sp, #0x8]
100527374: f9400fe2    	ldr	x2, [sp, #0x18]
100527378: 17ffff8a    	b	0x1005271a0 <__text+0x5261a0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).pruneKeyLocked
10052737c: 00000000    	udf	#0x0
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Lease).Write
RANGE: 0x100527380-0x100527440
===============================================================

0000000100001000 <__text>:
100527380: f9400b90    	ldr	x16, [x28, #0x10]
100527384: eb3063ff    	cmp	sp, x16
100527388: 54000469    	b.ls	0x100527414 <__text+0x526414>
10052738c: f81b0ffe    	str	x30, [sp, #-0x50]!
100527390: f81f83fd    	stur	x29, [sp, #-0x8]
100527394: d10023fd    	sub	x29, sp, #0x8
100527398: f90033e1    	str	x1, [sp, #0x60]
10052739c: f90037e2    	str	x2, [sp, #0x68]
1005273a0: f9003be3    	str	x3, [sp, #0x70]
1005273a4: b40001a0    	cbz	x0, 0x1005273d8 <__text+0x5263d8>
1005273a8: f9400407    	ldr	x7, [x0, #0x8]
1005273ac: b4000167    	cbz	x7, 0x1005273d8 <__text+0x5263d8>
1005273b0: f94000e0    	ldr	x0, [x7]
1005273b4: b4000120    	cbz	x0, 0x1005273d8 <__text+0x5263d8>
1005273b8: aa0503e6    	mov	x6, x5
1005273bc: aa0403e5    	mov	x5, x4
1005273c0: aa0303e4    	mov	x4, x3
1005273c4: b24003e3    	orr	x3, xzr, #0x1
1005273c8: 97ffeca2    	bl	0x100522650 <__text+0x521650>    ; -> github.com/coder/websocket.(*Conn).Write
1005273cc: f85f83fd    	ldur	x29, [sp, #-0x8]
1005273d0: f84507fe    	ldr	x30, [sp], #0x50
1005273d4: d65f03c0    	ret
1005273d8: b27c03e0    	orr	x0, xzr, #0x10
1005273dc: f0003621    	adrp	x1, 0x100bee000 <_xpc_date_create_from_current+0x100bee000>
1005273e0: 91326021    	add	x1, x1, #0xc98
1005273e4: b24003e2    	orr	x2, xzr, #0x1
1005273e8: 97ebddf6    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
1005273ec: b0000363    	adrp	x3, 0x100594000 <_xpc_date_create_from_current+0x100594000>
1005273f0: 9119f463    	add	x3, x3, #0x67d
1005273f4: d28002c4    	mov	x4, #0x16               ; =22
1005273f8: a9001003    	stp	x3, x4, [x0]
1005273fc: aa0003e1    	mov	x1, x0
100527400: f0003a60    	adrp	x0, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
100527404: 91328000    	add	x0, x0, #0xca0
100527408: f85f83fd    	ldur	x29, [sp, #-0x8]
10052740c: f84507fe    	ldr	x30, [sp], #0x50
100527410: d65f03c0    	ret
100527414: a90087e0    	stp	x0, x1, [sp, #0x8]
100527418: a9018fe2    	stp	x2, x3, [sp, #0x18]
10052741c: a90297e4    	stp	x4, x5, [sp, #0x28]
100527420: aa1e03e3    	mov	x3, x30
100527424: 97ed7ac3    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
100527428: a94087e0    	ldp	x0, x1, [sp, #0x8]
10052742c: a9418fe2    	ldp	x2, x3, [sp, #0x18]
100527430: a94297e4    	ldp	x4, x5, [sp, #0x28]
100527434: 17ffffd3    	b	0x100527380 <__text+0x526380>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Lease).Write
		...
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Lease).Read
RANGE: 0x100527440-0x100527580
===============================================================

0000000100001000 <__text>:
100527440: f9400b90    	ldr	x16, [x28, #0x10]
100527444: eb3063ff    	cmp	sp, x16
100527448: 540008a9    	b.ls	0x10052755c <__text+0x52655c>
10052744c: f81c0ffe    	str	x30, [sp, #-0x40]!
100527450: f81f83fd    	stur	x29, [sp, #-0x8]
100527454: d10023fd    	sub	x29, sp, #0x8
100527458: f9002be1    	str	x1, [sp, #0x50]
10052745c: f9002fe2    	str	x2, [sp, #0x58]
100527460: b40005a0    	cbz	x0, 0x100527514 <__text+0x526514>
100527464: f9400403    	ldr	x3, [x0, #0x8]
100527468: b4000563    	cbz	x3, 0x100527514 <__text+0x526514>
10052746c: f9400060    	ldr	x0, [x3]
100527470: b4000520    	cbz	x0, 0x100527514 <__text+0x526514>
100527474: 97ffe1ef    	bl	0x10051fc30 <__text+0x51ec30>    ; -> github.com/coder/websocket.(*Conn).Read
100527478: b50003e4    	cbnz	x4, 0x1005274f4 <__text+0x5264f4>
10052747c: f100041f    	cmp	x0, #0x1
100527480: 540002a0    	b.eq	0x1005274d4 <__text+0x5264d4>
100527484: f100081f    	cmp	x0, #0x2
100527488: 54000260    	b.eq	0x1005274d4 <__text+0x5264d4>
10052748c: b27c03e0    	orr	x0, xzr, #0x10
100527490: f0003621    	adrp	x1, 0x100bee000 <_xpc_date_create_from_current+0x100bee000>
100527494: 91326021    	add	x1, x1, #0xc98
100527498: b24003e2    	orr	x2, xzr, #0x1
10052749c: 97ebddc9    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
1005274a0: b00003a3    	adrp	x3, 0x10059c000 <_xpc_date_create_from_current+0x10059c000>
1005274a4: 913f5063    	add	x3, x3, #0xfd4
1005274a8: b27b03e4    	orr	x4, xzr, #0x20
1005274ac: a9001003    	stp	x3, x4, [x0]
1005274b0: aa1f03e1    	mov	x1, xzr
1005274b4: aa1f03e2    	mov	x2, xzr
1005274b8: f0003a63    	adrp	x3, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
1005274bc: 91328063    	add	x3, x3, #0xca0
1005274c0: aa0003e4    	mov	x4, x0
1005274c4: aa1f03e0    	mov	x0, xzr
1005274c8: f85f83fd    	ldur	x29, [sp, #-0x8]
1005274cc: f84407fe    	ldr	x30, [sp], #0x40
1005274d0: d65f03c0    	ret
1005274d4: aa0103e0    	mov	x0, x1
1005274d8: aa0203e1    	mov	x1, x2
1005274dc: aa0303e2    	mov	x2, x3
1005274e0: aa1f03e3    	mov	x3, xzr
1005274e4: aa1f03e4    	mov	x4, xzr
1005274e8: f85f83fd    	ldur	x29, [sp, #-0x8]
1005274ec: f84407fe    	ldr	x30, [sp], #0x40
1005274f0: d65f03c0    	ret
1005274f4: aa1f03e0    	mov	x0, xzr
1005274f8: aa1f03e1    	mov	x1, xzr
1005274fc: aa1f03e2    	mov	x2, xzr
100527500: aa0403e3    	mov	x3, x4
100527504: aa0503e4    	mov	x4, x5
100527508: f85f83fd    	ldur	x29, [sp, #-0x8]
10052750c: f84407fe    	ldr	x30, [sp], #0x40
100527510: d65f03c0    	ret
100527514: b27c03e0    	orr	x0, xzr, #0x10
100527518: f0003621    	adrp	x1, 0x100bee000 <_xpc_date_create_from_current+0x100bee000>
10052751c: 91326021    	add	x1, x1, #0xc98
100527520: b24003e2    	orr	x2, xzr, #0x1
100527524: 97ebdda7    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
100527528: b0000363    	adrp	x3, 0x100594000 <_xpc_date_create_from_current+0x100594000>
10052752c: 9119f463    	add	x3, x3, #0x67d
100527530: d28002c4    	mov	x4, #0x16               ; =22
100527534: a9001003    	stp	x3, x4, [x0]
100527538: aa1f03e1    	mov	x1, xzr
10052753c: aa1f03e2    	mov	x2, xzr
100527540: f0003a63    	adrp	x3, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
100527544: 91328063    	add	x3, x3, #0xca0
100527548: aa0003e4    	mov	x4, x0
10052754c: aa1f03e0    	mov	x0, xzr
100527550: f85f83fd    	ldur	x29, [sp, #-0x8]
100527554: f84407fe    	ldr	x30, [sp], #0x40
100527558: d65f03c0    	ret
10052755c: a90087e0    	stp	x0, x1, [sp, #0x8]
100527560: f9000fe2    	str	x2, [sp, #0x18]
100527564: aa1e03e3    	mov	x3, x30
100527568: 97ed7a72    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
10052756c: a94087e0    	ldp	x0, x1, [sp, #0x8]
100527570: f9400fe2    	ldr	x2, [sp, #0x18]
100527574: 17ffffb3    	b	0x100527440 <__text+0x526440>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Lease).Read
		...
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Lease).Release
RANGE: 0x100527580-0x100527600
===============================================================

0000000100001000 <__text>:
100527580: f9400b90    	ldr	x16, [x28, #0x10]
100527584: eb3063ff    	cmp	sp, x16
100527588: 540002a9    	b.ls	0x1005275dc <__text+0x5265dc>
10052758c: f81c0ffe    	str	x30, [sp, #-0x40]!
100527590: f81f83fd    	stur	x29, [sp, #-0x8]
100527594: d10023fd    	sub	x29, sp, #0x8
100527598: f9002be1    	str	x1, [sp, #0x50]
10052759c: b40001a0    	cbz	x0, 0x1005275d0 <__text+0x5265d0>
1005275a0: 90000003    	adrp	x3, 0x100527000 <__text+0x526000>
1005275a4: 912fc063    	add	x3, x3, #0xbf0
1005275a8: f9000fe3    	str	x3, [sp, #0x18]
1005275ac: f90013e0    	str	x0, [sp, #0x20]
1005275b0: f9001be2    	str	x2, [sp, #0x30]
1005275b4: f90017e1    	str	x1, [sp, #0x28]
1005275b8: 91004002    	add	x2, x0, #0x10
1005275bc: 88dffc42    	ldar	w2, [x2]
1005275c0: 35000082    	cbnz	w2, 0x1005275d0 <__text+0x5265d0>
1005275c4: 91004000    	add	x0, x0, #0x10
1005275c8: 910063e1    	add	x1, sp, #0x18
1005275cc: 97ed9329    	bl	0x10008c270 <__text+0x8b270>    ; -> sync.(*Once).doSlow
1005275d0: f85f83fd    	ldur	x29, [sp, #-0x8]
1005275d4: f84407fe    	ldr	x30, [sp], #0x40
1005275d8: d65f03c0    	ret
1005275dc: a90087e0    	stp	x0, x1, [sp, #0x8]
1005275e0: f9000fe2    	str	x2, [sp, #0x18]
1005275e4: aa1e03e3    	mov	x3, x30
1005275e8: 97ed7a52    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
1005275ec: a94087e0    	ldp	x0, x1, [sp, #0x8]
1005275f0: f9400fe2    	ldr	x2, [sp, #0x18]
1005275f4: 17ffffe3    	b	0x100527580 <__text+0x526580>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Lease).Release
		...
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Lease).MarkBroken
RANGE: 0x100527600-0x100527660
===============================================================

0000000100001000 <__text>:
100527600: f9400b90    	ldr	x16, [x28, #0x10]
100527604: eb3063ff    	cmp	sp, x16
100527608: 54000229    	b.ls	0x10052764c <__text+0x52664c>
10052760c: f81d0ffe    	str	x30, [sp, #-0x30]!
100527610: f81f83fd    	stur	x29, [sp, #-0x8]
100527614: d10023fd    	sub	x29, sp, #0x8
100527618: b4000140    	cbz	x0, 0x100527640 <__text+0x526640>
10052761c: 90000002    	adrp	x2, 0x100527000 <__text+0x526000>
100527620: 91310042    	add	x2, x2, #0xc40
100527624: a90183e2    	stp	x2, x0, [sp, #0x18]
100527628: 91004002    	add	x2, x0, #0x10
10052762c: 88dffc42    	ldar	w2, [x2]
100527630: 35000082    	cbnz	w2, 0x100527640 <__text+0x526640>
100527634: 91004000    	add	x0, x0, #0x10
100527638: 910063e1    	add	x1, sp, #0x18
10052763c: 97ed930d    	bl	0x10008c270 <__text+0x8b270>    ; -> sync.(*Once).doSlow
100527640: f85f83fd    	ldur	x29, [sp, #-0x8]
100527644: f84307fe    	ldr	x30, [sp], #0x30
100527648: d65f03c0    	ret
10052764c: f90007e0    	str	x0, [sp, #0x8]
100527650: aa1e03e3    	mov	x3, x30
100527654: 97ed7a37    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
100527658: f94007e0    	ldr	x0, [sp, #0x8]
10052765c: 17ffffe9    	b	0x100527600 <__text+0x526600>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Lease).MarkBroken
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.connectionKey
RANGE: 0x100527660-0x100527980
===============================================================

0000000100001000 <__text>:
100527660: f9400b90    	ldr	x16, [x28, #0x10]
100527664: d10843f1    	sub	x17, sp, #0x210
100527668: eb10023f    	cmp	x17, x16
10052766c: 54001749    	b.ls	0x100527954 <__text+0x526954>
100527670: d10a43f4    	sub	x20, sp, #0x290
100527674: a93ffa9d    	stp	x29, x30, [x20, #-0x8]
100527678: 9100029f    	mov	sp, x20
10052767c: d10023fd    	sub	x29, sp, #0x8
100527680: f9015fe4    	str	x4, [sp, #0x2b8]
100527684: f90163e5    	str	x5, [sp, #0x2c0]
100527688: f9014fe0    	str	x0, [sp, #0x298]
10052768c: f9015be3    	str	x3, [sp, #0x2b0]
100527690: f90157e2    	str	x2, [sp, #0x2a8]
100527694: f90153e1    	str	x1, [sp, #0x2a0]
100527698: d503201f    	nop
10052769c: d503201f    	nop
1005276a0: 9103a3e0    	add	x0, sp, #0xe8
1005276a4: a9007c1f    	stp	xzr, xzr, [x0]
1005276a8: a9017c1f    	stp	xzr, xzr, [x0, #0x10]
1005276ac: a9027c1f    	stp	xzr, xzr, [x0, #0x20]
1005276b0: a9037c1f    	stp	xzr, xzr, [x0, #0x30]
1005276b4: a9047c1f    	stp	xzr, xzr, [x0, #0x40]
1005276b8: a9057c1f    	stp	xzr, xzr, [x0, #0x50]
1005276bc: a9067c1f    	stp	xzr, xzr, [x0, #0x60]
1005276c0: f900381f    	str	xzr, [x0, #0x70]
1005276c4: 94001a87    	bl	0x10052e0e0 <__text+0x52d0e0>    ; -> crypto/internal/fips140/sha256.(*Digest).Reset
1005276c8: d0000321    	adrp	x1, 0x10058d000 <_xpc_date_create_from_current+0x10058d000>
1005276cc: 91364821    	add	x1, x1, #0xd92
1005276d0: d28001a2    	mov	x2, #0xd                ; =13
1005276d4: a9188be1    	stp	x1, x2, [sp, #0x188]
1005276d8: d0000341    	adrp	x1, 0x100591000 <_xpc_date_create_from_current+0x100591000>
1005276dc: 911f3821    	add	x1, x1, #0x7ce
1005276e0: d2800242    	mov	x2, #0x12               ; =18
1005276e4: a9198be1    	stp	x1, x2, [sp, #0x198]
1005276e8: 90000321    	adrp	x1, 0x10058b000 <_xpc_date_create_from_current+0x10058b000>
1005276ec: 913d3821    	add	x1, x1, #0xf4e
1005276f0: d2800142    	mov	x2, #0xa                ; =10
1005276f4: a91a8be1    	stp	x1, x2, [sp, #0x1a8]
1005276f8: 90000341    	adrp	x1, 0x10058f000 <_xpc_date_create_from_current+0x10058f000>
1005276fc: 91082421    	add	x1, x1, #0x209
100527700: b2400fe3    	orr	x3, xzr, #0xf
100527704: a91b8fe1    	stp	x1, x3, [sp, #0x1b8]
100527708: d0000361    	adrp	x1, 0x100595000 <_xpc_date_create_from_current+0x100595000>
10052770c: 91105821    	add	x1, x1, #0x416
100527710: d28002e3    	mov	x3, #0x17               ; =23
100527714: a91c8fe1    	stp	x1, x3, [sp, #0x1c8]
100527718: b0000341    	adrp	x1, 0x100590000 <_xpc_date_create_from_current+0x100590000>
10052771c: 912c1421    	add	x1, x1, #0xb05
100527720: d2800223    	mov	x3, #0x11               ; =17
100527724: a91d8fe1    	stp	x1, x3, [sp, #0x1d8]
100527728: 90000321    	adrp	x1, 0x10058b000 <_xpc_date_create_from_current+0x10058b000>
10052772c: 913b5821    	add	x1, x1, #0xed6
100527730: a91e8be1    	stp	x1, x2, [sp, #0x1e8]
100527734: 90000321    	adrp	x1, 0x10058b000 <_xpc_date_create_from_current+0x10058b000>
100527738: 913d6021    	add	x1, x1, #0xf58
10052773c: a91f8be1    	stp	x1, x2, [sp, #0x1f8]
100527740: b0000321    	adrp	x1, 0x10058c000 <_xpc_date_create_from_current+0x10058c000>
100527744: 91297821    	add	x1, x1, #0xa5e
100527748: d2800163    	mov	x3, #0xb                ; =11
10052774c: 910823fb    	add	x27, sp, #0x208
100527750: a9000f61    	stp	x1, x3, [x27]
100527754: 910623e1    	add	x1, sp, #0x188
100527758: aa1f03e0    	mov	x0, xzr
10052775c: 14000024    	b	0x1005277ec <__text+0x5267ec>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.connectionKey
100527760: f90063e0    	str	x0, [sp, #0xc0]
100527764: f900c3e1    	str	x1, [sp, #0x180]
100527768: a9400420    	ldp	x0, x1, [x1]
10052776c: f9005be1    	str	x1, [sp, #0xb0]
100527770: f900bbe0    	str	x0, [sp, #0x170]
100527774: 97ef79f3    	bl	0x100105f40 <__text+0x104f40>    ; -> strings.ToLower
100527778: f900bfe0    	str	x0, [sp, #0x178]
10052777c: f9005fe1    	str	x1, [sp, #0xb8]
100527780: f94163e0    	ldr	x0, [sp, #0x2c0]
100527784: f940bbe1    	ldr	x1, [sp, #0x170]
100527788: f9405be2    	ldr	x2, [sp, #0xb0]
10052778c: 97f96b29    	bl	0x100382430 <__text+0x381430>    ; -> net/textproto.MIMEHeader.Get
100527790: 97ef7d04    	bl	0x100106ba0 <__text+0x105ba0>    ; -> strings.TrimSpace
100527794: f9405fe2    	ldr	x2, [sp, #0xb8]
100527798: d00004e3    	adrp	x3, 0x1005c5000 <_xpc_date_create_from_current+0x1005c5000>
10052779c: 913e2063    	add	x3, x3, #0xf88
1005277a0: b24003e4    	orr	x4, xzr, #0x1
1005277a4: aa0003e5    	mov	x5, x0
1005277a8: aa0103e6    	mov	x6, x1
1005277ac: d00004e7    	adrp	x7, 0x1005c5000 <_xpc_date_create_from_current+0x1005c5000>
1005277b0: 912be0e7    	add	x7, x7, #0xaf8
1005277b4: aa0403e8    	mov	x8, x4
1005277b8: 9101e3e0    	add	x0, sp, #0x78
1005277bc: f940bfe1    	ldr	x1, [sp, #0x178]
1005277c0: 97ecfa9c    	bl	0x100066230 <__text+0x65230>    ; -> runtime.concatbyte4
1005277c4: aa0203e3    	mov	x3, x2
1005277c8: aa0103e2    	mov	x2, x1
1005277cc: aa0003e1    	mov	x1, x0
1005277d0: 9103a3e0    	add	x0, sp, #0xe8
1005277d4: 94001a8f    	bl	0x10052e210 <__text+0x52d210>    ; -> crypto/internal/fips140/sha256.(*Digest).Write
1005277d8: f940c3e2    	ldr	x2, [sp, #0x180]
1005277dc: 91004041    	add	x1, x2, #0x10
1005277e0: f94063e2    	ldr	x2, [sp, #0xc0]
1005277e4: 91000440    	add	x0, x2, #0x1
1005277e8: d2800142    	mov	x2, #0xa                ; =10
1005277ec: f100241f    	cmp	x0, #0x9
1005277f0: 54fffb8b    	b.lt	0x100527760 <__text+0x526760>
1005277f4: f9415fe0    	ldr	x0, [sp, #0x2b8]
1005277f8: aa0203e1    	mov	x1, x2
1005277fc: 97eba9f1    	bl	0x100011fc0 <__text+0x10fc0>    ; -> internal/strconv.FormatInt
100527800: f900b3e0    	str	x0, [sp, #0x160]
100527804: f9004fe1    	str	x1, [sp, #0x98]
100527808: 9103a3e0    	add	x0, sp, #0xe8
10052780c: aa1f03e1    	mov	x1, xzr
100527810: aa1f03e2    	mov	x2, xzr
100527814: aa1f03e3    	mov	x3, xzr
100527818: 94001b16    	bl	0x10052e470 <__text+0x52d470>    ; -> crypto/internal/fips140/sha256.(*Digest).Sum
10052781c: 8b010022    	add	x2, x1, x1
100527820: f100805f    	cmp	x2, #0x20
100527824: 540000c8    	b.hi	0x10052783c <__text+0x52683c>
100527828: 910323e3    	add	x3, sp, #0xc8
10052782c: a9007c7f    	stp	xzr, xzr, [x3]
100527830: a9017c7f    	stp	xzr, xzr, [x3, #0x10]
100527834: 910323e3    	add	x3, sp, #0xc8
100527838: 1400000c    	b	0x100527868 <__text+0x526868>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.connectionKey
10052783c: f90053e2    	str	x2, [sp, #0xa0]
100527840: f90057e1    	str	x1, [sp, #0xa8]
100527844: f900b7e0    	str	x0, [sp, #0x168]
100527848: d0003520    	adrp	x0, 0x100bcd000 <_xpc_date_create_from_current+0x100bcd000>
10052784c: 91134000    	add	x0, x0, #0x4d0
100527850: aa0203e1    	mov	x1, x2
100527854: 97ed6ec7    	bl	0x100083370 <__text+0x82370>    ; -> runtime.makeslice
100527858: f94057e1    	ldr	x1, [sp, #0xa8]
10052785c: f94053e2    	ldr	x2, [sp, #0xa0]
100527860: aa0003e3    	mov	x3, x0
100527864: f940b7e0    	ldr	x0, [sp, #0x168]
100527868: aa1f03e4    	mov	x4, xzr
10052786c: aa1f03e5    	mov	x5, xzr
100527870: 14000004    	b	0x100527880 <__text+0x526880>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.connectionKey
100527874: 38276866    	strb	w6, [x3, x7]
100527878: 91000484    	add	x4, x4, #0x1
10052787c: 910008a5    	add	x5, x5, #0x2
100527880: eb04003f    	cmp	x1, x4
100527884: 540001ed    	b.le	0x1005278c0 <__text+0x5268c0>
100527888: 38646806    	ldrb	w6, [x0, x4]
10052788c: d3441cc7    	ubfx	x7, x6, #4, #4
100527890: 90000348    	adrp	x8, 0x10058f000 <_xpc_date_create_from_current+0x10058f000>
100527894: 91351908    	add	x8, x8, #0xd46
100527898: 38676907    	ldrb	w7, [x8, x7]
10052789c: eb0104bf    	cmp	x5, x1, lsl #1
1005278a0: 54000562    	b.hs	0x10052794c <__text+0x52694c>
1005278a4: 38256867    	strb	w7, [x3, x5]
1005278a8: 910004a7    	add	x7, x5, #0x1
1005278ac: 92400cc6    	and	x6, x6, #0xf
1005278b0: 38666906    	ldrb	w6, [x8, x6]
1005278b4: eb0104ff    	cmp	x7, x1, lsl #1
1005278b8: 54fffde3    	b.lo	0x100527874 <__text+0x526874>
1005278bc: 14000023    	b	0x100527948 <__text+0x526948>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.connectionKey
1005278c0: 910163e0    	add	x0, sp, #0x58
1005278c4: aa0303e1    	mov	x1, x3
1005278c8: 97ecfa7e    	bl	0x1000662c0 <__text+0x652c0>    ; -> runtime.slicebytetostring
1005278cc: f940b3e3    	ldr	x3, [sp, #0x160]
1005278d0: f9404fe4    	ldr	x4, [sp, #0x98]
1005278d4: 910863fb    	add	x27, sp, #0x218
1005278d8: a9001363    	stp	x3, x4, [x27]
1005278dc: d00004e3    	adrp	x3, 0x1005c5000 <_xpc_date_create_from_current+0x1005c5000>
1005278e0: 91384063    	add	x3, x3, #0xe10
1005278e4: b24003e4    	orr	x4, xzr, #0x1
1005278e8: 9108a3fb    	add	x27, sp, #0x228
1005278ec: a9001363    	stp	x3, x4, [x27]
1005278f0: f94157e5    	ldr	x5, [sp, #0x2a8]
1005278f4: f9415be6    	ldr	x6, [sp, #0x2b0]
1005278f8: 9108e3fb    	add	x27, sp, #0x238
1005278fc: a9001b65    	stp	x5, x6, [x27]
100527900: 910923fb    	add	x27, sp, #0x248
100527904: a9001363    	stp	x3, x4, [x27]
100527908: f9414fe5    	ldr	x5, [sp, #0x298]
10052790c: f94153e6    	ldr	x6, [sp, #0x2a0]
100527910: 910963fb    	add	x27, sp, #0x258
100527914: a9001b65    	stp	x5, x6, [x27]
100527918: 9109a3fb    	add	x27, sp, #0x268
10052791c: a9001363    	stp	x3, x4, [x27]
100527920: 9109e3fb    	add	x27, sp, #0x278
100527924: a9000760    	stp	x0, x1, [x27]
100527928: aa1f03e0    	mov	x0, xzr
10052792c: 910863e1    	add	x1, sp, #0x218
100527930: b2400be2    	orr	x2, xzr, #0x7
100527934: aa0203e3    	mov	x3, x2
100527938: 97ecf89e    	bl	0x100065bb0 <__text+0x64bb0>    ; -> runtime.concatstrings
10052793c: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100527940: 910a43ff    	add	sp, sp, #0x290
100527944: d65f03c0    	ret
100527948: 97ed81be    	bl	0x100088040 <__text+0x87040>    ; -> runtime.panicBounds
10052794c: 97ed81bd    	bl	0x100088040 <__text+0x87040>    ; -> runtime.panicBounds
100527950: d503201f    	nop
100527954: a90087e0    	stp	x0, x1, [sp, #0x8]
100527958: a9018fe2    	stp	x2, x3, [sp, #0x18]
10052795c: a90297e4    	stp	x4, x5, [sp, #0x28]
100527960: aa1e03e3    	mov	x3, x30
100527964: 97ed7973    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
100527968: a94087e0    	ldp	x0, x1, [sp, #0x8]
10052796c: a9418fe2    	ldp	x2, x3, [sp, #0x18]
100527970: a94297e4    	ldp	x4, x5, [sp, #0x28]
100527974: 17ffff3b    	b	0x100527660 <__text+0x526660>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.connectionKey
		...
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.stickyKey
RANGE: 0x100527980-0x100527a10
===============================================================

0000000100001000 <__text>:
100527980: f9400b90    	ldr	x16, [x28, #0x10]
100527984: eb3063ff    	cmp	sp, x16
100527988: 54000329    	b.ls	0x1005279ec <__text+0x5269ec>
10052798c: f81a0ffe    	str	x30, [sp, #-0x60]!
100527990: f81f83fd    	stur	x29, [sp, #-0x8]
100527994: d10023fd    	sub	x29, sp, #0x8
100527998: f9003fe2    	str	x2, [sp, #0x78]
10052799c: f9003be1    	str	x1, [sp, #0x70]
1005279a0: d2800141    	mov	x1, #0xa                ; =10
1005279a4: 97eba987    	bl	0x100011fc0 <__text+0x10fc0>    ; -> internal/strconv.FormatInt
1005279a8: f9002be0    	str	x0, [sp, #0x50]
1005279ac: f90027e1    	str	x1, [sp, #0x48]
1005279b0: f9403be0    	ldr	x0, [sp, #0x70]
1005279b4: f9403fe1    	ldr	x1, [sp, #0x78]
1005279b8: 97ef7c7a    	bl	0x100106ba0 <__text+0x105ba0>    ; -> strings.TrimSpace
1005279bc: f94027e2    	ldr	x2, [sp, #0x48]
1005279c0: d00004e3    	adrp	x3, 0x1005c5000 <_xpc_date_create_from_current+0x1005c5000>
1005279c4: 91384063    	add	x3, x3, #0xe10
1005279c8: b24003e4    	orr	x4, xzr, #0x1
1005279cc: aa0003e5    	mov	x5, x0
1005279d0: aa0103e6    	mov	x6, x1
1005279d4: aa1f03e0    	mov	x0, xzr
1005279d8: f9402be1    	ldr	x1, [sp, #0x50]
1005279dc: 97ecf909    	bl	0x100065e00 <__text+0x64e00>    ; -> runtime.concatstring3
1005279e0: f85f83fd    	ldur	x29, [sp, #-0x8]
1005279e4: f84607fe    	ldr	x30, [sp], #0x60
1005279e8: d65f03c0    	ret
1005279ec: a90087e0    	stp	x0, x1, [sp, #0x8]
1005279f0: f9000fe2    	str	x2, [sp, #0x18]
1005279f4: aa1e03e3    	mov	x3, x30
1005279f8: 97ed794e    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
1005279fc: a94087e0    	ldp	x0, x1, [sp, #0x8]
100527a00: f9400fe2    	ldr	x2, [sp, #0x18]
100527a04: 17ffffdf    	b	0x100527980 <__text+0x526980>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.stickyKey
		...
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.closeConn
RANGE: 0x100527a10-0x100527a80
===============================================================

0000000100001000 <__text>:
100527a10: f9400b90    	ldr	x16, [x28, #0x10]
100527a14: eb3063ff    	cmp	sp, x16
100527a18: 54000249    	b.ls	0x100527a60 <__text+0x526a60>
100527a1c: f81d0ffe    	str	x30, [sp, #-0x30]!
100527a20: f81f83fd    	stur	x29, [sp, #-0x8]
100527a24: d10023fd    	sub	x29, sp, #0x8
100527a28: b4000160    	cbz	x0, 0x100527a54 <__text+0x526a54>
100527a2c: f9001fe0    	str	x0, [sp, #0x38]
100527a30: d2807d01    	mov	x1, #0x3e8              ; =1000
100527a34: aa1f03e2    	mov	x2, xzr
100527a38: aa1f03e3    	mov	x3, xzr
100527a3c: 97ffca8d    	bl	0x10051a470 <__text+0x519470>    ; -> github.com/coder/websocket.(*Conn).Close
100527a40: f9401fe0    	ldr	x0, [sp, #0x38]
100527a44: 97ffcaf3    	bl	0x10051a610 <__text+0x519610>    ; -> github.com/coder/websocket.(*Conn).CloseNow
100527a48: f85f83fd    	ldur	x29, [sp, #-0x8]
100527a4c: f84307fe    	ldr	x30, [sp], #0x30
100527a50: d65f03c0    	ret
100527a54: f85f83fd    	ldur	x29, [sp, #-0x8]
100527a58: f84307fe    	ldr	x30, [sp], #0x30
100527a5c: d65f03c0    	ret
100527a60: f90007e0    	str	x0, [sp, #0x8]
100527a64: aa1e03e3    	mov	x3, x30
100527a68: 97ed7932    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
100527a6c: f94007e0    	ldr	x0, [sp, #0x8]
100527a70: 17ffffe8    	b	0x100527a10 <__text+0x526a10>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.closeConn
		...
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).config.deferwrap1
RANGE: 0x100527a80-0x100527af0
===============================================================

0000000100001000 <__text>:
100527a80: f9400b90    	ldr	x16, [x28, #0x10]
100527a84: eb3063ff    	cmp	sp, x16
100527a88: 540002e9    	b.ls	0x100527ae4 <__text+0x526ae4>
100527a8c: f81e0ffe    	str	x30, [sp, #-0x20]!
100527a90: f81f83fd    	stur	x29, [sp, #-0x8]
100527a94: d10023fd    	sub	x29, sp, #0x8
100527a98: f9400740    	ldr	x0, [x26, #0x8]
100527a9c: 3980001b    	ldrsb	x27, [x0]
100527aa0: 9000403b    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100527aa4: 39524362    	ldrb	w2, [x27, #0x490]
100527aa8: 360000a2    	tbz	w2, #0x0, 0x100527abc <__text+0x526abc>
100527aac: 92800002    	mov	x2, #-0x1               ; =-1
100527ab0: b8e20001    	ldaddal	w2, w1, [x0]
100527ab4: 8b020021    	add	x1, x1, x2
100527ab8: 14000006    	b	0x100527ad0 <__text+0x526ad0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).config.deferwrap1
100527abc: 92800002    	mov	x2, #-0x1               ; =-1
100527ac0: 885ffc01    	ldaxr	w1, [x0]
100527ac4: 8b020021    	add	x1, x1, x2
100527ac8: 881bfc01    	stlxr	w27, w1, [x0]
100527acc: b5ffffbb    	cbnz	x27, 0x100527ac0 <__text+0x526ac0>
100527ad0: 34000041    	cbz	w1, 0x100527ad8 <__text+0x526ad8>
100527ad4: 97ed8f1b    	bl	0x10008b740 <__text+0x8a740>    ; -> internal/sync.(*Mutex).unlockSlow
100527ad8: f85f83fd    	ldur	x29, [sp, #-0x8]
100527adc: f84207fe    	ldr	x30, [sp], #0x20
100527ae0: d65f03c0    	ret
100527ae4: aa1e03e3    	mov	x3, x30
100527ae8: 97ed78f2    	bl	0x100085eb0 <__text+0x84eb0>    ; -> runtime.morestack
100527aec: 17ffffe5    	b	0x100527a80 <__text+0x526a80>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).config.deferwrap1
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).cleanupExpiredLocked.gowrap1
RANGE: 0x100527af0-0x100527b30
===============================================================

0000000100001000 <__text>:
100527af0: f9400b90    	ldr	x16, [x28, #0x10]
100527af4: eb3063ff    	cmp	sp, x16
100527af8: 54000129    	b.ls	0x100527b1c <__text+0x526b1c>
100527afc: f81e0ffe    	str	x30, [sp, #-0x20]!
100527b00: f81f83fd    	stur	x29, [sp, #-0x8]
100527b04: d10023fd    	sub	x29, sp, #0x8
100527b08: f9400740    	ldr	x0, [x26, #0x8]
100527b0c: 97ffffc1    	bl	0x100527a10 <__text+0x526a10>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.closeConn
100527b10: f85f83fd    	ldur	x29, [sp, #-0x8]
100527b14: f84207fe    	ldr	x30, [sp], #0x20
100527b18: d65f03c0    	ret
100527b1c: aa1e03e3    	mov	x3, x30
100527b20: 97ed78e4    	bl	0x100085eb0 <__text+0x84eb0>    ; -> runtime.morestack
100527b24: 17fffff3    	b	0x100527af0 <__text+0x526af0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).cleanupExpiredLocked.gowrap1
		...
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).pruneKeyLocked.gowrap1
RANGE: 0x100527b30-0x100527b70
===============================================================

0000000100001000 <__text>:
100527b30: f9400b90    	ldr	x16, [x28, #0x10]
100527b34: eb3063ff    	cmp	sp, x16
100527b38: 54000129    	b.ls	0x100527b5c <__text+0x526b5c>
100527b3c: f81e0ffe    	str	x30, [sp, #-0x20]!
100527b40: f81f83fd    	stur	x29, [sp, #-0x8]
100527b44: d10023fd    	sub	x29, sp, #0x8
100527b48: f9400740    	ldr	x0, [x26, #0x8]
100527b4c: 97ffffb1    	bl	0x100527a10 <__text+0x526a10>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.closeConn
100527b50: f85f83fd    	ldur	x29, [sp, #-0x8]
100527b54: f84207fe    	ldr	x30, [sp], #0x20
100527b58: d65f03c0    	ret
100527b5c: aa1e03e3    	mov	x3, x30
100527b60: 97ed78d4    	bl	0x100085eb0 <__text+0x84eb0>    ; -> runtime.morestack
100527b64: 17fffff3    	b	0x100527b30 <__text+0x526b30>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).pruneKeyLocked.gowrap1
		...
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).pruneKeyLocked.func1
RANGE: 0x100527b70-0x100527bf0
===============================================================

0000000100001000 <__text>:
100527b70: f9400b90    	ldr	x16, [x28, #0x10]
100527b74: eb3063ff    	cmp	sp, x16
100527b78: 540002e9    	b.ls	0x100527bd4 <__text+0x526bd4>
100527b7c: f81c0ffe    	str	x30, [sp, #-0x40]!
100527b80: f81f83fd    	stur	x29, [sp, #-0x8]
100527b84: d10023fd    	sub	x29, sp, #0x8
100527b88: a9409f46    	ldp	x6, x7, [x26, #0x8]
100527b8c: eb07001f    	cmp	x0, x7
100527b90: 540001e2    	b.hs	0x100527bcc <__text+0x526bcc>
100527b94: f86078c8    	ldr	x8, [x6, x0, lsl #3]
100527b98: a942a500    	ldp	x0, x9, [x8, #0x28]
100527b9c: eb07003f    	cmp	x1, x7
100527ba0: 54000142    	b.hs	0x100527bc8 <__text+0x526bc8>
100527ba4: f9401d02    	ldr	x2, [x8, #0x38]
100527ba8: f86178c6    	ldr	x6, [x6, x1, lsl #3]
100527bac: a94290c3    	ldp	x3, x4, [x6, #0x28]
100527bb0: f9401cc5    	ldr	x5, [x6, #0x38]
100527bb4: aa0903e1    	mov	x1, x9
100527bb8: 97eea896    	bl	0x1000d1e10 <__text+0xd0e10>    ; -> time.Time.Before
100527bbc: f85f83fd    	ldur	x29, [sp, #-0x8]
100527bc0: f84407fe    	ldr	x30, [sp], #0x40
100527bc4: d65f03c0    	ret
100527bc8: 97ed811e    	bl	0x100088040 <__text+0x87040>    ; -> runtime.panicBounds
100527bcc: 97ed811d    	bl	0x100088040 <__text+0x87040>    ; -> runtime.panicBounds
100527bd0: d503201f    	nop
100527bd4: a90087e0    	stp	x0, x1, [sp, #0x8]
100527bd8: aa1e03e3    	mov	x3, x30
100527bdc: 97ed78b5    	bl	0x100085eb0 <__text+0x84eb0>    ; -> runtime.morestack
100527be0: a94087e0    	ldp	x0, x1, [sp, #0x8]
100527be4: 17ffffe3    	b	0x100527b70 <__text+0x526b70>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).pruneKeyLocked.func1
		...
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Lease).Release.func1
RANGE: 0x100527bf0-0x100527c40
===============================================================

0000000100001000 <__text>:
100527bf0: f9400b90    	ldr	x16, [x28, #0x10]
100527bf4: eb3063ff    	cmp	sp, x16
100527bf8: 54000189    	b.ls	0x100527c28 <__text+0x526c28>
100527bfc: f81c0ffe    	str	x30, [sp, #-0x40]!
100527c00: f81f83fd    	stur	x29, [sp, #-0x8]
100527c04: d10023fd    	sub	x29, sp, #0x8
100527c08: f9400f43    	ldr	x3, [x26, #0x18]
100527c0c: a9408b45    	ldp	x5, x2, [x26, #0x8]
100527c10: a94004a0    	ldp	x0, x1, [x5]
100527c14: aa1f03e4    	mov	x4, xzr
100527c18: 97fffc8a    	bl	0x100526e40 <__text+0x525e40>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).release
100527c1c: f85f83fd    	ldur	x29, [sp, #-0x8]
100527c20: f84407fe    	ldr	x30, [sp], #0x40
100527c24: d65f03c0    	ret
100527c28: aa1e03e3    	mov	x3, x30
100527c2c: 97ed78a1    	bl	0x100085eb0 <__text+0x84eb0>    ; -> runtime.morestack
100527c30: 17fffff0    	b	0x100527bf0 <__text+0x526bf0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Lease).Release.func1
		...
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Lease).MarkBroken.func1
RANGE: 0x100527c40-0x100527c90
===============================================================

0000000100001000 <__text>:
100527c40: f9400b90    	ldr	x16, [x28, #0x10]
100527c44: eb3063ff    	cmp	sp, x16
100527c48: 540001a9    	b.ls	0x100527c7c <__text+0x526c7c>
100527c4c: f81c0ffe    	str	x30, [sp, #-0x40]!
100527c50: f81f83fd    	stur	x29, [sp, #-0x8]
100527c54: d10023fd    	sub	x29, sp, #0x8
100527c58: f9400745    	ldr	x5, [x26, #0x8]
100527c5c: a94004a0    	ldp	x0, x1, [x5]
100527c60: aa1f03e2    	mov	x2, xzr
100527c64: aa1f03e3    	mov	x3, xzr
100527c68: b24003e4    	orr	x4, xzr, #0x1
100527c6c: 97fffc75    	bl	0x100526e40 <__text+0x525e40>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Pool).release
100527c70: f85f83fd    	ldur	x29, [sp, #-0x8]
100527c74: f84407fe    	ldr	x30, [sp], #0x40
100527c78: d65f03c0    	ret
100527c7c: aa1e03e3    	mov	x3, x30
100527c80: 97ed788c    	bl	0x100085eb0 <__text+0x84eb0>    ; -> runtime.morestack
100527c84: 17ffffef    	b	0x100527c40 <__text+0x526c40>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/wsbridge.(*Lease).MarkBroken.func1
		...
