
TITLE PA6.asm

Comment @
Luca Pendlton
11/03/26
PA6
Description: Menu-based program that accepts user input and performs the following functions:
1. Find all prime numbers between 0 and an input 
2. Find the GCD of two numbers
3. Exit
@


Include Irvine32.inc

ClearEAX textequ <mov eax, 0>
ClearEBX textequ <mov ebx, 0>
ClearECX textequ <mov ecx, 0>
ClearEDX textequ <mov edx, 0>
ClearESI textequ <mov esi, 0>
ClearEDI textequ <mov edi, 0>

GCD PROTO, Numerator:sword, Denominator:sword
FindPrimes PROTO, primeArray:ptr byte, upperBound:dword
PrintResults PROTO, primeArray: ptr byte, upperBound:word, numPrimes:word

.data
menuPrompt byte 'MAIN MENU', 0Ah, 0Dh,
'--------------', 0Ah, 0Dh,
'1. Find all prime numbers between 2 and n (max of 10000):', 0Ah, 0Dh,
'2. Find the GCD of two numbers: ', 0Ah, 0Dh,
'3. Exit: ', 0Ah, 0Dh, 0h

; GCD menu stuff.
GCDPrompt byte "Enter a non-zero number between -10000 and 10000: ", 0
GCDErr byte "Invalid number.", 0Ah, 0Dh, 0
GCDinfo byte "Number #1", 9h, "Number #2", 9h, "GCD", 09h, "GCD Prime?", 0Ah, 0Dh,
'---------------------------------------------------', 0Ah, 0Dh, 0

; This needs to be global so other prodedures can access it (sucks)
bitArr byte 625 dup(0) ; 10000 / 2 = 5000 (only odd numbers) 5000 / 8 = 625 (bytes)

errormessage byte 'Invalid menu selection. Please try again.', 0Ah, 0Dh, 0h
userSelection sword 0h
userSecondSelection sword 0h
.code 

main PROC

menustart:
  ; Initial menu
  call clrscr
  mov edx, offset menuPrompt
  call WriteString
  call ReadDec
  mov userSelection, ax

; Sieve
opt1:
  cmp userSelection, 1
  jne opt2
  Call MainMenu ; Menu screen for the seive
  jmp menustart

; GCD
opt2:
  cmp userSelection, 2 
  jne opt3 

  ; Prompting for first number
  call clrscr
  mov edx, offset GCDPrompt 
  call WriteString 
  call ReadInt
  call clrscr

  ; Checking if valid
  cmp eax, 10000 
  jg opt2Err 
  cmp eax, 0 
  je opt2Err 
  cmp eax, -10000
  jl opt2Err
  mov userSelection, ax

  ; Prompting for second number
  call WriteString 
  call ReadInt
  call clrscr

  ; Checking if valid
  cmp eax, 10000 
  jg opt2Err 
  cmp eax, 0 
  je opt2Err 
  cmp eax, -10000
  jl opt2Err
  mov userSecondSelection, ax

  ; Outputting the menu before calling the function (it's easier this way when 
  ; it has to be recursive)
  mov edx, offset GCDinfo 
  call WriteString
  movsx eax, userSelection
  call WriteInt
  mov eax, 9h ; Tab character
  call WriteChar
  call WriteChar
  movsx eax, userSecondSelection
  call WriteInt
  mov eax, 9h ; Tab character
  call WriteChar
  call WriteChar

  ; GCD call
  INVOKE GCD, userSelection, userSecondSelection
  call waitmsg
  jmp menustart

opt2Err:
  mov edx, offset GCDErr 
  call WriteString 
  call waitmsg 
  jmp opt2

opt3:
  cmp userSelection, 3 
  jne printError
  jmp quit

printError:
  push edx
  mov edx, offset errormessage
  call writestring
  call waitmsg
  pop edx
  jmp menustart

quit:
  exit 

main ENDP
;// ---------------------------------------------------------------------------------
;// GetInt
;// Description:	Prompts the user for an unsigned integer between 2-10000 and stores it in EAX
;// Receives:		Nothing
;// Returns:		user input integer in EAX
;// Requires:		Nothing
;// Info: Recycled code from PA5. 
;// ---------------------------------------------------------------------------------
GetInt PROC USES edx
.data
promptInt BYTE "Input an integer between 2-10000: ", 0ah, 0dh, 0h
promptInvalid BYTE "Invalid Input", 0ah, 0dh, 0h

.code
start:
mov edx, OFFSET promptInt
call WriteString
call ReadInt
call clrscr


cmp eax, 10000
jg InvalidInput ; Jump invalid if greater than 10000
cmp eax, 2 
jnl validInput ; jump over if not less than two


; fallthrough or jump
InvalidInput:
mov edx, OFFSET promptInvalid
call WriteString
jmp start

