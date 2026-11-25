TITLE FinalProject.asm

Comment @
Luca Pendlton
11/19/26
PA6
Description: Menu-based game where you can play connect 3 on a 4x4 grid. You 
can choose between playing two player, playing against a computer, or watching
two computers duke it out. You get to choose what column you place your chip
in. Getting three in a row is a victory!
@


Include Irvine32.inc

ClearEAX textequ <mov eax, 0>
ClearEBX textequ <mov ebx, 0>
ClearECX textequ <mov ecx, 0>
ClearEDX textequ <mov edx, 0>
ClearESI textequ <mov esi, 0>
ClearEDI textequ <mov edi, 0>

ROWSIZE = 4
COLSIZE = 4

PrintBoard PROTO, board:ptr byte
PlayColumn PROTO, board:ptr byte, player:byte
CheckBoard PROTO, board:ptr byte, player:byte

.data 

gameBoard byte 0, 0, 0, 0,
               0, 0, 0, 0,
               0, 0, 0, 0,
               0, 0, 0, 0

currentPlayer byte ?

VictoryMessage byte "Victory!",0
drawMessage byte "draw",0
.code 
main PROC

  ; Randomize the first player
  call randomize
  mov eax, 2

  call RandomRange

  inc al 
  mov currentPlayer, al

PlayGame:
  INVOKE PrintBoard, offset gameBoard
  INVOKE PlayColumn, offset gameBoard, currentPlayer
  INVOKE CheckBoard, offset gameboard, currentPlayer
  cmp eax, 1
  je playerVictory
  cmp eax, 2 
  je playerDraw

  ; Switch between 1 and 2
  mov al, currentPlayer
  xor al, 00000011b ; switch between with an xor
  mov currentPlayer, al
  jmp PlayGame

playerDraw:
    mov edx, offset drawMessage
    call WriteString
    jmp EndProgram
    
playerVictory:
    mov edx, offset victoryMessage
    call WriteString
  
EndProgram:
  exit 
main ENDP


;---------------------------------- 
PrintBoard PROC, board:ptr byte
; Outputs the 4x4 board with it's rown numbers and currenty played chips 
; Recieves: A offset to a 4x4 2d matrix array
; Returns: nothing 
;---------------------------------- 
LOCAL currentIndex:byte
.data 
firstLines byte "  1   2   3   4  ", 0Ah, 0Dh,
                "-----------------", 0
spaces byte "   ", 0
secondLines byte "-----------------", 0Ah, 0Dh, 0

.code
  call clrscr
  ClearEBX
  ; Set the index to zero
  mov al, 1
  mov currentIndex, al

  ; Print out the first lines and |
  mov edx, offset firstLines
  call WriteString

  ; This will stay in AL the whole time
  mov al, '|'

  ; Board arr 
  mov esi, board

  ; Set the loop num
  mov ecx, 16

BoardPrint:
  ; Check for newline 
  push eax 
  ClearEDX 
  movzx eax, currentIndex 
  mov ebx, 4
  div ebx

  pop eax
  cmp edx, 1
  jne bypassNewline

  call crlf 
  call WriteChar 

bypassNewLine:
  mov edx, offset spaces
  mov bl, [esi]

  cmp bl, 1
  jg YellowChip
  jl Empty

  ; If a blue chip 
  push eax
  mov al, 10h
  call SetTextColor
  call WriteString
  jmp EndBoardPrint

YellowChip:
  push eax 
  mov al, 0E0h
  call SetTextColor 
  call WriteString 
  jmp EndBoardPrint 

Empty:
  push eax 
  call WriteString 

EndBoardPrint:
  mov al, 0Fh
  call SetTextColor
  pop eax 
  call WriteChar
  inc currentIndex 
  inc esi

  Loop BoardPrint 

  call crlf
  mov edx, offset secondLines
  call WriteString

  ret 

printBoard endp

;---------------------------------- 
PlayColumn PROC, board: ptr byte, player: byte
; Asks the player which column they'd like to play in. Asks again if it's in
; an invalid play spot (not between 1 and 4, or in a filled column). It then
; places the played chip in the bottom row of said column
; Recieves: A offset to a 4x4 2d matrix array,  player
; Returns: nothing 
;---------------------------------- 
.data 
  columnPromptMessage byte "Which column would you like to play [1 - 4]?", 0Ah, 0Dh, 0 
  columnInvalidMessage byte "Invalid column. Try again.", 0Ah, 0Dh, 0
.code

  ; Initialization of esi
  mov esi, board 
columnPrompt:

  ; Ask user for number between 1 & 4
  mov edx, offset columnPromptMessage
  call WriteString
  call ReadDec

  ; Make sure that column is between 1 and 4
  cmp al, 1
  jl columnInvalid
  cmp al, 4
  jg columnInvalid

  ; Fix index
  dec al

  mov bl, byte ptr [esi + eax]

  cmp bl, 0 
  jne columnInvalid ; jump if the number in the column is anything other than 0

  mov ecx, 4

