bits 16
org 0x7C00

	xor ax, ax
	mov ds, ax
	xor bx, bx
	cld
	mov si, msg
	mov ah, 0x0E
next:
	lodsb
	test al, al
	jz hang
	int 0x10
	jmp next
hang:
	hlt
	jmp hang

msg db "Hello from EmberKernel", 0

times 510-($-$$) db 0
dw 0xAA55
