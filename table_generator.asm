org 100h

section .data
    msg db 13,10,"Enter a number (1-20): $"
    err_range db 13,10,"Error: Number must be between 1 and 20!", 13,10,'$'
    retry_msg db 13,10,13,10,"Would you like to try another number? (y/n): $"
    newline db 13, 10, '$'
    x_str db " x $"
    eq_str db " = $"

section .bss
    num resb 1

section .text
start:
    ; Display prompt
    mov ah, 09h
    mov dx, msg
    int 21h

    call read_input  ; Returns number in AX
    
    ; --- RANGE CHECK ---
    cmp ax, 1
    jb invalid_range_label
    cmp ax, 20
    ja invalid_range_label

    mov [num], al    
    mov bl, 1        

loop_start:
    mov ah, 09h
    mov dx, newline
    int 21h

    xor ax, ax
    mov al, [num]
    call print_any_num

    mov ah, 09h
    mov dx, x_str
    int 21h

    xor ax, ax
    mov al, bl
    call print_any_num

    mov ah, 09h
    mov dx, eq_str
    int 21h

    xor ax, ax
    mov al, [num]
    mul bl           
    call print_any_num

    inc bl
    cmp bl, 10       ; Show 10 rows
    jbe loop_start

ask_retry:
    mov ah, 09h
    mov dx, retry_msg
    int 21h

    mov ah, 01h      ; Read char
    int 21h

    cmp al, 'y'
    je start
    cmp al, 'Y'
    je start
    cmp al, 'n'
    je exit_prog
    cmp al, 'N'
    je exit_prog
    jmp ask_retry    ; Invalid key, ask again

invalid_range_label:
    mov ah, 09h
    mov dx, err_range
    int 21h
    jmp start

exit_prog:
    mov ax, 4C00h
    int 21h

; --- Procedure: Read Input ---
read_input:
    xor bx, bx
next_digit_loop:
    mov ah, 01h
    int 21h
    cmp al, 13       ; Enter key
    je input_done
    sub al, '0'      
    mov cl, al
    mov ax, bx
    mov dx, 10
    mul dx
    add ax, cx
    mov bx, ax
    jmp next_digit_loop
input_done:
    mov ax, bx       
    ret

; --- Procedure: Print Number ---
print_any_num:
    push ax
    push bx
    push cx
    push dx
    mov cx, 0
    mov bx, 10
div_loop:
    xor dx, dx
    div bx
    push dx
    inc cx
    test ax, ax
    jnz div_loop
pri_loop:
    pop dx
    add dl, '0'
    mov ah, 02h
    int 21h
    loop pri_loop
    pop dx
    pop cx
    pop bx
    pop ax
    ret