# Laminadora‑Cortadora 2‑en‑1 (GRBL) — Tutorial práctico

Este README documenta, paso a paso, cómo poner en marcha una máquina 2‑en‑1 que **lamina** masa con rodillos (espesor fijo) y **corta** figuras como un plotter con ejes X/Y y eje Z de 23 mm, controlada por **Arduino UNO + GRBL 1.1f**.

> **Resumen del caso real**
> - Área de corte útil: **X = 250 mm, Y = 300 mm, Z = 23 mm**
> - Laminador: **rodillos + motor DC 12 V**, **on/off** (espesor **no regulable**)
> - Corte: **plotter 4 movimientos**: X (derecha/izquierda), Y (adelante/atrás), Z (subir/bajar 23 mm), cuchilla (opcional tangencial con servo 360°)
> - Transmisión X/Y: **varilla roscada paso 2 mm** con **tuerca THSL anti‑backlash**; eje auxiliar con **correa sincrónica** (en Y)
> - Motores X/Y: **NEMA17**; Z: stepper **o** servo 180° (sube/baja). Cuchilla tangencial opcional con **servo 360°**
> - Control de laminar: asignado a **Coolant** (M8/M9) o Spindle (M3/M5) según preferencia

## 1) Lista de materiales (BOM)
**Mecánica**
- 2× Motores **NEMA 17** (X, Y)
- Varillas roscadas **paso 2 mm** + **tuercas THSL anti‑backlash** (X, Y)
- Correa sincrónica y poleas (eje auxiliar Y)
- Conjunto de **rodillos** para laminado (espesor fijo)

**Electrónica**
- **Arduino UNO**, **CNC Shield** + A4988/DRV8825 (X, Y y si aplica Z)
- **Fuente 12 V 30 A**
- **Módulo IBT‑2** (opcional, para PWM robusto de motor DC)
- **LM2596** (step‑down 5 V), **Relé/MOSFET** para motor DC
- **2 finales de carrera** (mínimo X‑min y Y‑max)
- **Módulo Micro SD** (si vas a operar desde SD)
- **Cooler 4010**, borneras, resistencias, fusibles, capacitores
- **Servo 180°** (Z up/down) o **stepper para Z** + husillo corto (23 mm)
- **Servo 360°** (solo si implementás cuchilla tangencial)

## 2) Arquitectura de control
- **GRBL 1.1f** en Arduino UNO (control X/Y/Z vía G‑code)
- Operación vía **sender** (UGS/Candle/bCNC) o **controlador autónomo** (micro + TFT + SD)
- **Laminador (motor DC)**: Coolant (`M8`/`M9`) con relé/MOSFET o Spindle PWM (`M3 S###`/`M5`) con **IBT‑2**
- **Z** stepper (ideal) o **servo 180°** (requiere fork grbl‑servo o micro traductor)
- **Cuchilla tangencial 360°**: requiere G‑code con ángulos (`M100 Sθ`) + micro que mueva el servo

## 3) Cableado mínimo
- X/Y en CNC Shield, NEMA17 conectados
- Finales de carrera: X‑min, Y‑max (y Z‑max si Z es stepper)
- Laminador: salida Coolant/Spindle → relé/MOSFET/IBT‑2 → motor DC 12 V
- Masa común de GND, Vref de drivers ajustada

## 4) Instalar GRBL 1.1f (Arduino UNO)
1. Arduino IDE → **Sketch → Incluir biblioteca → Añadir .ZIP…** → `grbl‑1.1f.zip`
2. **Archivo → Ejemplos → grbl → grblUpload** → **Subir**
3. Abrir UGS/Candle y verificar `Grbl 1.1f ['$' for help]`

## 5) Configuración inicial (`$`)
Supuestos: paso **2 mm**, **1/16** microstep → **1600 steps/mm**; área 250×300×23; home: **X a min (0), Y y Z a max (300, 23)**.

Pegar línea por línea en la consola del sender:
```
$22=1
$20=1
$21=0
$23=6
$27=2
$24=50
$25=500
$26=250
$1=255

$100=1600
$101=1600
$102=1600

$110=2000
$111=2000
$112=800

$120=100
$121=100
$122=50

$130=250
$131=300
$132=23

$3=0
$5=0
$32=0
```

**Ajustes rápidos**: `$H` homing; si home va mal, cambiar `$23` (máscara X=1,Y=2,Z=4). Si `+X/+Y` al revés, cambiar `$3`. Reset: `$RST=$` / `$RST=#`.

## 6) Flujo de uso
1. Encender y **$H** homing
2. Posición de carga:
```
G21
G90
G0 Z23
G0 X0 Y300
M0 Coloque la masa y presione INICIAR
```
3. Laminar (opcional): `M8` … `M9`
4. Cargar archivo `.nc` y ejecutar

## 7) Archivo de prueba `.nc`
Guarda como `gcode/tests/test_corte_rectangulo.nc`:
```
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
```

## 8) Estructura sugerida
```
laminadora-cortadora-grbl/
├─ README.md
├─ firmware/
│  └─ referencias-grbl.md
├─ hardware/
│  ├─ mecanica/
│  └─ electronica/
├─ gcode/
│  └─ tests/
│     └─ test_corte_rectangulo.nc
└─ docs/
   └─ fotos/
```

## 9) Licencia
Sugerida: MIT o CC‑BY.