validInput:
ret

GetInt endp

GCD PROC, Numerator:sword, Denominator:sword
; Finds the greatest common denominator of two decimal numbers
; Recieves: Two unsigned integers from INVOKE
; Returns: eax, greatest common denominator 
;-------------------------
LOCAL NextDenominator:sword, NextNumerator:sword

.data 

yes byte "Yes", 0Ah, 0Dh, 0
no byte "No", 0Ah, 0Dh, 0

.code
  ClearEAX
  ClearEBX

  ; Order doesn't matter here
  movsx eax, Numerator
  movsx ebx, Denominator
  ; If negative, make positive
  cmp eax, 0
  jnl bypassNegation
  neg eax

  ; Recursive solution 
bypassNegation:
  cmp ebx, 0
  jnz GCDStart

  ; Output succes message
  call WriteDec
  mov eax, 9h
  call WriteChar
  movsx eax, Numerator

  ; Make sure it's not even
  ror eax,1 
  pushfd
  rol eax, 1
  jnc GCDNotPrime

  cmp eax, 2 
  jng GCDPrime ; If less than 2
  inc Numerator
  INVOKE FindPrimes, addr bitArr, Numerator
  dec Numerator

  ; Find the prime of said GCD 
  ClearEDX
  mov esi, offset bitArr
  movzx eax, Numerator
  mov ebx, 8
  shr eax, 1
  dec eax
  div ebx
  mov ecx, edx
  inc ecx
  movzx ebx, byte ptr [esi + eax]
  ror ebx, cl 
  pushfd
  rol ebx, cl 
  popfd
  jc GCDNotPrime

GCDPrime:
  mov edx, offset yes
  jmp GCDBaseCaseEnd
  
GCDNotPrime:
  mov edx, offset no

GCDBaseCaseEnd:
  call WriteString
  ret  ; Base case that returns

GCDStart:
  ClearEDX
  idiv ebx 

  ; Moving denominator into numerator
  mov NextNumerator, bx

  ; Moving the remainder into the denominator
  mov NextDenominator, dx 
  INVOKE GCD, NextNumerator, NextDenominator
  
  ; Returns after all lower return.
  ret

GCD ENDP

;-------------------------
FindPrimes PROC, primeArray:ptr byte, upperBound:dword
; Finds all the primes from 3 - a given number
; Recieves: an upperBound number on the stack, an (limit/2)/8 byte array of zeros offset on the stack
; Returns: number of primes found in eax
; INFO: Each number from 3 up to 10000 has it's own bit. This bit is found by dividing
; the current number by 2 (eliminating evens), dividing by 8 (eax holds the byte), 
; and rotating right by edx - 1 (remainder holds the bit location). this allows our 
; memory space to be 1/16 what it would be if each number had it's own byte, and 
; even numbers were checked. I know there are further optimizations that can be made 
; through segmentation, but this was enough for me. I can't even do LOOP because the 
; procedure is too large.
;-------------------------

LOCAL currentLocation:dword, multLocation:dword, numPrimes:dword

.code 
  mov eax, 1 ; Set the number of primes to 1 (including 2)
  mov numPrimes, eax
  mov esi, primeArray
  mov currentLocation, 3 ; Initial start location
  mov ecx, upperBound
  sub ecx, 1
  shr ecx, 1 ; Divide by two since all bits are odd numbers

  PrimeOuterLoop:
    ; Get current number
    mov eax, currentLocation
    shr eax, 1 ; Divide by 2 

    ; Divide by 8 and find remainder and result for shift position and array position
    ClearEDX
    push ecx ; Pushed because ecx must be used for rotate instructions
    mov ebx, 8
    dec eax ; Decrement so 3 -> 0, 5 -> 1, 7 -> 2, etc
    div ebx

    ; Find the location in the bitmask
    movzx ebx, byte ptr [esi + eax]
    mov ecx, edx
    ror ebx, cl  ; move the bit representing the current number as the lsb
    test ebx, 1 ; Check if the bit is one
    pushfd 
    rol ebx, cl ; repair the current number
    popfd
    jnz PrimeOuterLoopEnd ; Skip if is one
    
    ; Print 
    inc numPrimes
    mov eax, currentLocation
    ; call WriteDec 
    ; call Crlf
  ; Checking proper multiples
  PrimeInnerLoop:
    ; Next proper multiple
    add eax, currentLocation
    cmp eax, upperBound
    jg PrimeOuterLoopEnd ; Short circuit if greater than upperBound
    mov multLocation, eax

    ; Check if even
    test eax, 1
    jp incrementBypass ; Skip the bitmask if even

    shr eax, 1 ; divide by 2 

    ; Get the byte and location
    ClearEDX
    mov ebx, 8
    dec eax ; Decrement so 3 -> 0, 5 -> 1, 7 -> 2, etc
    div ebx

    ; Move the mask and edit it's apropriate location
    movzx ebx, byte ptr [esi + eax]
    mov ecx, edx
    ror ebx, cl
    or ebx, 00000001h
    rol ebx, cl
    mov byte ptr [esi + eax], bl ; move the mask back into the array

  incrementBypass:
    ; Move  the multLocation back into eax
    mov eax, multLocation
    jmp PrimeInnerLoop
  
  ; Move to the next number
  PrimeOuterLoopEnd:
    pop ecx

    ; Increment to the next number in the sequence
    mov eax, currentLocation 
    add eax, 2 
    mov currentLocation, eax 
    mov multLocation, 0

    ; Manual ecx check because this PROC is too large for conditional jumps
    dec ecx
    cmp ecx, 0
    jz PrimeLoopEnd 
    jmp PrimeOuterLoop

  PrimeLoopEnd:
    mov eax, numPrimes
    ret
