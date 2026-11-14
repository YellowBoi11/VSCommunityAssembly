;// Quiz 5 - Outline code
;// This is the starting point for Quiz 5.
;// You are to read through and fully comment the FillMatrix, ResetMatrix, and PrintMatrix procedures.
;// Then you will implement the CheckRow, CheckCols, and CheckDiag procedures.
;// Your completed program should print out all "words" found in the matrix.
;// (A "word" is a string of 5 characters with exactly 2 vowels).
;// Submit your finished program on Canvas.

Include Irvine32.inc


FillMatrix PROTO m : PTR BYTE, mLen : BYTE
ResetMatrix PROTO m : PTR BYTE, mLen : BYTE
PrintMatrix PROTO m : PTR BYTE

CheckRow PROTO m : PTR BYTE
CheckCols PROTO m : PTR BYTE
CheckDiag PROTO  m : PTR BYTE

.data
matrix BYTE 25 dup(? )
matrixLength BYTE 0
noWords BYTE 'No words in matrix.', 0ah, 0dh, 0h
continuePrompt BYTE 'Check another matrix? (Y/N)', 0h

.code
main proc

mov matrixLength, lengthof matrix

Start :
mov edx, 0
;// clear and reset the matrix on each iteration
INVOKE ResetMatrix, ADDR matrix, matrixLength
INVOKE FillMatrix, ADDR matrix, matrixLength
INVOKE PrintMatrix, ADDR matrix
;// check and print words horizontally, vertically, and diagonally
INVOKE CheckRow, ADDR matrix
INVOKE CheckCols, ADDR matrix
INVOKE CheckDiag, ADDR matrix
call crlf

;// if no words found,  print message
cmp edi, 0
jne cont
mov edx, OFFSET noWords
call WriteString


cont :
;// get loop input
mov edx, OFFSET continuePrompt
call WriteString
call readChar
cmp al, 'n'
je quit
cmp al, 'N'
je quit
call crlf
jmp Start

quit :

exit
main endp


;//-------------------------------------------------------------------------------------
;// FillMatrix
;// Description: Fills the matrix with letters, half of which will be vowels. 
;// Receives: an address to the matrix and the number of elements in that matrix
;// Returns:  The matrix filled with letters, with a 50/50 chance between vowels and consonants
FillMatrix PROC m : PTR BYTE, mlen : BYTE

.data
;// the two arrays to choose from
Con BYTE "BCDFGHJKLMNPQRSTVWXYZ", 0h
Vow BYTE "AEIOU", 0h

.code

; Reset the seed
call Randomize

; length of the matrix and offset in ecx edi
movzx ecx, mlen
mov edi, m

L1:
; loads al with random 32 bit int
call Random32

; Checks if al's last bit is 1
Test al, 1 
je cons ; puts a consanant in

vowel:
; Fills the matrix position with a vowel and a semi-rendom value
mov edx, 0
mov ebx, 5 ; size of vowel
div ebx ; eax is a random value, so edx is a random index
mov esi, OFFSET vow
mov al, [esi + edx] ; random value from vow array
mov[edi + ecx - 1], al ; load random value into matrix
loop L1
jmp full ; if fully filled, finish

cons:
; fills the matrix position with a conanant and a semi-random value in eax
mov edx, 0 ; clear edx
mov ebx, 21 ; size of consanant
div ebx ; divide the semi random balue by 21 so it can be a remainder between 0 - 20
mov esi, OFFSET con
mov al, [esi + edx] ; semi-random value from consanant into al
mov[edi + ecx - 1], al ; load into matrix
loop L1

; Once iterated fully
full :
ret

FillMatrix endp
;//-------------------------------------------------------------------------------------

;//-------------------------------------------------------------------------------------
;// ResetMatrix
;// Receives: address of the matrix and it's length
;// Returns:  the matrix reset to all 0's
ResetMatrix PROC m : PTR BYTE, mLen : BYTE

; move the length, offset, and zero into the right
movzx ecx, mLen ; counter is the length
mov esi, m ; esi is matrix offset
mov al, 0 ; reset char
clear :
  ; load zero into the matrix position from al until the full length is traversed
	mov[esi + ecx - 1], al
	loop clear

	ret

	ResetMatrix endp
	;//-------------------------------------------------------------------------------------

