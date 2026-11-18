TITLE PA7.asm

Comment @
Luca Pendlton
11/16/26
PA6
Description: Menu-based game where you must guess a word or all the letters in 
the word with only 5 letter guesses and 3 word guesses. Has the following 
options:
1. Guess A Letter 
2. Guess A Word
3. Quit
@


Include Irvine32.inc

ClearEAX textequ <mov eax, 0>
ClearEBX textequ <mov ebx, 0>
ClearECX textequ <mov ecx, 0>
ClearEDX textequ <mov edx, 0>
ClearESI textequ <mov esi, 0>
ClearEDI textequ <mov edi, 0>

GenerateWord PROTO, stringWord:ptr byte, shownWord:ptr byte

GuessLetter PROTO, stringWord:ptr byte, shownWord:ptr byte

GuessWord PROTO, stringWord:ptr byte

CheckWord PROTO, stringWord:ptr byte, guessedWord:ptr byte 

ClearArr PROTO, arr:ptr byte

.data
rules byte 'The rules are simple. A word is randomly generated, and you', 0Ah, 0Dh,
           'have to guess it. You get the length of the word, and any', 0Ah, 0Dh,
           'letters you have guessed. You have 5 letter guesses and 3', 0Ah, 0Dh,
           'word guesses. Good Luck!', 0Ah, 0Dh, 0

menuPrompt byte 'MAIN MENU', 0Ah, 0Dh,
'--------------', 0Ah, 0Dh,
'1. Guess a letter', 0Ah, 0Dh,
'2. Guess a word', 0Ah, 0Dh,
'3. Exit', 0Ah, 0Dh, 0Ah, 0Dh, 0h

victoryMessage byte "Congradulations! You won! The word was ", 0
lossMessage byte "You lost. The word was ", 0
guessesMessage byte " guesses remaining.", 0Ah, 0Dh, 0
outOfGuessesMessage byte "No more of those guesses remaining", 0Ah, 0Dh, 0
errormessage byte 'Invalid menu selection. Please try again.', 0Ah, 0Dh, 0h
userSelection byte 0h

; Counters for word and letter guesses 
wordGuesses byte ?
letterGuesses byte ?

; Array with the actual word
wordArr byte 15 DUP(0)

; Array with the displayed word (all the underscores)
shownArr byte 15 Dup(0)

.code 

main PROC
  mov edx, offset rules 
  call WriteString
  start:
    ; Set the arrays to nullterm on restart
    INVOKE ClearArr, addr wordArr
    INVOKE ClearArr, addr shownArr

    ; Set guesses to their normal values 
    mov al, 3 
    mov wordGuesses, al 
    mov al, 5 
    mov letterGuesses, al 
    ClearEAX

    ; Generate the word 
    cld
    INVOKE GenerateWord, addr wordArr, addr shownArr

    call waitmsg
  menustart:

    ; Check if all out of guesses
    mov al, letterGuesses
    mov bl, wordGuesses
    .if al == 0 && bl == 0
      jmp loss
    .endif

    ; Show the menu
    call clrscr
    mov edx, offset menuPrompt
    call WriteString

    ; Show the blanked string
    mov edx, offset shownArr 
    call WriteString 
    call crlf

    ; Get the option from the user 
    call ReadDec
    mov userSelection, al

  opt1:
    cmp userSelection, 1 
    jne opt2 
    call clrscr

    ; Check remaining guesses
    mov al, letterGuesses
    .if al <= 0
      mov edx, offset outOfGuessesMessage
      call WriteString
      call waitmsg
      jmp menustart ; jump to the start of menu if out of guesses
    .endif

    ; Decrement letter guesses
    dec letterGuesses
    INVOKE guessLetter, addr wordArr, addr shownArr

    ; Check if the strings are equal, and jump to victory if they are
    cmp eax, 1
    je won

    ; Display remaining guesses
    mov edx, offset guessesMessage
    movzx eax, letterGuesses
    call WriteDec 
    call WriteString
    call waitmsg
    jmp menustart


  opt2:
    cmp userSelection, 2
    jne opt3 
    call clrscr

    ; Check remaining guesses
    mov al, wordGuesses
    .if al <= 0
      mov edx, offset outOfGuessesMessage
      call WriteString
      call waitmsg
      jmp menustart ; jump to the start of menu if out of guesses
    .endif

    dec wordGuesses
    INVOKE guessWord, addr wordArr

    ; Check if the strings are equal, and jump to victory if they are
    cmp eax, 1
    je won

    ; Display remaining guesses
    mov edx, offset guessesMessage
    movzx eax, wordGuesses
    call WriteDec 
    call WriteString
    call waitmsg
    jmp menustart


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

  won:
    ; Write the victory message to the screen and jump to start
    call clrscr
    mov edx, offset victoryMessage 
    call WriteString
    mov edx, offset wordArr
    call WriteString
    call Crlf
    jmp start

  loss:
    ; Write the loss message to the screen and jump to start
    call clrscr
    mov edx, offset lossMessage 
    call WriteString
    mov edx, offset wordArr
    call WriteString
    call Crlf
    jmp start

  quit:
    exit
    
