.segment "HEADER"
  .byte $4E, $45, $53, $1A   ; iNES header identifier
  .byte 2                    ; 2x 16KB PRG code
  .byte 1                    ; 1x 8KB CHR data
  .byte $01, $00             ; Mapper 0, vertical mirroring

.segment "ZEROPAGE"
controller1: .res 1          ; Reserve 1 byte for controller state

TimerCounter:      .res 1    ; current timer value (0 to 9)
FrameDelayCounter: .res 1    ; how many frames to wait before incrementing timer  

TimerCounterGame:      .res 1    ; current timer value (0 to 9)
FrameDelayCounterGame: .res 1    ; how many frames to wait before incrementing timer  

TimerCounterGameOver:      .res 1    ; current timer value (0 to 9)
FrameDelayCounterGameOver: .res 1    ; how many frames to wait before incrementing timer  

TimerCounterWord:      .res 1    ; current timer value (0 to 9)
FrameDelayCounterword: .res 1    ; how many frames to wait before incrementing timer  

TimerCounter3:      .res 1    ; current timer value (0 to 9)
FrameDelayCounter3: .res 1    ; how many frames to wait before incrementing timer  

TimerCounter1:      .res 1    ; current timer value (0 to 9)
FrameDelayCounter1: .res 1    ; how many frames to wait before incrementing timer  


TimerCounter2:      .res 1    ; current timer value (0 to 9)
FrameDelayCounter2: .res 1    ; how many frames to wait before incrementing timer      

GameState: .res 1

pointerLo: .res 1    ; pointer variables declared in RAM
pointerHi: .res 1    ; low byte first, high byte immediately after

startedTimer: .res 1

currentAddress: .res 2
currentAddressHighLight: .res 2

Level2: .res 1

RNG = $00

.segment "VECTORS"
  .addr NMI                  ; NMI vector
  .addr RESET               ; Reset vector
  .addr 0                    ; IRQ vector (unused)

.segment "STARTUP"

.segment "CODE"



RESET:
  SEI          ; disable IRQs
  CLD          ; disable decimal mode
  LDX #$40
  STX $4017    ; disable APU frame IRQ
  LDX #$FF
  TXS          ; Set up stack
  INX          ; now X = 0
  STX $2000    ; disable NMI
  STX $2001    ; disable rendering
  STX $4010    ; disable DMC IRQs

vblankwait1:       ; First wait for vblank to make sure PPU is ready
  BIT $2002
  BPL vblankwait1

clrmem:
  LDA #$00
  STA $0000, x
  STA $0100, x
  STA $0200, x
  STA $0400, x
  STA $0500, x
  STA $0600, x
  STA $0700, x
  LDA #$FE
  STA $0300, x
  INX
  BNE clrmem
   
vblankwait2:      ; Second wait for vblank, PPU is ready after this
  BIT $2002
  BPL vblankwait2

loadpalettes:
    LDA $2002
    LDA #$3f
    STA $2006
    LDA #$00
    STA $2006
    LDX #$00
loadpalettesloop:
    LDA palette,X   ; load data from adddress (palette + X)
                        ; 1st time through loop it will load palette+0
                        ; 2nd time through loop it will load palette+1
                        ; 3rd time through loop it will load palette+2
                        ; etc
    STA $2007
    INX 
    CPX #$20
    BNE loadpalettesloop

loadsprites:
    LDX #$00
loadspritesloop:
    LDA sprites,X
    STA $0200,X
    INX 
    CPX #$FF
    BNE loadspritesloop 
                
;;; Using nested loops to load the background efficiently ;;;
loadbackground:
    LDA $2002               ; read PPU status to reset the high/low latch
    LDA #$20
    STA $2006               ; write high byte of $2000 address
    LDA #$00
    STA $2006               ; write low byte of $2000 address

    LDA #<background 
    STA pointerLo           ; put the low byte of address of background into pointer
    LDA #>background        ; #> is the same as HIGH() function in NESASM, used to get the high byte
    STA pointerHi           ; put high byte of address into pointer

    LDX #$00                ; start at pointer + 0
    LDY #$00                ; title screen color in the banner
outsideloop:

insideloop:
    LDA (pointerLo),Y       ; copy one background byte from address in pointer + Y
    STA $2007               ; runs 256*4 times

    INY                     ; inside loop counter
    CPY #$00                
    BNE insideloop          ; run inside loop 256 times before continuing

    INC pointerHi           ; low byte went from 0 -> 256, so high byte needs to be changed now

    INX                     ; increment outside loop counter
    CPX #$04                ; needs to happen $04 times, to copy 1KB data
    BNE outsideloop         


    CLI 
    LDA #%10010000  ; enable NMI, sprites from pattern table 0, background from 1
    STA $2000
    LDA #%00001110  ; background and sprites enable, no left clipping
    STA $2001



    LDA #$01
    STA currentAddress       ; Low byte

    LDA #$02
    STA currentAddress+1     ; High byte

    LDA #$02
    STA currentAddressHighLight       ; Low byte

    LDA #$02
    STA currentAddressHighLight+1     ; High byte





forever:
    JMP forever 







NMI:
  LDA #$00
  STA $2003       ; set the low byte (00) of the RAM address
  LDA #$02
  STA $4014       ; set the high byte (02) of the RAM address, start the transfer














GameEngine:  


  LDA GameState
  CMP #0
  BEQ EngineTitle    ;;game is displaying title screen

  LDA GameState
  CMP #1
  BEQ EnginePlaying   ;;game is playing

  LDA GameState
  CMP #2
  BEQ Info   ;;info screen

  LDA GameState
  CMP #3
  BEQ Wordpro   ;;word processor screen  

  LDA GameState
  CMP #4
  BEQ TimerIconClicked   ;;timer screen

  LDA GameState
  CMP #5
  BEQ GameIconClicked   ;;Game screen  

  LDA GameState
  CMP #6
  BEQ DocsIconClicked   ;;docs screen  

GameEngineDone:



EngineTitle:





LatchControllerT:
  LDA #$01
  STA $4016
  LDA #$00
  STA $4016       ; tell both the controllers to latch buttons



ReadAT: 
  LDA $4016       ; player 1 - A
  AND #%00000001  ; only look at bit 0
  BEQ ReadADoneT   ; branch to ReadADone if button is NOT pressed (0)
                  ; add instructions here to do something when button IS pressed (1)




ReadADoneT:        ; handling this button is done


ReadBT: 
  LDA $4016       ; player 1 - A
  AND #%00000001  ; only look at bit 0
  BEQ ReadBDoneT   ; branch to ReadADone if button is NOT pressed (0)
                  ; add instructions here to do something when button IS pressed (1)

ReadBDoneT:        ; handling this button is done


ReadSLT: 
  LDA $4016       ; player 1 - A
  AND #%00000001  ; only look at bit 0
  BEQ ReadSLDoneT   ; branch to ReadADone if button is NOT pressed (0)
                  ; add instructions here to do something when button IS pressed (1)

ReadSLDoneT:        ; handling this button is done




ReadSTT: 
  LDA $4016       ; player 1 - A
  AND #%00000001  ; only look at bit 0
  BEQ ReadSTDoneT   ; branch to ReadADone if button is NOT pressed (0)
                  ; add instructions here to do something when button IS pressed (1)

  JSR changeBG
  LDA #$01
  STA GameState

  JMP main
ReadSTDoneT:        ; handling this button is done


JSR TitleMusic
JMP GameEngineDone


EnginePlaying:

JMP main

TimerIconClicked:

JMP TimerInit

Wordpro:

JMP WordProInit

GameIconClicked:

JMP GameInit

DocsIconClicked:

JMP DocsInit

;-----------------------------------------------------------------------------------------------------------------------------------------------------------------
;-----------------------------------------------------------------------------------------------------------------------------------------------------------------
;-----------------------------------------------------------------------------------------------------------------------------------------------------------------
;                                   INFO 
;-----------------------------------------------------------------------------------------------------------------------------------------------------------------
;-----------------------------------------------------------------------------------------------------------------------------------------------------------------
;-----------------------------------------------------------------------------------------------------------------------------------------------------------------
Info:

JMP InfoScreen


InfoScreen:

;hide cursor
LDA #$FF
STA $0201

LDA #$FF
STA $0205

LatchControllerInfo:
  LDA #$01
  STA $4016
  LDA #$00
  STA $4016       ; tell both the controllers to latch buttons



ReadAInfo: 
  LDA $4016       ; player 1 - A
  AND #%00000001  ; only look at bit 0
  BEQ ReadADoneInfo   ; branch to ReadADone if button is NOT pressed (0)
                  ; add instructions here to do something when button IS pressed (1)




ReadADoneInfo:        ; handling this button is done


ReadBInfo: 
  LDA $4016       ; player 1 - A
  AND #%00000001  ; only look at bit 0
  BEQ ReadBDoneInfo   ; branch to ReadADone if button is NOT pressed (0)
                  ; add instructions here to do something when button IS pressed (1)

ReadBDoneInfo:        ; handling this button is done


ReadSLInfo: 
  LDA $4016       ; player 1 - A
  AND #%00000001  ; only look at bit 0
  BEQ ReadSLDoneInfo   ; branch to ReadADone if button is NOT pressed (0)
                  ; add instructions here to do something when button IS pressed (1)

  JSR changeBG
  LDA #$01
  STA GameState


ReadSLDoneInfo:        ; handling this button is done


RTI












main:
;-----------------------------------------------------------------------------------------------------------------------------------------------------------------
;-----------------------------------------------------------------------------------------------------------------------------------------------------------------
;-----------------------------------------------------------------------------------------------------------------------------------------------------------------
;                                   MAIN DESKTOP
;-----------------------------------------------------------------------------------------------------------------------------------------------------------------
;-----------------------------------------------------------------------------------------------------------------------------------------------------------------
;-----------------------------------------------------------------------------------------------------------------------------------------------------------------

;attribute for cursor
LDA #$00
STA $0202

;----------------------------------------------------------------------
;make sprites invisible
LDA #$FF
STA $0205
STA $0209
STA $020D

;make cursor show
LDA #$95
STA $0201