;//-------------------------------------------------------------------------------------
;// printMatrix
;// Description: Prints the matrix in 5x5 format
;// Receives: address of the matrix
;// Returns:  matrix printed to console in 5x5 format
PrintMatrix PROC m : PTR BYTE

.data
rowInd BYTE 0

.code
mov ecx, 5 ; row size
mov edi, m ; offset
rowSz = 5
line:
; increment the line
mov esi, 0
push ecx
mov ecx, 5 ; iterate the number of columns
index:
; mov the value at the row + col into al and print it
mov al, [edi + esi] ; edi[index]
call writeChar
mov al, ' ' ; print a space
call writeChar
inc esi ; incement the column
loop index ; loop if not through the row yet
pop ecx
add edi, rowSz ; increment the row
call crlf ; newline for new row
loop line

ret

PrintMatrix endp
;//-------------------------------------------------------------------------------------

;//-------------------------------------------------------------------------------------
;// CheckRow
;// Description: Checks matrix for horizontal words and prints them
;// Receives: address of the matrix
;// Returns:  all horizontal words printed to console
;// Hint: lodsb might be useful. 

CheckRow PROC m : PTR BYTE
.data
wordSpacer BYTE ', ', 0h

.code
rowSize = 5

;// YOUR CODE HERE

cld
mov eax, 0
mov edi, 0 ; word counter
mov ebx, 0 ; Row counter
mov ecx, 5
mov esi, m ; offset

RowCheckRow:
  mov edx, 0 ; Vowel counter
  push ecx
  mov ecx, 5 ; iterate the number of columns
ColCheckRow:
  mov al, [esi]
  inc esi
  cmp al, 'A'
  je VowelFound
  cmp al, 'E'
  je VowelFound
  cmp al, 'I'
  je VowelFound
  cmp al, 'O'
  je VowelFound
  cmp al, 'U'
  je VowelFound
  loop ColCheckRow


  ; When column checked
EndRowCheckRow:
  pop ecx
  inc ebx 
  loop RowCheckRow
  jmp CheckRowExit 

VowelFound:
  inc edx 
  cmp edx, 2
  je WordFound
  loop ColCheckRow ; loop 
  jmp EndRowCheckRow ; end outer loop

WordFound:
  push esi
  mov esi, m
  inc edi ; inc word counter
  mov eax, ebx ; load row into eax
  mov edx, 0 ; zero edx
  push ecx ; Need more registers
  mov ecx, 5
  mul ecx; multiply eax by row size
  pop ecx
  add esi, eax ; get row 
  push ecx 
  mov ecx, 5
  mov edx, 0 ; column counter

; output the word
PrintWord:
  mov al, [esi + edx]
  call WriteChar 
  inc edx 
  loop PrintWord
  pop ecx
  pop esi
  inc ebx
  mov edx, offset wordSpacer
  call WriteString
  pop ecx

  ; Set esi straight 
  mov esi, m 
  mov eax, 5
  mul ebx
  add esi, eax

  ; Jump too far, manual check
  dec ecx 
  cmp ecx, 0 
  je CheckRowExit 
  jmp RowCheckRow
; Exit
CheckRowExit:
ret

CheckRow endp
;//-------------------------------------------------------------------------------------

;//-------------------------------------------------------------------------------------
;// CheckCols
;// Description: Checks matrix for vertical words and prints them.
;// Receives:	address of the matrix 
;// Returns:	vertical words printed to screen

CheckCols PROC m : PTR BYTE
.data
wordSpace BYTE ', ', 0h

.code
rowSize = 5
;// YOUR CODE HERE

cld
mov eax, 0
mov ebx, 0 ; Row counter
mov ecx, 5

ColCheckCol:
  mov esi, m ; reset offset
  add esi, ebx
  mov edx, 0 ; Vowel counter
  push ecx
  mov ecx, 5 ; iterate the number of columns
