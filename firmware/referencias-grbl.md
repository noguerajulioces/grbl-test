# Referencias GRBL
- Comandos de configuración: `$$`, `$H`, `$RST=$`, `$RST=#`
- Máscara de homing `$23`: X=1, Y=2, Z=4 (sumar los que van a **máximo**)
- Dirección de movimiento `$3`: misma máscara que `$23`
- Cálculo steps/mm (husillo paso 2 mm, 1/16): 200 * 16 / 2 = **1600**