;icon collision sprites reset to position
;y pos
LDA #$20
STA $0204
LDA #$40
STA $0208
LDA #$60
STA $020C
LDA #$80
STA $0210
LDA #$A0
STA $0214

;x pos
LDA #$16
STA $0207
STA $020B
STA $020F
STA $0213
STA $0217

;hide all other sprites
LDA #$FF
STA $0211
STA $0215
STA $0219
STA $021D
STA $0221
STA $0225
STA $0229
STA $022D
STA $0231
STA $0235
STA $0239
STA $023D
STA $0241
STA $0245
STA $0249
STA $024D
STA $0251
STA $0255
STA $0259
STA $025D
STA $0261
STA $0265
STA $0269
STA $026D
STA $0271
STA $0275
STA $0279
STA $027D
STA $0281
STA $0285
STA $0289
STA $028D
STA $0291
STA $0295
STA $0299
STA $029D
STA $02A1
STA $02A5
STA $02A9
STA $02AD
STA $02B1
STA $02B5
STA $02B9
STA $02BD
STA $02C1
STA $02C5
STA $02C9
STA $02CD
STA $02D1
STA $02D5
STA $02D9
STA $02DD
STA $02E1
STA $02E5
STA $02E9
STA $02ED
STA $02F1
STA $02F5
STA $02F9
STA $02FD

;------------------------------------------------------------------------------------------------------------
;Controls
;------------------------------------------------------------------------------------------------------------




ReadA: 
LDA $4016       
AND #%00000001 
BEQ ReadADone   
  
; clicking - check cursor collision with icon sprites 
JSR CheckClick




ReadADone:       
  
ReadB: 
LDA $4016       
AND #%00000001  
BEQ ReadBDone   


ReadBDone:        

ReadSelect:
LDA $4016      
AND #%00000001  
BEQ ReadSelectDone   



ReadSelectDone:

ReadStart: 
LDA $4016       
AND #%00000001  
BEQ ReadStartDone   


ReadStartDone:

ReadUp:
LDA $4016       ; player 1 - B
AND #%00000001  ; only look at bit 0
BEQ ReadUpDone   ; branch to ReadBDone if button is NOT pressed (0)

LDA $0200       ; load sprite1 X position
SEC             ; make sure the carry flag is clear
SBC #$01        ; A = A + 1
STA $0200       ; save sprite X position


ReadUpDone:

down:
LDA $4016       ; player 1 - B
AND #%00000001  ; only look at bit 0
BEQ downdone   ; branch to ReadBDone if button is NOT pressed (0)

LDA $0200       ; load sprite1 X position
CLC             ; make sure the carry flag is clear
ADC #$01        ; A = A + 1
STA $0200       ; save sprite X position

downdone:

left:
LDA $4016       ; player 1 - B
AND #%00000001  ; only look at bit 0
BEQ leftdone   ; branch to ReadBDone if button is NOT pressed (0) 

LDA $0203       ; load sprite1 X position
SEC             ; make sure the carry flag is clear
SBC #$01        ; A = A + 1
STA $0203       ; save sprite X position

leftdone:

right:

LDA $4016       ; player 1 - B
AND #%00000001  ; only look at bit 0
BEQ rightdone  ; branch to ReadBDone if button is NOT pressed (0)

LDA $0203       ; load sprite1 X position
CLC             ; make sure the carry flag is clear
ADC #$01        ; A = A + 1
STA $0203       ; save sprite X position


rightdone:

LatchController:
LDA #$01
STA $4016
LDA #$00
STA $4016       ; tell both the controllers to latch buttons




RTI




changeBG:
LDA #%00000000
    STA $2001        ; disable rendering

loadbackground2:
    LDA $2002               ; read PPU status to reset the high/low latch
    LDA #$20
    STA $2006               ; write high byte of $2000 address
    LDA #$00
    STA $2006               ; write low byte of $2000 address

    LDA #<background2
    STA pointerLo           ; put the low byte of address of background into pointer
    LDA #>background2       ; #> is the same as HIGH() function in NESASM, used to get the high byte
    STA pointerHi           ; put high byte of address into pointer

    LDX #$00                ; start at pointer + 0
    LDY #$00
outsideloop2:

insideloop2:
    LDA (pointerLo),Y       ; copy one background byte from address in pointer + Y
    STA $2007               ; runs 256*4 times

    INY                     ; inside loop counter
    CPY #$00                
    BNE insideloop2          ; run inside loop 256 times before continuing

    INC pointerHi           ; low byte went from 0 -> 256, so high byte needs to be changed now

    INX                     ; increment outside loop counter
    CPX #$04                ; needs to happen $04 times, to copy 1KB data
    BNE outsideloop2         


    CLI 
    LDA #%10010000  ; enable NMI, sprites from pattern table 0, background from 1
    STA $2000
    LDA #%00011110  ; background and sprites enable, no left clipping
    STA $2001


RTS



ChangeBGInfo:
LDA #%00000000
    STA $2001        ; disable rendering

loadbackground3:
    LDA $2002               ; read PPU status to reset the high/low latch
    LDA #$20
    STA $2006               ; write high byte of $2000 address
    LDA #$00
    STA $2006               ; write low byte of $2000 address

    LDA #<background3
    STA pointerLo           ; put the low byte of address of background into pointer
    LDA #>background3       ; #> is the same as HIGH() function in NESASM, used to get the high byte
    STA pointerHi           ; put high byte of address into pointer

    LDX #$00                ; start at pointer + 0
    LDY #$00
outsideloop3:

insideloop3:
    LDA (pointerLo),Y       ; copy one background byte from address in pointer + Y
    STA $2007               ; runs 256*4 times

    INY                     ; inside loop counter
    CPY #$00                
    BNE insideloop3          ; run inside loop 256 times before continuing

    INC pointerHi           ; low byte went from 0 -> 256, so high byte needs to be changed now

    INX                     ; increment outside loop counter
    CPX #$04                ; needs to happen $04 times, to copy 1KB data
    BNE outsideloop3         


    CLI 
    LDA #%10010000  ; enable NMI, sprites from pattern table 0, background from 1
    STA $2000
    LDA #%00011110  ; background and sprites enable, no left clipping
    STA $2001


RTS


ChangeBGBlack: ;timer etc
LDA #%00000000
    STA $2001        ; disable rendering

loadbackground4:
    LDA $2002               ; read PPU status to reset the high/low latch
    LDA #$20
    STA $2006               ; write high byte of $2000 address
    LDA #$00
    STA $2006               ; write low byte of $2000 address

    LDA #<background4
    STA pointerLo           ; put the low byte of address of background into pointer
    LDA #>background4       ; #> is the same as HIGH() function in NESASM, used to get the high byte
    STA pointerHi           ; put high byte of address into pointer

    LDX #$00                ; start at pointer + 0
    LDY #$00
outsideloop4:

insideloop4:
    LDA (pointerLo),Y       ; copy one background byte from address in pointer + Y
    STA $2007               ; runs 256*4 times

    INY                     ; inside loop counter
    CPY #$00                
    BNE insideloop4          ; run inside loop 256 times before continuing

    INC pointerHi           ; low byte went from 0 -> 256, so high byte needs to be changed now

    INX                     ; increment outside loop counter
    CPX #$04                ; needs to happen $04 times, to copy 1KB data
    BNE outsideloop4         


    CLI 
    LDA #%10010000  ; enable NMI, sprites from pattern table 0, background from 1
    STA $2000
    LDA #%00011110  ; background and sprites enable, no left clipping
    STA $2001


RTS


ChangeBGCompletelyBlack: ;word pro etc
LDA #%00000000
    STA $2001        ; disable rendering

loadbackground5:
    LDA $2002               ; read PPU status to reset the high/low latch
    LDA #$20
    STA $2006               ; write high byte of $2000 address
    LDA #$00
    STA $2006               ; write low byte of $2000 address

    LDA #<background5
    STA pointerLo           ; put the low byte of address of background into pointer
    LDA #>background5       ; #> is the same as HIGH() function in NESASM, used to get the high byte
    STA pointerHi           ; put high byte of address into pointer

    LDX #$00                ; start at pointer + 0
    LDY #$00
outsideloop5:

insideloop5:
    LDA (pointerLo),Y       ; copy one background byte from address in pointer + Y
    STA $2007               ; runs 256*4 times

    INY                     ; inside loop counter
    CPY #$00                
    BNE insideloop5          ; run inside loop 256 times before continuing

    INC pointerHi           ; low byte went from 0 -> 256, so high byte needs to be changed now

    INX                     ; increment outside loop counter
    CPX #$04                ; needs to happen $04 times, to copy 1KB data
    BNE outsideloop5         


    CLI 
    LDA #%10010000  ; enable NMI, sprites from pattern table 0, background from 1
    STA $2000
    LDA #%00011110  ; background and sprites enable, no left clipping
    STA $2001


RTS


ChangeBGSaved: ;word pro etc
LDA #%00000000
    STA $2001        ; disable rendering

loadbackground6:
    LDA $2002               ; read PPU status to reset the high/low latch
    LDA #$20
    STA $2006               ; write high byte of $2000 address
    LDA #$00
    STA $2006               ; write low byte of $2000 address

    LDA #<background6
    STA pointerLo           ; put the low byte of address of background into pointer
    LDA #>background6       ; #> is the same as HIGH() function in NESASM, used to get the high byte
    STA pointerHi           ; put high byte of address into pointer

    LDX #$00                ; start at pointer + 0
    LDY #$00
outsideloop6:

insideloop6:
    LDA (pointerLo),Y       ; copy one background byte from address in pointer + Y
    STA $2007               ; runs 256*4 times

    INY                     ; inside loop counter
    CPY #$00                
    BNE insideloop6          ; run inside loop 256 times before continuing

    INC pointerHi           ; low byte went from 0 -> 256, so high byte needs to be changed now

    INX                     ; increment outside loop counter
    CPX #$04                ; needs to happen $04 times, to copy 1KB data
    BNE outsideloop6         


    CLI 
    LDA #%10010000  ; enable NMI, sprites from pattern table 0, background from 1
    STA $2000
    LDA #%00011110  ; background and sprites enable, no left clipping
    STA $2001


RTS



