TITLE Even/Odd Number Separator        (EvenOddSeparator.asm)

; =====================================================================
;  COAL Semester Project  -  Even/Odd Number Separator
;  Language : x86 Assembly (MASM) with Irvine32 library
;
;  Group Members : ______________________   (write names / roll numbers)
;
;  Description:
;    The user enters up to 50 signed integers from the keyboard, or
;    loads them from the text file "numbers.txt". The program stores
;    them in an array, separates them into an EVEN array and an ODD
;    array, shows the lists and statistics, and can save the complete
;    result to the text file "results.txt".
;
;  Project requirements covered:
;    1. User defined functions : 14 procedures (see list below)
;    2. Arrays using loops     : numbers, evenArr, oddArr are filled,
;                                separated, searched and printed
;                                with loops
;    3. File handling          : LoadFromFile reads  numbers.txt
;                                SaveToFile   writes results.txt
;
;  Procedures:
;    main, ShowMenu, CheckData, InputNumbers, SeparateNumbers,
;    DisplayArray, ShowAllNumbers, ShowSeparated, FindMax, FindMin,
;    ShowStatistics, LoadFromFile, SaveToFile,
;    WriteStrToFile, WriteIntToFile, WriteArrayToFile
; =====================================================================

INCLUDE Irvine32.inc

MAX_SIZE = 50                       ; maximum numbers the program holds
BUF_SIZE = 2000                     ; maximum bytes read from the file

.data
; ----------------------------- messages ------------------------------
lineMsg     BYTE "==============================================", 0
titleMsg    BYTE "         EVEN / ODD NUMBER SEPARATOR          ", 0
menu1       BYTE "  1. Enter numbers from keyboard", 0
menu2       BYTE "  2. Load numbers from file (numbers.txt)", 0
menu3       BYTE "  3. Display all numbers", 0
menu4       BYTE "  4. Display separated Even and Odd numbers", 0
menu5       BYTE "  5. Show statistics", 0
menu6       BYTE "  6. Save results to file (results.txt)", 0
menu7       BYTE "  7. Exit", 0
choiceMsg   BYTE "  Enter your choice (1-7): ", 0

howManyMsg  BYTE "How many numbers do you want to enter (1-50)? ", 0
badCountMsg BYTE "Invalid! Please enter a value from 1 to 50.", 0
enterMsg1   BYTE "Enter number ", 0
enterMsg2   BYTE " : ", 0
storedMsg   BYTE "Numbers stored and separated successfully.", 0

allMsg      BYTE "All numbers  : ", 0
evenMsg     BYTE "Even numbers : ", 0
oddMsg      BYTE "Odd numbers  : ", 0
noneMsg     BYTE "(none)", 0

statTitle   BYTE "---------------- STATISTICS ----------------", 0
totalMsg    BYTE "Total numbers entered : ", 0
evenCntMsg  BYTE "Count of even numbers : ", 0
oddCntMsg   BYTE "Count of odd numbers  : ", 0
evenSumMsg  BYTE "Sum of even numbers   : ", 0
oddSumMsg   BYTE "Sum of odd numbers    : ", 0
evenMaxMsg  BYTE "Largest even number   : ", 0
evenMinMsg  BYTE "Smallest even number  : ", 0
oddMaxMsg   BYTE "Largest odd number    : ", 0
oddMinMsg   BYTE "Smallest odd number   : ", 0

noDataMsg   BYTE "No data found! Please enter or load numbers first.", 0
invalidMsg  BYTE "Invalid choice! Please select 1 to 7.", 0
byeMsg      BYTE "Thank you for using Even/Odd Number Separator!", 0

; ------------------------- file handling data ------------------------
inFileName  BYTE "numbers.txt", 0
outFileName BYTE "results.txt", 0
fileHandle  DWORD ?
bytesRead   DWORD 0
fileBuf     BYTE BUF_SIZE DUP(0)    ; text read from numbers.txt
numBuf      BYTE 12 DUP(0)          ; one number converted to text
isNegative  BYTE 0

openErrMsg  BYTE "Error: could not open numbers.txt. Keep it in the", 0
openErrMsg2 BYTE "same folder as the program and try again.", 0
readErrMsg  BYTE "Error: could not read from numbers.txt.", 0
emptyMsg    BYTE "No numbers were found inside numbers.txt.", 0
loadedMsg1  BYTE "Numbers loaded from numbers.txt : ", 0
createErr   BYTE "Error: could not create results.txt.", 0
savedMsg    BYTE "Results saved successfully in results.txt.", 0