FindPrimes ENDP

;-------------------------
PrintResults PROC, primeArray:ptr byte, upperBound:word, numPrimes:word
; Prints the results of the FindPrimes procedure 
; Requires: The offset of the primeArray on the stack, the upper bound on the stack, 
; the number of primes on the stack
; Returns: Nothing, outputs to the screen 
;-------------------------
LOCAL currentLocation:dword, numOutputs:dword
.data 
results1 byte "There are ", 0
results2 byte " primes between 2 and n (n = ", 0
results3 byte ")", 0Ah, 0Dh, "--------------------------------------------", 0Ah, 0Dh, 0
TAB = 9h
.code 
  ; Output priming 
  mov eax, 0 
  mov numOutputs, eax
  ; Output the strings first 
  mov edx, offset results1 ; There are
  call WriteString 
  movzx eax, numPrimes  ; x
  call WriteDec
  mov edx, offset results2 ; primes between 2 and n ( n = 
  call WriteString 
  movzx eax, upperBound ; n
  mov edx, offset results3 ; ) \n --------------
  call WriteDec 
  call WriteString

  ; Output just 2 
  mov eax, 2 
  call WriteDec 
  mov eax, TAB 
  call WriteChar
  inc numOutputs
  
  ; Actuall looping
  mov esi, primeArray
  mov currentLocation, 3 ; Initial start location
  movzx ecx, upperBound
  sub ecx, 1
  shr ecx, 1 ; Divide by two since all bits are odd numbers

OutputPrimesLoop:
  ; Get current number
  mov eax, currentLocation
  shr eax, 1 ; Divide by 2 

  ; Divide by 8 and find remainder and result for shift position and array position
  ClearEDX
  push ecx ; Pushed because ecx must be used for rotate instructions
  mov ebx, 8
  dec eax ; Decrement so 3 -> 0, 5 -> 1, 7 -> 2, etc
  div ebx

  ; Output a newline if more than 7 chars output
  push eax ; out of registers and I need registers for cmp
  mov eax, numOutputs 
  cmp eax, 7
  jne bypassNewline 
  
  ; Sets num outputs to zero and prints a newline 
  mov eax, 0 
  mov numOutputs, eax 
  call crlf

bypassNewline:
  pop eax
  ; Find the location in the bitmask
  movzx ebx, byte ptr [esi + eax]
  mov ecx, edx
  ror ebx, cl  ; move the bit representing the current number as the lsb
  test ebx, 1 ; Check if the bit is one
  pushfd 
  rol ebx, cl ; repair the current number
  popfd
  jnz OutputPrimesLoopEnd ; Skip if is one
  
  ; Print
  mov eax, currentLocation
  call WriteDec
  mov eax, TAB 
  call WriteChar 
  inc numOutputs

OutputPrimesLoopEnd:
  pop ecx

  ; Increment to the next number in the sequence
  mov eax, currentLocation 
  add eax, 2 
  mov currentLocation, eax 
  loop OutputPrimesLoop
  

  call crlf
  ret

PrintResults ENDP

;-------------------------
MainMenu PROC 
; Asks the user for a number for the sieve and asks if they want to continue 
; receives: nothing 
; returns: nothing, outputs menu prompts to the screen
;-------------------------
.data 
  returnQuestion byte "Would you like to continue? [y]: ", 0
.code 
PrimeMenuStart:
  call clrscr
  call GetInt
  mov userSelection, ax
  INVOKE FindPrimes, offset bitArr, eax
  INVOKE PrintResults, offset bitArr, userSelection, ax
  call waitmsg
  call clrscr
  mov edx, offset returnQuestion 
  call WriteString 
  call ReadChar 
  cmp al, 'y'
  je PrimeMenuStart 
  cmp al, 'Y'
  je PrimeMenuStart

  ret 


MainMenu ENDP

END main