ChangeBGDocs: ;word pro etc
LDA #%00000000
    STA $2001        ; disable rendering

loadbackground7:
    LDA $2002               ; read PPU status to reset the high/low latch
    LDA #$20
    STA $2006               ; write high byte of $2000 address
    LDA #$00
    STA $2006               ; write low byte of $2000 address

    LDA #<background7
    STA pointerLo           ; put the low byte of address of background into pointer
    LDA #>background7       ; #> is the same as HIGH() function in NESASM, used to get the high byte
    STA pointerHi           ; put high byte of address into pointer

    LDX #$00                ; start at pointer + 0
    LDY #$00
outsideloop7:

insideloop7:
    LDA (pointerLo),Y       ; copy one background byte from address in pointer + Y
    STA $2007               ; runs 256*4 times

    INY                     ; inside loop counter
    CPY #$00                
    BNE insideloop7          ; run inside loop 256 times before continuing

    INC pointerHi           ; low byte went from 0 -> 256, so high byte needs to be changed now

    INX                     ; increment outside loop counter
    CPX #$04                ; needs to happen $04 times, to copy 1KB data
    BNE outsideloop7         


    CLI 
    LDA #%10010000  ; enable NMI, sprites from pattern table 0, background from 1
    STA $2000
    LDA #%00011110  ; background and sprites enable, no left clipping
    STA $2001


RTS




TitleMusic:

RTI

;-----------------------------------------------------------------------------------------------------------------------------------------------------------------
;-----------------------------------------------------------------------------------------------------------------------------------------------------------------
;-----------------------------------------------------------------------------------------------------------------------------------------------------------------
;                                     CHECK CLICK 
;-----------------------------------------------------------------------------------------------------------------------------------------------------------------
;-----------------------------------------------------------------------------------------------------------------------------------------------------------------
;-----------------------------------------------------------------------------------------------------------------------------------------------------------------

CheckClick:

;info click
  LDA $0200 
  CLC
  ADC #10 
  CMP $0204
  BCC NoClickInfo

  LDA $0203 
  CLC
  ADC #10 
  CMP $0207
  BCC NoClickInfo


  LDA $0204
  CLC
  ADC #10 
  CMP $0200
  BCC NoClickInfo

  LDA $0207
  CLC
  ADC #10 
  CMP $0203 
  BCC NoClickInfo

  JSR ChangeBGInfo
  LDA #$02
  STA GameState

NoClickInfo:


;word processor click
  LDA $0200 
  CLC
  ADC #10 
  CMP $0208
  BCC NoClickWord

  LDA $0203 
  CLC
  ADC #10 
  CMP $020B
  BCC NoClickWord


  LDA $0208
  CLC
  ADC #10 
  CMP $0200
  BCC NoClickWord

  LDA $020B
  CLC
  ADC #10 
  CMP $0203 
  BCC NoClickWord

  LDA #$00
  STA $0201

  JSR ChangeBGDocs
  LDA #$03
  STA GameState

NoClickWord:


;timer click
  LDA $0200 
  CLC
  ADC #10 
  CMP $020C
  BCC NoClickTimer

  LDA $0203 
  CLC
  ADC #10 
  CMP $020F
  BCC NoClickTimer


  LDA $020C
  CLC
  ADC #10 
  CMP $0200
  BCC NoClickTimer

  LDA $020F
  CLC
  ADC #10 
  CMP $0203 
  BCC NoClickTimer

  ;make all digits display 00
  LDA #$00
  STA $0221
  STA $0225
  STA $0229
  STA $022D
  STA $0231
  STA $0235
  STA $0239
  STA $023D

  JSR ChangeBGBlack
  LDA #$04
  STA GameState

NoClickTimer:







;game click
  LDA $0200 
  CLC
  ADC #10 
  CMP $0210
  BCC NoClickGame

  LDA $0203 
  CLC
  ADC #10 
  CMP $0213
  BCC NoClickGame


  LDA $0210
  CLC
  ADC #10 
  CMP $0200
  BCC NoClickGame

  LDA $0213
  CLC
  ADC #10 
  CMP $0203 
  BCC NoClickGame
  
  JSR MakeCharsLight
  ;set pplayer icon
  LDA #$B8
  STA $0200
  LDA #$78
  STA $0203
  ;set objects
  LDA #$10
  STA $0204
  LDA #$01
  STA $0208

  ;score index
  LDA #$00
  STA $0221
  LDA #$00
  STA $0225
  LDA #$00
  STA $0229
  LDA #$00
  STA $022D  

  JSR ChangeBGCompletelyBlack
  LDA #$05
  STA GameState

NoClickGame:


;docs processor click
  LDA $0200 
  CLC
  ADC #10 
  CMP $0214
  BCC NoClickDocs

  LDA $0203 
  CLC
  ADC #10 
  CMP $0217
  BCC NoClickDocs


  LDA $0214
  CLC
  ADC #10 
  CMP $0200
  BCC NoClickDocs

  LDA $0217
  CLC
  ADC #10 
  CMP $0203 
  BCC NoClickDocs
  

  JSR ChangeBGDocs
  LDA #$06
  STA GameState

NoClickDocs:

RTS



;-----------------------------------------------------------------------------------------------------------------------------------------------------------------
;-----------------------------------------------------------------------------------------------------------------------------------------------------------------
;-----------------------------------------------------------------------------------------------------------------------------------------------------------------
;                                   TIMER
;-----------------------------------------------------------------------------------------------------------------------------------------------------------------
;-----------------------------------------------------------------------------------------------------------------------------------------------------------------
;-----------------------------------------------------------------------------------------------------------------------------------------------------------------

TimerInit:

;reset attributes
LDA #$00
STA $0222
STA $0226
STA $022A
STA $022E
STA $0232
STA $0236
STA $023A
STA $023E


;hide cursor and other sprites
LDA #$FF
STA $0204
STA $0208
STA $020C

LDA #$FF
STA $0201
LDA #$5F
STA $0200

;y pos digits 
LDA #$6C
STA $0220
STA $0224
STA $0228
STA $022C
STA $0230
STA $0234
STA $0238
STA $023C


;x pos digits
LDA #$A0
STA $0223
LDA #$98
STA $0227
LDA #$88
STA $022B
LDA #$80
STA $022F
LDA #$70
STA $0233
LDA #$68
STA $0237
LDA #$58
STA $023B
LDA #$50
STA $023F

LDA startedTimer
CMP #$00
BEQ started

JSR ScoreCounter

started:

LatchControllerTimer:
LDA #$01
STA $4016
LDA #$00
STA $4016       ; tell both the controllers to latch buttons

ReadATimer: 
LDA $4016       
AND #%00000001 
BEQ ReadADoneTimer   
  

LDA #$01
STA startedTimer


ReadADoneTimer:       
  
ReadBTimer: 
LDA $4016       
AND #%00000001  
BEQ ReadBDoneTimer   

LDA #$00
STA startedTimer

ReadBDoneTimer:        

ReadSelectTimer:
LDA $4016      
AND #%00000001  
BEQ ReadSelectDoneTimer   

;go back to desktop
JSR changeBG

;cursor is back on screen
LDA #$98
STA $0201


;hide digits
;y pos digits 
LDA #$FF
STA $0220
STA $0224
STA $0228
STA $022C
STA $0230
STA $0234
STA $0238
STA $023C

LDA #$01
STA GameState

ReadSelectDoneTimer:

ReadStartTimer: 
LDA $4016       
AND #%00000001  
BEQ ReadStartDoneTimer   
                
LDA #$00
STA $0221
STA $0225
STA $0229
STA $022D
STA $0231
STA $0235
STA $0239


ReadStartDoneTimer:




RTI

ScoreCounter: 

    ; Increment frame delay counter
    LDA FrameDelayCounter
    CLC
    ADC #1
    STA FrameDelayCounter

    CMP #01             ; wait ~32 frames (adjust as needed)
    BNE SkipTimerInc     ; not yet time to increment

    ; Reset frame delay
    LDA #$00
    STA FrameDelayCounter

    ; Load current timer value
    LDA TimerCounter
    CMP #$01
    BEQ TimerDone       ; If timer == 9, jump to done routine

    ; Increment timer
    CLC
    ADC #1
    STA TimerCounter

  SkipTimerInc:
  RTS

  TimerDone:

  INC $0221 ;increment score 0 -9

  LDA $0221
  CMP #$0A
  BEQ IncrementSecondCounter



  RTS

  IncrementSecondCounter:
  LDA #$00
  STA $0221
  INC $0225 ;increment score 10 - 99

  LDA $0225
  CMP #$06
  BEQ IncrementThirdCounter

  RTS

  IncrementThirdCounter:

  LDA #$00
  STA $0225
  INC $229 ;increment score 100 - 999

  LDA $0229
  CMP #$0A
  BEQ IncrementFourthCounter

  RTS

  IncrementFourthCounter:

  LDA #$00
  STA $0229
  INC $022D ;increment score 999 - 1000

  LDA $022D
  CMP #$06
  BEQ IncrementFifthCounter

  RTS

  IncrementFifthCounter:

  LDA #$00
  STA $022D
  INC $0231
  
  LDA $0231
  CMP #$0A
  BEQ IncrementSixthCounter

  RTS

  IncrementSixthCounter:

  LDA #$00
  STA $0231
  INC $0235

  LDA $0235
  CMP #$06
  BEQ IncrementSeventhCounter

  RTS

  IncrementSeventhCounter:

  LDA #$00
  STA $0235
  INC $0239

  LDA $0239
  CMP #$0A
  BEQ IncrementEigthCounter

  RTS
   
  IncrementEigthCounter:

  LDA #$00
  STA $0239
 
  INC $023D
  
  RTS

;-----------------------------------------------------------------------------------------------------------------------------------------------------------------
;-----------------------------------------------------------------------------------------------------------------------------------------------------------------
;-----------------------------------------------------------------------------------------------------------------------------------------------------------------
;                                    WORD PORCESSOR
;-----------------------------------------------------------------------------------------------------------------------------------------------------------------
;-----------------------------------------------------------------------------------------------------------------------------------------------------------------
;-----------------------------------------------------------------------------------------------------------------------------------------------------------------

WordProInit:

