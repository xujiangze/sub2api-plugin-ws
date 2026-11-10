===============================================================
FUNC: main.main
RANGE: 0x10052d120-0x10052d250
===============================================================

0000000100001000 <__text>:
10052d120: f9400b90    	ldr	x16, [x28, #0x10]
10052d124: d100c3f1    	sub	x17, sp, #0x30
10052d128: eb10023f    	cmp	x17, x16
10052d12c: 540008c9    	b.ls	0x10052d244 <__text+0x52c244>
10052d130: f8150ffe    	str	x30, [sp, #-0xb0]!
10052d134: f81f83fd    	stur	x29, [sp, #-0x8]
10052d138: d10023fd    	sub	x29, sp, #0x8
10052d13c: 97ffead5    	bl	0x100527c90 <__text+0x526c90>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginserver.New
10052d140: f90023e0    	str	x0, [sp, #0x40]
10052d144: 97ed4747    	bl	0x10007ee60 <__text+0x7de60>    ; -> runtime.makemap_small
10052d148: f9001fe0    	str	x0, [sp, #0x38]
10052d14c: b27c03e0    	orr	x0, xzr, #0x10
10052d150: b0003801    	adrp	x1, 0x100c2e000 <_xpc_date_create_from_current+0x100c2e000>
10052d154: 910e8021    	add	x1, x1, #0x3a0
10052d158: b24003e2    	orr	x2, xzr, #0x1
10052d15c: 97ebc699    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
10052d160: b0003a81    	adrp	x1, 0x100c7e000 <_xpc_date_create_from_current+0x100c7e000>
10052d164: 912ac021    	add	x1, x1, #0xab0
10052d168: f9000001    	str	x1, [x0]
10052d16c: d0003ffb    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052d170: b94c2361    	ldr	w1, [x27, #0xc20]
10052d174: 35000061    	cbnz	w1, 0x10052d180 <__text+0x52c180>
10052d178: f94023e4    	ldr	x4, [sp, #0x40]
10052d17c: 14000004    	b	0x10052d18c <__text+0x52c18c>    ; -> main.main
10052d180: 97ed6af8    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
10052d184: f94023e4    	ldr	x4, [sp, #0x40]
10052d188: f9000324    	str	x4, [x25]
10052d18c: f9001be0    	str	x0, [sp, #0x30]
10052d190: f9000404    	str	x4, [x0, #0x8]
10052d194: 900032c0    	adrp	x0, 0x100b85000 <_xpc_date_create_from_current+0x100b85000>
10052d198: 91336000    	add	x0, x0, #0xcd8
10052d19c: f9401fe1    	ldr	x1, [sp, #0x38]
10052d1a0: d0000302    	adrp	x2, 0x10058f000 <_xpc_date_create_from_current+0x10058f000>
10052d1a4: 91020c42    	add	x2, x2, #0x83
10052d1a8: b2400fe3    	orr	x3, xzr, #0xf
10052d1ac: 97eb7c61    	bl	0x10000c330 <__text+0xb330>    ; -> runtime.mapassign_faststr
10052d1b0: 90003a64    	adrp	x4, 0x100c79000 <_xpc_date_create_from_current+0x100c79000>
10052d1b4: 91358084    	add	x4, x4, #0xd60
10052d1b8: f9000004    	str	x4, [x0]
10052d1bc: d0003ffb    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10052d1c0: b94c2364    	ldr	w4, [x27, #0xc20]
10052d1c4: 35000064    	cbnz	w4, 0x10052d1d0 <__text+0x52c1d0>
10052d1c8: f9401be2    	ldr	x2, [sp, #0x30]
10052d1cc: 14000005    	b	0x10052d1e0 <__text+0x52c1e0>    ; -> main.main
10052d1d0: f9400401    	ldr	x1, [x0, #0x8]
10052d1d4: 97ed6ae7    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
10052d1d8: f9401be2    	ldr	x2, [sp, #0x30]
10052d1dc: a9000722    	stp	x2, x1, [x25]
10052d1e0: f9000402    	str	x2, [x0, #0x8]
10052d1e4: 910123e0    	add	x0, sp, #0x48
10052d1e8: a9007c1f    	stp	xzr, xzr, [x0]
10052d1ec: a9017c1f    	stp	xzr, xzr, [x0, #0x10]
10052d1f0: a9027c1f    	stp	xzr, xzr, [x0, #0x20]
10052d1f4: a9037c1f    	stp	xzr, xzr, [x0, #0x30]
10052d1f8: a9047c1f    	stp	xzr, xzr, [x0, #0x40]
10052d1fc: a9057c1f    	stp	xzr, xzr, [x0, #0x50]
10052d200: d0003dfb    	adrp	x27, 0x100ceb000 <_xpc_date_create_from_current+0x100ceb000>
10052d204: 9132037b    	add	x27, x27, #0xc80
10052d208: ad400760    	ldp	q0, q1, [x27]
10052d20c: d0003dfb    	adrp	x27, 0x100ceb000 <_xpc_date_create_from_current+0x100ceb000>
10052d210: f9465361    	ldr	x1, [x27, #0xca0]
10052d214: 910123fb    	add	x27, sp, #0x48
10052d218: ad000760    	stp	q0, q1, [x27]
10052d21c: f90037e1    	str	x1, [sp, #0x68]
10052d220: f9401fe1    	ldr	x1, [sp, #0x38]
10052d224: f9003fe1    	str	x1, [sp, #0x78]
10052d228: 90003aa1    	adrp	x1, 0x100c81000 <_xpc_date_create_from_current+0x100c81000>
10052d22c: 91012021    	add	x1, x1, #0x48
10052d230: f90047e1    	str	x1, [sp, #0x88]
10052d234: 97ff6f43    	bl	0x100508f40 <__text+0x507f40>    ; -> github.com/hashicorp/go-plugin.Serve
10052d238: f85f83fd    	ldur	x29, [sp, #-0x8]
10052d23c: f84b07fe    	ldr	x30, [sp], #0xb0
10052d240: d65f03c0    	ret
10052d244: aa1e03e3    	mov	x3, x30
10052d248: 97ed633a    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
10052d24c: 17ffffb5    	b	0x10052d120 <__text+0x52c120>    ; -> main.main
