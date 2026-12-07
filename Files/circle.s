
                THUMB
                AREA    MyCode, CODE, READONLY
                EXPORT  AsmMain
                IMPORT  printFloat

AsmMain         PROC
                PUSH    {R4, LR}

                ; Head
                LDR     R0, =115
                LDR     R1, =320
                LDR     R2, =170
                BL      DrawCircle

                ; Body
                LDR     R0, =80
                LDR     R1, =320
                LDR     R2, =200
                BL      DrawCircle

                ; Left eye
                LDR     R0, =20
                LDR     R1, =290
                LDR     R2, =130
                BL      DrawCircle

                ; Right eye
                LDR     R0, =20
                LDR     R1, =350
                LDR     R2, =130
                BL      DrawCircle

                ; Nose
                LDR     R0, =14
                LDR     R1, =320
                LDR     R2, =155
                BL      DrawCircle

                POP     {R4, LR}

Stop
                BKPT    #0
                B       Stop
                ENDP


DrawCircle      PROC
                PUSH    {R4-R11, LR}
                SUB     SP, SP, #4

                ; Store circle parameters
                MOV     R9, R0
                MOV     R10, R1
                MOV     R11, R2

                MOVS    R6, #0

Circle_Loop		; the loop
                MOVS    R7, #0
                MOVS    R8, #0

                ; Find the quadrant
                CMP     R6, #90
                BLE     First_Quadrant
                CMP     R6, #180
                BLE     Second_Quadrant
                LDR     R0, =270
                CMP     R6, R0
                BLE     Third_Quadrant
                ; Fourth quadrant
                LDR     R0, =360
                SUB     R1, R0, R6
                MOVS    R7, #1
                B       Angle_Ready

First_Quadrant
                MOV     R1, R6
                B       Angle_Ready

Second_Quadrant
                MOVS    R0, #180
                SUB     R1, R0, R6
                MOVS    R8, #1
                B       Angle_Ready

Third_Quadrant
                SUB     R1, R6, #180
                MOVS    R7, #1
                MOVS    R8, #1

Angle_Ready
                ; get sin value
                VMOV    S0, R1
                VCVT.F32.S32 S0, S0
                BL      Sine
				; confirm if the obtained sin value has the same sign as that of the quadrant
                CMP     R7, #0
                BEQ     Sine_Ready
                VNEG.F32 S0, S0		; else flip the sign

Sine_Ready
                VMOV.F32 S10, S0

                ; Calculate cos
                VMOV    S0, R1
                VCVT.F32.S32 S0, S0
                BL      Cosine
				; check if the obtained cos value has the same sign as that of the quadrant
                CMP     R8, #0
                BEQ     Cosine_Ready
                VNEG.F32 S0, S0		; else flip the sign

Cosine_Ready
                VMOV.F32 S11, S0

                ; Convert them float
                VMOV    S1, R9
                VCVT.F32.S32 S1, S1
                VMOV    S2, R10
                VCVT.F32.S32 S2, S2
                VMOV    S3, R11
                VCVT.F32.S32 S3, S3

                ; calculate x and y according to the formula
                VMUL.F32 S8, S1, S11
                VADD.F32 S8, S8, S2

                VMUL.F32 S9, S1, S10
                VSUB.F32 S9, S3, S9

                ; Convert them to pixel so intergers
                VCVT.S32.F32 S8, S8
                VMOV    R4, S8
                VCVT.S32.F32 S9, S9
                VMOV    R5, S9

                ; check if the coordinates are inside the page else skip them
                CMP     R4, #0
                BLT     Next_Angle

                LDR     R0, =639
                CMP     R4, R0
                BGT     Next_Angle

                CMP     R5, #0
                BLT     Next_Angle

                LDR     R0, =479
                CMP     R5, R0
                BGT     Next_Angle

                ; Print them coordinates using sir function
                VMOV    S0, R4
                VCVT.F32.S32 S0, S0
                VMOV    R0, S0
                BL      printFloat

                VMOV    S0, R5
                VCVT.F32.S32 S0, S0
                VMOV    R0, S0
                BL      printFloat

Next_Angle		; proceed to the next angle
                ADDS    R6, R6, #1

                LDR     R0, =361
                CMP     R6, R0
                BLT     Circle_Loop

                ; Restore registers
                ADD     SP, SP, #4
                POP     {R4-R11, LR}
                BX      LR

                ENDP


; Sin using first 4 Taylor series terms
Sine            PROC		; convert them to rad
                VLDR.F32 S1, =0.01745329252
                VMUL.F32 S0, S0, S1
				; for x^2
                VMUL.F32 S2, S0, S0

                VMOV.F32 S3, S0
                VMOV.F32 S4, S0		; for running sum
                VNEG.F32 S5, S2		; -x^2

                ; 2nd term
                VLDR.F32 S6, =6.0
                VMUL.F32 S3, S3, S5
                VDIV.F32 S3, S3, S6
                VADD.F32 S4, S4, S3

                ; 3rd term
                VLDR.F32 S6, =20.0
                VMUL.F32 S3, S3, S5
                VDIV.F32 S3, S3, S6
                VADD.F32 S4, S4, S3

                ; 4th term
                VLDR.F32 S6, =42.0
                VMUL.F32 S3, S3, S5
                VDIV.F32 S3, S3, S6
                VADD.F32 S4, S4, S3

                VMOV.F32 S0, S4
                BX      LR
                ENDP


; Cos using the first 4 Taylor series terms
Cosine          PROC
                VLDR.F32 S1, =0.01745329252
                VMUL.F32 S0, S0, S1

                VMUL.F32 S2, S0, S0

                VLDR.F32 S4, =1.0
                VMOV.F32 S3, S4		; running sum it has
                VNEG.F32 S5, S2		; -x^2

                ; 2nd term
                VLDR.F32 S6, =2.0
                VMUL.F32 S3, S3, S5
                VDIV.F32 S3, S3, S6
                VADD.F32 S4, S4, S3

                ; 3rd term
                VLDR.F32 S6, =12.0
                VMUL.F32 S3, S3, S5
                VDIV.F32 S3, S3, S6
                VADD.F32 S4, S4, S3

                ; 4th term
                VLDR.F32 S6, =30.0
                VMUL.F32 S3, S3, S5
                VDIV.F32 S3, S3, S6
                VADD.F32 S4, S4, S3

                VMOV.F32 S0, S4
                BX      LR
                ENDP

                END
