TITLE Quiz5.asm

Comment @
Luca Pendlton
10/28/26
PA5
Description: Menu-based program that accepts user input and performs the following functions:
1. Enter a string
2. Convert the string to lower case.
3. Remove all non-alphabetic characters from the string. 
4. Is the string a palindrome?
5. Print the string.
6. Exit
@


Include Irvine32.inc

ClearEAX textequ <mov eax, 0>
ClearEBX textequ <mov ebx, 0>
ClearECX textequ <mov ecx, 0>
ClearEDX textequ <mov edx, 0>
ClearESI textequ <mov esi, 0>
ClearEDI textequ <mov edi, 0>
ROWSIZE = 
COLSIZE = 

.data 

.code 

main PROC

main ENDP

END main