JSR MakeCharsDark

;set position of characters

;row 1 y pos
LDA #$34
STA $0200
STA $0204
STA $0208
STA $020C
STA $0210
STA $0214
STA $0218
STA $021C

;row 2 ;y pos
LDA #$3D
STA $0220
STA $0224
STA $0228
STA $022C
STA $0230
STA $0234
STA $0238
STA $023C

;row 3 ;y pos
LDA #$46
STA $0240
STA $0244
STA $0248
STA $024C
STA $0250
STA $0254
STA $0258
STA $025C

;row 4 ;y pos
LDA #$4F
STA $0260
STA $0264
STA $0268
STA $026C
STA $0270
STA $0274
STA $0278
STA $027C

;row 5 ;y pos
LDA #$58
STA $0280
STA $0284
STA $0288
STA $028C
STA $0290
STA $0294
STA $0298
STA $029C

;row 6 ;y pos
LDA #$61
STA $02A0
STA $02A4
STA $02A8
STA $02AC
STA $02B0
STA $02B4
STA $02B8
STA $02BC

;row 7 ;y pos
LDA #$6A
STA $02C0
STA $02C4
STA $02C8
STA $02CC
STA $02D0
STA $02D4
STA $02D8
STA $02DC

;row 8 ;y pos
LDA #$73
STA $02E0
STA $02E4
STA $02E8
STA $02EC
STA $02F0
STA $02F4
STA $02F8
STA $02FC


; x pos row 1
LDA #$60
STA $0203
LDA #$68
STA $0207
LDA #$70
STA $020B
LDA #$78
STA $020F
LDA #$80
STA $0213
LDA #$88
STA $0217
LDA #$90
STA $021B
LDA #$98
STA $021F

; 2 pos row 1
LDA #$60
STA $0223
LDA #$68
STA $0227
LDA #$70
STA $022B
LDA #$78
STA $022F
LDA #$80
STA $0233
LDA #$88
STA $0237
LDA #$90
STA $023B
LDA #$98
STA $023F

;last sptite x pos
LDA #$98
STA $02FF


;------------------------------------------------------------------------------------------------------------
;Controls
;------------------------------------------------------------------------------------------------------------


LatchControllerWord:
LDA #$01
STA $4016
LDA #$00
STA $4016       ; tell both the controllers to latch buttons

ReadAWord: 
LDA $4016       
AND #%00000001 
BEQ ReadADoneWord   
  

JSR Increment

ReadADoneWord:       
  
ReadBWord: 
LDA $4016       
AND #%00000001  
BEQ ReadBDoneWord   




ReadBDoneWord:        

ReadSelectWord:
LDA $4016      
AND #%00000001  
BEQ ReadSelectDoneWord   

LDA #$98
STA $0201
JSR changeBG
LDA #$01
STA GameState

ReadSelectDoneWord:

ReadStartWord: 
LDA $4016       
AND #%00000001  
BEQ ReadStartDoneWord   

JSR MakeCharsLight
JSR SaveDoc
JSR ChangeBGSaved

ReadStartDoneWord:




ReadUpWord:
LDA $4016       ; player 1 - B
AND #%00000001  ; only look at bit 0
BEQ ReadUpDoneWord   ; branch to ReadBDone if button is NOT pressed (0)

JSR Increment


ReadUpDoneWord:

downWord:
LDA $4016       ; player 1 - B
AND #%00000001  ; only look at bit 0
BEQ downdoneWord   ; branch to ReadBDone if button is NOT pressed (0)

JSR Decrement

downdoneWord:

leftWord:
LDA $4016       ; player 1 - B
AND #%00000001  ; only look at bit 0
BEQ leftdoneWord   ; branch to ReadBDone if button is NOT pressed (0) 

JSR PreviousChar

leftdoneWord:

rightWord:

LDA $4016       ; player 1 - B
AND #%00000001  ; only look at bit 0
BEQ rightdoneWord  ; branch to ReadBDone if button is NOT pressed (0)


JSR NextChar

rightdoneWord:

RTI            
  


;-----------------------------------------------------------------------------------
;Timers
;-----------------------------------------------------------------------------------
Decrement: 
    ; Increment frame delay counter
    LDA FrameDelayCounter
    CLC
    ADC #1
    STA FrameDelayCounter

    CMP #$04             ; wait ~32 frames (adjust as needed)
    BNE SkipTimerIncWord     ; not yet time to increment

    ; Reset frame delay
    LDA #$00
    STA FrameDelayCounter

    ; Load current timer value
    LDA TimerCounter
    CMP #$01
    BEQ TimerDoneWord       ; If timer == 9, jump to done routine

    ; Increment timer
    CLC
    ADC #1
    STA TimerCounter

  SkipTimerIncWord:
  RTS

  TimerDoneWord:


    LDY #$00

    LDA (currentAddress),Y
    SEC
    SBC #$01
    STA (currentAddress),Y


     RTS


Increment: 
    ; Increment frame delay counter
    LDA FrameDelayCounter1
    CLC
    ADC #1
    STA FrameDelayCounter1

    CMP #$04             ; wait ~32 frames (adjust as needed)
    BNE SkipTimerInc1     ; not yet time to increment

    ; Reset frame delay
    LDA #$00
    STA FrameDelayCounter1

    ; Load current timer value
    LDA TimerCounter1
    CMP #$01
    BEQ TimerDone1       ; If timer == 9, jump to done routine

    ; Increment timer
    CLC
    ADC #1
    STA TimerCounter1

  SkipTimerInc1:
  RTS

  TimerDone1:


    LDY #$00

    LDA (currentAddress),Y
    CLC
    ADC #$01
    STA (currentAddress),Y


    RTS

NextChar: 
    ; Increment frame delay counter
    LDA FrameDelayCounter2
    CLC
    ADC #1
    STA FrameDelayCounter2

    CMP #$05             ; wait ~32 frames (adjust as needed)
    BNE SkipTimerInc2     ; not yet time to increment

    ; Reset frame delay
    LDA #$00
    STA FrameDelayCounter2

    ; Load current timer value
    LDA TimerCounter2
    CMP #$01
    BEQ TimerDone2       ; If timer == 9, jump to done routine

    ; Increment timer
    CLC
    ADC #1
    STA TimerCounter2

  SkipTimerInc2:
  RTS

  TimerDone2:
      
    


  ; Move pointer forward by 4 bytes
      LDA currentAddress
      CLC
      ADC #$04
      STA currentAddress

      LDA currentAddress+1
      ADC #$00
      STA currentAddress+1

  ; Increment the value at the new address
      LDY #$00
      LDA (currentAddress),Y
      CLC
      ADC #$01
      STA (currentAddress),Y



    RTS


PreviousChar: 
    ; Increment frame delay counter
    LDA FrameDelayCounter3
    CLC
    ADC #1
    STA FrameDelayCounter3

    CMP #$05             ; wait ~32 frames (adjust as needed)
    BNE SkipTimerInc3     ; not yet time to increment

    ; Reset frame delay
    LDA #$00
    STA FrameDelayCounter3

    ; Load current timer value
    LDA TimerCounter3
    CMP #$01
    BEQ TimerDone3       ; If timer == 9, jump to done routine

    ; Increment timer
    CLC
    ADC #1
    STA TimerCounter3

  SkipTimerInc3:
  RTS

  TimerDone3:
  
  ; decrement the value at the new address

      
      LDA #$FF
      STA (currentAddress),Y
  ; Move pointer backwards by 4 bytes
      LDA currentAddress
      SEC
      SBC #$04
      STA currentAddress

      LDA currentAddress+1
      SBC #$00
      STA currentAddress+1




    RTS 


RTI

;-----------------------------------------------------------------------------------------------------------------------------------------------------------------
;-----------------------------------------------------------------------------------------------------------------------------------------------------------------
;-----------------------------------------------------------------------------------------------------------------------------------------------------------------
;                                    GAME
;-----------------------------------------------------------------------------------------------------------------------------------------------------------------
;-----------------------------------------------------------------------------------------------------------------------------------------------------------------
;-----------------------------------------------------------------------------------------------------------------------------------------------------------------

GameInit:
JSR ScoreCounterGame

LDA $022D
CMP #$0A
BNE NotBeatGame

JSR Gameover

NotBeatGame:


;3rd counter reset
  LDA $0229
  CMP #$0A
  BNE ResetsCounterProperly

  LDA #$00
  STA $0229
  INC $022D
  ResetsCounterProperly:

;player pos
LDA #$97
STA $0201

;object index
LDA #$48
STA $0205
STA $0209
STA $020D
STA $0211
STA $0215

LDA #$8D
STA $0235

;blink bonus
INC $0236


;score y pos
LDA #$10
STA $0220

LDA #$10
STA $0224

LDA #$10
STA $0228

LDA #$10
STA $022C

;score x pos
LDA #$28
STA $0223

LDA #$20
STA $0227

LDA #$18
STA $022B

LDA #$10
STA $022F

;-------------------------------------------------------------
;Movement
;------------------------------------------------------------
  ;enemy movement

  Here:

  ; enemy 1
  LDA $0204
  CLC
  ADC #$02
  STA $0204

  ;enemy 2
  LDA $0208
  CLC
  ADC #$03
  STA $0208

  ;enemy 3
  LDA $020C
  CLC
  ADC #$03
  STA $020C

  ;enemy 4
  LDA $0210
  CLC
  ADC #$02
  STA $0210

  ;enemy 5
  LDA $0214
  CLC
  ADC #$02
  STA $0214

  ;enemy 6
  LDA $0218
  CLC
  ADC #$04
  STA $0218

  ;bonus object
  LDA $0234
  CLC
  ADC #$01
  STA $0234


;-------------------------------------------------------------
;Player barrier
;-------------------------------------------------------------


  LDA $0203        ; Load sprite X position
  CMP #$F2         
  BCC NoMoveRightPlayer1   

  LDA $0203
  SEC
  SBC #$01
  STA $0203

  NoMoveRightPlayer1:

  LDA $0203        ; Load sprite X position
  CMP #$08         
  BCS NoMoveLeftPlayer1   

  LDA $0203
  CLC
  ADC #$01
  STA $0203

  NoMoveLeftPlayer1:

