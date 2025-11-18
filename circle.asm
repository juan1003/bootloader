BITS 16
ORG 0x7C00

start:
  cli
  xor ax, ax
  mov ds, ax
  mov es, ax
  mov ss, ax
  mov sp, 0x7C00
  sti

  mov ax, 0x0013
  int 0x10

  mov ax, 0xA000
  mov es, ax

  call draw_circle

hang:
  jmp hang

draw_circle:
  push ax
  push bx
  push dx
  push si
  push di
  push bp

  mov di, [radius]
  xor bx, bx

  mov ax, di
  shl ax, 1
  mov bp, 3
  sub bp, ax

circle_loop:
  cmp bx, di
  jg circle_done

  mov [xOffset], bx
  mov [yOffset], di
  call plot_octants
  mov bx, [xOffset]
  mov di, [yOffset]

  cmp bp, 0
  jle decision_le_zero

  dec di
  mov ax, bx
  sub ax, di
  shl ax, 2
  add ax, 10
  add bp, ax
  jmp after_update

decision_le_zero:
  mov ax, bx
  shl ax, 2
  add ax, 6
  add bp, ax

after_update:
  inc bx
  jmp circle_loop

circle_done:
  pop bp
  pop di
  pop si
  pop dx
  pop bx
  pop ax
  ret

plot_octants:
  push ax
  push bx

  mov ax, [centerY]
  add ax, [yOffset]
  mov bx, [centerX]
  add bx, [xOffset]
  call plot_pixel

  mov ax, [centerY]
  add ax, [yOffset]
  mov bx, [centerX]
  sub bx, [xOffset]
  call plot_pixel

  mov ax, [centerY]
  sub ax, [yOffset]
  mov bx, [centerX]
  add bx, [xOffset]
  call plot_pixel

  mov ax, [centerY]
  sub ax, [yOffset]
  mov bx, [centerX]
  sub bx, [xOffset]
  call plot_pixel

  mov ax, [centerY]
  add ax, [xOffset]
  mov bx, [centerX]
  add bx, [yOffset]
  call plot_pixel

  mov ax, [centerY]
  add ax, [xOffset]
  mov bx, [centerX]
  sub bx, [yOffset]
  call plot_pixel

  mov ax, [centerY]
  sub ax, [xOffset]
  mov bx, [centerX]
  add bx, [yOffset]
  call plot_pixel

  mov ax, [centerY]
  sub ax, [xOffset]
  mov bx, [centerX]
  sub bx, [yOffset]
  call plot_pixel

  pop bx
  pop ax
  ret

plot_pixel:
  push dx
  mov dx, 0x0140
  mul dx
  add ax, bx
  mov si, ax
  mov al, [color]
  mov [es:si], al
  pop dx
  ret

centerX dw 160
centerY dw 100
radius  dw 60
color   db 12
xOffset dw 0
yOffset dw 0

times 510 - ($ - $$) db 0
dw 0xAA55