newLine     BYTE 0Dh, 0Ah, 0        ; line break for the text file
spaceStr    BYTE "  ", 0

; ------------------------------- arrays ------------------------------
numbers     SDWORD MAX_SIZE DUP(0)  ; original numbers
evenArr     SDWORD MAX_SIZE DUP(0)  ; even numbers only
oddArr      SDWORD MAX_SIZE DUP(0)  ; odd numbers only

count       DWORD 0                 ; how many numbers are stored
evenCount   DWORD 0                 ; how many are even
oddCount    DWORD 0                 ; how many are odd
evenSum     SDWORD 0                ; sum of even numbers
oddSum      SDWORD 0                ; sum of odd numbers

.code
; =====================================================================
;  main - shows the menu again and again until the user selects Exit
; =====================================================================
main PROC
menuLoop:
    call Clrscr
    call ShowMenu
    call ReadInt                    ; EAX = user choice

    cmp  eax, 1
    je   optInput
    cmp  eax, 2
    je   optLoad
    cmp  eax, 3
    je   optShowAll
    cmp  eax, 4
    je   optShowSeparated
    cmp  eax, 5
    je   optStats
    cmp  eax, 6
    je   optSave
    cmp  eax, 7
    je   optExit

    ; anything else is an invalid choice
    call Crlf
    mov  eax, lightRed + (black * 16)
    call SetTextColor
    mov  edx, OFFSET invalidMsg
    call WriteString
    call Crlf
    jmp  pauseAndRepeat

optInput:
    call InputNumbers
    call SeparateNumbers
    call Crlf
    mov  eax, lightGreen + (black * 16)
    call SetTextColor
    mov  edx, OFFSET storedMsg
    call WriteString
    call Crlf
    jmp  pauseAndRepeat

optLoad:
    call LoadFromFile
    call SeparateNumbers
    jmp  pauseAndRepeat

optShowAll:
    call CheckData                  ; EAX = 0 if there is no data
    cmp  eax, 0
    je   pauseAndRepeat
    call ShowAllNumbers
    jmp  pauseAndRepeat

optShowSeparated:
    call CheckData
    cmp  eax, 0
    je   pauseAndRepeat
    call ShowSeparated
    jmp  pauseAndRepeat

optStats:
    call CheckData
    cmp  eax, 0
    je   pauseAndRepeat
    call ShowStatistics
    jmp  pauseAndRepeat

optSave:
    call CheckData
    cmp  eax, 0
    je   pauseAndRepeat
    call SaveToFile
    jmp  pauseAndRepeat

pauseAndRepeat:
    mov  eax, white + (black * 16)
    call SetTextColor
    call Crlf
    call WaitMsg                    ; "Press any key to continue..."
    jmp  menuLoop

optExit:
    call Crlf
    mov  eax, lightGreen + (black * 16)
    call SetTextColor
    mov  edx, OFFSET byeMsg
    call WriteString
    call Crlf
    mov  eax, white + (black * 16)
    call SetTextColor
    exit
main ENDP

; =====================================================================
;  ShowMenu - prints the title and the menu options
;  Receives: nothing        Returns: nothing
; =====================================================================
ShowMenu PROC USES eax edx
    mov  eax, yellow + (black * 16)
    call SetTextColor
    mov  edx, OFFSET lineMsg
    call WriteString
    call Crlf
    mov  edx, OFFSET titleMsg
    call WriteString
    call Crlf
    mov  edx, OFFSET lineMsg
    call WriteString
    call Crlf

    mov  eax, lightCyan + (black * 16)
    call SetTextColor
    mov  edx, OFFSET menu1
    call WriteString
    call Crlf
    mov  edx, OFFSET menu2
    call WriteString
    call Crlf
    mov  edx, OFFSET menu3
    call WriteString
    call Crlf
    mov  edx, OFFSET menu4
    call WriteString
    call Crlf
    mov  edx, OFFSET menu5
    call WriteString
    call Crlf
    mov  edx, OFFSET menu6
    call WriteString
    call Crlf
    mov  edx, OFFSET menu7
    call WriteString
    call Crlf

    mov  eax, yellow + (black * 16)
    call SetTextColor
    mov  edx, OFFSET lineMsg
    call WriteString
    call Crlf

    mov  eax, white + (black * 16)
    call SetTextColor
    mov  edx, OFFSET choiceMsg
    call WriteString
    ret
ShowMenu ENDP

