[BITS 16]
org 0x7C00

start:
  cli
  xor ax, ax
  mov ds, ax
  mov es, ax
  mov ss, ax
  mov sp, 0x7C00
  sti

  mov si, message
print_loop:
  lodsb
  test al, al
  jz idle
  mov ah, 0x0E
  mov bx, 0x0007
  int 0x10
  jmp print_loop

idle:
  hlt
  jmp idle

message db "Custom bootloader ready.", 0

times 510 - ($ - $$) db 0
dw 0xAA55