columnSelect:
  add esi, eax 
  mov al, 4

  ; Doesnt matter on last iteration
  mov bl, [esi + eax]
  cmp bl, 0 
  loopz columnSelect

  mov bl, player
  mov byte ptr [esi], bl
  jmp PlayColumnEnd

columnInvalid:
  mov edx, offset columnInvalidMessage
  call WriteString
  jmp columnPrompt

PlayColumnEnd:
  ret

PlayColumn ENDP

;---------------------------------- 
CheckBoard PROC, board: ptr byte, player: byte
; Checks the 4x4 matrix board for a three in a row completion, or a draw. It 
; does this in three parts. Columns, rows, across. Each one has slightly
; differing conditions, but they each iterate 8 times, and iterate 3 times 
; internally. Short circuit if a victory is found. 
; Recieves: The offset of the board and the current player on the stack. 
; Returns: eax with 1 = victory, 0 = loss, 2 = draw.
;---------------------------------- 
LOCAL diagOffset:byte
  mov esi, board
  mov ecx, 8 ; loop counter

CheckColumns:
  push ecx 
  mov ecx, 3 ; internal iterationi for the actual checking
  mov edx, 0 ; number of player chips counter

  ; set the offset for checking each chip
  mov eax, 0

; Internal loop for checking each chip
CheckColChip:
  mov bl, [esi + eax]
  cmp bl, player
  jne BypassEDXIncCol ; bypass the increment
  inc edx

BypassEDXIncCol:
  add eax, 4
  loop CheckColChip

  inc esi ; move to the next column to be checked

  pop ecx

  ; Checks if edx = 3
  cmp edx, 3 
  je victory

  loop CheckColumns

  ; next loop boilerplate
  mov esi, board
  mov ecx, 8 ; loop counter

  ; set the offset for changing the start of each three in a row check, but this
  ; needs to be alternated uses an xor to change how much needs to be added
  mov ebx, 3

CheckRows:
  push ecx 
  mov ecx, 3 ; internal iterationi for the actual checking
  mov edx, 0 ; number of player chips counter

  mov eax, 0

; Internal loop for checking each chip
CheckRowChip:
  push ebx
  mov bl, [esi + eax]
  cmp bl, player
  jne BypassEDXIncRow ; bypass the increment
  inc edx

BypassEDXIncRow:
  inc eax
  pop ebx

  loop CheckRowChip

  xor ebx, 00000010b ; alternates between 1 and three for checking rows
  add esi, ebx ; move to the next column to be checked

  pop ecx

  ; Checks if edx = 3
  cmp edx, 3 
  je victory

  loop CheckRows

  ; next loop boilerplate
  mov esi, board
  mov ecx, 8 ; loop counter

  ; set the offset for checking each chip, but this needs to be alternated
  ; uses an exor to change how much needs to be added
  mov ebx, 3
  mov diagOffset, bl
  ; counts the index if esi. If the index is even (0, 2, 4, 6) it will xor ebx
  ; with 00000110b to alternate between 3 and 5. This will check either right 
  ; diagonals when on the left half of the board, or left diagonals when on 
  ; the right jhalf of the board
  mov eax, 0  

CheckDiags:
  push ecx
  mov ecx, 3
  mov edx, 0 ; number of player chips counted

  ; Checks if eax is even to alternate index offset
  mov bl, diagOffset
  push eax
  test eax, 1
  jnz BypassXorDiagOffset ; bypass the xoring of ebx

  xor ebx, 00000110b ; alternates between + 3 and + 5
  mov diagOffset, bl

BypassXorDiagOffset:
  clearEBX
; Internal loop for checking each chip
CheckDiagChip:
  mov al, [esi + ebx]
  cmp al, player
  jne BypassEDXIncDiag
  inc edx

BypassEDXIncDiag:
  add bl, diagOffset
  loop CheckDiagChip

  ; restore diag offset, outer loop, and index counter
  mov bl, diagOffset
  pop eax
  pop ecx
  ; move to next index
  inc esi
  inc eax

  ; Checks if edx = 3
  cmp edx, 3 
  je victory

  loop CheckDiags

  ; boilerplate for draw check loop
  mov ecx, ROWSIZE * COLSIZE
  mov esi, board
  ClearEAX

; Fairly simple loop. If any tile is zero, jump to the end. Otherwise loop. 
; Falls through to the draw case, which has been labled, even if there are no 
; jumps to it

CheckDraw:
  mov bl, [esi]
  cmp bl, 0 
  je EndCheckBoard
  inc esi 
  loop CheckDraw
  
draw:
  mov eax, 2 ; two is the return value for draw 
  jmp EndCheckBoard

victory:
  mov eax, 1
  jmp EndCheckBoard
  

EndCheckBoard:
  ret
CheckBoard ENDP

end main
