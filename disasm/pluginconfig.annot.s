===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.Parse
RANGE: 0x100512aa0-0x100513000
===============================================================

0000000100001000 <__text>:
100512aa0: f9400b90    	ldr	x16, [x28, #0x10]
100512aa4: d108c3f1    	sub	x17, sp, #0x230
100512aa8: eb10023f    	cmp	x17, x16
100512aac: 54002989    	b.ls	0x100512fdc <__text+0x511fdc>
100512ab0: d10ac3f4    	sub	x20, sp, #0x2b0
100512ab4: a93ffa9d    	stp	x29, x30, [x20, #-0x8]
100512ab8: 9100029f    	mov	sp, x20
100512abc: d10023fd    	sub	x29, sp, #0x8
100512ac0: f901bbe2    	str	x2, [sp, #0x370]
100512ac4: f901b7e1    	str	x1, [sp, #0x368]
100512ac8: f901b3e0    	str	x0, [sp, #0x360]
100512acc: 910ae3e0    	add	x0, sp, #0x2b8
100512ad0: a9007c1f    	stp	xzr, xzr, [x0]
100512ad4: a9017c1f    	stp	xzr, xzr, [x0, #0x10]
100512ad8: a9027c1f    	stp	xzr, xzr, [x0, #0x20]
100512adc: a9037c1f    	stp	xzr, xzr, [x0, #0x30]
100512ae0: a9047c1f    	stp	xzr, xzr, [x0, #0x40]
100512ae4: a9057c1f    	stp	xzr, xzr, [x0, #0x50]
100512ae8: a9067c1f    	stp	xzr, xzr, [x0, #0x60]
100512aec: a9077c1f    	stp	xzr, xzr, [x0, #0x70]
100512af0: a9087c1f    	stp	xzr, xzr, [x0, #0x80]
100512af4: a9097c1f    	stp	xzr, xzr, [x0, #0x90]
100512af8: f900501f    	str	xzr, [x0, #0xa0]
100512afc: 910423e0    	add	x0, sp, #0x108
100512b00: 90002f01    	adrp	x1, 0x100af2000 <_xpc_date_create_from_current+0x100af2000>
100512b04: 9128e021    	add	x1, x1, #0xa38
100512b08: ad404430    	ldp	q16, q17, [x1]
100512b0c: ad004410    	stp	q16, q17, [x0]
100512b10: ad414430    	ldp	q16, q17, [x1, #0x20]
100512b14: ad014410    	stp	q16, q17, [x0, #0x20]
100512b18: ad424430    	ldp	q16, q17, [x1, #0x40]
100512b1c: ad024410    	stp	q16, q17, [x0, #0x40]
100512b20: ad434430    	ldp	q16, q17, [x1, #0x60]
100512b24: ad034410    	stp	q16, q17, [x0, #0x60]
100512b28: ad444430    	ldp	q16, q17, [x1, #0x80]
100512b2c: ad044410    	stp	q16, q17, [x0, #0x80]
100512b30: f9405039    	ldr	x25, [x1, #0xa0]
100512b34: f9005019    	str	x25, [x0, #0xa0]
100512b38: 97edb0ca    	bl	0x10007ee60 <__text+0x7de60>    ; -> runtime.makemap_small
100512b3c: f900d7e0    	str	x0, [sp, #0x1a8]
100512b40: 910703e0    	add	x0, sp, #0x1c0
100512b44: 910423e1    	add	x1, sp, #0x108
100512b48: ad404430    	ldp	q16, q17, [x1]
100512b4c: ad004410    	stp	q16, q17, [x0]
100512b50: ad414430    	ldp	q16, q17, [x1, #0x20]
100512b54: ad014410    	stp	q16, q17, [x0, #0x20]
100512b58: ad424430    	ldp	q16, q17, [x1, #0x40]
100512b5c: ad024410    	stp	q16, q17, [x0, #0x40]
100512b60: ad434430    	ldp	q16, q17, [x1, #0x60]
100512b64: ad034410    	stp	q16, q17, [x0, #0x60]
100512b68: ad444430    	ldp	q16, q17, [x1, #0x80]
100512b6c: ad044410    	stp	q16, q17, [x0, #0x80]
100512b70: f9405039    	ldr	x25, [x1, #0xa0]
100512b74: f9005019    	str	x25, [x0, #0xa0]
100512b78: f941b3e0    	ldr	x0, [sp, #0x360]
100512b7c: f941b7e1    	ldr	x1, [sp, #0x368]
100512b80: f941bbe2    	ldr	x2, [sp, #0x370]
100512b84: 97eff3f3    	bl	0x10010fb50 <__text+0x10eb50>    ; -> bytes.TrimSpace
100512b88: b40000a1    	cbz	x1, 0x100512b9c <__text+0x511b9c>
100512b8c: f941bbe1    	ldr	x1, [sp, #0x370]
100512b90: f941b7e2    	ldr	x2, [sp, #0x368]
100512b94: f941b3e0    	ldr	x0, [sp, #0x360]
100512b98: 1400000a    	b	0x100512bc0 <__text+0x511bc0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.Parse
100512b9c: b27f03e0    	orr	x0, xzr, #0x2
100512ba0: b0003221    	adrp	x1, 0x100b57000 <_xpc_date_create_from_current+0x100b57000>
100512ba4: 912b6021    	add	x1, x1, #0xad8
100512ba8: b24003e2    	orr	x2, xzr, #0x1
100512bac: 97ec3571    	bl	0x100020170 <__text+0x1f170>    ; -> runtime.mallocgcTinySC2
100512bb0: d28faf63    	mov	x3, #0x7d7b             ; =32123
100512bb4: 79000003    	strh	w3, [x0]
100512bb8: b27f03e1    	orr	x1, xzr, #0x2
100512bbc: b27f03e2    	orr	x2, xzr, #0x2
100512bc0: f90083e1    	str	x1, [sp, #0x100]
100512bc4: f9007fe2    	str	x2, [sp, #0xf8]
100512bc8: f90137e0    	str	x0, [sp, #0x268]
100512bcc: 90003ae0    	adrp	x0, 0x100c6e000 <_xpc_date_create_from_current+0x100c6e000>
100512bd0: 91058000    	add	x0, x0, #0x160
100512bd4: 97ec2dbb    	bl	0x10001e2c0 <__text+0x1d2c0>    ; -> runtime.newobject
100512bd8: f90153e0    	str	x0, [sp, #0x2a0]
100512bdc: d2800500    	mov	x0, #0x28               ; =40
100512be0: d0003881    	adrp	x1, 0x100c24000 <_xpc_date_create_from_current+0x100c24000>
100512be4: 91180021    	add	x1, x1, #0x600
100512be8: b24003e2    	orr	x2, xzr, #0x1
100512bec: 97ec3295    	bl	0x10001f640 <__text+0x1e640>    ; -> runtime.mallocgcSmallScanNoHeaderSC5
100512bf0: f9407fe1    	ldr	x1, [sp, #0xf8]
100512bf4: f94083e2    	ldr	x2, [sp, #0x100]
100512bf8: a9008801    	stp	x1, x2, [x0, #0x8]
100512bfc: b00040db    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100512c00: b94c2361    	ldr	w1, [x27, #0xc20]
100512c04: 35000061    	cbnz	w1, 0x100512c10 <__text+0x511c10>
100512c08: f94137e2    	ldr	x2, [sp, #0x268]
100512c0c: 14000004    	b	0x100512c1c <__text+0x511c1c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.Parse
100512c10: 97edd454    	bl	0x100087d60 <__text+0x86d60>    ; -> runtime.gcWriteBarrier1
100512c14: f94137e2    	ldr	x2, [sp, #0x268]
100512c18: f9000322    	str	x2, [x25]
100512c1c: f9000002    	str	x2, [x0]
100512c20: 92800002    	mov	x2, #-0x1               ; =-1
100512c24: a901881f    	stp	xzr, x2, [x0, #0x18]
100512c28: aa0003e1    	mov	x1, x0
100512c2c: 90003b20    	adrp	x0, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
100512c30: 91330000    	add	x0, x0, #0xcc0
100512c34: 97f259db    	bl	0x1001a93a0 <__text+0x1a83a0>    ; -> encoding/json.NewDecoder
100512c38: f900dfe0    	str	x0, [sp, #0x1b8]
100512c3c: 97f25a21    	bl	0x1001a94c0 <__text+0x1a84c0>    ; -> encoding/json.(*Decoder).DisallowUnknownFields
100512c40: f940dfe0    	ldr	x0, [sp, #0x1b8]
100512c44: f0003121    	adrp	x1, 0x100b39000 <_xpc_date_create_from_current+0x100b39000>
100512c48: 9116a021    	add	x1, x1, #0x5a8
100512c4c: f94153e2    	ldr	x2, [sp, #0x2a0]
100512c50: 97f25a54    	bl	0x1001a95a0 <__text+0x1a85a0>    ; -> encoding/json.(*Decoder).Decode
100512c54: b4000600    	cbz	x0, 0x100512d14 <__text+0x511d14>
100512c58: 910a03fb    	add	x27, sp, #0x280
100512c5c: a9007f7f    	stp	xzr, xzr, [x27]
100512c60: b4000040    	cbz	x0, 0x100512c68 <__text+0x511c68>
100512c64: f9400400    	ldr	x0, [x0, #0x8]
100512c68: 910a03fb    	add	x27, sp, #0x280
100512c6c: a9000760    	stp	x0, x1, [x27]
100512c70: b00003e0    	adrp	x0, 0x10058f000 <_xpc_date_create_from_current+0x10058f000>
100512c74: 913a5800    	add	x0, x0, #0xe96
100512c78: b27c03e1    	orr	x1, xzr, #0x10
100512c7c: 910a03e2    	add	x2, sp, #0x280
100512c80: b24003e3    	orr	x3, xzr, #0x1
100512c84: aa0303e4    	mov	x4, x3
100512c88: 97ef7e7e    	bl	0x1000f2680 <__text+0xf1680>    ; -> fmt.errorf
100512c8c: b50001c0    	cbnz	x0, 0x100512cc4 <__text+0x511cc4>
100512c90: d503201f    	nop
100512c94: b27c03e0    	orr	x0, xzr, #0x10
100512c98: 900036e1    	adrp	x1, 0x100bee000 <_xpc_date_create_from_current+0x100bee000>
100512c9c: 91326021    	add	x1, x1, #0xc98
100512ca0: b24003e2    	orr	x2, xzr, #0x1
100512ca4: 97ec2fc7    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
100512ca8: b00003e3    	adrp	x3, 0x10058f000 <_xpc_date_create_from_current+0x10058f000>
100512cac: 913a5863    	add	x3, x3, #0xe96
100512cb0: b27c03e4    	orr	x4, xzr, #0x10
100512cb4: a9001003    	stp	x3, x4, [x0]
100512cb8: aa0003e1    	mov	x1, x0
100512cbc: 90003b20    	adrp	x0, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
100512cc0: 91328000    	add	x0, x0, #0xca0
100512cc4: 910ae3e5    	add	x5, sp, #0x2b8
100512cc8: a9007cbf    	stp	xzr, xzr, [x5]
100512ccc: a9017cbf    	stp	xzr, xzr, [x5, #0x10]
100512cd0: a9027cbf    	stp	xzr, xzr, [x5, #0x20]
100512cd4: a9037cbf    	stp	xzr, xzr, [x5, #0x30]
100512cd8: a9047cbf    	stp	xzr, xzr, [x5, #0x40]
100512cdc: a9057cbf    	stp	xzr, xzr, [x5, #0x50]
100512ce0: a9067cbf    	stp	xzr, xzr, [x5, #0x60]
100512ce4: a9077cbf    	stp	xzr, xzr, [x5, #0x70]
100512ce8: a9087cbf    	stp	xzr, xzr, [x5, #0x80]
100512cec: a9097cbf    	stp	xzr, xzr, [x5, #0x90]
100512cf0: f90050bf    	str	xzr, [x5, #0xa0]
100512cf4: aa1f03e2    	mov	x2, xzr
100512cf8: aa0003e3    	mov	x3, x0
100512cfc: aa0103e4    	mov	x4, x1
100512d00: aa1f03e0    	mov	x0, xzr
100512d04: aa1f03e1    	mov	x1, xzr
100512d08: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100512d0c: 910ac3ff    	add	sp, sp, #0x2b0
100512d10: d65f03c0    	ret
100512d14: f940dfe0    	ldr	x0, [sp, #0x1b8]
100512d18: b00031a1    	adrp	x1, 0x100b47000 <_xpc_date_create_from_current+0x100b47000>
100512d1c: 9139e021    	add	x1, x1, #0xe78
100512d20: b00040c2    	adrp	x2, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100512d24: 91120042    	add	x2, x2, #0x480
100512d28: 97f25a1e    	bl	0x1001a95a0 <__text+0x1a85a0>    ; -> encoding/json.(*Decoder).Decode
100512d2c: 90003e9b    	adrp	x27, 0x100ce2000 <_xpc_date_create_from_current+0x100ce2000>
100512d30: 9101037b    	add	x27, x27, #0x40
100512d34: a9400b63    	ldp	x3, x2, [x27]
100512d38: eb03001f    	cmp	x0, x3
100512d3c: 540000e1    	b.ne	0x100512d58 <__text+0x511d58>
100512d40: f900dbe1    	str	x1, [sp, #0x1b0]
100512d44: f9007be0    	str	x0, [sp, #0xf0]
100512d48: 97ec089a    	bl	0x100014fb0 <__text+0x13fb0>    ; -> runtime.ifaceeq
100512d4c: 37000a20    	tbnz	w0, #0x0, 0x100512e90 <__text+0x511e90>
100512d50: f9407be0    	ldr	x0, [sp, #0xf0]
100512d54: f940dbe1    	ldr	x1, [sp, #0x1b0]
100512d58: b4000600    	cbz	x0, 0x100512e18 <__text+0x511e18>
100512d5c: 9109c3fb    	add	x27, sp, #0x270
100512d60: a9007f7f    	stp	xzr, xzr, [x27]
100512d64: b4000040    	cbz	x0, 0x100512d6c <__text+0x511d6c>
100512d68: f9400400    	ldr	x0, [x0, #0x8]
100512d6c: 9109c3fb    	add	x27, sp, #0x270
100512d70: a9000760    	stp	x0, x1, [x27]
100512d74: b0000460    	adrp	x0, 0x10059f000 <_xpc_date_create_from_current+0x10059f000>
100512d78: 91048800    	add	x0, x0, #0x122
100512d7c: d2800441    	mov	x1, #0x22               ; =34
100512d80: 9109c3e2    	add	x2, sp, #0x270
100512d84: b24003e3    	orr	x3, xzr, #0x1
100512d88: aa0303e4    	mov	x4, x3
100512d8c: 97ef7e3d    	bl	0x1000f2680 <__text+0xf1680>    ; -> fmt.errorf
100512d90: b50001c0    	cbnz	x0, 0x100512dc8 <__text+0x511dc8>
100512d94: d503201f    	nop
100512d98: b27c03e0    	orr	x0, xzr, #0x10
100512d9c: 900036e1    	adrp	x1, 0x100bee000 <_xpc_date_create_from_current+0x100bee000>
100512da0: 91326021    	add	x1, x1, #0xc98
100512da4: b24003e2    	orr	x2, xzr, #0x1
100512da8: 97ec2f86    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
100512dac: b0000463    	adrp	x3, 0x10059f000 <_xpc_date_create_from_current+0x10059f000>
100512db0: 91048863    	add	x3, x3, #0x122
100512db4: d2800444    	mov	x4, #0x22               ; =34
100512db8: a9001003    	stp	x3, x4, [x0]
100512dbc: aa0003e1    	mov	x1, x0
100512dc0: 90003b20    	adrp	x0, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
100512dc4: 91328000    	add	x0, x0, #0xca0
100512dc8: 910ae3e5    	add	x5, sp, #0x2b8
100512dcc: a9007cbf    	stp	xzr, xzr, [x5]
100512dd0: a9017cbf    	stp	xzr, xzr, [x5, #0x10]
100512dd4: a9027cbf    	stp	xzr, xzr, [x5, #0x20]
100512dd8: a9037cbf    	stp	xzr, xzr, [x5, #0x30]
100512ddc: a9047cbf    	stp	xzr, xzr, [x5, #0x40]
100512de0: a9057cbf    	stp	xzr, xzr, [x5, #0x50]
100512de4: a9067cbf    	stp	xzr, xzr, [x5, #0x60]
100512de8: a9077cbf    	stp	xzr, xzr, [x5, #0x70]
100512dec: a9087cbf    	stp	xzr, xzr, [x5, #0x80]
100512df0: a9097cbf    	stp	xzr, xzr, [x5, #0x90]
100512df4: f90050bf    	str	xzr, [x5, #0xa0]
100512df8: aa1f03e2    	mov	x2, xzr
100512dfc: aa0003e3    	mov	x3, x0
100512e00: aa0103e4    	mov	x4, x1
100512e04: aa1f03e0    	mov	x0, xzr
100512e08: aa1f03e1    	mov	x1, xzr
100512e0c: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100512e10: 910ac3ff    	add	sp, sp, #0x2b0
100512e14: d65f03c0    	ret
100512e18: b27c03e0    	orr	x0, xzr, #0x10
100512e1c: 900036e1    	adrp	x1, 0x100bee000 <_xpc_date_create_from_current+0x100bee000>
100512e20: 91326021    	add	x1, x1, #0xc98
100512e24: b24003e2    	orr	x2, xzr, #0x1
100512e28: 97ec2f66    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
100512e2c: d0000463    	adrp	x3, 0x1005a0000 <_xpc_date_create_from_current+0x1005a0000>
100512e30: 91282863    	add	x3, x3, #0xa0a
100512e34: d2800484    	mov	x4, #0x24               ; =36
100512e38: a9001003    	stp	x3, x4, [x0]
100512e3c: 910ae3e3    	add	x3, sp, #0x2b8
100512e40: a9007c7f    	stp	xzr, xzr, [x3]
100512e44: a9017c7f    	stp	xzr, xzr, [x3, #0x10]
100512e48: a9027c7f    	stp	xzr, xzr, [x3, #0x20]
100512e4c: a9037c7f    	stp	xzr, xzr, [x3, #0x30]
100512e50: a9047c7f    	stp	xzr, xzr, [x3, #0x40]
100512e54: a9057c7f    	stp	xzr, xzr, [x3, #0x50]
100512e58: a9067c7f    	stp	xzr, xzr, [x3, #0x60]
100512e5c: a9077c7f    	stp	xzr, xzr, [x3, #0x70]
100512e60: a9087c7f    	stp	xzr, xzr, [x3, #0x80]
100512e64: a9097c7f    	stp	xzr, xzr, [x3, #0x90]
100512e68: f900507f    	str	xzr, [x3, #0xa0]
100512e6c: aa1f03e1    	mov	x1, xzr
100512e70: aa1f03e2    	mov	x2, xzr
100512e74: 90003b23    	adrp	x3, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
100512e78: 91328063    	add	x3, x3, #0xca0
100512e7c: aa0003e4    	mov	x4, x0
100512e80: aa1f03e0    	mov	x0, xzr
100512e84: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100512e88: 910ac3ff    	add	sp, sp, #0x2b0
100512e8c: d65f03c0    	ret
100512e90: 910023e1    	add	x1, sp, #0x8
100512e94: f94153e2    	ldr	x2, [sp, #0x2a0]
100512e98: b24007f8    	orr	x24, xzr, #0x3
100512e9c: acc14450    	ldp	q16, q17, [x2], #0x20
100512ea0: ac814430    	stp	q16, q17, [x1], #0x20
100512ea4: acc14450    	ldp	q16, q17, [x2], #0x20
100512ea8: ac814430    	stp	q16, q17, [x1], #0x20
100512eac: d1000718    	sub	x24, x24, #0x1
100512eb0: b5ffff78    	cbnz	x24, 0x100512e9c <__text+0x511e9c>
100512eb4: ad404450    	ldp	q16, q17, [x2]
100512eb8: ad004430    	stp	q16, q17, [x1]
100512ebc: 910703e0    	add	x0, sp, #0x1c0
100512ec0: 94000050    	bl	0x100513000 <__text+0x512000>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.applyRaw
100512ec4: 910023e1    	add	x1, sp, #0x8
100512ec8: 910703e2    	add	x2, sp, #0x1c0
100512ecc: ad404450    	ldp	q16, q17, [x2]
100512ed0: ad004430    	stp	q16, q17, [x1]
100512ed4: ad414450    	ldp	q16, q17, [x2, #0x20]
100512ed8: ad014430    	stp	q16, q17, [x1, #0x20]
100512edc: ad424450    	ldp	q16, q17, [x2, #0x40]
100512ee0: ad024430    	stp	q16, q17, [x1, #0x40]
100512ee4: ad434450    	ldp	q16, q17, [x2, #0x60]
100512ee8: ad034430    	stp	q16, q17, [x1, #0x60]
100512eec: ad444450    	ldp	q16, q17, [x2, #0x80]
100512ef0: ad044430    	stp	q16, q17, [x1, #0x80]
100512ef4: f9405059    	ldr	x25, [x2, #0xa0]
100512ef8: f9005039    	str	x25, [x1, #0xa0]
100512efc: 940000c1    	bl	0x100513200 <__text+0x512200>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.Config.Validate
100512f00: b40002a0    	cbz	x0, 0x100512f54 <__text+0x511f54>
100512f04: 910ae3e5    	add	x5, sp, #0x2b8
100512f08: a9007cbf    	stp	xzr, xzr, [x5]
100512f0c: a9017cbf    	stp	xzr, xzr, [x5, #0x10]
100512f10: a9027cbf    	stp	xzr, xzr, [x5, #0x20]
100512f14: a9037cbf    	stp	xzr, xzr, [x5, #0x30]
100512f18: a9047cbf    	stp	xzr, xzr, [x5, #0x40]
100512f1c: a9057cbf    	stp	xzr, xzr, [x5, #0x50]
100512f20: a9067cbf    	stp	xzr, xzr, [x5, #0x60]
100512f24: a9077cbf    	stp	xzr, xzr, [x5, #0x70]
100512f28: a9087cbf    	stp	xzr, xzr, [x5, #0x80]
100512f2c: a9097cbf    	stp	xzr, xzr, [x5, #0x90]
100512f30: f90050bf    	str	xzr, [x5, #0xa0]
100512f34: aa1f03e2    	mov	x2, xzr
100512f38: aa0003e3    	mov	x3, x0
100512f3c: aa0103e4    	mov	x4, x1
100512f40: aa1f03e0    	mov	x0, xzr
100512f44: aa1f03e1    	mov	x1, xzr
100512f48: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100512f4c: 910ac3ff    	add	sp, sp, #0x2b0
100512f50: d65f03c0    	ret
100512f54: b0003ac0    	adrp	x0, 0x100c6b000 <_xpc_date_create_from_current+0x100c6b000>
100512f58: 911d6000    	add	x0, x0, #0x758
100512f5c: 910703e1    	add	x1, sp, #0x1c0
100512f60: 97ec1e04    	bl	0x10001a770 <__text+0x19770>    ; -> runtime.convT
100512f64: 90003b22    	adrp	x2, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
100512f68: 91338042    	add	x2, x2, #0xce0
100512f6c: b0003f03    	adrp	x3, 0x100cf3000 <_xpc_date_create_from_current+0x100cf3000>
100512f70: 91218063    	add	x3, x3, #0x860
100512f74: 910a43fb    	add	x27, sp, #0x290
100512f78: a9000f62    	stp	x2, x3, [x27]
100512f7c: aa0003e1    	mov	x1, x0
100512f80: 910a43e2    	add	x2, sp, #0x290
100512f84: b24003e3    	orr	x3, xzr, #0x1
100512f88: aa0303e4    	mov	x4, x3
100512f8c: b0003ac0    	adrp	x0, 0x100c6b000 <_xpc_date_create_from_current+0x100c6b000>
100512f90: 911d6000    	add	x0, x0, #0x758
100512f94: 97f196db    	bl	0x100178b00 <__text+0x177b00>    ; -> encoding/json/v2.Marshal
100512f98: 910ae3e5    	add	x5, sp, #0x2b8
100512f9c: 910703e6    	add	x6, sp, #0x1c0
100512fa0: ad4044d0    	ldp	q16, q17, [x6]
100512fa4: ad0044b0    	stp	q16, q17, [x5]
100512fa8: ad4144d0    	ldp	q16, q17, [x6, #0x20]
100512fac: ad0144b0    	stp	q16, q17, [x5, #0x20]
100512fb0: ad4244d0    	ldp	q16, q17, [x6, #0x40]
100512fb4: ad0244b0    	stp	q16, q17, [x5, #0x40]
100512fb8: ad4344d0    	ldp	q16, q17, [x6, #0x60]
100512fbc: ad0344b0    	stp	q16, q17, [x5, #0x60]
100512fc0: ad4444d0    	ldp	q16, q17, [x6, #0x80]
100512fc4: ad0444b0    	stp	q16, q17, [x5, #0x80]
100512fc8: f94050d9    	ldr	x25, [x6, #0xa0]
100512fcc: f90050b9    	str	x25, [x5, #0xa0]
100512fd0: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100512fd4: 910ac3ff    	add	sp, sp, #0x2b0
100512fd8: d65f03c0    	ret
100512fdc: a90b07e0    	stp	x0, x1, [sp, #0xb0]
100512fe0: f90063e2    	str	x2, [sp, #0xc0]
100512fe4: aa1e03e3    	mov	x3, x30
100512fe8: 97edcbd2    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
100512fec: a94b07e0    	ldp	x0, x1, [sp, #0xb0]
100512ff0: f94063e2    	ldr	x2, [sp, #0xc0]
100512ff4: 17fffeab    	b	0x100512aa0 <__text+0x511aa0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.Parse
		...
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.applyRaw
RANGE: 0x100513000-0x100513200
===============================================================

0000000100001000 <__text>:
100513000: f9400b90    	ldr	x16, [x28, #0x10]
100513004: eb3063ff    	cmp	sp, x16
100513008: 54000ec9    	b.ls	0x1005131e0 <__text+0x5121e0>
10051300c: f81e0ffe    	str	x30, [sp, #-0x20]!
100513010: f81f83fd    	stur	x29, [sp, #-0x8]
100513014: d10023fd    	sub	x29, sp, #0x8
100513018: f94017e2    	ldr	x2, [sp, #0x28]
10051301c: b4000062    	cbz	x2, 0x100513028 <__text+0x512028>
100513020: 39400042    	ldrb	w2, [x2]
100513024: 39000002    	strb	w2, [x0]
100513028: f9401be2    	ldr	x2, [sp, #0x30]
10051302c: b4000062    	cbz	x2, 0x100513038 <__text+0x512038>
100513030: 39400042    	ldrb	w2, [x2]
100513034: 39000402    	strb	w2, [x0, #0x1]
100513038: f9401fe2    	ldr	x2, [sp, #0x38]
10051303c: b4000062    	cbz	x2, 0x100513048 <__text+0x512048>
100513040: f9400042    	ldr	x2, [x2]
100513044: f9000402    	str	x2, [x0, #0x8]
100513048: f94023e2    	ldr	x2, [sp, #0x40]
10051304c: b4000062    	cbz	x2, 0x100513058 <__text+0x512058>
100513050: f9400042    	ldr	x2, [x2]
100513054: f9000802    	str	x2, [x0, #0x10]
100513058: f94027e2    	ldr	x2, [sp, #0x48]
10051305c: b4000062    	cbz	x2, 0x100513068 <__text+0x512068>
100513060: f9400042    	ldr	x2, [x2]
100513064: f9000c02    	str	x2, [x0, #0x18]
100513068: f9402be2    	ldr	x2, [sp, #0x50]
10051306c: b4000062    	cbz	x2, 0x100513078 <__text+0x512078>
100513070: f9400042    	ldr	x2, [x2]
100513074: f9001002    	str	x2, [x0, #0x20]
100513078: f9402fe2    	ldr	x2, [sp, #0x58]
10051307c: b4000062    	cbz	x2, 0x100513088 <__text+0x512088>
100513080: f9400042    	ldr	x2, [x2]
100513084: f9001402    	str	x2, [x0, #0x28]
100513088: f94033e2    	ldr	x2, [sp, #0x60]
10051308c: b4000062    	cbz	x2, 0x100513098 <__text+0x512098>
100513090: f9400042    	ldr	x2, [x2]
100513094: f9001802    	str	x2, [x0, #0x30]
100513098: f94037e2    	ldr	x2, [sp, #0x68]
10051309c: b4000062    	cbz	x2, 0x1005130a8 <__text+0x5120a8>
1005130a0: f9400042    	ldr	x2, [x2]
1005130a4: f9001c02    	str	x2, [x0, #0x38]
1005130a8: f9403be2    	ldr	x2, [sp, #0x70]
1005130ac: b4000062    	cbz	x2, 0x1005130b8 <__text+0x5120b8>
1005130b0: f9400042    	ldr	x2, [x2]
1005130b4: f9002002    	str	x2, [x0, #0x40]
1005130b8: f9403fe2    	ldr	x2, [sp, #0x78]
1005130bc: b4000062    	cbz	x2, 0x1005130c8 <__text+0x5120c8>
1005130c0: f9400042    	ldr	x2, [x2]
1005130c4: f9002402    	str	x2, [x0, #0x48]
1005130c8: f94043e2    	ldr	x2, [sp, #0x80]
1005130cc: b4000062    	cbz	x2, 0x1005130d8 <__text+0x5120d8>
1005130d0: f9400042    	ldr	x2, [x2]
1005130d4: f9002802    	str	x2, [x0, #0x50]
1005130d8: f94047e2    	ldr	x2, [sp, #0x88]
1005130dc: b4000062    	cbz	x2, 0x1005130e8 <__text+0x5120e8>
1005130e0: f9400042    	ldr	x2, [x2]
1005130e4: f9002c02    	str	x2, [x0, #0x58]
1005130e8: f9404be2    	ldr	x2, [sp, #0x90]
1005130ec: b4000062    	cbz	x2, 0x1005130f8 <__text+0x5120f8>
1005130f0: f9400042    	ldr	x2, [x2]
1005130f4: f9003002    	str	x2, [x0, #0x60]
1005130f8: f9404fe2    	ldr	x2, [sp, #0x98]
1005130fc: b4000062    	cbz	x2, 0x100513108 <__text+0x512108>
100513100: f9400042    	ldr	x2, [x2]
100513104: f9003402    	str	x2, [x0, #0x68]
100513108: f94053e2    	ldr	x2, [sp, #0xa0]
10051310c: b4000062    	cbz	x2, 0x100513118 <__text+0x512118>
100513110: f9400042    	ldr	x2, [x2]
100513114: f9003802    	str	x2, [x0, #0x70]
100513118: f94057e2    	ldr	x2, [sp, #0xa8]
10051311c: b4000062    	cbz	x2, 0x100513128 <__text+0x512128>
100513120: 39400042    	ldrb	w2, [x2]
100513124: 3901e002    	strb	w2, [x0, #0x78]
100513128: f90087e0    	str	x0, [sp, #0x108]
10051312c: f9405be2    	ldr	x2, [sp, #0xb0]
100513130: b40001c2    	cbz	x2, 0x100513168 <__text+0x512168>
100513134: a9400440    	ldp	x0, x1, [x2]
100513138: 97efce9a    	bl	0x100106ba0 <__text+0x105ba0>    ; -> strings.TrimSpace
10051313c: 97efcb81    	bl	0x100105f40 <__text+0x104f40>    ; -> strings.ToLower
100513140: f94087e2    	ldr	x2, [sp, #0x108]
100513144: f9004441    	str	x1, [x2, #0x88]
100513148: 900040db    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
10051314c: b94c2363    	ldr	w3, [x27, #0xc20]
100513150: 34000083    	cbz	w3, 0x100513160 <__text+0x512160>
100513154: f9404043    	ldr	x3, [x2, #0x80]
100513158: 97edd306    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
10051315c: a9000f20    	stp	x0, x3, [x25]
100513160: f9004040    	str	x0, [x2, #0x80]
100513164: aa0203e0    	mov	x0, x2
100513168: f9405fe2    	ldr	x2, [sp, #0xb8]
10051316c: b40001a2    	cbz	x2, 0x1005131a0 <__text+0x5121a0>
100513170: a9400440    	ldp	x0, x1, [x2]
100513174: 97efce8b    	bl	0x100106ba0 <__text+0x105ba0>    ; -> strings.TrimSpace
100513178: f94087e2    	ldr	x2, [sp, #0x108]
10051317c: f9004c41    	str	x1, [x2, #0x98]
100513180: 900040db    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100513184: b94c2363    	ldr	w3, [x27, #0xc20]
100513188: 34000083    	cbz	w3, 0x100513198 <__text+0x512198>
10051318c: f9404841    	ldr	x1, [x2, #0x90]
100513190: 97edd2f8    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
100513194: a9000720    	stp	x0, x1, [x25]
100513198: f9004840    	str	x0, [x2, #0x90]
10051319c: aa0203e0    	mov	x0, x2
1005131a0: f94063e1    	ldr	x1, [sp, #0xc0]
1005131a4: b4000181    	cbz	x1, 0x1005131d4 <__text+0x5121d4>
1005131a8: f9400020    	ldr	x0, [x1]
1005131ac: 940003f9    	bl	0x100514190 <__text+0x513190>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.cloneHeaders
1005131b0: f94087e1    	ldr	x1, [sp, #0x108]
1005131b4: 3980003b    	ldrsb	x27, [x1]
1005131b8: 900040db    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
1005131bc: b94c2362    	ldr	w2, [x27, #0xc20]
1005131c0: 34000082    	cbz	w2, 0x1005131d0 <__text+0x5121d0>
1005131c4: f9405022    	ldr	x2, [x1, #0xa0]
1005131c8: 97edd2ea    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
1005131cc: a9000b20    	stp	x0, x2, [x25]
1005131d0: f9005020    	str	x0, [x1, #0xa0]
1005131d4: f85f83fd    	ldur	x29, [sp, #-0x8]
1005131d8: f84207fe    	ldr	x30, [sp], #0x20
1005131dc: d65f03c0    	ret
1005131e0: f90077e0    	str	x0, [sp, #0xe8]
1005131e4: aa1e03e3    	mov	x3, x30
1005131e8: 97edcb52    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
1005131ec: f94077e0    	ldr	x0, [sp, #0xe8]
1005131f0: 17ffff84    	b	0x100513000 <__text+0x512000>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.applyRaw
		...
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.Config.Validate
RANGE: 0x100513200-0x100513b60
===============================================================

0000000100001000 <__text>:
100513200: f9400b90    	ldr	x16, [x28, #0x10]
100513204: d10a43f1    	sub	x17, sp, #0x290
100513208: eb10023f    	cmp	x17, x16
10051320c: 540049e9    	b.ls	0x100513b48 <__text+0x512b48>
100513210: d10c43f4    	sub	x20, sp, #0x310
100513214: a93ffa9d    	stp	x29, x30, [x20, #-0x8]
100513218: 9100029f    	mov	sp, x20
10051321c: d10023fd    	sub	x29, sp, #0x8
100513220: 910923e0    	add	x0, sp, #0x248
100513224: a9007c1f    	stp	xzr, xzr, [x0]
100513228: a9017c1f    	stp	xzr, xzr, [x0, #0x10]
10051322c: a9027c1f    	stp	xzr, xzr, [x0, #0x20]
100513230: 910603e0    	add	x0, sp, #0x180
100513234: b24007e1    	orr	x1, xzr, #0x3
100513238: a8817c1f    	stp	xzr, xzr, [x0], #0x10
10051323c: a8817c1f    	stp	xzr, xzr, [x0], #0x10
100513240: a8817c1f    	stp	xzr, xzr, [x0], #0x10
100513244: a8817c1f    	stp	xzr, xzr, [x0], #0x10
100513248: d1000421    	sub	x1, x1, #0x1
10051324c: b5ffff61    	cbnz	x1, 0x100513238 <__text+0x512238>
100513250: f900001f    	str	xzr, [x0]
100513254: b201c3e0    	mov	x0, #-0x7f7f7f7f7f7f7f80 ; =-9187201950435737472
100513258: f900c3e0    	str	x0, [sp, #0x180]
10051325c: 910603e0    	add	x0, sp, #0x180
100513260: f9012fe0    	str	x0, [sp, #0x258]
100513264: 97edb9cb    	bl	0x100081990 <__text+0x80990>    ; -> runtime.rand
100513268: f9012be0    	str	x0, [sp, #0x250]
10051326c: f94193e0    	ldr	x0, [sp, #0x320]
100513270: f90027e0    	str	x0, [sp, #0x48]
100513274: d0003380    	adrp	x0, 0x100b85000 <_xpc_date_create_from_current+0x100b85000>
100513278: 911c0000    	add	x0, x0, #0x700
10051327c: 910923e1    	add	x1, sp, #0x248
100513280: 90000402    	adrp	x2, 0x100593000 <_xpc_date_create_from_current+0x100593000>
100513284: 91028042    	add	x2, x2, #0xa0
100513288: d2800283    	mov	x3, #0x14               ; =20
10051328c: 97ebe429    	bl	0x10000c330 <__text+0xb330>    ; -> runtime.mapassign_faststr
100513290: f94027e1    	ldr	x1, [sp, #0x48]
100513294: f9000001    	str	x1, [x0]
100513298: f94197e0    	ldr	x0, [sp, #0x328]
10051329c: f90027e0    	str	x0, [sp, #0x48]
1005132a0: d0003380    	adrp	x0, 0x100b85000 <_xpc_date_create_from_current+0x100b85000>
1005132a4: 911c0000    	add	x0, x0, #0x700
1005132a8: 910923e1    	add	x1, sp, #0x248
1005132ac: b0000422    	adrp	x2, 0x100598000 <_xpc_date_create_from_current+0x100598000>
1005132b0: 911bfc42    	add	x2, x2, #0x6ff
1005132b4: d2800363    	mov	x3, #0x1b               ; =27
1005132b8: 97ebe41e    	bl	0x10000c330 <__text+0xb330>    ; -> runtime.mapassign_faststr
1005132bc: f94027e1    	ldr	x1, [sp, #0x48]
1005132c0: f9000001    	str	x1, [x0]
1005132c4: f9419be0    	ldr	x0, [sp, #0x330]
1005132c8: f90027e0    	str	x0, [sp, #0x48]
1005132cc: d0003380    	adrp	x0, 0x100b85000 <_xpc_date_create_from_current+0x100b85000>
1005132d0: 911c0000    	add	x0, x0, #0x700
1005132d4: 910923e1    	add	x1, sp, #0x248
1005132d8: 90000422    	adrp	x2, 0x100597000 <_xpc_date_create_from_current+0x100597000>
1005132dc: 912b6042    	add	x2, x2, #0xad8
1005132e0: d2800343    	mov	x3, #0x1a               ; =26
1005132e4: 97ebe413    	bl	0x10000c330 <__text+0xb330>    ; -> runtime.mapassign_faststr
1005132e8: f94027e1    	ldr	x1, [sp, #0x48]
1005132ec: f9000001    	str	x1, [x0]
1005132f0: f9419fe0    	ldr	x0, [sp, #0x338]
1005132f4: f90027e0    	str	x0, [sp, #0x48]
1005132f8: d0003380    	adrp	x0, 0x100b85000 <_xpc_date_create_from_current+0x100b85000>
1005132fc: 911c0000    	add	x0, x0, #0x700
100513300: 910923e1    	add	x1, sp, #0x248
100513304: 90000442    	adrp	x2, 0x10059b000 <_xpc_date_create_from_current+0x10059b000>
100513308: 910bec42    	add	x2, x2, #0x2fb
10051330c: b27f0fe3    	orr	x3, xzr, #0x1e
100513310: 97ebe408    	bl	0x10000c330 <__text+0xb330>    ; -> runtime.mapassign_faststr
100513314: f94027e1    	ldr	x1, [sp, #0x48]
100513318: f9000001    	str	x1, [x0]
10051331c: f941bfe0    	ldr	x0, [sp, #0x378]
100513320: f90027e0    	str	x0, [sp, #0x48]
100513324: d0003380    	adrp	x0, 0x100b85000 <_xpc_date_create_from_current+0x100b85000>
100513328: 911c0000    	add	x0, x0, #0x700
10051332c: 910923e1    	add	x1, sp, #0x248
100513330: b0000462    	adrp	x2, 0x1005a0000 <_xpc_date_create_from_current+0x1005a0000>
100513334: 9128b842    	add	x2, x2, #0xa2e
100513338: d2800483    	mov	x3, #0x24               ; =36
10051333c: 97ebe3fd    	bl	0x10000c330 <__text+0xb330>    ; -> runtime.mapassign_faststr
100513340: f94027e1    	ldr	x1, [sp, #0x48]
100513344: f9000001    	str	x1, [x0]
100513348: f941c3e0    	ldr	x0, [sp, #0x380]
10051334c: f90027e0    	str	x0, [sp, #0x48]
100513350: d0003380    	adrp	x0, 0x100b85000 <_xpc_date_create_from_current+0x100b85000>
100513354: 911c0000    	add	x0, x0, #0x700
100513358: 910923e1    	add	x1, sp, #0x248
10051335c: f0000422    	adrp	x2, 0x10059a000 <_xpc_date_create_from_current+0x10059a000>
100513360: 910f5842    	add	x2, x2, #0x3d6
100513364: d28003a3    	mov	x3, #0x1d               ; =29
100513368: 97ebe3f2    	bl	0x10000c330 <__text+0xb330>    ; -> runtime.mapassign_faststr
10051336c: f94027e1    	ldr	x1, [sp, #0x48]
100513370: f9000001    	str	x1, [x0]
100513374: f941c7e0    	ldr	x0, [sp, #0x388]
100513378: f90027e0    	str	x0, [sp, #0x48]
10051337c: d0003380    	adrp	x0, 0x100b85000 <_xpc_date_create_from_current+0x100b85000>
100513380: 911c0000    	add	x0, x0, #0x700
100513384: 910923e1    	add	x1, sp, #0x248
100513388: b0000402    	adrp	x2, 0x100594000 <_xpc_date_create_from_current+0x100594000>
10051338c: 91199c42    	add	x2, x2, #0x667
100513390: d28002c3    	mov	x3, #0x16               ; =22
100513394: 97ebe3e7    	bl	0x10000c330 <__text+0xb330>    ; -> runtime.mapassign_faststr
100513398: f94027e1    	ldr	x1, [sp, #0x48]
10051339c: f9000001    	str	x1, [x0]
1005133a0: 9109e3e2    	add	x2, sp, #0x278
1005133a4: a9007c5f    	stp	xzr, xzr, [x2]
1005133a8: a9017c5f    	stp	xzr, xzr, [x2, #0x10]
1005133ac: a9027c5f    	stp	xzr, xzr, [x2, #0x20]
1005133b0: a9037c5f    	stp	xzr, xzr, [x2, #0x30]
1005133b4: a9047c5f    	stp	xzr, xzr, [x2, #0x40]
1005133b8: a9057c5f    	stp	xzr, xzr, [x2, #0x50]
1005133bc: d0003380    	adrp	x0, 0x100b85000 <_xpc_date_create_from_current+0x100b85000>
1005133c0: 911c0000    	add	x0, x0, #0x700
1005133c4: 910923e1    	add	x1, sp, #0x248
1005133c8: 97ec3afe    	bl	0x100021fc0 <__text+0x20fc0>    ; -> runtime.mapIterStart
1005133cc: 14000003    	b	0x1005133d8 <__text+0x5123d8>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.Config.Validate
1005133d0: 9109e3e0    	add	x0, sp, #0x278
1005133d4: 97ec3b17    	bl	0x100022030 <__text+0x21030>    ; -> runtime.mapIterNext
1005133d8: 9109e3fb    	add	x27, sp, #0x278
1005133dc: a9401363    	ldp	x3, x4, [x27]
1005133e0: b4000443    	cbz	x3, 0x100513468 <__text+0x512468>
1005133e4: a9400460    	ldp	x0, x1, [x3]
1005133e8: f9400082    	ldr	x2, [x4]
1005133ec: f138405f    	cmp	x2, #0xe10
1005133f0: 54ffff09    	b.ls	0x1005133d0 <__text+0x5123d0>
1005133f4: a9177fff    	stp	xzr, xzr, [sp, #0x170]
1005133f8: 97edacda    	bl	0x10007e760 <__text+0x7d760>    ; -> runtime.convTstring
1005133fc: d00035c2    	adrp	x2, 0x100bcd000 <_xpc_date_create_from_current+0x100bcd000>
100513400: 91114042    	add	x2, x2, #0x450
100513404: a91703e2    	stp	x2, x0, [sp, #0x170]
100513408: 90000440    	adrp	x0, 0x10059b000 <_xpc_date_create_from_current+0x10059b000>
10051340c: 910c6400    	add	x0, x0, #0x319
100513410: b27f0fe1    	orr	x1, xzr, #0x1e
100513414: 9105c3e2    	add	x2, sp, #0x170
100513418: b24003e3    	orr	x3, xzr, #0x1
10051341c: aa0303e4    	mov	x4, x3
100513420: 97ef7c98    	bl	0x1000f2680 <__text+0xf1680>    ; -> fmt.errorf
100513424: b50001c0    	cbnz	x0, 0x10051345c <__text+0x51245c>
100513428: d503201f    	nop
10051342c: b27c03e0    	orr	x0, xzr, #0x10
100513430: f00036c1    	adrp	x1, 0x100bee000 <_xpc_date_create_from_current+0x100bee000>
100513434: 91326021    	add	x1, x1, #0xc98
100513438: b24003e2    	orr	x2, xzr, #0x1
10051343c: 97ec2de1    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
100513440: 90000443    	adrp	x3, 0x10059b000 <_xpc_date_create_from_current+0x10059b000>
100513444: 910c6463    	add	x3, x3, #0x319
100513448: b27f0fe4    	orr	x4, xzr, #0x1e
10051344c: a9001003    	stp	x3, x4, [x0]
100513450: aa0003e1    	mov	x1, x0
100513454: f0003b00    	adrp	x0, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
100513458: 91328000    	add	x0, x0, #0xca0
10051345c: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100513460: 910c43ff    	add	sp, sp, #0x310
100513464: d65f03c0    	ret
100513468: 910c83fb    	add	x27, sp, #0x320
10051346c: a9401363    	ldp	x3, x4, [x27]
100513470: b4000be3    	cbz	x3, 0x1005135ec <__text+0x5125ec>
100513474: b4000bc4    	cbz	x4, 0x1005135ec <__text+0x5125ec>
100513478: f941a3e3    	ldr	x3, [sp, #0x340]
10051347c: f102007f    	cmp	x3, #0x80
100513480: 54000988    	b.hi	0x1005135b0 <__text+0x5125b0>
100513484: 910503e0    	add	x0, sp, #0x140
100513488: a9007c1f    	stp	xzr, xzr, [x0]
10051348c: a9017c1f    	stp	xzr, xzr, [x0, #0x10]
100513490: a9027c1f    	stp	xzr, xzr, [x0, #0x20]
100513494: 9101e3e0    	add	x0, sp, #0x78
100513498: b24007e1    	orr	x1, xzr, #0x3
10051349c: a8817c1f    	stp	xzr, xzr, [x0], #0x10
1005134a0: a8817c1f    	stp	xzr, xzr, [x0], #0x10
1005134a4: a8817c1f    	stp	xzr, xzr, [x0], #0x10
1005134a8: a8817c1f    	stp	xzr, xzr, [x0], #0x10
1005134ac: d1000421    	sub	x1, x1, #0x1
1005134b0: b5ffff61    	cbnz	x1, 0x10051349c <__text+0x51249c>
1005134b4: f900001f    	str	xzr, [x0]
1005134b8: b201c3e0    	mov	x0, #-0x7f7f7f7f7f7f7f80 ; =-9187201950435737472
1005134bc: f9003fe0    	str	x0, [sp, #0x78]
1005134c0: 9101e3e0    	add	x0, sp, #0x78
1005134c4: f900abe0    	str	x0, [sp, #0x150]
1005134c8: 97edb932    	bl	0x100081990 <__text+0x80990>    ; -> runtime.rand
1005134cc: f900a7e0    	str	x0, [sp, #0x148]
1005134d0: f941afe0    	ldr	x0, [sp, #0x358]
1005134d4: f90027e0    	str	x0, [sp, #0x48]
1005134d8: d0003380    	adrp	x0, 0x100b85000 <_xpc_date_create_from_current+0x100b85000>
1005134dc: 911c0000    	add	x0, x0, #0x700
1005134e0: 910503e1    	add	x1, sp, #0x140
1005134e4: 90000402    	adrp	x2, 0x100593000 <_xpc_date_create_from_current+0x100593000>
1005134e8: 912ff442    	add	x2, x2, #0xbfd
1005134ec: d28002a3    	mov	x3, #0x15               ; =21
1005134f0: 97ebe390    	bl	0x10000c330 <__text+0xb330>    ; -> runtime.mapassign_faststr
1005134f4: f94027e1    	ldr	x1, [sp, #0x48]
1005134f8: f9000001    	str	x1, [x0]
1005134fc: f941b3e0    	ldr	x0, [sp, #0x360]
100513500: f90027e0    	str	x0, [sp, #0x48]
100513504: d0003380    	adrp	x0, 0x100b85000 <_xpc_date_create_from_current+0x100b85000>
100513508: 911c0000    	add	x0, x0, #0x700
10051350c: 910503e1    	add	x1, sp, #0x140
100513510: 90000402    	adrp	x2, 0x100593000 <_xpc_date_create_from_current+0x100593000>
100513514: 9102d042    	add	x2, x2, #0xb4
100513518: d2800283    	mov	x3, #0x14               ; =20
10051351c: 97ebe385    	bl	0x10000c330 <__text+0xb330>    ; -> runtime.mapassign_faststr
100513520: f94027e1    	ldr	x1, [sp, #0x48]
100513524: f9000001    	str	x1, [x0]
100513528: f941b7e0    	ldr	x0, [sp, #0x368]
10051352c: f90027e0    	str	x0, [sp, #0x48]
100513530: d0003380    	adrp	x0, 0x100b85000 <_xpc_date_create_from_current+0x100b85000>
100513534: 911c0000    	add	x0, x0, #0x700
100513538: 910503e1    	add	x1, sp, #0x140
10051353c: f0000422    	adrp	x2, 0x10059a000 <_xpc_date_create_from_current+0x10059a000>
100513540: 910fcc42    	add	x2, x2, #0x3f3
100513544: d28003a3    	mov	x3, #0x1d               ; =29
100513548: 97ebe37a    	bl	0x10000c330 <__text+0xb330>    ; -> runtime.mapassign_faststr
10051354c: f94027e1    	ldr	x1, [sp, #0x48]
100513550: f9000001    	str	x1, [x0]
100513554: f941bbe0    	ldr	x0, [sp, #0x370]
100513558: f90027e0    	str	x0, [sp, #0x48]
10051355c: d0003380    	adrp	x0, 0x100b85000 <_xpc_date_create_from_current+0x100b85000>
100513560: 911c0000    	add	x0, x0, #0x700
100513564: 910503e1    	add	x1, sp, #0x140
100513568: f0000402    	adrp	x2, 0x100596000 <_xpc_date_create_from_current+0x100596000>
10051356c: 91069442    	add	x2, x2, #0x1a5
100513570: b27d07e3    	orr	x3, xzr, #0x18
100513574: 97ebe36f    	bl	0x10000c330 <__text+0xb330>    ; -> runtime.mapassign_faststr
100513578: f94027e1    	ldr	x1, [sp, #0x48]
10051357c: f9000001    	str	x1, [x0]
100513580: 9109e3e2    	add	x2, sp, #0x278
100513584: a9007c5f    	stp	xzr, xzr, [x2]
100513588: a9017c5f    	stp	xzr, xzr, [x2, #0x10]
10051358c: a9027c5f    	stp	xzr, xzr, [x2, #0x20]
100513590: a9037c5f    	stp	xzr, xzr, [x2, #0x30]
100513594: a9047c5f    	stp	xzr, xzr, [x2, #0x40]
100513598: a9057c5f    	stp	xzr, xzr, [x2, #0x50]
10051359c: d0003380    	adrp	x0, 0x100b85000 <_xpc_date_create_from_current+0x100b85000>
1005135a0: 911c0000    	add	x0, x0, #0x700
1005135a4: 910503e1    	add	x1, sp, #0x140
1005135a8: 97ec3a86    	bl	0x100021fc0 <__text+0x20fc0>    ; -> runtime.mapIterStart
1005135ac: 14000021    	b	0x100513630 <__text+0x512630>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.Config.Validate
1005135b0: b27c03e0    	orr	x0, xzr, #0x10
1005135b4: f00036c1    	adrp	x1, 0x100bee000 <_xpc_date_create_from_current+0x100bee000>
1005135b8: 91326021    	add	x1, x1, #0xc98
1005135bc: b24003e2    	orr	x2, xzr, #0x1
1005135c0: 97ec2d80    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
1005135c4: 900004e3    	adrp	x3, 0x1005af000 <_xpc_date_create_from_current+0x1005af000>
1005135c8: 910cb063    	add	x3, x3, #0x32c
1005135cc: d2800744    	mov	x4, #0x3a               ; =58
1005135d0: a9001003    	stp	x3, x4, [x0]
1005135d4: aa0003e1    	mov	x1, x0
1005135d8: f0003b00    	adrp	x0, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
1005135dc: 91328000    	add	x0, x0, #0xca0
1005135e0: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
1005135e4: 910c43ff    	add	sp, sp, #0x310
1005135e8: d65f03c0    	ret
1005135ec: b27c03e0    	orr	x0, xzr, #0x10
1005135f0: f00036c1    	adrp	x1, 0x100bee000 <_xpc_date_create_from_current+0x100bee000>
1005135f4: 91326021    	add	x1, x1, #0xc98
1005135f8: b24003e2    	orr	x2, xzr, #0x1
1005135fc: 97ec2d71    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
100513600: f00004e3    	adrp	x3, 0x1005b2000 <_xpc_date_create_from_current+0x1005b2000>
100513604: 911f6c63    	add	x3, x3, #0x7db
100513608: d2800864    	mov	x4, #0x43               ; =67
10051360c: a9001003    	stp	x3, x4, [x0]
100513610: aa0003e1    	mov	x1, x0
100513614: f0003b00    	adrp	x0, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
100513618: 91328000    	add	x0, x0, #0xca0
10051361c: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100513620: 910c43ff    	add	sp, sp, #0x310
100513624: d65f03c0    	ret
100513628: 9109e3e0    	add	x0, sp, #0x278
10051362c: 97ec3a81    	bl	0x100022030 <__text+0x21030>    ; -> runtime.mapIterNext
100513630: 9109e3fb    	add	x27, sp, #0x278
100513634: a9401363    	ldp	x3, x4, [x27]
100513638: b40004a3    	cbz	x3, 0x1005136cc <__text+0x5126cc>
10051363c: a9400460    	ldp	x0, x1, [x3]
100513640: f9400082    	ldr	x2, [x4]
100513644: d1000442    	sub	x2, x2, #0x1
100513648: d290d3e3    	mov	x3, #0x869f             ; =34463
10051364c: f2a00023    	movk	x3, #0x1, lsl #16
100513650: eb03005f    	cmp	x2, x3
100513654: 54fffea9    	b.ls	0x100513628 <__text+0x512628>
100513658: a906ffff    	stp	xzr, xzr, [sp, #0x68]
10051365c: 97edac41    	bl	0x10007e760 <__text+0x7d760>    ; -> runtime.convTstring
100513660: d00035c2    	adrp	x2, 0x100bcd000 <_xpc_date_create_from_current+0x100bcd000>
100513664: 91114042    	add	x2, x2, #0x450
100513668: a90683e2    	stp	x2, x0, [sp, #0x68]
10051366c: b0000440    	adrp	x0, 0x10059c000 <_xpc_date_create_from_current+0x10059c000>
100513670: 913e5000    	add	x0, x0, #0xf94
100513674: b27b03e1    	orr	x1, xzr, #0x20
100513678: 9101a3e2    	add	x2, sp, #0x68
10051367c: b24003e3    	orr	x3, xzr, #0x1
100513680: aa0303e4    	mov	x4, x3
100513684: 97ef7bff    	bl	0x1000f2680 <__text+0xf1680>    ; -> fmt.errorf
100513688: b50001c0    	cbnz	x0, 0x1005136c0 <__text+0x5126c0>
10051368c: d503201f    	nop
100513690: b27c03e0    	orr	x0, xzr, #0x10
100513694: f00036c1    	adrp	x1, 0x100bee000 <_xpc_date_create_from_current+0x100bee000>
100513698: 91326021    	add	x1, x1, #0xc98
10051369c: b24003e2    	orr	x2, xzr, #0x1
1005136a0: 97ec2d48    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
1005136a4: b0000443    	adrp	x3, 0x10059c000 <_xpc_date_create_from_current+0x10059c000>
1005136a8: 913e5063    	add	x3, x3, #0xf94
1005136ac: b27b03e4    	orr	x4, xzr, #0x20
1005136b0: a9001003    	stp	x3, x4, [x0]
1005136b4: aa0003e1    	mov	x1, x0
1005136b8: f0003b00    	adrp	x0, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
1005136bc: 91328000    	add	x0, x0, #0xca0
1005136c0: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
1005136c4: 910c43ff    	add	sp, sp, #0x310
1005136c8: d65f03c0    	ret
1005136cc: 910d23fb    	add	x27, sp, #0x348
1005136d0: a9401363    	ldp	x3, x4, [x27]
1005136d4: d1440063    	sub	x3, x3, #0x100, lsl #12 ; =0x100000
1005136d8: d2a7fe05    	mov	x5, #0x3ff00000         ; =1072693248
1005136dc: eb05007f    	cmp	x3, x5
1005136e0: 54001468    	b.hi	0x10051396c <__text+0x51296c>
1005136e4: d1440083    	sub	x3, x4, #0x100, lsl #12 ; =0x100000
1005136e8: eb05007f    	cmp	x3, x5
1005136ec: 54001228    	b.hi	0x100513930 <__text+0x512930>
1005136f0: 910e63fb    	add	x27, sp, #0x398
1005136f4: a9401363    	ldp	x3, x4, [x27]
1005136f8: f1001c9f    	cmp	x4, #0x7
1005136fc: 540001a1    	b.ne	0x100513730 <__text+0x512730>
100513700: b9400065    	ldr	w5, [x3]
100513704: d28c6c26    	mov	x6, #0x6361             ; =25441
100513708: f2adec66    	movk	x6, #0x6f63, lsl #16
10051370c: 6b0600bf    	cmp	w5, w6
100513710: 54000101    	b.ne	0x100513730 <__text+0x512730>
100513714: 79400865    	ldrh	w5, [x3, #0x4]
100513718: d28dcea6    	mov	x6, #0x6e75             ; =28277
10051371c: 6b0600bf    	cmp	w5, w6
100513720: 54000081    	b.ne	0x100513730 <__text+0x512730>
100513724: 39401865    	ldrb	w5, [x3, #0x6]
100513728: 7101d0bf    	cmp	w5, #0x74
10051372c: 54000460    	b.eq	0x1005137b8 <__text+0x5127b8>
100513730: f100209f    	cmp	x4, #0x8
100513734: 54000101    	b.ne	0x100513754 <__text+0x512754>
100513738: f9400065    	ldr	x5, [x3]
10051373c: d28d2c86    	mov	x6, #0x6964             ; =26980
100513740: f2ac2e66    	movk	x6, #0x6173, lsl #16
100513744: f2cd8c46    	movk	x6, #0x6c62, lsl #32
100513748: f2ec8ca6    	movk	x6, #0x6465, lsl #48
10051374c: eb0600bf    	cmp	x5, x6
100513750: 54000340    	b.eq	0x1005137b8 <__text+0x5127b8>
100513754: f100149f    	cmp	x4, #0x5
100513758: 54000121    	b.ne	0x10051377c <__text+0x51277c>
10051375c: b9400065    	ldr	w5, [x3]
100513760: d28d2cc6    	mov	x6, #0x6966             ; =26982
100513764: f2acaf06    	movk	x6, #0x6578, lsl #16
100513768: 6b0600bf    	cmp	w5, w6
10051376c: 54000081    	b.ne	0x10051377c <__text+0x51277c>
100513770: 39401065    	ldrb	w5, [x3, #0x4]
100513774: 710190bf    	cmp	w5, #0x64
100513778: 54000200    	b.eq	0x1005137b8 <__text+0x5127b8>
10051377c: b27c03e0    	orr	x0, xzr, #0x10
100513780: f00036c1    	adrp	x1, 0x100bee000 <_xpc_date_create_from_current+0x100bee000>
100513784: 91326021    	add	x1, x1, #0xc98
100513788: b24003e2    	orr	x2, xzr, #0x1
10051378c: 97ec2d0d    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
100513790: f00004a3    	adrp	x3, 0x1005aa000 <_xpc_date_create_from_current+0x1005aa000>
100513794: 911b2863    	add	x3, x3, #0x6ca
100513798: d2800624    	mov	x4, #0x31               ; =49
10051379c: a9001003    	stp	x3, x4, [x0]
1005137a0: aa0003e1    	mov	x1, x0
1005137a4: f0003b00    	adrp	x0, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
1005137a8: 91328000    	add	x0, x0, #0xca0
1005137ac: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
1005137b0: 910c43ff    	add	sp, sp, #0x310
1005137b4: d65f03c0    	ret
1005137b8: f100149f    	cmp	x4, #0x5
1005137bc: 54000561    	b.ne	0x100513868 <__text+0x512868>
1005137c0: b9400064    	ldr	w4, [x3]
1005137c4: d28d2cc5    	mov	x5, #0x6966             ; =26982
1005137c8: f2acaf05    	movk	x5, #0x6578, lsl #16
1005137cc: 6b05009f    	cmp	w4, w5
1005137d0: 540004c1    	b.ne	0x100513868 <__text+0x512868>
1005137d4: 39401063    	ldrb	w3, [x3, #0x4]
1005137d8: 7101907f    	cmp	w3, #0x64
1005137dc: 54000461    	b.ne	0x100513868 <__text+0x512868>
1005137e0: 910ea3fb    	add	x27, sp, #0x3a8
1005137e4: a9400760    	ldp	x0, x1, [x27]
1005137e8: 94000136    	bl	0x100513cc0 <__text+0x512cc0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.ParseProxyURL
1005137ec: b4000421    	cbz	x1, 0x100513870 <__text+0x512870>
1005137f0: 910be3fb    	add	x27, sp, #0x2f8
1005137f4: a9007f7f    	stp	xzr, xzr, [x27]
1005137f8: b4000041    	cbz	x1, 0x100513800 <__text+0x512800>
1005137fc: f9400421    	ldr	x1, [x1, #0x8]
100513800: 910be3fb    	add	x27, sp, #0x2f8
100513804: a9000b61    	stp	x1, x2, [x27]
100513808: f00003e0    	adrp	x0, 0x100592000 <_xpc_date_create_from_current+0x100592000>
10051380c: 910cd800    	add	x0, x0, #0x336
100513810: d2800261    	mov	x1, #0x13               ; =19
100513814: 910be3e2    	add	x2, sp, #0x2f8
100513818: b24003e3    	orr	x3, xzr, #0x1
10051381c: aa0303e4    	mov	x4, x3
100513820: 97ef7b98    	bl	0x1000f2680 <__text+0xf1680>    ; -> fmt.errorf
100513824: b50001c0    	cbnz	x0, 0x10051385c <__text+0x51285c>
100513828: d503201f    	nop
10051382c: b27c03e0    	orr	x0, xzr, #0x10
100513830: f00036c1    	adrp	x1, 0x100bee000 <_xpc_date_create_from_current+0x100bee000>
100513834: 91326021    	add	x1, x1, #0xc98
100513838: b24003e2    	orr	x2, xzr, #0x1
10051383c: 97ec2ce1    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
100513840: f00003e3    	adrp	x3, 0x100592000 <_xpc_date_create_from_current+0x100592000>
100513844: 910cd863    	add	x3, x3, #0x336
100513848: d2800264    	mov	x4, #0x13               ; =19
10051384c: a9001003    	stp	x3, x4, [x0]
100513850: aa0003e1    	mov	x1, x0
100513854: f0003b00    	adrp	x0, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
100513858: 91328000    	add	x0, x0, #0xca0
10051385c: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100513860: 910c43ff    	add	sp, sp, #0x310
100513864: d65f03c0    	ret
100513868: f941dbe3    	ldr	x3, [sp, #0x3b0]
10051386c: b5000443    	cbnz	x3, 0x1005138f4 <__text+0x5128f4>
100513870: f941dfe1    	ldr	x1, [sp, #0x3b8]
100513874: b4000061    	cbz	x1, 0x100513880 <__text+0x512880>
100513878: f9400023    	ldr	x3, [x1]
10051387c: 14000002    	b	0x100513884 <__text+0x512884>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.Config.Validate
100513880: aa1f03e3    	mov	x3, xzr
100513884: f101007f    	cmp	x3, #0x40
100513888: 5400018c    	b.gt	0x1005138b8 <__text+0x5128b8>
10051388c: 9109e3e2    	add	x2, sp, #0x278
100513890: a9007c5f    	stp	xzr, xzr, [x2]
100513894: a9017c5f    	stp	xzr, xzr, [x2, #0x10]
100513898: a9027c5f    	stp	xzr, xzr, [x2, #0x20]
10051389c: a9037c5f    	stp	xzr, xzr, [x2, #0x30]
1005138a0: a9047c5f    	stp	xzr, xzr, [x2, #0x40]
1005138a4: a9057c5f    	stp	xzr, xzr, [x2, #0x50]
1005138a8: f0003380    	adrp	x0, 0x100b86000 <_xpc_date_create_from_current+0x100b86000>
1005138ac: 91002000    	add	x0, x0, #0x8
1005138b0: 97ec39c4    	bl	0x100021fc0 <__text+0x20fc0>    ; -> runtime.mapIterStart
1005138b4: 1400003f    	b	0x1005139b0 <__text+0x5129b0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.Config.Validate
1005138b8: b27c03e0    	orr	x0, xzr, #0x10
1005138bc: f00036c1    	adrp	x1, 0x100bee000 <_xpc_date_create_from_current+0x100bee000>
1005138c0: 91326021    	add	x1, x1, #0xc98
1005138c4: b24003e2    	orr	x2, xzr, #0x1
1005138c8: 97ec2cbe    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
1005138cc: d0000483    	adrp	x3, 0x1005a5000 <_xpc_date_create_from_current+0x1005a5000>
1005138d0: 91301863    	add	x3, x3, #0xc06
1005138d4: d2800544    	mov	x4, #0x2a               ; =42
1005138d8: a9001003    	stp	x3, x4, [x0]
1005138dc: aa0003e1    	mov	x1, x0
1005138e0: f0003b00    	adrp	x0, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
1005138e4: 91328000    	add	x0, x0, #0xca0
1005138e8: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
1005138ec: 910c43ff    	add	sp, sp, #0x310
1005138f0: d65f03c0    	ret
1005138f4: b27c03e0    	orr	x0, xzr, #0x10
1005138f8: f00036c1    	adrp	x1, 0x100bee000 <_xpc_date_create_from_current+0x100bee000>
1005138fc: 91326021    	add	x1, x1, #0xc98
100513900: b24003e2    	orr	x2, xzr, #0x1
100513904: 97ec2caf    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
100513908: b00004c3    	adrp	x3, 0x1005ac000 <_xpc_date_create_from_current+0x1005ac000>
10051390c: 9107fc63    	add	x3, x3, #0x1ff
100513910: d2800684    	mov	x4, #0x34               ; =52
100513914: a9001003    	stp	x3, x4, [x0]
100513918: aa0003e1    	mov	x1, x0
10051391c: f0003b00    	adrp	x0, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
100513920: 91328000    	add	x0, x0, #0xca0
100513924: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100513928: 910c43ff    	add	sp, sp, #0x310
10051392c: d65f03c0    	ret
100513930: b27c03e0    	orr	x0, xzr, #0x10
100513934: f00036c1    	adrp	x1, 0x100bee000 <_xpc_date_create_from_current+0x100bee000>
100513938: 91326021    	add	x1, x1, #0xc98
10051393c: b24003e2    	orr	x2, xzr, #0x1
100513940: 97ec2ca0    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
100513944: d00004c3    	adrp	x3, 0x1005ad000 <_xpc_date_create_from_current+0x1005ad000>
100513948: 9131a463    	add	x3, x3, #0xc69
10051394c: d28006e4    	mov	x4, #0x37               ; =55
100513950: a9001003    	stp	x3, x4, [x0]
100513954: aa0003e1    	mov	x1, x0
100513958: f0003b00    	adrp	x0, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
10051395c: 91328000    	add	x0, x0, #0xca0
100513960: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100513964: 910c43ff    	add	sp, sp, #0x310
100513968: d65f03c0    	ret
10051396c: b27c03e0    	orr	x0, xzr, #0x10
100513970: f00036c1    	adrp	x1, 0x100bee000 <_xpc_date_create_from_current+0x100bee000>
100513974: 91326021    	add	x1, x1, #0xc98
100513978: b24003e2    	orr	x2, xzr, #0x1
10051397c: 97ec2c91    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
100513980: b00004e3    	adrp	x3, 0x1005b0000 <_xpc_date_create_from_current+0x1005b0000>
100513984: 9101fc63    	add	x3, x3, #0x7f
100513988: b27e0fe4    	orr	x4, xzr, #0x3c
10051398c: a9001003    	stp	x3, x4, [x0]
100513990: aa0003e1    	mov	x1, x0
100513994: f0003b00    	adrp	x0, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
100513998: 91328000    	add	x0, x0, #0xca0
10051399c: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
1005139a0: 910c43ff    	add	sp, sp, #0x310
1005139a4: d65f03c0    	ret
1005139a8: 9109e3e0    	add	x0, sp, #0x278
1005139ac: 97ec39a1    	bl	0x100022030 <__text+0x21030>    ; -> runtime.mapIterNext
1005139b0: 9109e3fb    	add	x27, sp, #0x278
1005139b4: a9400f62    	ldp	x2, x3, [x27]
1005139b8: b4000be2    	cbz	x2, 0x100513b34 <__text+0x512b34>
1005139bc: a9401063    	ldp	x3, x4, [x3]
1005139c0: f9001fe4    	str	x4, [sp, #0x38]
1005139c4: f9002fe3    	str	x3, [sp, #0x58]
1005139c8: a9400440    	ldp	x0, x1, [x2]
1005139cc: f90023e1    	str	x1, [sp, #0x40]
1005139d0: f90033e0    	str	x0, [sp, #0x60]
1005139d4: 97efcc73    	bl	0x100106ba0 <__text+0x105ba0>    ; -> strings.TrimSpace
1005139d8: 97f9bea2    	bl	0x100383460 <__text+0x382460>    ; -> net/textproto.CanonicalMIMEHeaderKey
1005139dc: f9002be0    	str	x0, [sp, #0x50]
1005139e0: f9001be1    	str	x1, [sp, #0x30]
1005139e4: b5000061    	cbnz	x1, 0x1005139f0 <__text+0x5129f0>
1005139e8: b24003e2    	orr	x2, xzr, #0x1
1005139ec: 14000005    	b	0x100513a00 <__text+0x512a00>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.Config.Validate
1005139f0: 94000120    	bl	0x100513e70 <__text+0x512e70>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.protectedHeader
1005139f4: f9401be1    	ldr	x1, [sp, #0x30]
1005139f8: aa0003e2    	mov	x2, x0
1005139fc: f9402be0    	ldr	x0, [sp, #0x50]
100513a00: 37000582    	tbnz	w2, #0x0, 0x100513ab0 <__text+0x512ab0>
100513a04: f9402fe0    	ldr	x0, [sp, #0x58]
100513a08: f9401fe1    	ldr	x1, [sp, #0x38]
100513a0c: f0000382    	adrp	x2, 0x100586000 <__text+0x585000>
100513a10: 91242842    	add	x2, x2, #0x90a
100513a14: b27f03e3    	orr	x3, xzr, #0x2
100513a18: 97efc3ea    	bl	0x1001049c0 <__text+0x1039c0>    ; -> strings.IndexAny
100513a1c: b6f80080    	tbz	x0, #0x3f, 0x100513a2c <__text+0x512a2c>
100513a20: f9401fe2    	ldr	x2, [sp, #0x38]
100513a24: f140085f    	cmp	x2, #0x2, lsl #12       ; =0x2000
100513a28: 54fffc0d    	b.le	0x1005139a8 <__text+0x5129a8>
100513a2c: 910b63fb    	add	x27, sp, #0x2d8
100513a30: a9007f7f    	stp	xzr, xzr, [x27]
100513a34: f9402be0    	ldr	x0, [sp, #0x50]
100513a38: f9401be1    	ldr	x1, [sp, #0x30]
100513a3c: 97edab49    	bl	0x10007e760 <__text+0x7d760>    ; -> runtime.convTstring
100513a40: d00035c2    	adrp	x2, 0x100bcd000 <_xpc_date_create_from_current+0x100bcd000>
100513a44: 91114042    	add	x2, x2, #0x450
100513a48: 910b63fb    	add	x27, sp, #0x2d8
100513a4c: a9000362    	stp	x2, x0, [x27]
100513a50: 90000440    	adrp	x0, 0x10059b000 <_xpc_date_create_from_current+0x10059b000>
100513a54: 910cdc00    	add	x0, x0, #0x337
100513a58: b27f0fe1    	orr	x1, xzr, #0x1e
100513a5c: 910b63e2    	add	x2, sp, #0x2d8
100513a60: b24003e3    	orr	x3, xzr, #0x1
100513a64: aa0303e4    	mov	x4, x3
100513a68: 97ef7b06    	bl	0x1000f2680 <__text+0xf1680>    ; -> fmt.errorf
100513a6c: b50001c0    	cbnz	x0, 0x100513aa4 <__text+0x512aa4>
100513a70: d503201f    	nop
100513a74: b27c03e0    	orr	x0, xzr, #0x10
100513a78: f00036c1    	adrp	x1, 0x100bee000 <_xpc_date_create_from_current+0x100bee000>
100513a7c: 91326021    	add	x1, x1, #0xc98
100513a80: b24003e2    	orr	x2, xzr, #0x1
100513a84: 97ec2c4f    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
100513a88: 90000443    	adrp	x3, 0x10059b000 <_xpc_date_create_from_current+0x10059b000>
100513a8c: 910cdc63    	add	x3, x3, #0x337
100513a90: b27f0fe4    	orr	x4, xzr, #0x1e
100513a94: a9001003    	stp	x3, x4, [x0]
100513a98: aa0003e1    	mov	x1, x0
100513a9c: f0003b00    	adrp	x0, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
100513aa0: 91328000    	add	x0, x0, #0xca0
100513aa4: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100513aa8: 910c43ff    	add	sp, sp, #0x310
100513aac: d65f03c0    	ret
100513ab0: 910ba3fb    	add	x27, sp, #0x2e8
100513ab4: a9007f7f    	stp	xzr, xzr, [x27]
100513ab8: f94033e0    	ldr	x0, [sp, #0x60]
100513abc: f94023e1    	ldr	x1, [sp, #0x40]
100513ac0: 97edab28    	bl	0x10007e760 <__text+0x7d760>    ; -> runtime.convTstring
100513ac4: d00035c2    	adrp	x2, 0x100bcd000 <_xpc_date_create_from_current+0x100bcd000>
100513ac8: 91114042    	add	x2, x2, #0x450
100513acc: 910ba3fb    	add	x27, sp, #0x2e8
100513ad0: a9000362    	stp	x2, x0, [x27]
100513ad4: b0000440    	adrp	x0, 0x10059c000 <_xpc_date_create_from_current+0x10059c000>
100513ad8: 913ed000    	add	x0, x0, #0xfb4
100513adc: b27b03e1    	orr	x1, xzr, #0x20
100513ae0: 910ba3e2    	add	x2, sp, #0x2e8
100513ae4: b24003e3    	orr	x3, xzr, #0x1
100513ae8: aa0303e4    	mov	x4, x3
100513aec: 97ef7ae5    	bl	0x1000f2680 <__text+0xf1680>    ; -> fmt.errorf
100513af0: b50001c0    	cbnz	x0, 0x100513b28 <__text+0x512b28>
100513af4: d503201f    	nop
100513af8: b27c03e0    	orr	x0, xzr, #0x10
100513afc: f00036c1    	adrp	x1, 0x100bee000 <_xpc_date_create_from_current+0x100bee000>
100513b00: 91326021    	add	x1, x1, #0xc98
100513b04: b24003e2    	orr	x2, xzr, #0x1
100513b08: 97ec2c2e    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
100513b0c: b0000443    	adrp	x3, 0x10059c000 <_xpc_date_create_from_current+0x10059c000>
100513b10: 913ed063    	add	x3, x3, #0xfb4
100513b14: b27b03e4    	orr	x4, xzr, #0x20
100513b18: a9001003    	stp	x3, x4, [x0]
100513b1c: aa0003e1    	mov	x1, x0
100513b20: f0003b00    	adrp	x0, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
100513b24: 91328000    	add	x0, x0, #0xca0
100513b28: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100513b2c: 910c43ff    	add	sp, sp, #0x310
100513b30: d65f03c0    	ret
100513b34: aa1f03e0    	mov	x0, xzr
100513b38: aa1f03e1    	mov	x1, xzr
100513b3c: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100513b40: 910c43ff    	add	sp, sp, #0x310
100513b44: d65f03c0    	ret
100513b48: aa1e03e3    	mov	x3, x30
100513b4c: 97edc8f9    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
100513b50: 17fffdac    	b	0x100513200 <__text+0x512200>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.Config.Validate
		...
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.Config.ResolveProxy
RANGE: 0x100513b60-0x100513cc0
===============================================================

0000000100001000 <__text>:
100513b60: f9400b90    	ldr	x16, [x28, #0x10]
100513b64: d10103f1    	sub	x17, sp, #0x40
100513b68: eb10023f    	cmp	x17, x16
100513b6c: 54000a09    	b.ls	0x100513cac <__text+0x512cac>
100513b70: f8140ffe    	str	x30, [sp, #-0xc0]!
100513b74: f81f83fd    	stur	x29, [sp, #-0x8]
100513b78: d10023fd    	sub	x29, sp, #0x8
100513b7c: f900bbe0    	str	x0, [sp, #0x170]
100513b80: a9549be5    	ldp	x5, x6, [sp, #0x148]
100513b84: f10014df    	cmp	x6, #0x5
100513b88: 54000161    	b.ne	0x100513bb4 <__text+0x512bb4>
100513b8c: b94000a6    	ldr	w6, [x5]
100513b90: d28d2cc7    	mov	x7, #0x6966             ; =26982
100513b94: f2acaf07    	movk	x7, #0x6578, lsl #16
100513b98: 6b0700df    	cmp	w6, w7
100513b9c: 540002c1    	b.ne	0x100513bf4 <__text+0x512bf4>
100513ba0: 394010a5    	ldrb	w5, [x5, #0x4]
100513ba4: 710190bf    	cmp	w5, #0x64
100513ba8: 54000261    	b.ne	0x100513bf4 <__text+0x512bf4>
100513bac: a95587e0    	ldp	x0, x1, [sp, #0x158]
100513bb0: 14000013    	b	0x100513bfc <__text+0x512bfc>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.Config.ResolveProxy
100513bb4: f1001cdf    	cmp	x6, #0x7
100513bb8: 540001e1    	b.ne	0x100513bf4 <__text+0x512bf4>
100513bbc: b94000a6    	ldr	w6, [x5]
100513bc0: d28c6c27    	mov	x7, #0x6361             ; =25441
100513bc4: f2adec67    	movk	x7, #0x6f63, lsl #16
100513bc8: 6b0700df    	cmp	w6, w7
100513bcc: 54000141    	b.ne	0x100513bf4 <__text+0x512bf4>
100513bd0: 794008a6    	ldrh	w6, [x5, #0x4]
100513bd4: d28dcea7    	mov	x7, #0x6e75             ; =28277
100513bd8: 6b0700df    	cmp	w6, w7
100513bdc: 540000c1    	b.ne	0x100513bf4 <__text+0x512bf4>
100513be0: 394018a5    	ldrb	w5, [x5, #0x6]
100513be4: 7101d0bf    	cmp	w5, #0x74
100513be8: 54000061    	b.ne	0x100513bf4 <__text+0x512bf4>
100513bec: 97efcbed    	bl	0x100106ba0 <__text+0x105ba0>    ; -> strings.TrimSpace
100513bf0: 14000003    	b	0x100513bfc <__text+0x512bfc>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.Config.ResolveProxy
100513bf4: aa1f03e1    	mov	x1, xzr
100513bf8: aa1f03e0    	mov	x0, xzr
100513bfc: b4000461    	cbz	x1, 0x100513c88 <__text+0x512c88>
100513c00: 94000030    	bl	0x100513cc0 <__text+0x512cc0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.ParseProxyURL
100513c04: b4000121    	cbz	x1, 0x100513c28 <__text+0x512c28>
100513c08: aa1f03e0    	mov	x0, xzr
100513c0c: aa0103e3    	mov	x3, x1
100513c10: aa0203e4    	mov	x4, x2
100513c14: aa1f03e1    	mov	x1, xzr
100513c18: aa1f03e2    	mov	x2, xzr
100513c1c: f85f83fd    	ldur	x29, [sp, #-0x8]
100513c20: f84c07fe    	ldr	x30, [sp], #0xc0
100513c24: d65f03c0    	ret
100513c28: f9005be0    	str	x0, [sp, #0xb0]
100513c2c: 3980001b    	ldrsb	x27, [x0]
100513c30: 910083e1    	add	x1, sp, #0x20
100513c34: ad404410    	ldp	q16, q17, [x0]
100513c38: ad004430    	stp	q16, q17, [x1]
100513c3c: ad414410    	ldp	q16, q17, [x0, #0x20]
100513c40: ad014430    	stp	q16, q17, [x1, #0x20]
100513c44: ad424410    	ldp	q16, q17, [x0, #0x40]
100513c48: ad024430    	stp	q16, q17, [x1, #0x40]
100513c4c: ad434410    	ldp	q16, q17, [x0, #0x60]
100513c50: ad034430    	stp	q16, q17, [x1, #0x60]
100513c54: 3dc02010    	ldr	q16, [x0, #0x80]
100513c58: 3d802030    	str	q16, [x1, #0x80]
100513c5c: f90023ff    	str	xzr, [sp, #0x40]
100513c60: aa0103e0    	mov	x0, x1
100513c64: 97f6a3bb    	bl	0x1002bcb50 <__text+0x2bbb50>    ; -> net/url.(*URL).String
100513c68: aa0103e2    	mov	x2, x1
100513c6c: aa1f03e3    	mov	x3, xzr
100513c70: aa1f03e4    	mov	x4, xzr
100513c74: aa0003e1    	mov	x1, x0
100513c78: f9405be0    	ldr	x0, [sp, #0xb0]
100513c7c: f85f83fd    	ldur	x29, [sp, #-0x8]
100513c80: f84c07fe    	ldr	x30, [sp], #0xc0
100513c84: d65f03c0    	ret
100513c88: aa1f03e0    	mov	x0, xzr
100513c8c: b00003a1    	adrp	x1, 0x100588000 <_xpc_date_create_from_current+0x100588000>
100513c90: 91095821    	add	x1, x1, #0x256
100513c94: b27f07e2    	orr	x2, xzr, #0x6
100513c98: aa1f03e3    	mov	x3, xzr
100513c9c: aa1f03e4    	mov	x4, xzr
100513ca0: f85f83fd    	ldur	x29, [sp, #-0x8]
100513ca4: f84c07fe    	ldr	x30, [sp], #0xc0
100513ca8: d65f03c0    	ret
100513cac: a90b07e0    	stp	x0, x1, [sp, #0xb0]
100513cb0: aa1e03e3    	mov	x3, x30
100513cb4: 97edc89f    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
100513cb8: a94b07e0    	ldp	x0, x1, [sp, #0xb0]
100513cbc: 17ffffa9    	b	0x100513b60 <__text+0x512b60>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.Config.ResolveProxy
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.ParseProxyURL
RANGE: 0x100513cc0-0x100513e70
===============================================================

0000000100001000 <__text>:
100513cc0: f9400b90    	ldr	x16, [x28, #0x10]
100513cc4: eb3063ff    	cmp	sp, x16
100513cc8: 54000c89    	b.ls	0x100513e58 <__text+0x512e58>
100513ccc: f81c0ffe    	str	x30, [sp, #-0x40]!
100513cd0: f81f83fd    	stur	x29, [sp, #-0x8]
100513cd4: d10023fd    	sub	x29, sp, #0x8
100513cd8: f90027e0    	str	x0, [sp, #0x48]
100513cdc: 97efcbb1    	bl	0x100106ba0 <__text+0x105ba0>    ; -> strings.TrimSpace
100513ce0: 97f69df4    	bl	0x1002bb4b0 <__text+0x2ba4b0>    ; -> net/url.Parse
100513ce4: b50000a1    	cbnz	x1, 0x100513cf8 <__text+0x512cf8>
100513ce8: f9001be0    	str	x0, [sp, #0x30]
100513cec: a9428400    	ldp	x0, x1, [x0, #0x28]
100513cf0: 97f6ac98    	bl	0x1002bef50 <__text+0x2bdf50>    ; -> net/url.splitHostPort
100513cf4: b5000221    	cbnz	x1, 0x100513d38 <__text+0x512d38>
100513cf8: b27c03e0    	orr	x0, xzr, #0x10
100513cfc: f00036c1    	adrp	x1, 0x100bee000 <_xpc_date_create_from_current+0x100bee000>
100513d00: 91326021    	add	x1, x1, #0xc98
100513d04: b24003e2    	orr	x2, xzr, #0x1
100513d08: 97ec2bae    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
100513d0c: d00003e3    	adrp	x3, 0x100591000 <_xpc_date_create_from_current+0x100591000>
100513d10: 911ef063    	add	x3, x3, #0x7bc
100513d14: d2800244    	mov	x4, #0x12               ; =18
100513d18: a9001003    	stp	x3, x4, [x0]
100513d1c: f0003b01    	adrp	x1, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
100513d20: 91328021    	add	x1, x1, #0xca0
100513d24: aa0003e2    	mov	x2, x0
100513d28: aa1f03e0    	mov	x0, xzr
100513d2c: f85f83fd    	ldur	x29, [sp, #-0x8]
100513d30: f84407fe    	ldr	x30, [sp], #0x40
100513d34: d65f03c0    	ret
100513d38: f9401be2    	ldr	x2, [sp, #0x30]
100513d3c: a9400440    	ldp	x0, x1, [x2]
100513d40: 97efc880    	bl	0x100105f40 <__text+0x104f40>    ; -> strings.ToLower
100513d44: f100143f    	cmp	x1, #0x5
100513d48: 5400028c    	b.gt	0x100513d98 <__text+0x512d98>
100513d4c: f100103f    	cmp	x1, #0x4
100513d50: 540000e1    	b.ne	0x100513d6c <__text+0x512d6c>
100513d54: b9400003    	ldr	w3, [x0]
100513d58: d28e8d04    	mov	x4, #0x7468             ; =29800
100513d5c: f2ae0e84    	movk	x4, #0x7074, lsl #16
100513d60: 6b04007f    	cmp	w3, w4
100513d64: 540004e0    	b.eq	0x100513e00 <__text+0x512e00>
100513d68: 1400002c    	b	0x100513e18 <__text+0x512e18>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.ParseProxyURL
100513d6c: f100143f    	cmp	x1, #0x5
100513d70: 54000541    	b.ne	0x100513e18 <__text+0x512e18>
100513d74: b9400003    	ldr	w3, [x0]
100513d78: d28e8d04    	mov	x4, #0x7468             ; =29800
100513d7c: f2ae0e84    	movk	x4, #0x7074, lsl #16
100513d80: 6b04007f    	cmp	w3, w4
100513d84: 540004a1    	b.ne	0x100513e18 <__text+0x512e18>
100513d88: 39401003    	ldrb	w3, [x0, #0x4]
100513d8c: 7101cc7f    	cmp	w3, #0x73
100513d90: 54000380    	b.eq	0x100513e00 <__text+0x512e00>
100513d94: 14000021    	b	0x100513e18 <__text+0x512e18>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.ParseProxyURL
100513d98: f100183f    	cmp	x1, #0x6
100513d9c: 54000161    	b.ne	0x100513dc8 <__text+0x512dc8>
100513da0: b9400003    	ldr	w3, [x0]
100513da4: d28dee64    	mov	x4, #0x6f73             ; =28531
100513da8: f2ad6c64    	movk	x4, #0x6b63, lsl #16
100513dac: 6b04007f    	cmp	w3, w4
100513db0: 54000341    	b.ne	0x100513e18 <__text+0x512e18>
100513db4: 79400803    	ldrh	w3, [x0, #0x4]
100513db8: d286ae64    	mov	x4, #0x3573             ; =13683
100513dbc: 6b04007f    	cmp	w3, w4
100513dc0: 54000200    	b.eq	0x100513e00 <__text+0x512e00>
100513dc4: 14000015    	b	0x100513e18 <__text+0x512e18>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.ParseProxyURL
100513dc8: f1001c3f    	cmp	x1, #0x7
100513dcc: 54000261    	b.ne	0x100513e18 <__text+0x512e18>
100513dd0: b9400003    	ldr	w3, [x0]
100513dd4: d28dee64    	mov	x4, #0x6f73             ; =28531
100513dd8: f2ad6c64    	movk	x4, #0x6b63, lsl #16
100513ddc: 6b04007f    	cmp	w3, w4
100513de0: 540001c1    	b.ne	0x100513e18 <__text+0x512e18>
100513de4: 79400803    	ldrh	w3, [x0, #0x4]
100513de8: d286ae64    	mov	x4, #0x3573             ; =13683
100513dec: 6b04007f    	cmp	w3, w4
100513df0: 54000141    	b.ne	0x100513e18 <__text+0x512e18>
100513df4: 39401803    	ldrb	w3, [x0, #0x6]
100513df8: 7101a07f    	cmp	w3, #0x68
100513dfc: 540000e1    	b.ne	0x100513e18 <__text+0x512e18>
100513e00: f9401be0    	ldr	x0, [sp, #0x30]
100513e04: aa1f03e1    	mov	x1, xzr
100513e08: aa1f03e2    	mov	x2, xzr
100513e0c: f85f83fd    	ldur	x29, [sp, #-0x8]
100513e10: f84407fe    	ldr	x30, [sp], #0x40
100513e14: d65f03c0    	ret
100513e18: b27c03e0    	orr	x0, xzr, #0x10
100513e1c: f00036c1    	adrp	x1, 0x100bee000 <_xpc_date_create_from_current+0x100bee000>
100513e20: 91326021    	add	x1, x1, #0xc98
100513e24: b24003e2    	orr	x2, xzr, #0x1
100513e28: 97ec2b66    	bl	0x10001ebc0 <__text+0x1dbc0>    ; -> runtime.mallocgcSmallScanNoHeaderSC2
100513e2c: d00004c3    	adrp	x3, 0x1005ad000 <_xpc_date_create_from_current+0x1005ad000>
100513e30: 91328063    	add	x3, x3, #0xca0
100513e34: d28006e4    	mov	x4, #0x37               ; =55
100513e38: a9001003    	stp	x3, x4, [x0]
100513e3c: f0003b01    	adrp	x1, 0x100c76000 <_xpc_date_create_from_current+0x100c76000>
100513e40: 91328021    	add	x1, x1, #0xca0
100513e44: aa0003e2    	mov	x2, x0
100513e48: aa1f03e0    	mov	x0, xzr
100513e4c: f85f83fd    	ldur	x29, [sp, #-0x8]
100513e50: f84407fe    	ldr	x30, [sp], #0x40
100513e54: d65f03c0    	ret
100513e58: a90087e0    	stp	x0, x1, [sp, #0x8]
100513e5c: aa1e03e3    	mov	x3, x30
100513e60: 97edc834    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
100513e64: a94087e0    	ldp	x0, x1, [sp, #0x8]
100513e68: 17ffff96    	b	0x100513cc0 <__text+0x512cc0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.ParseProxyURL
100513e6c: 00000000    	udf	#0x0
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.protectedHeader
RANGE: 0x100513e70-0x100514190
===============================================================

0000000100001000 <__text>:
100513e70: f9400b90    	ldr	x16, [x28, #0x10]
100513e74: eb3063ff    	cmp	sp, x16
100513e78: 540017c9    	b.ls	0x100514170 <__text+0x513170>
100513e7c: f81e0ffe    	str	x30, [sp, #-0x20]!
100513e80: f81f83fd    	stur	x29, [sp, #-0x8]
100513e84: d10023fd    	sub	x29, sp, #0x8
100513e88: f9001be1    	str	x1, [sp, #0x30]
100513e8c: f90017e0    	str	x0, [sp, #0x28]
100513e90: 97f9bd74    	bl	0x100383460 <__text+0x382460>    ; -> net/textproto.CanonicalMIMEHeaderKey
100513e94: d1000822    	sub	x2, x1, #0x2
100513e98: f100445f    	cmp	x2, #0x11
100513e9c: 54001388    	b.hi	0x10051410c <__text+0x51310c>
100513ea0: d0002ee1    	adrp	x1, 0x100af1000 <_xpc_date_create_from_current+0x100af1000>
100513ea4: 91328021    	add	x1, x1, #0xca0
100513ea8: f862783b    	ldr	x27, [x1, x2, lsl #3]
100513eac: d61f0360    	br	x27
100513eb0: 79400002    	ldrh	w2, [x0]
100513eb4: d28caa83    	mov	x3, #0x6554             ; =25940
100513eb8: 6b03005f    	cmp	w2, w3
100513ebc: 54001200    	b.eq	0x1005140fc <__text+0x5130fc>
100513ec0: 14000093    	b	0x10051410c <__text+0x51310c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.protectedHeader
100513ec4: b9400002    	ldr	w2, [x0]
100513ec8: d28de903    	mov	x3, #0x6f48             ; =28488
100513ecc: f2ae8e63    	movk	x3, #0x7473, lsl #16
100513ed0: 6b03005f    	cmp	w2, w3
100513ed4: 54001140    	b.eq	0x1005140fc <__text+0x5130fc>
100513ed8: 1400008d    	b	0x10051410c <__text+0x51310c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.protectedHeader
100513edc: b9400002    	ldr	w2, [x0]
100513ee0: d28de863    	mov	x3, #0x6f43             ; =28483
100513ee4: f2ad6de3    	movk	x3, #0x6b6f, lsl #16
100513ee8: 6b03005f    	cmp	w2, w3
100513eec: 54001101    	b.ne	0x10051410c <__text+0x51310c>
100513ef0: 79400802    	ldrh	w2, [x0, #0x4]
100513ef4: d28cad23    	mov	x3, #0x6569             ; =25961
100513ef8: 6b03005f    	cmp	w2, w3
100513efc: 54001000    	b.eq	0x1005140fc <__text+0x5130fc>
100513f00: 14000083    	b	0x10051410c <__text+0x51310c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.protectedHeader
100513f04: b9400002    	ldr	w2, [x0]
100513f08: d28e4a83    	mov	x3, #0x7254             ; =29268
100513f0c: f2ad2c23    	movk	x3, #0x6961, lsl #16
100513f10: 6b03005f    	cmp	w2, w3
100513f14: 54000101    	b.ne	0x100513f34 <__text+0x512f34>
100513f18: 79400803    	ldrh	w3, [x0, #0x4]
100513f1c: d28cad84    	mov	x4, #0x656c             ; =25964
100513f20: 6b04007f    	cmp	w3, w4
100513f24: 54000081    	b.ne	0x100513f34 <__text+0x512f34>
100513f28: 39401803    	ldrb	w3, [x0, #0x6]
100513f2c: 7101c87f    	cmp	w3, #0x72
100513f30: 54000e60    	b.eq	0x1005140fc <__text+0x5130fc>
100513f34: d28e0aa3    	mov	x3, #0x7055             ; =28757
100513f38: f2ae4ce3    	movk	x3, #0x7267, lsl #16
100513f3c: 6b03005f    	cmp	w2, w3
100513f40: 54000e61    	b.ne	0x10051410c <__text+0x51310c>
100513f44: 79400802    	ldrh	w2, [x0, #0x4]
100513f48: d28c8c23    	mov	x3, #0x6461             ; =25697
100513f4c: 6b03005f    	cmp	w2, w3
100513f50: 54000de1    	b.ne	0x10051410c <__text+0x51310c>
100513f54: 39401802    	ldrb	w2, [x0, #0x6]
100513f58: 7101945f    	cmp	w2, #0x65
100513f5c: 54000d00    	b.eq	0x1005140fc <__text+0x5130fc>
100513f60: 1400006b    	b	0x10051410c <__text+0x51310c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.protectedHeader
100513f64: f9400002    	ldr	x2, [x0]
100513f68: d28de863    	mov	x3, #0x6f43             ; =28483
100513f6c: f2adcdc3    	movk	x3, #0x6e6e, lsl #16
100513f70: f2cc6ca3    	movk	x3, #0x6365, lsl #32
100513f74: f2ed2e83    	movk	x3, #0x6974, lsl #48
100513f78: eb03005f    	cmp	x2, x3
100513f7c: 54000c81    	b.ne	0x10051410c <__text+0x51310c>
100513f80: 79401002    	ldrh	w2, [x0, #0x8]
100513f84: d28dcde3    	mov	x3, #0x6e6f             ; =28271
100513f88: 6b03005f    	cmp	w2, w3
100513f8c: 54000b80    	b.eq	0x1005140fc <__text+0x5130fc>
100513f90: 1400005f    	b	0x10051410c <__text+0x51310c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.protectedHeader
100513f94: f9400002    	ldr	x2, [x0]
100513f98: d28e09e3    	mov	x3, #0x704f             ; =28751
100513f9c: f2adcca3    	movk	x3, #0x6e65, lsl #16
100513fa0: f2cd2c23    	movk	x3, #0x6961, lsl #32
100513fa4: f2e845a3    	movk	x3, #0x422d, lsl #48
100513fa8: eb03005f    	cmp	x2, x3
100513fac: 54000b01    	b.ne	0x10051410c <__text+0x51310c>
100513fb0: 79401002    	ldrh	w2, [x0, #0x8]
100513fb4: d28e8ca3    	mov	x3, #0x7465             ; =29797
100513fb8: 6b03005f    	cmp	w2, w3
100513fbc: 54000a81    	b.ne	0x10051410c <__text+0x51310c>
100513fc0: 39402802    	ldrb	w2, [x0, #0xa]
100513fc4: 7101845f    	cmp	w2, #0x61
100513fc8: 540009a0    	b.eq	0x1005140fc <__text+0x5130fc>
100513fcc: 14000050    	b	0x10051410c <__text+0x51310c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.protectedHeader
100513fd0: f9400002    	ldr	x2, [x0]
100513fd4: d28ea823    	mov	x3, #0x7541             ; =30017
100513fd8: f2ad0e83    	movk	x3, #0x6874, lsl #16
100513fdc: f2ce4de3    	movk	x3, #0x726f, lsl #32
100513fe0: f2ef4d23    	movk	x3, #0x7a69, lsl #48
100513fe4: eb03005f    	cmp	x2, x3
100513fe8: 54000921    	b.ne	0x10051410c <__text+0x51310c>
100513fec: b9400802    	ldr	w2, [x0, #0x8]
100513ff0: d28e8c23    	mov	x3, #0x7461             ; =29793
100513ff4: f2aded23    	movk	x3, #0x6f69, lsl #16
100513ff8: 6b03005f    	cmp	w2, w3
100513ffc: 54000881    	b.ne	0x10051410c <__text+0x51310c>
100514000: 39403002    	ldrb	w2, [x0, #0xc]
100514004: 7101b85f    	cmp	w2, #0x6e
100514008: 540007a0    	b.eq	0x1005140fc <__text+0x5130fc>
10051400c: 14000040    	b	0x10051410c <__text+0x51310c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.protectedHeader
100514010: f9400002    	ldr	x2, [x0]
100514014: d28de863    	mov	x3, #0x6f43             ; =28483
100514018: f2ae8dc3    	movk	x3, #0x746e, lsl #16
10051401c: f2cdcca3    	movk	x3, #0x6e65, lsl #32
100514020: f2e5ae83    	movk	x3, #0x2d74, lsl #48
100514024: eb03005f    	cmp	x2, x3
100514028: 54000721    	b.ne	0x10051410c <__text+0x51310c>
10051402c: b9400802    	ldr	w2, [x0, #0x8]
100514030: d28ca983    	mov	x3, #0x654c             ; =25932
100514034: f2acedc3    	movk	x3, #0x676e, lsl #16
100514038: 6b03005f    	cmp	w2, w3
10051403c: 54000681    	b.ne	0x10051410c <__text+0x51310c>
100514040: 79401802    	ldrh	w2, [x0, #0xc]
100514044: d28d0e83    	mov	x3, #0x6874             ; =26740
100514048: 6b03005f    	cmp	w2, w3
10051404c: 54000580    	b.eq	0x1005140fc <__text+0x5130fc>
100514050: 1400002f    	b	0x10051410c <__text+0x51310c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.protectedHeader
100514054: 39804002    	ldrsb	x2, [x0, #0x10]
100514058: d3401c42    	ubfx	x2, x2, #0, #8
10051405c: a9401003    	ldp	x3, x4, [x0]
100514060: d288a5a5    	mov	x5, #0x452d             ; =17709
100514064: f2ac6dc5    	movk	x5, #0x636e, lsl #16
100514068: f2cc8de5    	movk	x5, #0x646f, lsl #32
10051406c: f2edcd25    	movk	x5, #0x6e69, lsl #48
100514070: eb05009f    	cmp	x4, x5
100514074: 9a9f17e4    	cset	x4, eq
100514078: d28e4a85    	mov	x5, #0x7254             ; =29268
10051407c: f2adcc25    	movk	x5, #0x6e61, lsl #16
100514080: f2ccce65    	movk	x5, #0x6673, lsl #32
100514084: f2ee4ca5    	movk	x5, #0x7265, lsl #48
100514088: eb05007f    	cmp	x3, x5
10051408c: 9a9f17e3    	cset	x3, eq
100514090: 8a030083    	and	x3, x4, x3
100514094: 71019c5f    	cmp	w2, #0x67
100514098: 9a9f17e2    	cset	x2, eq
10051409c: 8a020062    	and	x2, x3, x2
1005140a0: 370002e2    	tbnz	w2, #0x0, 0x1005140fc <__text+0x5130fc>
1005140a4: 1400001a    	b	0x10051410c <__text+0x51310c>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.protectedHeader
1005140a8: b880f002    	ldursw	x2, [x0, #0xf]
1005140ac: a9401003    	ldp	x3, x4, [x0]
1005140b0: d28d0e85    	mov	x5, #0x6874             ; =26740
1005140b4: f2ae4de5    	movk	x5, #0x726f, lsl #16
1005140b8: f2cf4d25    	movk	x5, #0x7a69, lsl #32
1005140bc: f2ee8c25    	movk	x5, #0x7461, lsl #48
1005140c0: eb05009f    	cmp	x4, x5
1005140c4: 9a9f17e4    	cset	x4, eq
1005140c8: d28e4a05    	mov	x5, #0x7250             ; =29264
1005140cc: f2af0de5    	movk	x5, #0x786f, lsl #16
1005140d0: f2c5af25    	movk	x5, #0x2d79, lsl #32
1005140d4: f2eea825    	movk	x5, #0x7541, lsl #48
1005140d8: eb05007f    	cmp	x3, x5
1005140dc: 9a9f17e3    	cset	x3, eq
1005140e0: 8a040063    	and	x3, x3, x4
1005140e4: d28d2e84    	mov	x4, #0x6974             ; =26996
1005140e8: f2adcde4    	movk	x4, #0x6e6f, lsl #16
1005140ec: 6b04005f    	cmp	w2, w4
1005140f0: 9a9f17e2    	cset	x2, eq
1005140f4: 8a020062    	and	x2, x3, x2
1005140f8: 360000a2    	tbz	w2, #0x0, 0x10051410c <__text+0x51310c>
1005140fc: b24003e0    	orr	x0, xzr, #0x1
100514100: f85f83fd    	ldur	x29, [sp, #-0x8]
100514104: f84207fe    	ldr	x30, [sp], #0x20
100514108: d65f03c0    	ret
10051410c: f94017e0    	ldr	x0, [sp, #0x28]
100514110: f9401be1    	ldr	x1, [sp, #0x30]
100514114: 97efc78b    	bl	0x100105f40 <__text+0x104f40>    ; -> strings.ToLower
100514118: f100383f    	cmp	x1, #0xe
10051411c: 5400022b    	b.lt	0x100514160 <__text+0x513160>
100514120: f9400001    	ldr	x1, [x0]
100514124: f8406002    	ldur	x2, [x0, #0x6]
100514128: d28e6c43    	mov	x3, #0x7362             ; =29538
10051412c: f2ac6de3    	movk	x3, #0x636f, lsl #16
100514130: f2ccad63    	movk	x3, #0x656b, lsl #32
100514134: f2e5ae83    	movk	x3, #0x2d74, lsl #48
100514138: eb03005f    	cmp	x2, x3
10051413c: 9a9f17e2    	cset	x2, eq
100514140: d28cae63    	mov	x3, #0x6573             ; =25971
100514144: f2a5ac63    	movk	x3, #0x2d63, lsl #16
100514148: f2ccaee3    	movk	x3, #0x6577, lsl #32
10051414c: f2ee6c43    	movk	x3, #0x7362, lsl #48
100514150: eb03003f    	cmp	x1, x3
100514154: 9a9f17e1    	cset	x1, eq
100514158: 8a020020    	and	x0, x1, x2
10051415c: 14000002    	b	0x100514164 <__text+0x513164>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.protectedHeader
100514160: aa1f03e0    	mov	x0, xzr
100514164: f85f83fd    	ldur	x29, [sp, #-0x8]
100514168: f84207fe    	ldr	x30, [sp], #0x20
10051416c: d65f03c0    	ret
100514170: a90087e0    	stp	x0, x1, [sp, #0x8]
100514174: aa1e03e3    	mov	x3, x30
100514178: 97edc76e    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
10051417c: a94087e0    	ldp	x0, x1, [sp, #0x8]
100514180: 17ffff3c    	b	0x100513e70 <__text+0x512e70>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.protectedHeader
		...
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.cloneHeaders
RANGE: 0x100514190-0x1005142a0
===============================================================

0000000100001000 <__text>:
100514190: f9400b90    	ldr	x16, [x28, #0x10]
100514194: d100c3f1    	sub	x17, sp, #0x30
100514198: eb10023f    	cmp	x17, x16
10051419c: 54000769    	b.ls	0x100514288 <__text+0x513288>
1005141a0: f8150ffe    	str	x30, [sp, #-0xb0]!
1005141a4: f81f83fd    	stur	x29, [sp, #-0x8]
1005141a8: d10023fd    	sub	x29, sp, #0x8
1005141ac: f9005fe0    	str	x0, [sp, #0xb8]
1005141b0: b4000060    	cbz	x0, 0x1005141bc <__text+0x5131bc>
1005141b4: f9400001    	ldr	x1, [x0]
1005141b8: 14000002    	b	0x1005141c0 <__text+0x5131c0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.cloneHeaders
1005141bc: aa1f03e1    	mov	x1, xzr
1005141c0: d0003380    	adrp	x0, 0x100b86000 <_xpc_date_create_from_current+0x100b86000>
1005141c4: 91002000    	add	x0, x0, #0x8
1005141c8: aa1f03e2    	mov	x2, xzr
1005141cc: 97edab39    	bl	0x10007eeb0 <__text+0x7deb0>    ; -> runtime.makemap
1005141d0: f90023e0    	str	x0, [sp, #0x40]
1005141d4: 910123e2    	add	x2, sp, #0x48
1005141d8: a9007c5f    	stp	xzr, xzr, [x2]
1005141dc: a9017c5f    	stp	xzr, xzr, [x2, #0x10]
1005141e0: a9027c5f    	stp	xzr, xzr, [x2, #0x20]
1005141e4: a9037c5f    	stp	xzr, xzr, [x2, #0x30]
1005141e8: a9047c5f    	stp	xzr, xzr, [x2, #0x40]
1005141ec: a9057c5f    	stp	xzr, xzr, [x2, #0x50]
1005141f0: d0003380    	adrp	x0, 0x100b86000 <_xpc_date_create_from_current+0x100b86000>
1005141f4: 91002000    	add	x0, x0, #0x8
1005141f8: f9405fe1    	ldr	x1, [sp, #0xb8]
1005141fc: 97ec3771    	bl	0x100021fc0 <__text+0x20fc0>    ; -> runtime.mapIterStart
100514200: 14000004    	b	0x100514210 <__text+0x513210>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.cloneHeaders
100514204: f9000002    	str	x2, [x0]
100514208: 910123e0    	add	x0, sp, #0x48
10051420c: 97ec3789    	bl	0x100022030 <__text+0x21030>    ; -> runtime.mapIterNext
100514210: a9448fe2    	ldp	x2, x3, [sp, #0x48]
100514214: b4000322    	cbz	x2, 0x100514278 <__text+0x513278>
100514218: a9400440    	ldp	x0, x1, [x2]
10051421c: a9400c62    	ldp	x2, x3, [x3]
100514220: f9001be3    	str	x3, [sp, #0x30]
100514224: f9001fe2    	str	x2, [sp, #0x38]
100514228: 97efca5e    	bl	0x100106ba0 <__text+0x105ba0>    ; -> strings.TrimSpace
10051422c: 97f9bc8d    	bl	0x100383460 <__text+0x382460>    ; -> net/textproto.CanonicalMIMEHeaderKey
100514230: aa0003e2    	mov	x2, x0
100514234: aa0103e3    	mov	x3, x1
100514238: d0003380    	adrp	x0, 0x100b86000 <_xpc_date_create_from_current+0x100b86000>
10051423c: 91002000    	add	x0, x0, #0x8
100514240: f94023e1    	ldr	x1, [sp, #0x40]
100514244: 97ebe03b    	bl	0x10000c330 <__text+0xb330>    ; -> runtime.mapassign_faststr
100514248: f9401be2    	ldr	x2, [sp, #0x30]
10051424c: f9000402    	str	x2, [x0, #0x8]
100514250: f00040bb    	adrp	x27, 0x100d2b000 <_xpc_date_create_from_current+0x100d2b000>
100514254: b94c2362    	ldr	w2, [x27, #0xc20]
100514258: 35000062    	cbnz	w2, 0x100514264 <__text+0x513264>
10051425c: f9401fe2    	ldr	x2, [sp, #0x38]
100514260: 17ffffe9    	b	0x100514204 <__text+0x513204>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.cloneHeaders
100514264: f9400001    	ldr	x1, [x0]
100514268: 97edcec2    	bl	0x100087d70 <__text+0x86d70>    ; -> runtime.gcWriteBarrier2
10051426c: f9401fe2    	ldr	x2, [sp, #0x38]
100514270: a9000722    	stp	x2, x1, [x25]
100514274: 17ffffe4    	b	0x100514204 <__text+0x513204>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.cloneHeaders
100514278: f94023e0    	ldr	x0, [sp, #0x40]
10051427c: f85f83fd    	ldur	x29, [sp, #-0x8]
100514280: f84b07fe    	ldr	x30, [sp], #0xb0
100514284: d65f03c0    	ret
100514288: f90007e0    	str	x0, [sp, #0x8]
10051428c: aa1e03e3    	mov	x3, x30
100514290: 97edc728    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
100514294: f94007e0    	ldr	x0, [sp, #0x8]
100514298: 17ffffbe    	b	0x100514190 <__text+0x513190>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.cloneHeaders
10051429c: 00000000    	udf	#0x0
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.(*Config).ResolveProxy
RANGE: 0x1005142a0-0x100514370
===============================================================

0000000100001000 <__text>:
1005142a0: f9400b90    	ldr	x16, [x28, #0x10]
1005142a4: d103c3f1    	sub	x17, sp, #0xf0
1005142a8: eb10023f    	cmp	x17, x16
1005142ac: 54000529    	b.ls	0x100514350 <__text+0x513350>
1005142b0: d105c3f4    	sub	x20, sp, #0x170
1005142b4: a93ffa9d    	stp	x29, x30, [x20, #-0x8]
1005142b8: 9100029f    	mov	sp, x20
1005142bc: d10023fd    	sub	x29, sp, #0x8
1005142c0: f900c3e1    	str	x1, [sp, #0x180]
1005142c4: b4000420    	cbz	x0, 0x100514348 <__text+0x513348>
1005142c8: 910303e3    	add	x3, sp, #0xc0
1005142cc: ad404410    	ldp	q16, q17, [x0]
1005142d0: ad004470    	stp	q16, q17, [x3]
1005142d4: ad414410    	ldp	q16, q17, [x0, #0x20]
1005142d8: ad014470    	stp	q16, q17, [x3, #0x20]
1005142dc: ad424410    	ldp	q16, q17, [x0, #0x40]
1005142e0: ad024470    	stp	q16, q17, [x3, #0x40]
1005142e4: ad434410    	ldp	q16, q17, [x0, #0x60]
1005142e8: ad034470    	stp	q16, q17, [x3, #0x60]
1005142ec: ad444410    	ldp	q16, q17, [x0, #0x80]
1005142f0: ad044470    	stp	q16, q17, [x3, #0x80]
1005142f4: f9405019    	ldr	x25, [x0, #0xa0]
1005142f8: f9005079    	str	x25, [x3, #0xa0]
1005142fc: 910023e4    	add	x4, sp, #0x8
100514300: ad404470    	ldp	q16, q17, [x3]
100514304: ad004490    	stp	q16, q17, [x4]
100514308: ad414470    	ldp	q16, q17, [x3, #0x20]
10051430c: ad014490    	stp	q16, q17, [x4, #0x20]
100514310: ad424470    	ldp	q16, q17, [x3, #0x40]
100514314: ad024490    	stp	q16, q17, [x4, #0x40]
100514318: ad434470    	ldp	q16, q17, [x3, #0x60]
10051431c: ad034490    	stp	q16, q17, [x4, #0x60]
100514320: ad444470    	ldp	q16, q17, [x3, #0x80]
100514324: ad044490    	stp	q16, q17, [x4, #0x80]
100514328: f9405079    	ldr	x25, [x3, #0xa0]
10051432c: f9005099    	str	x25, [x4, #0xa0]
100514330: aa0103e0    	mov	x0, x1
100514334: aa0203e1    	mov	x1, x2
100514338: 97fffe0a    	bl	0x100513b60 <__text+0x512b60>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.Config.ResolveProxy
10051433c: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100514340: 9105c3ff    	add	sp, sp, #0x170
100514344: d65f03c0    	ret
100514348: 97ec11e2    	bl	0x100018ad0 <__text+0x17ad0>    ; -> runtime.panicwrap
10051434c: d503201f    	nop
100514350: a90087e0    	stp	x0, x1, [sp, #0x8]
100514354: f9000fe2    	str	x2, [sp, #0x18]
100514358: aa1e03e3    	mov	x3, x30
10051435c: 97edc6f5    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
100514360: a94087e0    	ldp	x0, x1, [sp, #0x8]
100514364: f9400fe2    	ldr	x2, [sp, #0x18]
100514368: 17ffffce    	b	0x1005142a0 <__text+0x5132a0>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.(*Config).ResolveProxy
10051436c: 00000000    	udf	#0x0
===============================================================
FUNC: github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.(*Config).Validate
RANGE: 0x100514370-0x100514430
===============================================================

0000000100001000 <__text>:
100514370: f9400b90    	ldr	x16, [x28, #0x10]
100514374: d10383f1    	sub	x17, sp, #0xe0
100514378: eb10023f    	cmp	x17, x16
10051437c: 540004c9    	b.ls	0x100514414 <__text+0x513414>
100514380: d10583f4    	sub	x20, sp, #0x160
100514384: a93ffa9d    	stp	x29, x30, [x20, #-0x8]
100514388: 9100029f    	mov	sp, x20
10051438c: d10023fd    	sub	x29, sp, #0x8
100514390: b40003e0    	cbz	x0, 0x10051440c <__text+0x51340c>
100514394: 9102c3e1    	add	x1, sp, #0xb0
100514398: ad404410    	ldp	q16, q17, [x0]
10051439c: ad004430    	stp	q16, q17, [x1]
1005143a0: ad414410    	ldp	q16, q17, [x0, #0x20]
1005143a4: ad014430    	stp	q16, q17, [x1, #0x20]
1005143a8: ad424410    	ldp	q16, q17, [x0, #0x40]
1005143ac: ad024430    	stp	q16, q17, [x1, #0x40]
1005143b0: ad434410    	ldp	q16, q17, [x0, #0x60]
1005143b4: ad034430    	stp	q16, q17, [x1, #0x60]
1005143b8: ad444410    	ldp	q16, q17, [x0, #0x80]
1005143bc: ad044430    	stp	q16, q17, [x1, #0x80]
1005143c0: f9405019    	ldr	x25, [x0, #0xa0]
1005143c4: f9005039    	str	x25, [x1, #0xa0]
1005143c8: 910023e0    	add	x0, sp, #0x8
1005143cc: ad404430    	ldp	q16, q17, [x1]
1005143d0: ad004410    	stp	q16, q17, [x0]
1005143d4: ad414430    	ldp	q16, q17, [x1, #0x20]
1005143d8: ad014410    	stp	q16, q17, [x0, #0x20]
1005143dc: ad424430    	ldp	q16, q17, [x1, #0x40]
1005143e0: ad024410    	stp	q16, q17, [x0, #0x40]
1005143e4: ad434430    	ldp	q16, q17, [x1, #0x60]
1005143e8: ad034410    	stp	q16, q17, [x0, #0x60]
1005143ec: ad444430    	ldp	q16, q17, [x1, #0x80]
1005143f0: ad044410    	stp	q16, q17, [x0, #0x80]
1005143f4: f9405039    	ldr	x25, [x1, #0xa0]
1005143f8: f9005019    	str	x25, [x0, #0xa0]
1005143fc: 97fffb81    	bl	0x100513200 <__text+0x512200>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.Config.Validate
100514400: a97ffbfd    	ldp	x29, x30, [sp, #-0x8]
100514404: 910583ff    	add	sp, sp, #0x160
100514408: d65f03c0    	ret
10051440c: 97ec11b1    	bl	0x100018ad0 <__text+0x17ad0>    ; -> runtime.panicwrap
100514410: d503201f    	nop
100514414: f90007e0    	str	x0, [sp, #0x8]
100514418: aa1e03e3    	mov	x3, x30
10051441c: 97edc6c5    	bl	0x100085f30 <__text+0x84f30>    ; -> runtime.morestack_noctxt
100514420: f94007e0    	ldr	x0, [sp, #0x8]
100514424: 17ffffd3    	b	0x100514370 <__text+0x513370>    ; -> github.com/Wei-Shaw/sub2api/plugins/openai-ws-sse-accelerator/internal/pluginconfig.(*Config).Validate
		...