;-------------------------------------------------------------
;Object despawn
;-------------------------------------------------------------

  ;object 1
  ;despawn and respawn at same x pos as player
  LDA $0204       
  CMP #$FE        
  BCC NoDespawn   

  LDA $0204  
  CLC
  ADC $0203
  STA $0207 ;spawn at players x pos

  LDA $0207
  CLC
  ADC #$01
  STA $0207 ;and this adds $01 pixels to the right

  INC $0206

  NoDespawn:

  ;object 2
  ;despawn and respawn at top but add $27 pixels to previous x pos, or in this case spawns according to RNG
  LDA $0208       
  CMP #$FE        
  BCC NoDespawn2   

  LDA $020B
  CLC
  ADC #$23
  STA $020B
  NoDespawn2:


  ;object 3
  LDA $020C       
  CMP #$F0        
  BCC NoDespawn3   


  LDA $020F
  CLC
  ADC $0203
  STA $020F

  NoDespawn3: 


  ;object 4
  LDA $0210       
  CMP #$FC        
  BCC NoDespawn4   


  LDA $0213
  CLC
  ADC $0203
  STA $0213

  INC $0212

  NoDespawn4: 



  ;object 5
  LDA $0214       
  CMP #$FE        
  BCC NoDespawn5   


  LDA $0217
  CLC
  ADC $0203
  STA $0217

  INC $0216

  NoDespawn5: 



  ;object bonus object
  LDA $0234       
  CMP #$FE        
  BCC NoDespawnBonus   


  LDA #$FF
  STA $0237

  NoDespawnBonus: 


  LDA $12
  CMP #$03
  BNE No6thObject

  LDA #$80
  STA $021B


  No6thObject:


;------------------------------------------------------------------------------------------------------------
;Collision
;------------------------------------------------------------------------------------------------------------
Check_Collision: ;object 1

  LDA $0200 
  CLC
  ADC #8 
  CMP $0204
  BCC NoCollision

  LDA $0203 
  CLC
  ADC #8 
  CMP $0207
  BCC NoCollision


  LDA $0204
  CLC
  ADC #8 
  CMP $0200
  BCC NoCollision

  LDA $0207
  CLC
  ADC #8 
  CMP $0203 
  BCC NoCollision

  JMP Gameover

NoCollision:

Check_Collision2: ;object 2

  LDA $0200 
  CLC
  ADC #8 
  CMP $0208
  BCC NoCollision2

  LDA $0203 
  CLC
  ADC #8 
  CMP $020B
  BCC NoCollision2


  LDA $0208
  CLC
  ADC #8 
  CMP $0200
  BCC NoCollision2

  LDA $020B
  CLC
  ADC #8 
  CMP $0203 
  BCC NoCollision2

  JMP Gameover
  
NoCollision2:

Check_Collision3: ;object 3

  LDA $0200 
  CLC
  ADC #8 
  CMP $020C
  BCC NoCollision3

  LDA $0203 
  CLC
  ADC #8 
  CMP $020F
  BCC NoCollision3


  LDA $020C
  CLC
  ADC #8 
  CMP $0200
  BCC NoCollision3

  LDA $020F
  CLC
  ADC #8 
  CMP $0203 
  BCC NoCollision3

  JMP Gameover
  
NoCollision3:

Check_Collision4: ;object 4

  LDA $0200 
  CLC
  ADC #8 
  CMP $0210
  BCC NoCollision4

  LDA $0203 
  CLC
  ADC #8 
  CMP $0213
  BCC NoCollision4


  LDA $0210
  CLC
  ADC #8 
  CMP $0200
  BCC NoCollision4

  LDA $0213
  CLC
  ADC #8 
  CMP $0203 
  BCC NoCollision4

  JMP Gameover
  
NoCollision4:

Check_Collision5: ;object 5

  LDA $0200 
  CLC
  ADC #8 
  CMP $0214
  BCC NoCollision5

  LDA $0203 
  CLC
  ADC #8 
  CMP $0217
  BCC NoCollision5


  LDA $0214
  CLC
  ADC #8 
  CMP $0200
  BCC NoCollision5

  LDA $0217
  CLC
  ADC #8 
  CMP $0203 
  BCC NoCollision5

  JMP Gameover
  
NoCollision5:

Check_CollisionBonus: ;bonus object

  LDA $0200 
  CLC
  ADC #8 
  CMP $0234
  BCC NoCollisionBonus

  LDA $0203 
  CLC
  ADC #8 
  CMP $0237
  BCC NoCollisionBonus


  LDA $0234
  CLC
  ADC #8 
  CMP $0200
  BCC NoCollisionBonus

  LDA $0237
  CLC
  ADC #8 
  CMP $0203 
  BCC NoCollisionBonus

  LDA #$FF
  STA $0237
  INC $229

  LDA $12
  CLC
  ADC #$01
  STA $12 ;bonus var
  
NoCollisionBonus:


;------------------------------------------------------------------------------------
;controls
;------------------------------------------------------------------------------------

LatchControllerGame:
LDA #$01
STA $4016
LDA #$00
STA $4016       ; tell both the controllers to latch buttons

ReadAGame: 
LDA $4016       
AND #%00000001 
BEQ ReadADoneGame   
  



ReadADoneGame:       
  
ReadBGame: 
LDA $4016       
AND #%00000001  
BEQ ReadBDoneGame   



ReadBDoneGame:        

ReadSelectGame:
LDA $4016      
AND #%00000001  
BEQ ReadSelectDoneGame   





JSR changeBG
LDA #$01
STA GameState

LDA #$86
STA $0200
LDA #$28
STA $0203

ReadSelectDoneGame:

ReadStartGame: 
LDA $4016       
AND #%00000001  
BEQ ReadStartDoneGame   

ReadStartDoneGame:                

ReadUpGame:
LDA $4016       ; player 1 - B
AND #%00000001  ; only look at bit 0
BEQ ReadUpDoneGame   ; branch to ReadBDone if button is NOT pressed (0)



ReadUpDoneGame:

downGame:
LDA $4016       ; player 1 - B
AND #%00000001  ; only look at bit 0
BEQ downdoneGame   ; branch to ReadBDone if button is NOT pressed (0)



downdoneGame:

leftGame:
LDA $4016       ; player 1 - B
AND #%00000001  ; only look at bit 0
BEQ leftdoneGame   ; branch to ReadBDone if button is NOT pressed (0) 

LDA $0203       ; load sprite1 X position
SEC             ; make sure the carry flag is clear
SBC #$01        ; A = A + 1
STA $0203       ; save sprite X position

leftdoneGame:

rightGame:

LDA $4016       ; player 1 - B
AND #%00000001  ; only look at bit 0
BEQ rightdoneGame  ; branch to ReadBDone if button is NOT pressed (0)

LDA $0203       ; load sprite1 X position
CLC             ; make sure the carry flag is clear
ADC #$01        ; A = A + 1
STA $0203       ; save sprite X position


rightdoneGame:



INC $40

RTI            
  


;-----------------------------------------------------------------------------------
;Timers
;-----------------------------------------------------------------------------------
ScoreCounterGame: 
    ; Increment frame delay counter
    LDA FrameDelayCounterGame
    CLC
    ADC #1
    STA FrameDelayCounterGame

    CMP #$30             ; wait ~32 frames (adjust as needed)
    BNE SkipTimerIncGame     ; not yet time to increment

    ; Reset frame delay
    LDA #$00
    STA FrameDelayCounterGame

    ; Load current timer value
    LDA TimerCounterGame
    CMP #$01
    BEQ TimerDoneGame       ; If timer == 9, jump to done routine

    ; Increment timer
    CLC
    ADC #1
    STA TimerCounterGame



  SkipTimerIncGame:
  RTS

  TimerDoneGame:

  INC $0221 ;increment score 0 -9

  LDA $0221
  CMP #$0A
  BEQ IncrementSecondCounterGame

  RTS

  IncrementSecondCounterGame:
  LDA #$00
  STA $0221
  INC $0225 ;increment score 10 - 99

  LDA $40  ;bonus object appears after 1000 points
  STA $0237
  LDA #$00
  STA $0234

  LDA #$01
  STA Level2

  LDA $0225
  CMP #$0A
  BEQ IncrementThirdCounterGame

  RTS

  IncrementThirdCounterGame:


  LDA #$00
  STA $0225
  INC $229 ;increment score 100 - 999

  LDA $0229
  CMP #$0A
  BEQ IncrementFourthCounterGame

  RTS

  IncrementFourthCounterGame:

  LDA #$00
  STA $0229
  INC $022D ;increment score 999 - 1000



  RTS



Gameover:
  LDA #$02
  STA GameState

  LDA #$86
  STA $0200
  LDA #$28
  STA $0203





RTI

;--------------------------------------------------------------------------------------------------------------------------------------
;--------------------------------------------------------------------------------------------------------------------------------------
;                                     DOCS
;--------------------------------------------------------------------------------------------------------------------------------------
;--------------------------------------------------------------------------------------------------------------------------------------
DocsInit:
;reset color of sprite after playing game (this was the flashing bonus object in the game)
LDA #$00
STA $0236

JSR MakeCharsDark







;load saved sprite index

;row 1
LDA $6000
STA $0201

LDA $6001
STA $0205

LDA $6002
STA $0209

LDA $6003
STA $020D

LDA $6004
STA $0211

LDA $6005
STA $0215

LDA $6006
STA $0219

LDA $6007
STA $021D

;row 2
LDA $6008
STA $0221

LDA $6009
STA $0225

LDA $600A
STA $0229

LDA $600B
STA $022D

LDA $600C
STA $0231

LDA $600D
STA $0235

LDA $600E
STA $0239

LDA $600F
STA $023D

;row 3

LDA $6010
STA $0241

LDA $6011
STA $0245

LDA $6012
STA $0249

LDA $6013
STA $024D

LDA $6014
STA $0251

LDA $6015
STA $0255

LDA $6016
STA $0259

LDA $6017
STA $025D

;row 4
LDA $6018
STA $0261

LDA $6019
STA $0265

LDA $601A
STA $0269

LDA $601B
STA $026D

LDA $601C
STA $0271

LDA $601D
STA $0275