RowCheckCol:
  mov al, [esi]
  add esi, 5 ; add five to esi
  cmp al, 'A'
  je VowelFound
  cmp al, 'E'
  je VowelFound
  cmp al, 'I'
  je VowelFound
  cmp al, 'O'
  je VowelFound
  cmp al, 'U'
  je VowelFound
  loop RowCheckCol


  ; When column checked
EndColCheckCol:
  pop ecx
  inc ebx 
  loop ColCheckCol
  jmp CheckColExit 

VowelFound:
  inc edx 
  cmp edx, 2
  je WordFound
  loop RowCheckCol ; loop 
  jmp EndColCheckCol ; end outer loop

WordFound:
  mov esi, m
  add esi, ebx ; Mov esi back to the beginning of the line
  inc edi ; inc word counter
  push ecx 
  mov ecx, 5
  mov edx, 0 ; column counter

; output the word
PrintWord:
  mov al, [esi]
  call WriteChar 
  add esi, 5
  loop PrintWord
  pop ecx
  inc ebx
  mov edx, offset wordSpacer
  call WriteString
  pop ecx

  ; Jump too far, manual check
  dec ecx 
  cmp ecx, 0 
  je CheckColExit 
  jmp ColCheckCol
; Exit
CheckColExit:

ret

CheckCols endp
;//-------------------------------------------------------------------------------------

;//-------------------------------------------------------------------------------------
;// CheckDiag
;// Description: Checks matrix for diagonal words and prints them.
;// Receives:	 address of matrix
;// Returns:	 diagonal words printed to console
CheckDiag PROC  m : PTR BYTE

.data
wordsp BYTE ', ', 0h

.code

rowsize = 5

;// YOUR CODE HERE
; The best way I can think to do this is a section for each case
mov esi, m
mov ecx, 5
mov edx, 0 ; vowel counter

; Only two cases, check them both
CheckLeftToRight:
  mov al, [esi]
  add esi, 6 ; The difference is consistent
  cmp al, 'A'
  je VowelFoundLeftToRight ; Different jumps depending on the direction
  cmp al, 'E'
  je VowelFoundLeftToRight
  cmp al, 'I'
  je VowelFoundLeftToRight
  cmp al, 'O'
  je VowelFoundLeftToRight
  cmp al, 'U'
  je VowelFoundLeftToRight
  loop CheckLeftToRight
  jmp BeforeRightToLeft

WordFoundLeftToRight:
  mov ecx, 5
  mov esi, m 
  mov edx, offset wordsp

LeftToRightWordLoop:
  mov al, [esi]
  add esi, 6 ; the difference is consistent each time
  call WriteChar
  loop LeftToRightWordLoop
  call WriteString 
  jmp BeforeRightToLeft

VowelFoundLeftToRight:
  inc edx 
  cmp edx, 2
  je WordFoundLeftToRight ; Jump to word output prepairation
  loop CheckLeftToRight ; loop 

; Falltrhough to next one
BeforeRightToLeft:
  mov ecx, 5
  mov edx, 0 ; vowel count is zero now
  mov esi, m
  add esi, 4 ; set esi to the top right

CheckRightToLeft:
  mov al, [esi]
  add esi, 4 ; the difference is the same
  cmp al, 'A'
  je VowelFoundRighttoleft ; Different jumps depending on the direction
  cmp al, 'E'
  je VowelFoundRightToLeft
  cmp al, 'I'
  je VowelFoundRightToLeft
  cmp al, 'O'
  je VowelFoundRightToLeft
  cmp al, 'U'
  je VowelFoundRightToLeft
  loop CheckRightToLeft
  jmp done

WordFoundRightToLeft:
  mov ecx, 5
  mov esi, m 
  add esi, 4 ; Put it in the top right
  mov edx, offset wordsp

RightToLeftWordLoop:
  mov al, [esi]
  add esi, 4 ; the difference is consistent each time
  call WriteChar
  loop RightToLeftWordLoop
  call WriteString 
  jmp done
  

VowelFoundRightToLeft:
  inc edx
  cmp edx, 2 
  je WordFoundRightToleft
  loop CheckRightToleft

done :
ret

CheckDiag endp
;//-------------------------------------------------------------------------------------

END main