main endp 



;-------------------------
ClearArr PROC, arr:ptr byte
; Clears out an array that ends in a nullterminator, with null terminators.
; receives: an address of an array on the stack
; returns: nothing, sets the array to zeros
;-------------------------

mov esi, arr

; Iterates until a nullptr is found.
.WHILE byte ptr [esi] != 0
  mov byte ptr [esi], 0
  inc esi
.ENDW

ret

ClearArr ENDP


;-------------------------
GenerateWord PROC, stringWord:ptr byte, shownWord: ptr byte
; Generates and fills a random word from a whole host of potential words. 
; Receives: the address of the word, and the address of the showable word on 
; the stack 
; returns: nothing, sets the stringWord to whatever word is generated, and the
; apropriate amount of underscores 
;-------------------------
.data 
possibleWords byte "APPLE", 0,
                   "ARCHITECTURE", 0,
                   "ASSEMBLE", 0,
                   "ASSEMBLY", 0,
                   "BOOK", 0,
                   "BUG", 0,
                   "CABINET", 0,
                   "CODING", 0,
                   "COMPUTER", 0,
                   "CONDUCT", 0,
                   "DARKNESS", 0,
                   "DESIGN", 0,
                   "DIGITAL", 0,
                   "DOGGY", 0,
                   "ESSENTIAL", 0,
                   "FINAL", 0,
                   "GEOMETRY", 0,
                   "GIANT", 0,
                   "GRAD", 0,
                   "GRADE", 0,
                   "HANGMAN", 0,
                   "HEARSE", 0,
                   "HEARS", 0,
                   "HELLO", 0,
                   "HOARSE", 0,
                   "HORSE", 0,
                   "INSTRUMENT", 0,
                   "KITTY", 0,
                   "LANGUAGE", 0,
                   "LINGUISTIC", 0,
                   "MATHEMATICS", 0,
                   "MEAT", 0,
                   "MEOW", 0,
                   "MINESTRONE", 0,
                   "MISSISSIPPI", 0,
                   "NEWS", 0,
                   "NEWT", 0,
                   "NOMENCLATURE", 0,
                   "ORANGE", 0,
                   "PARIS", 0,
                   "PARISIAN", 0,
                   "PASTE", 0,
                   "PASTEL", 0,
                   "PILOT", 0,
                   "POSTAL", 0,
                   "PROJECT", 0,
                   "PROOF", 0,
                   "SCIENCE", 0,
                   "SCREEN", 0,
                   "SEAT", 0,
                   "SMELL", 0,
                   "SMELT", 0,
                   "SMILE", 0,
                   "SMITE", 0,
                   "SMOKE", 0,
                   "SMOTE", 0,
                   "SPELL", 0,
                   "SPELT", 0,
                   "SUGARY", 0,
                   "SURREAL", 0,
                   "TRAJECTORY", 0,
                   "WATER", 0,
                   "WOLF", 0,
                   "WOOF", 0,
                   "WYOMING", 0

