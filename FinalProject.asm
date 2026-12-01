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
; TODO: CREATE PlayColumnComputer proc!!!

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
PlayColumnComputer PROTO, board:ptr byte, player:byte
CheckBoard PROTO, board:ptr byte, player:byte
FullClearArr PROTO, arr:ptr byte, arrSize: dword

.data 

badInputMessage byte "Invalid Input.", 0Ah, 0Dh, 0
modeChoiceMessage byte "Welcome to Connect 3! How would you like to play?", 0Ah, 0Dh,
                "|---------- Game Modes ----------|", 0Ah, 0Dh,
                "1. Player vs Player", 0Ah, 0Dh,
                "2. Player vs Computer", 0Ah, 0Dh,
                "3. Computer vs Computer", 0Ah, 0Dh,
                "4. Quit", 0Ah, 0Dh, 0

modeChoice byte ?

gameBoard byte 16 DUP(?)
               

currentPlayer byte ?

VictoryMessage1 byte "Victory! Player ",0
VictoryMessage2 byte " wins!", 0Ah, 0Dh, 0
drawMessage byte "draw", 0Ah, 0Dh, 0
computerThinkingMessage byte "Computer is thinking...", 0
.code 
main PROC
restart:
  call clrscr
  ; Zero the game board fully
  mov eax, COLSIZE * ROWSIZE
  INVOKE FullClearArr, offset gameBoard, eax

GameChoice:
  ; Ask for game type 
  mov edx, offset modeChoiceMessage
  call WriteString
  call ReadDec 
  dec eax ; decrement it down to more easily work with 0-3 rather than 1-4

  ; immediately loop if invalid number (unsigned, so greter than three is all that's needed)
  cmp eax, 3 
  ja BadInput
  je EndProgram

  mov modeChoice, al

  ; Randomize the first player
  call randomize
  mov eax, 2

  call RandomRange

  inc al 
  mov currentPlayer, al

  mov al, modeChoice

  ; Skip if CVC
  cmp al, 2 
  je PlayGameComputer 

  ; Skip if PVP 
  cmp al, 0 
  je PlayGamePlayer

  ; Skip if player two starts (jump right to Computer)
  mov al, currentPlayer
  cmp al, 2
  je PlayGameComputer 

PlayGamePlayer:
  ; Print, Play, And Check the board for victory and draw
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

  ; Checks if it's pvp, jump if so 
  mov al, modeChoice
  cmp al, 0 
  je PlayGamePlayer

PlayGameComputer:
  ; Delay the computer for one second and print a thinking message
  INVOKE PrintBoard, offset gameBoard
  mov edx, offset computerThinkingMessage
  call WriteString
  mov eax, 1000
  call Delay

  ; Play And Check the board for victory and draw as the computer
  INVOKE PlayColumnComputer, offset gameBoard, currentPlayer
  INVOKE CheckBoard, offset gameboard, currentPlayer
  cmp eax, 1
  je playerVictory
  cmp eax, 2 
  je playerDraw
  
  ; Switch between 1 and 2
  mov al, currentPlayer
  xor al, 00000011b ; switch between with an xor
  mov currentPlayer, al

  ; Check if cvc, otherwise jump to PlayGamePlayer
  mov al, modeChoice
  cmp al, 2
  jz PlayGameComputer
  jmp PlayGamePlayer

playerDraw:
    INVOKE PrintBoard, offset gameBoard
    mov edx, offset drawMessage
    call WriteString
    call waitmsg
    jmp restart
    
playerVictory:
    INVOKE PrintBoard, offset gameBoard
    mov edx, offset victoryMessage1
    call WriteString
    movzx eax, currentPlayer
    call WriteDec
    mov edx, offset victoryMessage2
    call WriteString
    call waitmsg
    jmp restart
  
; block to jump for when a bad input is entered in the GameChoice section 
BadInput:
  call clrscr 
  mov edx, offset badInputMessage
  call WriteString 
  jmp GameChoice

; End the program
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
firstLine byte "   1     2     3     4  ", 0
spaces byte "     ", 0
secondLines byte "-------------------------", 0Ah, 0Dh, 0

.code
  call clrscr
  ClearEBX
  ; Set the index to zero
  mov al, 1
  mov currentIndex, al

  ; Print out the first lines and |
  mov edx, offset firstLine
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
  mov edx, offset secondLines
  call WriteString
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
  columnPromptMessage1 byte "Player ", 0
  columnPromptMessage2 byte ", which column would you like to play [1 - 4]?", 0Ah, 0Dh, 0 
  columnInvalidMessage byte "Invalid column. Try again.", 0Ah, 0Dh, 0
.code

  ; Initialization of esi
  mov esi, board 
columnPrompt:

  ; Ask user for number between 1 & 4
  movzx eax, player
  mov edx, offset columnPromptMessage1
  call WriteString
  call WriteDec 
  mov edx, offset columnPromptMessage2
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

;---------------------------------- 
FullClearArr PROC, arr: ptr byte, arrSize: dword
; Fully clears size number of elements in an array, sets them to 0/nullterminator
; Recieves: The offset of the array and it's size on the stack
; Returns: nothing. Empties the array
;---------------------------------- 
  
  ; Array store, and loopsize
  mov edi, arr 
  mov al, 0 
  mov ecx, arrSize

  rep stosb

  ret

FullClearArr endp

;---------------------------------- 
PlayColumnComputer PROC, board: ptr byte, player: byte
; Randomly places a chip in the valid bottom row of a random column as a given 
; player. Will generate another number if the column is invalid.
; Recieves: A offset to a 4x4 2d matrix array,  player
; Returns: nothing 
;---------------------------------- 

  ; Initialization of esi
  mov esi, board 
generatingColumn:

  ; Generate a random number between 0-3 and increment
  mov eax, 4
  call RandomRange 
  inc eax

  ; Fix index
  dec al

  mov bl, byte ptr [esi + eax]

  cmp bl, 0 
  jne generatingColumn ; jump if the number in the column is anything other than 0

  mov ecx, 4

; Finds the proper row to place the chip in
columnSelect:
  add esi, eax 
  mov al, 4

  ; Doesnt matter on last iteration
  mov bl, [esi + eax]
  cmp bl, 0 
  loopz columnSelect ; loops until zero

  mov bl, player
  mov byte ptr [esi], bl
  jmp PlayColumnEnd

PlayColumnEnd:
  ret

PlayColumnComputer ENDP
end main