LDA $601E
STA $0279

LDA $601F
STA $027D

;row 5
LDA $6020
STA $0281

LDA $6021
STA $0285

LDA $6022
STA $0289

LDA $6023
STA $028D

LDA $6024
STA $0291

LDA $6025
STA $0295

LDA $6026
STA $0299

LDA $6027
STA $029D

;row 6
LDA $6028
STA $02A1

LDA $6029
STA $02A5

LDA $602A
STA $02A9

LDA $602B
STA $02AD

LDA $602C
STA $02B1

LDA $602D
STA $02B5

LDA $602E
STA $02B9

LDA $602F
STA $02BD

;row 7
LDA $6030
STA $02C1

LDA $6031
STA $02C5

LDA $6032
STA $02C9

LDA $6033
STA $02CD

LDA $6034
STA $02D1

LDA $6035
STA $02D5

LDA $6036
STA $02D9

LDA $6037
STA $02DD

;row 8
LDA $6038
STA $02E1

LDA $6039
STA $02E5

LDA $603A
STA $02E9

LDA $603B
STA $02ED

LDA $603C
STA $02F1

LDA $603D
STA $02F5

LDA $603E
STA $02F9

LDA $603F
STA $02FD


;set position of characters

;row 1 y pos
LDA #$34
STA $0200
STA $0204
STA $0208
STA $020C
STA $0210
STA $0214
STA $0218
STA $021C

;row 2 ;y pos
LDA #$3D
STA $0220
STA $0224
STA $0228
STA $022C
STA $0230
STA $0234
STA $0238
STA $023C

;row 3 ;y pos
LDA #$46
STA $0240
STA $0244
STA $0248
STA $024C
STA $0250
STA $0254
STA $0258
STA $025C

;row 4 ;y pos
LDA #$4F
STA $0260
STA $0264
STA $0268
STA $026C
STA $0270
STA $0274
STA $0278
STA $027C

;row 5 ;y pos
LDA #$58
STA $0280
STA $0284
STA $0288
STA $028C
STA $0290
STA $0294
STA $0298
STA $029C

;row 6 ;y pos
LDA #$61
STA $02A0
STA $02A4
STA $02A8
STA $02AC
STA $02B0
STA $02B4
STA $02B8
STA $02BC

;row 7 ;y pos
LDA #$6A
STA $02C0
STA $02C4
STA $02C8
STA $02CC
STA $02D0
STA $02D4
STA $02D8
STA $02DC

;row 8 ;y pos
LDA #$73
STA $02E0
STA $02E4
STA $02E8
STA $02EC
STA $02F0
STA $02F4
STA $02F8
STA $02FC


; x pos row 1
LDA #$60
STA $0203
LDA #$68
STA $0207
LDA #$70
STA $020B
LDA #$78
STA $020F
LDA #$80
STA $0213
LDA #$88
STA $0217
LDA #$90
STA $021B
LDA #$98
STA $021F

; 2 x pos row 1
LDA #$60
STA $0223
LDA #$68
STA $0227
LDA #$70
STA $022B
LDA #$78
STA $022F
LDA #$80
STA $0233
LDA #$88
STA $0237
LDA #$90
STA $023B
LDA #$98
STA $023F


;row 7 xpos last sprite
 LDA #$98
 STA $02DF


;last sptite x pos
LDA #$98
STA $02FF






LatchControllerDocs:
  LDA #$01
  STA $4016
  LDA #$00
  STA $4016       ; tell both the controllers to latch buttons



ReadADocs: 
  LDA $4016       ; player 1 - A
  AND #%00000001  ; only look at bit 0
  BEQ ReadADoneDocs   ; branch to ReadADone if button is NOT pressed (0)
                  ; add instructions here to do something when button IS pressed (1)




ReadADoneDocs:        ; handling this button is done


ReadBDocs: 
  LDA $4016       ; player 1 - A
  AND #%00000001  ; only look at bit 0
  BEQ ReadBDoneDocs   ; branch to ReadADone if button is NOT pressed (0)
                  ; add instructions here to do something when button IS pressed (1)

ReadBDoneDocs:        ; handling this button is done


ReadSLDocs: 
  LDA $4016       ; player 1 - A
  AND #%00000001  ; only look at bit 0
  BEQ ReadSLDoneDocs   ; branch to ReadADone if button is NOT pressed (0)
                  ; add instructions here to do something when button IS pressed (1)

  LDA #$A0
  STA $0200
  LDA #$18
  STA $0203
  

  JSR changeBG
  LDA #$01
  STA GameState


ReadSLDoneDocs:        ; handling this button is done

RTI


SaveDoc:

;row 1
LDA $0201
STA $6000

LDA $0205
STA $6001

LDA $0209
STA $6002

LDA $020D
STA $6003

LDA $0211
STA $6004

LDA $0215
STA $6005

LDA $0219
STA $6006

LDA $021D
STA $6007

;row 2
LDA $0221
STA $6008

LDA $0225
STA $6009

LDA $0229
STA $600A

LDA $022D
STA $600B

LDA $0231
STA $600C

LDA $0235
STA $600D

LDA $0239
STA $600E

LDA $023D
STA $600F

;row 3
LDA $0241
STA $6010

LDA $0245
STA $6011

LDA $0249
STA $6012

LDA $024D
STA $6013

LDA $0251
STA $6014

LDA $0255
STA $6015

LDA $0259
STA $6016

LDA $025D
STA $6017

;row 4
LDA $0261
STA $6018

LDA $0265
STA $6019

LDA $0269
STA $601A

LDA $026D
STA $601B

LDA $0271
STA $601C

LDA $0275
STA $601D

LDA $0279
STA $601E

LDA $027D
STA $601F

;row 5 

LDA $0281
STA $6020

LDA $0285
STA $6021

LDA $0289
STA $6022

LDA $028D
STA $6023

LDA $0291
STA $6024

LDA $0295
STA $6025

LDA $0299
STA $6026

LDA $029D
STA $6027

;row 6
LDA $02A1
STA $6028

LDA $02A5
STA $6029

LDA $02A9
STA $602A

LDA $02AD
STA $602B

LDA $02B1
STA $602C

LDA $02B5
STA $602D

LDA $02B9
STA $602E

LDA $02BD
STA $602F

;row 7
LDA $02C1
STA $6030

LDA $02C5
STA $6031

LDA $02C9
STA $6032

LDA $02CD
STA $6033

LDA $02D1
STA $6034

LDA $02D5
STA $6035

LDA $02D9
STA $6036

LDA $02DD
STA $6037

;row 8
LDA $02E1
STA $6038

LDA $02E5
STA $6039

LDA $02E9
STA $603A

LDA $02ED
STA $603B

LDA $02F1
STA $603C

LDA $02F5
STA $603D

LDA $02F9
STA $603E

LDA $02FD
STA $603F

RTS


MakeCharsDark:

LDA #$02
STA $0202
STA $0206
STA $020A
STA $020E
STA $0212
STA $0216
STA $021A
STA $021E
STA $0222
STA $0226
STA $022A
STA $022E
STA $0232
STA $0236
STA $023A
STA $023E
STA $0242
STA $0246
STA $024A
STA $024E
STA $0252
STA $0256
STA $025A
STA $025E
STA $0262
STA $0266
STA $026A
STA $026E
STA $0272
STA $0276
STA $027A
STA $027E
STA $0282
STA $0286
STA $028A
STA $028E
STA $0292
STA $0296
STA $029A
STA $029E
STA $02A2
STA $02A6
STA $02AA
STA $02AE
STA $02B2
STA $02B6
STA $02BA
STA $02BE
STA $02C2
STA $02C6
STA $02CA
STA $02CE
STA $02D2
STA $02D6
STA $02DA
STA $02DE
STA $02E2
STA $02E6
STA $02EA
STA $02EE
STA $02F2
STA $02F6
STA $02FA
STA $02FE

RTS

MakeCharsLight:

LDA #$00
STA $0202
STA $0206
STA $020A
STA $020E
STA $0212
STA $0216
STA $021A
STA $021E
STA $0222
STA $0226
STA $022A
STA $022E
STA $0232
STA $0236
STA $023A
STA $023E
STA $0242
STA $0246
STA $024A
STA $024E
STA $0252
STA $0256
STA $025A
STA $025E
STA $0262
STA $0266
STA $026A
STA $026E
STA $0272
STA $0276
STA $027A
STA $027E
STA $0282
STA $0286
STA $028A
STA $028E
STA $0292
STA $0296
STA $029A
STA $029E
STA $02A2
STA $02A6
STA $02AA
STA $02AE
STA $02B2
STA $02B6
STA $02BA
STA $02BE
STA $02C2
STA $02C6
STA $02CA
STA $02CE
STA $02D2
STA $02D6
STA $02DA
STA $02DE
STA $02E2
STA $02E6
STA $02EA
STA $02EE
STA $02F2
STA $02F6
STA $02FA
STA $02FE

RTS

background:
  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  ;not visible on NTSC
  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  ;not visible on NTSC

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$27,$55,$24,$24,$27,$24,$27,$27,$27,$24,$54,$27,$27,$55,$24,$24,$54,$27,$27,$55,$24,$54,$27,$27,$55,$24,$24,$24 

  .byte $24,$24,$24,$24,$27,$56,$55,$24,$27,$24,$27,$24,$24,$24,$27,$24,$24,$24,$24,$24,$27,$24,$24,$27,$24,$27,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$27,$24,$56,$55,$27,$24,$27,$27,$27,$24,$56,$27,$27,$55,$24,$24,$27,$24,$24,$27,$24,$56,$27,$27,$55,$24,$24,$24 

  .byte $24,$24,$24,$24,$27,$24,$24,$56,$27,$24,$27,$24,$24,$24,$24,$24,$24,$27,$24,$24,$27,$24,$24,$27,$24,$24,$24,$24,$27,$24,$24,$24     

  .byte $24,$24,$24,$24,$27,$24,$24,$24,$27,$24,$27,$27,$27,$24,$56,$27,$27,$57,$24,$24,$56,$27,$27,$57,$24,$56,$27,$27,$57,$24,$24,$24 

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24 

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24   

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24 

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    