; =====================================================================
;  CheckData - checks whether any numbers are stored yet
;  Returns : EAX = 1 if data exists, EAX = 0 (and prints a message)
;            if nothing has been entered
; =====================================================================
CheckData PROC USES edx
    call Crlf
    cmp  count, 0
    jne  hasData

    mov  eax, lightRed + (black * 16)
    call SetTextColor
    mov  edx, OFFSET noDataMsg
    call WriteString
    call Crlf
    mov  eax, 0
    ret

hasData:
    mov  eax, 1
    ret
CheckData ENDP

; =====================================================================
;  InputNumbers - asks how many numbers, then reads them into 'numbers'
;  Receives: nothing        Returns: count = how many were entered
; =====================================================================
InputNumbers PROC USES eax ecx edx esi
    call Crlf

askCount:
    mov  edx, OFFSET howManyMsg
    call WriteString
    call ReadInt                    ; EAX = how many
    cmp  eax, 1
    jl   badCount
    cmp  eax, MAX_SIZE
    jg   badCount
    jmp  countOk

badCount:
    mov  edx, OFFSET badCountMsg
    call WriteString
    call Crlf
    jmp  askCount

countOk:
    mov  count, eax
    mov  ecx, eax                   ; loop counter
    mov  esi, 0                     ; array index
    call Crlf

readNext:
    mov  edx, OFFSET enterMsg1
    call WriteString
    mov  eax, esi
    inc  eax                        ; show position starting from 1
    call WriteDec
    mov  edx, OFFSET enterMsg2
    call WriteString

    call ReadInt                    ; EAX = number typed by the user
    mov  numbers[esi * 4], eax

    inc  esi
    dec  ecx
    jnz  readNext
    ret
InputNumbers ENDP

; =====================================================================
;  SeparateNumbers - copies every number into evenArr or oddArr
;  A number is odd when its lowest bit (bit 0) is 1. This also works
;  for negative numbers because they are stored in two's complement.
;  Returns : evenArr, oddArr, evenCount, oddCount, evenSum, oddSum
; =====================================================================
SeparateNumbers PROC USES eax ecx esi edi
    mov  evenCount, 0
    mov  oddCount, 0
    mov  evenSum, 0
    mov  oddSum, 0

    mov  ecx, count
    cmp  ecx, 0
    je   sepDone
    mov  esi, 0                     ; index into 'numbers'

sepNext:
    mov  eax, numbers[esi * 4]
    test eax, 1                     ; check bit 0
    jnz  isOdd

    ; ---- even number ----
    mov  edi, evenCount
    mov  evenArr[edi * 4], eax
    inc  evenCount
    add  evenSum, eax
    jmp  sepContinue

isOdd:
    ; ---- odd number ----
    mov  edi, oddCount
    mov  oddArr[edi * 4], eax
    inc  oddCount
    add  oddSum, eax

sepContinue:
    inc  esi
    dec  ecx
    jnz  sepNext

sepDone:
    ret
SeparateNumbers ENDP

; =====================================================================
;  DisplayArray - prints the elements of an SDWORD array on one line
;  Receives: ESI = address of the array, ECX = number of elements
; =====================================================================
DisplayArray PROC USES eax ecx edx esi
    cmp  ecx, 0
    jne  dispNext
    mov  edx, OFFSET noneMsg        ; array is empty
    call WriteString
    jmp  dispDone

dispNext:
    mov  eax, [esi]
    call WriteInt
    mov  al, ' '
    call WriteChar
    call WriteChar
    add  esi, TYPE SDWORD
    dec  ecx
    jnz  dispNext

dispDone:
    call Crlf
    ret
DisplayArray ENDP

; =====================================================================
;  ShowAllNumbers - prints the original list
; =====================================================================
ShowAllNumbers PROC USES eax ecx edx esi
    mov  eax, white + (black * 16)
    call SetTextColor
    mov  edx, OFFSET allMsg
    call WriteString
    mov  esi, OFFSET numbers
    mov  ecx, count
    call DisplayArray
    ret
ShowAllNumbers ENDP

; =====================================================================
;  ShowSeparated - prints the original list, then even and odd lists
; =====================================================================
ShowSeparated PROC USES eax ecx edx esi
    call ShowAllNumbers
    call Crlf

    mov  eax, lightGreen + (black * 16)
    call SetTextColor
    mov  edx, OFFSET evenMsg
    call WriteString
    mov  esi, OFFSET evenArr
    mov  ecx, evenCount
    call DisplayArray

    mov  eax, lightMagenta + (black * 16)
    call SetTextColor
    mov  edx, OFFSET oddMsg
    call WriteString
    mov  esi, OFFSET oddArr
    mov  ecx, oddCount
    call DisplayArray
    ret