.code

  ; String initialization
  mov esi, offset possibleWords
  mov edi, stringWord
  mov edx, shownWord

  ; Set the seed
  call Randomize
  
  ; set the upper bound and randomize 
  mov eax, 65
  call RandomRange
  
  mov ecx, eax ; loop counter

  cmp ecx, 0 ; short circuit if zero
  je PopulateWord

; Iterates over the word until it hits nullterm to move onto the next
ChooseWord:
  .while byte ptr [esi] != 0
    inc esi
  .endw

  ; sets esi to the start of the next word
  inc esi
  loop ChooseWord

PopulateWord:
  ; underscore for the shown word
  mov al, '_'
  
  ; iterate while not nullterm
  .while byte ptr [esi] != 0
    movsb ; Move the char into edi
    mov byte ptr [edx], al ; move the underscore into edx
    inc edx
  .endw

  ret

GenerateWord endp


;-------------------------
GuessLetter PROC, stringWord:ptr byte, shownWord: ptr byte
; Prompts the user to guess a letter and compares it to every letter in 
; the stringWord. If it matches, sets the letter in the same position in 
; the shownWord to the letter
; Recieves: the offset of the stringword and offset of the shown word on the 
; stack 
; Returns: 1 in eax if the word is found, and 0 in eax if not.
;-------------------------
LOCAL guessedLetter:byte
.data 
  letterPrompt byte "Which letter would you like to check?", 0Ah, 0Dh, 0
.code
  mov edi, stringWord 
  mov esi, shownWord 

  ; Ask for letter
  call clrscr
  mov edx, offset letterPrompt
  call WriteString

  ; Get a letter
  call ReadChar

  ; Set the letter to upercase
  and al, 11011111b
  mov guessedLetter, al

  mov ebx, 0 ; index counter

  .while byte ptr [edi] != 0
    scasb
    
    ; check if zero
    .if ZERO?
      mov dl, guessedLetter
      mov byte ptr [esi + ebx], dl
    .endif

    inc ebx
  .endw

  ; Compare the shown word and the shown word
  INVOKE CheckWord, stringWord, shownWord

  ret

GuessLetter endp

;-------------------------
CheckWord PROC, stringWord:ptr byte, guessedWord:ptr byte 
; Compares two words to each other
; Recieves: the offset of the stringword and offset of the guessed word on the 
; stack 
; Returns: 1 in eax if the word is found, and 0 in eax if not.
;-------------------------

  ; Compare the shown word and the guessed word
  mov esi, stringWord
  mov edi, guessedWord
  mov eax, 1

  .while byte ptr [esi] != 0
    cmpsb 

    ; If they are not equal
    .if !ZERO? 
      mov eax, 0 
    .endif 

  .endw


  ret 

CheckWord ENDP

;-------------------------
GuessWord PROC, stringWord:ptr byte 
; Asks the user for a string of a length of less than 15
; Recieves: the offset of the stringword on the stack
; Returns: 1 in eax if the word is found, and 0 in eax if not.
;-------------------------
.data
  stringPrompt byte "Input your string guess: ", 0
  guessBuffer byte 15 Dup(0)
.code


; Ask for the string
mov edx, offset stringPrompt 
call WriteString

; Read the string 
mov edx, offset guessBuffer
mov ecx, 15
call ReadString

; Uppercase the string 
mov eax, 0
.while byte ptr [edx + eax] != 0
  and byte ptr [edx + eax], 11011111b
  inc eax
.endw

; Check the word
INVOKE CheckWord, stringWord, addr guessBuffer

ret

GuessWord ENDP

end main