attributes:  ;8 x 8 = 64 bytes
  .byte %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000
  .byte %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000
  .byte %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000
  .byte %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000
  .byte %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000
  .byte %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000
  .byte %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000
  .byte %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000


  .byte $24,$24,$24,$24, $47,$47,$24,$24 
  .byte $47,$47,$47,$47, $47,$47,$24,$24 
  .byte $24,$24,$24,$24 ,$24,$24,$24,$24
  .byte $24,$24,$24,$24, $55,$56,$24,$24  ;;brick bottoms
  .byte $47,$47,$47,$47, $47,$47,$24,$24 
  .byte $24,$24,$24,$24 ,$24,$24,$24,$24
  .byte $24,$24,$24,$24, $55,$56,$24,$24 



palette:
.byte $1D,$17,$1C,$30,  $1D,$1C,$1B,$30,  $1D,$07,$27,$30,  $1D,$0C,$1C,$30
.byte $1D,$03,$17,$36,  $1D,$07,$38,$28,  $1D,$0C,$00,$1C,  $1D,$16,$22,$3C






background2: ;desktop
  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  ;not visible on NTSC
  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  ;not visible on NTSC

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$30,$31,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$40,$41,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$12,$17,$0F,$18,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24 

  .byte $24,$24,$32,$33,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$42,$43,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24 

  .byte $24,$20,$18,$1B,$0D,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24     

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24 

  .byte $24,$24,$34,$35,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24 

  .byte $24,$24,$44,$45,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$1D,$12,$16,$0E,$1B,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$36,$37,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$46,$47,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24 

  .byte $24,$10,$0A,$16,$0E,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$3C,$3D,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$4C,$4D,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$0D,$18,$0C,$1C,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  



attributes2:  ;8 x 8 = 64 bytes
  .byte %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000
  .byte %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000
  .byte %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000
  .byte %01010101, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %10101010
  .byte %10101010, %10101010, %10101010, %10101010, %10101010, %10101010, %10101010, %10101010
  .byte %10101010, %10101010, %10101010, %10101010, %10101010, %10101010, %10101010, %10101010
  .byte %10101010, %11111111, %11111111, %11111111, %11111111, %11111111, %11111111, %11111111
  .byte %01010101, %01010101, %01010101, %01010101, %01010101, %01010101, %01010101, %01010101


  .byte $24,$24,$24,$24, $47,$47,$24,$24 
  .byte $47,$47,$47,$47, $47,$47,$24,$24 
  .byte $24,$24,$24,$24 ,$24,$24,$24,$24
  .byte $24,$24,$24,$24, $55,$56,$24,$24  ;;brick bottoms
  .byte $47,$47,$47,$47, $47,$47,$24,$24 
  .byte $24,$24,$24,$24 ,$24,$24,$24,$24
  .byte $24,$24,$24,$24, $55,$56,$24,$24 



palette2:
.byte $21,$1A,$30,$17,  $21,$2A,$1B,$17,  $21,$1A,$11,$17,  $21,$1A,$30,$17
.byte $21,$3E,$35,$17,  $31,$15,$38,$1A,  $0F,$28,$24,$02,  $31,$16,$22,$3C





background3: ;info
  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  ;not visible on NTSC
  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  ;not visible on NTSC

  .byte $24,$1C,$22,$1C,$1D,$0E,$16,$24,$1C,$19,$0E,$0C,$12,$0F,$12,$0C,$0A,$1D,$12,$18,$17,$1C,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$0C,$19,$1E,$2C,$24,$24,$24,$24,$24,$24,$24,$24,$24,$16,$18,$1C,$24,$06,$05,$00,$02,$2E,$01,$2D,$07,$09,$24,$16,$11,$23,$24    ;mos

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24 

  .byte $24,$16,$0E,$16,$18,$1B,$22,$2C,$24,$24,$24,$24,$24,$24,$02,$24,$14,$0B,$24,$1B,$0A,$16,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24     ;memory

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24 

  .byte $24,$19,$19,$1E,$2C,$24,$24,$24,$24,$24,$24,$24,$24,$24,$02,$24,$14,$0B,$24,$1B,$0A,$16,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24     ;ppu

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24 

  .byte $24,$0A,$19,$1E,$2C,$24,$24,$24,$24,$24,$24,$24,$24,$24,$05,$24,$0C,$11,$0A,$17,$17,$0E,$15,$1C,$24,$24,$24,$24,$24,$24,$24,$24     ;APU

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$1C,$22,$1C,$1D,$0E,$16,$24,$1C,$12,$23,$0E,$2C,$24,$04,$00,$24,$14,$0B,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24     ;system size

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$0D,$12,$1C,$19,$15,$0A,$22,$2C,$24,$24,$24,$24,$24,$02,$05,$06,$29,$02,$04,$00,$24,$19,$21,$24,$24,$24,$24,$24,$24,$24,$24   ;display

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$0F,$1B,$0A,$16,$0E,$24,$1B,$0A,$1D,$0E,$2C,$24,$24,$06,$00,$24,$0F,$19,$1C,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  ;fps

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$0B,$1E,$12,$15,$1D,$24,$18,$17,$2C,$24,$24,$24,$24,$02,$00,$02,$06,$28,$01,$00,$28,$03,$00,$24,$24,$24,$24,$24,$24,$24,$24  ;built on 

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24 






attributes3:  ;8 x 8 = 64 bytes
  .byte %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000
  .byte %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000
  .byte %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000
  .byte %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000
  .byte %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000
  .byte %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000
  .byte %01010101, %01010101, %01010101, %01010101, %01010101, %01010101, %01010101, %01010101
  .byte %01010101, %01010101, %01010101, %01010101, %01010101, %01010101, %01010101, %01010101


  .byte $24,$24,$24,$24, $47,$47,$24,$24 
  .byte $47,$47,$47,$47, $47,$47,$24,$24 
  .byte $24,$24,$24,$24 ,$24,$24,$24,$24
  .byte $24,$24,$24,$24, $55,$56,$24,$24  ;;brick bottoms
  .byte $47,$47,$47,$47, $47,$47,$24,$24 
  .byte $24,$24,$24,$24 ,$24,$24,$24,$24
  .byte $24,$24,$24,$24, $55,$56,$24,$24 



palette3:
.byte $21,$16,$30,$0C,  $21,$2A,$1B,$17,  $21,$1A,$11,$17,  $21,$1A,$30,$17
.byte $21,$1D,$0C,$35,  $21,$1D,$06,$37,  $21,$1D,$2D,$02,  $31,$16,$22,$3C



background4: ;timer/black BG
  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  ;not visible on NTSC
  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  ;not visible on NTSC

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24 

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24 

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24     

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24 

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24 

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$2C,$24,$24,$2C,$24,$24,$2C,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24 

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  




attributes4:  ;8 x 8 = 64 bytes
  .byte %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000
  .byte %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000
  .byte %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000
  .byte %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000
  .byte %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000
  .byte %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000
  .byte %01010101, %01010101, %01010101, %01010101, %01010101, %01010101, %01010101, %01010101
  .byte %01010101, %01010101, %01010101, %01010101, %01010101, %01010101, %01010101, %01010101


  .byte $24,$24,$24,$24, $47,$47,$24,$24 
  .byte $47,$47,$47,$47, $47,$47,$24,$24 
  .byte $24,$24,$24,$24 ,$24,$24,$24,$24
  .byte $24,$24,$24,$24, $55,$56,$24,$24  ;;brick bottoms
  .byte $47,$47,$47,$47, $47,$47,$24,$24 
  .byte $24,$24,$24,$24 ,$24,$24,$24,$24
  .byte $24,$24,$24,$24, $55,$56,$24,$24 



palette4:
.byte $21,$16,$30,$0C,  $21,$2A,$1B,$17,  $21,$1A,$11,$17,  $21,$1A,$30,$17
.byte $21,$1D,$0C,$35,  $21,$1D,$06,$37,  $21,$1D,$2D,$02,  $31,$16,$22,$3C

background5: ;completely black screen
  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  ;not visible on NTSC
  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  ;not visible on NTSC

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24 

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24 

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24     

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24 

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24 

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24   

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24 

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  




attributes5:  ;8 x 8 = 64 bytes
  .byte %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000
  .byte %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000
  .byte %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000
  .byte %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000
  .byte %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000
  .byte %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000
  .byte %01010101, %01010101, %01010101, %01010101, %01010101, %01010101, %01010101, %01010101
  .byte %01010101, %01010101, %01010101, %01010101, %01010101, %01010101, %01010101, %01010101


  .byte $24,$24,$24,$24, $47,$47,$24,$24 
  .byte $47,$47,$47,$47, $47,$47,$24,$24 
  .byte $24,$24,$24,$24 ,$24,$24,$24,$24
  .byte $24,$24,$24,$24, $55,$56,$24,$24  ;;brick bottoms
  .byte $47,$47,$47,$47, $47,$47,$24,$24 
  .byte $24,$24,$24,$24 ,$24,$24,$24,$24
  .byte $24,$24,$24,$24, $55,$56,$24,$24 



palette5:
.byte $21,$16,$30,$0C,  $21,$2A,$1B,$17,  $21,$1A,$11,$17,  $21,$1A,$30,$17
.byte $21,$1D,$0C,$35,  $21,$1D,$06,$37,  $21,$1D,$2D,$02,  $31,$16,$22,$3C


