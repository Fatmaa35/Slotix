;  OTOPARK DOLULUK SAYACI  -  AT89C51
;
; Senaryo:
;   - Otoparkin kapasitesi 9 aractir.
;   - 7 segment ekranda bos yer sayisi gosterilir (9..0).
;   - Giris sensorune (INT0) basilinca, bos yer varsa bariyer
;     (step motor) 90 derece acilir, arac gecer, 3 sn sonra
;     bariyer kapanir ve bos yer sayisi 1 azalir.
;   - Otopark doluysa (bos yer = 0) kirmizi LED yanar ve
;     bariyer acilmaz.
;   - Cikis sensorune (INT1) basilinca bos yer sayisi 1 artar.
;   - Cikis kesmesi yuksek onceliklidir (IP): bir arac cikarken
;     sayim hicbir zaman gecikmez veya kaybolmaz.
;
; Baglantilar:
;   P0.0-P0.6  -> 7 segment a-g (ortak anot, 1k direnclerle)
;   P1.0-P1.3  -> L293D IN1-IN4 (bipolar step motor)
;   P3.2 INT0  <- Giris sensoru (buton, aktif dusuk)
;   P3.3 INT1  <- Cikis sensoru (buton, aktif dusuk)
;   P3.4       -> Yesil LED  (aktif dusuk: 0 = yanar)
;   P3.5       -> Kirmizi LED (aktif dusuk: 0 = yanar)


KAPASITE      EQU 9         
BARIYER_ADIM  EQU 12       
ADIM_SURE     EQU 50        

BOS           EQU 30H       
ADIM_NO       EQU 31H       
GIRIS_ISTEK   BIT 00H      

YESIL_LED     BIT P3.4
KIRMIZI_LED   BIT P3.5


        ORG 0000H
        LJMP BASLA              

        ORG 0003H
        LJMP GIRIS_ISR        
        ORG 0013H
        LJMP CIKIS_ISR         


        ORG 0030H
BASLA:
        MOV SP, #5FH            
        MOV BOS, #KAPASITE      
        MOV ADIM_NO, #0
        CLR GIRIS_ISTEK

        
        MOV P1, #05H
        MOV R4, #100
        ACALL BEKLE_MS
        MOV P1, #00H

        
        SETB IT0              
        SETB IT1               
        SETB PX1                
        SETB EX0                
        SETB EX1                
        SETB EA                

ANA_DONGU:
        ACALL EKRAN_GUNCELLE
        JB GIRIS_ISTEK, ARAC_GIRIYOR
        SJMP ANA_DONGU

ARAC_GIRIYOR:
        MOV A, BOS              
        JZ ISTEK_SIL
        DEC BOS                
ISTEK_SIL:
        CLR GIRIS_ISTEK         
        JZ ANA_DONGU           
        ACALL EKRAN_GUNCELLE
        ACALL BARIYER_AC
        ACALL BEKLE_3SN         
        ACALL BARIYER_KAPAT
        SJMP ANA_DONGU





GIRIS_ISR:
        PUSH ACC
        PUSH PSW
        MOV A, BOS
        JZ GIRIS_SON           
        SETB GIRIS_ISTEK
GIRIS_SON:
        POP PSW
        POP ACC
        RETI

CIKIS_ISR:
        PUSH ACC
        PUSH PSW
        MOV A, BOS
        CJNE A, #KAPASITE, CIKIS_SAY
        SJMP CIKIS_SON          
CIKIS_SAY:
        INC BOS
CIKIS_SON:
        POP PSW
        POP ACC
        RETI



EKRAN_GUNCELLE:
        MOV A, BOS
        MOV DPTR, #SEG_TABLO
        MOVC A, @A+DPTR         
        MOV P0, A
        MOV A, BOS
        JZ DOLU
        CLR YESIL_LED          
        SETB KIRMIZI_LED
        RET
DOLU:
        SETB YESIL_LED          
        CLR KIRMIZI_LED
        RET

BARIYER_AC:
        MOV R2, #BARIYER_ADIM
AC_DONGU:
        MOV A, ADIM_NO
        INC A
        ANL A, #03H             
        MOV ADIM_NO, A
        ACALL ADIM_VER
        DJNZ R2, AC_DONGU
        MOV P1, #00H            
        RET

BARIYER_KAPAT:
        MOV R2, #BARIYER_ADIM
KAPAT_DONGU:
        MOV A, ADIM_NO
        DEC A
        ANL A, #03H             
        MOV ADIM_NO, A
        ACALL ADIM_VER
        DJNZ R2, KAPAT_DONGU
        MOV P1, #00H
        RET


ADIM_VER:
        MOV A, ADIM_NO
        MOV DPTR, #ADIM_TABLO
        MOVC A, @A+DPTR
        MOV P1, A
        ACALL EKRAN_GUNCELLE  
        MOV R4, #ADIM_SURE
        ACALL BEKLE_MS
        RET


BEKLE_MS:
BMS_DIS:
        MOV R7, #250
BMS_IC:
        NOP
        NOP
        DJNZ R7, BMS_IC
        DJNZ R4, BMS_DIS
        RET

BEKLE_3SN:
        MOV R5, #12
B3_DONGU:
        ACALL EKRAN_GUNCELLE
        MOV R4, #250
        ACALL BEKLE_MS
        DJNZ R5, B3_DONGU
        RET



SEG_TABLO:
        DB 0C0H                 ; 0
        DB 0F9H                 ; 1
        DB 0A4H                 ; 2
        DB 0B0H                 ; 3
        DB 099H                 ; 4
        DB 092H                 ; 5
        DB 082H                 ; 6
        DB 0F8H                 ; 7
        DB 080H                 ; 8
        DB 090H                 ; 9
ADIM_TABLO:
        DB 05H                 
        DB 06H                 
        DB 0AH                 
        DB 09H                 

        END
