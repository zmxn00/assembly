; =============================================
; 가위바위보 게임 (Rock Paper Scissors)
; - 사용자가 1~3 중 하나를 고르면 컴퓨터가 랜덤으로 냄
; - 승/패/무를 판정하고 누적 전적을 보여줌
; - 0을 입력하면 최종 전적을 보여주고 종료
; 환경: MASM + Irvine32 라이브러리
; =============================================
INCLUDE Irvine32.inc

.data
titleMsg  BYTE "===== Rock Paper Scissors =====", 0dh, 0ah, 0
menuMsg   BYTE "1) Rock  2) Paper  3) Scissors  0) Quit", 0dh, 0ah
          BYTE "Your choice: ", 0

rockStr   BYTE "Rock", 0
paperStr  BYTE "Paper", 0
scisStr   BYTE "Scissors", 0
; 번호(1~3)로 이름을 찾기 위한 주소 표 (각 4바이트)
nameTable DWORD OFFSET rockStr, OFFSET paperStr, OFFSET scisStr

youMsg    BYTE "You: ", 0
comMsg    BYTE "   vs   Computer: ", 0
winMsg    BYTE "=> You WIN!", 0dh, 0ah, 0
loseMsg   BYTE "=> You LOSE...", 0dh, 0ah, 0
drawMsg   BYTE "=> DRAW", 0dh, 0ah, 0
badMsg    BYTE "Invalid choice. Enter 0~3.", 0dh, 0ah, 0
winStr    BYTE "[Win: ", 0
loseStr   BYTE "  Lose: ", 0
drawStr   BYTE "  Draw: ", 0
endStr    BYTE "]", 0dh, 0ah, 0
finalMsg  BYTE "Final score ", 0
byeMsg    BYTE "Thanks for playing!", 0dh, 0ah, 0

user      DWORD ?           ; 사용자 선택 (1~3)
com       DWORD ?           ; 컴퓨터 선택 (1~3)
wins      DWORD 0
losses    DWORD 0
draws     DWORD 0

.code
main PROC
    call Randomize
    mov  edx, OFFSET titleMsg
    call WriteString

GameLoop:
    call Crlf
    mov  edx, OFFSET menuMsg
    call WriteString
    call ReadInt

    cmp  eax, 0
    je   Quit
    cmp  eax, 1
    jl   BadChoice
    cmp  eax, 3
    jg   BadChoice
    mov  user, eax

    ; 컴퓨터 선택: 1~3
    mov  eax, 3
    call RandomRange        ; 0~2
    inc  eax                ; 1~3
    mov  com, eax

    ; 두 선택 출력 (주소 표에서 이름 꺼내기)
    mov  edx, OFFSET youMsg
    call WriteString
    mov  esi, user
    dec  esi                ; 1~3 -> 0~2
    mov  edx, nameTable[esi*4]
    call WriteString

    mov  edx, OFFSET comMsg
    call WriteString
    mov  esi, com
    dec  esi
    mov  edx, nameTable[esi*4]
    call WriteString
    call Crlf

    ; 승패 판정: (user - com + 3) % 3
    ;   0 = 무승부, 1 = 사용자 승, 2 = 사용자 패
    mov  eax, user
    sub  eax, com
    add  eax, 3             ; 음수가 되지 않게 3을 더함
    mov  edx, 0
    mov  ebx, 3
    div  ebx                ; 나머지 -> EDX

    cmp  edx, 0
    je   Draw
    cmp  edx, 1
    je   Win

Lose:
    inc  losses
    mov  edx, OFFSET loseMsg
    call WriteString
    jmp  ShowScore

Win:
    inc  wins
    mov  edx, OFFSET winMsg
    call WriteString
    jmp  ShowScore

Draw:
    inc  draws
    mov  edx, OFFSET drawMsg
    call WriteString

ShowScore:
    call PrintScore
    jmp  GameLoop

BadChoice:
    mov  edx, OFFSET badMsg
    call WriteString
    jmp  GameLoop

Quit:
    call Crlf
    mov  edx, OFFSET finalMsg
    call WriteString
    call PrintScore
    mov  edx, OFFSET byeMsg
    call WriteString
    exit
main ENDP

; ---------------------------------------------
; PrintScore: 현재 전적을 [Win: x  Lose: y  Draw: z] 형식으로 출력
; ---------------------------------------------
PrintScore PROC
    mov  edx, OFFSET winStr
    call WriteString
    mov  eax, wins
    call WriteDec

    mov  edx, OFFSET loseStr
    call WriteString
    mov  eax, losses
    call WriteDec

    mov  edx, OFFSET drawStr
    call WriteString
    mov  eax, draws
    call WriteDec

    mov  edx, OFFSET endStr
    call WriteString
    ret
PrintScore ENDP

END main