ShowSeparated ENDP

; =====================================================================
;  FindMax - finds the largest value in an SDWORD array
;  Receives: ESI = address of the array, ECX = number of elements (>0)
;  Returns : EAX = largest value
; =====================================================================
FindMax PROC USES ecx esi
    mov  eax, [esi]                 ; assume first element is largest
maxNext:
    cmp  [esi], eax
    jle  maxSkip
    mov  eax, [esi]
maxSkip:
    add  esi, TYPE SDWORD
    dec  ecx
    jnz  maxNext
    ret
FindMax ENDP

; =====================================================================
;  FindMin - finds the smallest value in an SDWORD array
;  Receives: ESI = address of the array, ECX = number of elements (>0)
;  Returns : EAX = smallest value
; =====================================================================
FindMin PROC USES ecx esi
    mov  eax, [esi]                 ; assume first element is smallest
minNext:
    cmp  [esi], eax
    jge  minSkip
    mov  eax, [esi]
minSkip:
    add  esi, TYPE SDWORD
    dec  ecx
    jnz  minNext
    ret
FindMin ENDP

; =====================================================================
;  ShowStatistics - counts, sums, largest and smallest of each group
; =====================================================================
ShowStatistics PROC USES eax ecx edx esi
    mov  eax, yellow + (black * 16)
    call SetTextColor
    mov  edx, OFFSET statTitle
    call WriteString
    call Crlf

    mov  eax, white + (black * 16)
    call SetTextColor
    mov  edx, OFFSET totalMsg
    call WriteString
    mov  eax, count
    call WriteDec
    call Crlf
    call Crlf

    ; ------------------------- even group -------------------------
    mov  eax, lightGreen + (black * 16)
    call SetTextColor
    mov  edx, OFFSET evenCntMsg
    call WriteString
    mov  eax, evenCount
    call WriteDec
    call Crlf

    mov  edx, OFFSET evenSumMsg
    call WriteString
    mov  eax, evenSum
    call WriteInt
    call Crlf

    cmp  evenCount, 0               ; max/min only if evens exist
    je   oddPart

    mov  edx, OFFSET evenMaxMsg
    call WriteString
    mov  esi, OFFSET evenArr
    mov  ecx, evenCount
    call FindMax
    call WriteInt
    call Crlf

    mov  edx, OFFSET evenMinMsg
    call WriteString
    call FindMin                    ; ESI and ECX are still set
    call WriteInt
    call Crlf

oddPart:
    call Crlf
    ; -------------------------- odd group -------------------------
    mov  eax, lightMagenta + (black * 16)
    call SetTextColor
    mov  edx, OFFSET oddCntMsg
    call WriteString
    mov  eax, oddCount
    call WriteDec
    call Crlf

    mov  edx, OFFSET oddSumMsg
    call WriteString
    mov  eax, oddSum
    call WriteInt
    call Crlf

    cmp  oddCount, 0                ; max/min only if odds exist
    je   statsDone

    mov  edx, OFFSET oddMaxMsg
    call WriteString
    mov  esi, OFFSET oddArr
    mov  ecx, oddCount
    call FindMax
    call WriteInt
    call Crlf

    mov  edx, OFFSET oddMinMsg
    call WriteString
    call FindMin
    call WriteInt
    call Crlf

statsDone:
    ret
ShowStatistics ENDP

; =====================================================================
;                          FILE HANDLING
; =====================================================================

