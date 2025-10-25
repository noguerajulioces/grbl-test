(Test de maquina laminadora/cortadora - GRBL 1.1)
(Área útil esperada: X250 Y300 Z23)
(Nota: Ejecutar homing $H ANTES de correr este archivo si es posible)

G21           ; milimetros
G90           ; coordenadas absolutas

; --- Posición de carga ---
G0 Z23        ; subir herramienta a altura segura
G0 X0 Y300    ; llevar al fondo (Y max) y X=0
M0 Coloque la masa y presione INICIAR

; --- (Opcional) Encender laminador si está mapeado a Coolant ---
;M8            ; ON laminador
;M9            ; OFF laminador

; --- Corte de prueba: rectángulo 180x100 desde (X20,Y20) ---
F800          ; velocidad de avance mm/min
G0 X20 Y20    ; mover al punto inicial
; Si Z es stepper que baja 23mm, usar Z0 para tocar superficie (ajustar offset si corresponde)
; Si usa servo para subir/bajar, reemplace estas líneas por M3/M5 o su comando de servo.
G1 Z0         ; bajar herramienta a plano de corte
G1 X200 Y20   ; borde inferior (180 mm)
G1 X200 Y120  ; lateral derecho (100 mm)
G1 X20  Y120  ; borde superior
G1 X20  Y20   ; lateral izquierdo y cerrar
G1 Z23        ; subir herramienta

; --- Fin y regreso a posición segura ---
G0 X0 Y300    ; ir al fondo nuevamente
M30           ; fin del programa