background6: ;saved! screen
  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  ;not visible on NTSC
  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  ;not visible on NTSC

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$30,$31,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$40,$41,$24,$24,$24,$24,$24,$24,$24,$2A,$2A,$2A,$2A,$2A,$2A,$2A,$2A,$2A,$2A,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$12,$17,$0F,$18,$24,$24,$24,$24,$24,$24,$27,$27,$27,$27,$27,$27,$27,$27,$27,$27,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$27,$27,$27,$27,$27,$27,$27,$27,$27,$27,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24   

  .byte $24,$24,$32,$33,$24,$24,$24,$24,$24,$24,$24,$27,$27,$27,$27,$27,$27,$27,$27,$27,$27,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24   

  .byte $24,$24,$42,$43,$24,$24,$24,$24,$24,$24,$24,$27,$27,$27,$27,$27,$27,$27,$27,$27,$27,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24   

  .byte $24,$20,$18,$1B,$0D,$24,$24,$24,$24,$24,$24,$27,$27,$27,$27,$27,$27,$27,$27,$27,$27,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24   

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$27,$27,$27,$27,$27,$27,$27,$27,$27,$27,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24   

  .byte $24,$24,$34,$35,$24,$24,$24,$24,$24,$24,$24,$27,$27,$27,$27,$27,$27,$27,$27,$27,$27,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24   

  .byte $24,$24,$44,$45,$24,$24,$24,$24,$24,$24,$24,$27,$27,$27,$27,$27,$27,$27,$27,$27,$27,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24   

  .byte $24,$1D,$12,$16,$0E,$1B,$24,$24,$24,$24,$24,$27,$27,$27,$27,$27,$27,$27,$27,$27,$27,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24   

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$27,$27,$27,$27,$27,$27,$27,$27,$27,$27,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24   

  .byte $24,$24,$36,$37,$24,$24,$24,$24,$24,$24,$24,$27,$27,$27,$27,$27,$27,$27,$27,$27,$27,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24       

  .byte $24,$24,$46,$47,$24,$24,$24,$24,$24,$24,$24,$27,$27,$27,$27,$27,$27,$27,$27,$27,$27,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24   

  .byte $24,$10,$0A,$16,$0E,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$3C,$3D,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$4C,$4D,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$0D,$18,$0C,$1C,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24   

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$1C,$0A,$1F,$0E,$0D,$2B,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  


attributes6:  ;8 x 8 = 64 bytes
  .byte %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000
  .byte %00000000, %11111111, %11111111, %11111111, %11111111, %11111111, %11111111, %11111111
  .byte %00000000, %11111111, %11111111, %11111111, %11111111, %11111111, %11111111, %11111111
  .byte %01010101, %00000000, %11111111, %11111111, %11111111, %11111111, %11111111, %11111111
  .byte %10101010, %10101010, %10101010, %10101010, %10101010, %10101010, %10101010, %10101010
  .byte %10101010, %10101010, %10101010, %10101010, %10101010, %10101010, %10101010, %10101010
  .byte %10101010, %11111111, %11111111, %11111111, %11111111, %11111111, %11111111, %11111111
  .byte %01010101, %01010101, %01010101, %01010101, %01010101, %01010101, %01010101, %01010101


  .byte $24,$24,$24,$24, $47,$47,$24,$24 
  .byte $47,$47,$47,$47, $47,$47,$24,$24 
  .byte $24,$24,$24,$24 ,$24,$24,$24,$24
  .byte $24,$24,$24,$24, $55,$56,$24,$24  ;;brick bottoms
  .byte $47,$47,$47,$47, $47,$47,$24,$24 
  .byte $24,$24,$24,$24 ,$24,$24,$24,$24
  .byte $24,$24,$24,$24, $55,$56,$24,$24 



palette6:
.byte $21,$16,$30,$0C,  $21,$2A,$1B,$17,  $21,$1A,$11,$17,  $21,$1A,$30,$17
.byte $21,$1D,$0C,$35,  $21,$1D,$06,$37,  $21,$1D,$2D,$02,  $31,$16,$22,$3C




background7: ;Docs screen
  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  ;not visible on NTSC
  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  ;not visible on NTSC

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$30,$31,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$40,$41,$24,$24,$24,$24,$24,$24,$24,$2A,$2A,$2A,$2A,$2A,$2A,$2A,$2A,$2A,$2A,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$12,$17,$0F,$18,$24,$24,$24,$24,$24,$24,$27,$27,$27,$27,$27,$27,$27,$27,$27,$27,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$27,$27,$27,$27,$27,$27,$27,$27,$27,$27,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24   

  .byte $24,$24,$32,$33,$24,$24,$24,$24,$24,$24,$24,$27,$27,$27,$27,$27,$27,$27,$27,$27,$27,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24   

  .byte $24,$24,$42,$43,$24,$24,$24,$24,$24,$24,$24,$27,$27,$27,$27,$27,$27,$27,$27,$27,$27,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24   

  .byte $24,$20,$18,$1B,$0D,$24,$24,$24,$24,$24,$24,$27,$27,$27,$27,$27,$27,$27,$27,$27,$27,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24   

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$27,$27,$27,$27,$27,$27,$27,$27,$27,$27,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24   

  .byte $24,$24,$34,$35,$24,$24,$24,$24,$24,$24,$24,$27,$27,$27,$27,$27,$27,$27,$27,$27,$27,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24   

  .byte $24,$24,$44,$45,$24,$24,$24,$24,$24,$24,$24,$27,$27,$27,$27,$27,$27,$27,$27,$27,$27,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24   

  .byte $24,$1D,$12,$16,$0E,$1B,$24,$24,$24,$24,$24,$27,$27,$27,$27,$27,$27,$27,$27,$27,$27,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24   

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$27,$27,$27,$27,$27,$27,$27,$27,$27,$27,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24   

  .byte $24,$24,$36,$37,$24,$24,$24,$24,$24,$24,$24,$27,$27,$27,$27,$27,$27,$27,$27,$27,$27,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24       

  .byte $24,$24,$46,$47,$24,$24,$24,$24,$24,$24,$24,$27,$27,$27,$27,$27,$27,$27,$27,$27,$27,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24   

  .byte $24,$10,$0A,$16,$0E,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$3C,$3D,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$4C,$4D,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$0D,$18,$0C,$1C,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24    

  .byte $24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24,$24  
 


attributes7:  ;8 x 8 = 64 bytes
  .byte %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000
  .byte %00000000, %11111111, %11111111, %11111111, %11111111, %11111111, %11111111, %11111111
  .byte %00000000, %11111111, %11111111, %11111111, %11111111, %11111111, %11111111, %11111111
  .byte %01010101, %00000000, %11111111, %11111111, %11111111, %11111111, %11111111, %11111111
  .byte %10101010, %10101010, %10101010, %10101010, %10101010, %10101010, %10101010, %10101010
  .byte %10101010, %10101010, %10101010, %10101010, %10101010, %10101010, %10101010, %10101010
  .byte %10101010, %11111111, %11111111, %11111111, %11111111, %11111111, %11111111, %11111111
  .byte %01010101, %01010101, %01010101, %01010101, %01010101, %01010101, %01010101, %01010101


  .byte $24,$24,$24,$24, $47,$47,$24,$24 
  .byte $47,$47,$47,$47, $47,$47,$24,$24 
  .byte $24,$24,$24,$24 ,$24,$24,$24,$24
  .byte $24,$24,$24,$24, $55,$56,$24,$24  ;;brick bottoms
  .byte $47,$47,$47,$47, $47,$47,$24,$24 
  .byte $24,$24,$24,$24 ,$24,$24,$24,$24
  .byte $24,$24,$24,$24, $55,$56,$24,$24 



palette7:
.byte $21,$1A,$30,$17,  $21,$2A,$1B,$17,  $21,$1A,$11,$17,  $21,$1A,$30,$17
.byte $21,$3E,$35,$17,  $31,$15,$38,$1A,  $0F,$28,$24,$02,  $31,$16,$22,$3C




sprites:
;vert tile attr horiz
;row 1
.byte $80, $95, $00, $80 ;cursor
.byte $20, $47, $00, $16 ;info sprite 
.byte $40, $47, $00, $16 ;word sprite 
.byte $60, $47, $00, $16 ;timer
.byte $80, $FF, $00, $16 ;game sprite
.byte $A0, $FF, $00, $16  ;docs sprite
.byte $10, $FF, $00, $90
.byte $10, $FF, $00, $98

;row 2
.byte $3D, $FF, $00, $60  
.byte $3D, $FF, $00, $68 
.byte $3D, $FF, $00, $70 
.byte $3D, $FF, $00, $78 
.byte $3D, $FF, $00, $80
.byte $3D, $FF, $00, $88
.byte $3D, $FF, $00, $90
.byte $3D, $FF, $00, $98

;row 3
.byte $46, $FF, $00, $60  
.byte $46, $FF, $00, $68 
.byte $46, $FF, $00, $70 
.byte $46, $FF, $00, $78 
.byte $46, $FF, $00, $80
.byte $46, $FF, $00, $88
.byte $46, $FF, $00, $90
.byte $46, $FF, $00, $98

;row 4
.byte $4F, $FF, $00, $60  
.byte $4F, $FF, $00, $68 
.byte $4F, $FF, $00, $70 
.byte $4F, $FF, $00, $78 
.byte $4F, $FF, $00, $80
.byte $4F, $FF, $00, $88
.byte $4F, $FF, $00, $90
.byte $4F, $FF, $00, $98

;row 5
.byte $58, $FF, $00, $60  
.byte $58, $FF, $00, $68 
.byte $58, $FF, $00, $70 
.byte $58, $FF, $00, $78 
.byte $58, $FF, $00, $80
.byte $58, $FF, $00, $88
.byte $58, $FF, $00, $90
.byte $58, $FF, $00, $98

;row 6
.byte $61, $FF, $00, $60  
.byte $61, $FF, $00, $68 
.byte $61, $FF, $00, $70 
.byte $61, $FF, $00, $78 
.byte $61, $FF, $00, $80
.byte $61, $FF, $00, $88
.byte $61, $FF, $00, $90
.byte $61, $FF, $00, $98

;row 7
.byte $6A, $FF, $00, $60  
.byte $6A, $FF, $00, $68 
.byte $6A, $FF, $00, $70 
.byte $6A, $FF, $00, $78 
.byte $6A, $FF, $00, $80
.byte $6A, $FF, $00, $88
.byte $6A, $FF, $00, $90
.byte $6A, $FF, $00, $98

;row 8
.byte $73, $FF, $00, $60  
.byte $73, $FF, $00, $68 
.byte $73, $FF, $00, $70 
.byte $73, $FF, $00, $78 
.byte $73, $FF, $00, $80
.byte $73, $FF, $00, $88
.byte $73, $FF, $00, $90
.byte $73, $FF, $00, $98




 .segment "CHARS"
    .incbin "Typeface.chr"        ; Includes the 8 KB CHR-ROM graphics file
  