; =====================================================================
;  LoadFromFile - reads numbers.txt and fills the 'numbers' array
;  The file is plain text. Numbers can be separated by spaces, commas
;  or new lines, and may be negative (for example:  12 -7 30, 45).
;  At most MAX_SIZE numbers are loaded.
;  Returns : numbers array and count (unchanged if the file can't open)
; =====================================================================
LoadFromFile PROC USES eax ebx ecx edx esi edi
    call Crlf

    ; ---- step 1: open the file ----
    mov  edx, OFFSET inFileName
    call OpenInputFile              ; EAX = file handle
    cmp  eax, INVALID_HANDLE_VALUE
    jne  fileOpened

    mov  eax, lightRed + (black * 16)
    call SetTextColor
    mov  edx, OFFSET openErrMsg
    call WriteString
    call Crlf
    mov  edx, OFFSET openErrMsg2
    call WriteString
    call Crlf
    jmp  loadDone

fileOpened:
    mov  fileHandle, eax

    ; ---- step 2: read the whole file into fileBuf ----
    mov  edx, OFFSET fileBuf
    mov  ecx, BUF_SIZE
    call ReadFromFile               ; EAX = bytes read, CF = 1 on error
    jnc  readOk

    mov  eax, fileHandle
    call CloseFile
    mov  eax, lightRed + (black * 16)
    call SetTextColor
    mov  edx, OFFSET readErrMsg
    call WriteString
    call Crlf
    jmp  loadDone

readOk:
    mov  bytesRead, eax

    ; ---- step 3: close the file ----
    mov  eax, fileHandle
    call CloseFile

    ; ---- step 4: convert the text into integers ----
    mov  esi, OFFSET fileBuf        ; ESI = current character
    mov  ecx, bytesRead             ; ECX = characters left
    mov  edi, 0                     ; EDI = numbers stored so far

scanChar:
    cmp  ecx, 0
    je   parseDone
    cmp  edi, MAX_SIZE
    jae  parseDone

    mov  al, [esi]
    cmp  al, '-'
    je   minusFound
    cmp  al, '0'
    jb   skipChar
    cmp  al, '9'
    ja   skipChar
    mov  ebx, 0                     ; EBX = 0 means positive
    jmp  startDigits

minusFound:
    cmp  ecx, 1                     ; '-' must be followed by a digit
    jbe  skipChar
    mov  al, [esi + 1]
    cmp  al, '0'
    jb   skipChar
    cmp  al, '9'
    ja   skipChar
    mov  ebx, 1                     ; EBX = 1 means negative
    inc  esi                        ; move past the '-'
    dec  ecx

startDigits:
    mov  edx, 0                     ; EDX = value being built

digitLoop:
    cmp  ecx, 0
    je   storeNumber
    movzx eax, BYTE PTR [esi]
    cmp  al, '0'
    jb   storeNumber
    cmp  al, '9'
    ja   storeNumber
    sub  eax, '0'                   ; character -> digit value
    imul edx, 10                    ; value = value * 10 + digit
    add  edx, eax
    inc  esi
    dec  ecx
    jmp  digitLoop

storeNumber:
    cmp  ebx, 0
    je   storePositive
    neg  edx
storePositive:
    mov  numbers[edi * 4], edx
    inc  edi
    jmp  scanChar

skipChar:
    inc  esi
    dec  ecx
    jmp  scanChar

parseDone:
    mov  count, edi

    ; ---- step 5: tell the user what happened ----
    cmp  edi, 0
    jne  showLoaded
    mov  eax, lightRed + (black * 16)
    call SetTextColor
    mov  edx, OFFSET emptyMsg
    call WriteString
    call Crlf
    jmp  loadDone

showLoaded:
    mov  eax, lightGreen + (black * 16)
    call SetTextColor
    mov  edx, OFFSET loadedMsg1
    call WriteString
    mov  eax, count
    call WriteDec
    call Crlf
    call Crlf
    call ShowAllNumbers

loadDone:
    ret
LoadFromFile ENDP

; =====================================================================
;  WriteStrToFile - writes a null-terminated string to the open file
;  Receives: EDX = address of the string, fileHandle = open file
; =====================================================================
WriteStrToFile PROC USES eax ecx edx esi
    mov  esi, edx
    mov  ecx, 0                     ; ECX = length of the string
lenNext:
    cmp  BYTE PTR [esi], 0
    je   lenDone
    inc  esi
    inc  ecx
    jmp  lenNext
lenDone:
    mov  eax, fileHandle
    call WriteToFile                ; EAX = handle, EDX = text, ECX = bytes
    ret
WriteStrToFile ENDP

; =====================================================================
;  WriteIntToFile - converts a signed integer to text and writes it
;  Receives: EAX = the integer, fileHandle = open file
;  Method  : divide by 10 again and again; each remainder is one digit.
;            Digits come out last-to-first, so the buffer is filled
;            from its end towards its start.
; =====================================================================
WriteIntToFile PROC USES eax ebx ecx edx edi
    mov  edi, OFFSET numBuf + 12    ; one position past the buffer end
    mov  ecx, 0                     ; ECX = number of characters
    mov  ebx, 10
    mov  isNegative, 0

    cmp  eax, 0
    jge  convertNext
    neg  eax                        ; work with the positive value
    mov  isNegative, 1

convertNext:
    mov  edx, 0
    div  ebx                        ; EAX = quotient, EDX = remainder
    add  dl, '0'                    ; digit value -> character
    dec  edi
    mov  [edi], dl
    inc  ecx
    cmp  eax, 0
    jne  convertNext

    cmp  isNegative, 0
    je   writeNumber
    dec  edi
    mov  BYTE PTR [edi], '-'
    inc  ecx

writeNumber:
    mov  eax, fileHandle
    mov  edx, edi
    call WriteToFile
    ret
WriteIntToFile ENDP

; =====================================================================
;  WriteArrayToFile - writes an SDWORD array on one line of the file
;  Receives: ESI = address of the array, ECX = number of elements
; =====================================================================
WriteArrayToFile PROC USES eax ecx edx esi
    cmp  ecx, 0
    jne  fileNext
    mov  edx, OFFSET noneMsg
    call WriteStrToFile
    jmp  fileArrDone

fileNext:
    mov  eax, [esi]
    call WriteIntToFile
    mov  edx, OFFSET spaceStr
    call WriteStrToFile
    add  esi, TYPE SDWORD
    dec  ecx
    jnz  fileNext

fileArrDone:
    mov  edx, OFFSET newLine
    call WriteStrToFile
    ret
WriteArrayToFile ENDP

; =====================================================================
;  SaveToFile - creates results.txt and writes the lists and summary
; =====================================================================
SaveToFile PROC USES eax ecx edx esi
    ; ---- step 1: create the file ----
    mov  edx, OFFSET outFileName
    call CreateOutputFile           ; EAX = file handle
    cmp  eax, INVALID_HANDLE_VALUE
    jne  fileCreated

    mov  eax, lightRed + (black * 16)
    call SetTextColor
    mov  edx, OFFSET createErr
    call WriteString
    call Crlf
    jmp  saveDone

fileCreated:
    mov  fileHandle, eax

    ; ---- step 2: write the heading ----
    mov  edx, OFFSET lineMsg
    call WriteStrToFile
    mov  edx, OFFSET newLine
    call WriteStrToFile
    mov  edx, OFFSET titleMsg
    call WriteStrToFile
    mov  edx, OFFSET newLine
    call WriteStrToFile
    mov  edx, OFFSET lineMsg
    call WriteStrToFile
    mov  edx, OFFSET newLine
    call WriteStrToFile

    ; ---- step 3: write the three arrays ----
    mov  edx, OFFSET allMsg
    call WriteStrToFile
    mov  esi, OFFSET numbers
    mov  ecx, count
    call WriteArrayToFile

    mov  edx, OFFSET evenMsg
    call WriteStrToFile
    mov  esi, OFFSET evenArr
    mov  ecx, evenCount
    call WriteArrayToFile

    mov  edx, OFFSET oddMsg
    call WriteStrToFile
    mov  esi, OFFSET oddArr
    mov  ecx, oddCount
    call WriteArrayToFile

    ; ---- step 4: write the summary ----
    mov  edx, OFFSET newLine
    call WriteStrToFile
    mov  edx, OFFSET statTitle
    call WriteStrToFile
    mov  edx, OFFSET newLine
    call WriteStrToFile

    mov  edx, OFFSET totalMsg
    call WriteStrToFile
    mov  eax, count
    call WriteIntToFile
    mov  edx, OFFSET newLine
    call WriteStrToFile

    mov  edx, OFFSET evenCntMsg
    call WriteStrToFile
    mov  eax, evenCount
    call WriteIntToFile
    mov  edx, OFFSET newLine
    call WriteStrToFile

    mov  edx, OFFSET oddCntMsg
    call WriteStrToFile
    mov  eax, oddCount
    call WriteIntToFile
    mov  edx, OFFSET newLine
    call WriteStrToFile

    mov  edx, OFFSET evenSumMsg
    call WriteStrToFile
    mov  eax, evenSum
    call WriteIntToFile
    mov  edx, OFFSET newLine
    call WriteStrToFile

    mov  edx, OFFSET oddSumMsg
    call WriteStrToFile
    mov  eax, oddSum
    call WriteIntToFile
    mov  edx, OFFSET newLine
    call WriteStrToFile

    ; ---- step 5: close the file ----
    mov  eax, fileHandle
    call CloseFile

    mov  eax, lightGreen + (black * 16)
    call SetTextColor
    mov  edx, OFFSET savedMsg
    call WriteString
    call Crlf

saveDone:
    ret
SaveToFile ENDP

END main