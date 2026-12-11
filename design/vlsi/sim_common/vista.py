#!/usr/bin/env python3
"""Copia una vista de GTKWave (.gtkw) con un intervalo y un marcador.

    python3 vista.py <entrada.gtkw> <salida.gtkw> <desde> <hasta> [marca]

Los tiempos llevan su unidad: 0, 93us, 104200ns, 1.5ms. Los usa "make ver DESDE=... HASTA=...".
Se escribe en el .gtkw (y no con un script Tcl) porque no todas las versiones de GTKWave
traen Tcl. El zoom se calcula para un área de ondas de unos ANCHO píxeles; en pantallas
más angostas o más anchas el intervalo visible es un poco menor o mayor.
"""
import math
import re
import sys

ANCHO = 1200                      # píxeles del área de ondas (aproximado)
UNIDADES = {"fs": 1e-3, "ps": 1, "ns": 1e3, "us": 1e6, "ms": 1e9, "s": 1e12}


def a_ps(texto):
    m = re.fullmatch(r"\s*([0-9.]+)\s*([a-z]*)\s*", texto)
    if not m:
        sys.exit(f"vista.py: tiempo no válido: {texto!r} (ejemplos: 0, 93us, 104200ns)")
    unidad = m.group(2) or "ps"
    if unidad not in UNIDADES:
        sys.exit(f"vista.py: unidad no válida en {texto!r} (fs, ps, ns, us, ms o s)")
    return int(float(m.group(1)) * UNIDADES[unidad])


def main():
    if len(sys.argv) < 5:
        sys.exit(__doc__)
    entrada, salida, desde, hasta = sys.argv[1:5]
    marca = sys.argv[5] if len(sys.argv) > 5 and sys.argv[5] else ""
    t0 = a_ps(desde) if desde else 0
    t1 = a_ps(hasta) if hasta else 0
    tm = a_ps(marca) if marca else -1
    if desde and t1 <= t0:
        sys.exit("vista.py: HASTA debe ser mayor que DESDE")

    lineas = [l for l in open(entrada, encoding="utf-8")
              if not l.startswith(("[timestart]", "*-", "*0", "*1", "*2", "*3", "*4", "*5",
                                   "*6", "*7", "*8", "*9"))]
    extra = []
    if desde:
        extra.append(f"[timestart] {t0}\n")
        # GTKWave muestra unos 2^(-zoom) / 206 ps por píxel (medido con GTKWave 3.3)
        zoom = -math.log2((t1 - t0) / ANCHO * 206)
        extra.append(f"*{zoom:.6f} {tm}" + " -1" * 26 + "\n")
    elif marca:   # solo marcador: unos 6 µs alrededor de él
        extra.append(f"[timestart] {max(0, tm - 3_000_000)}\n")
        extra.append("*-20.000000 " + str(tm) + " -1" * 26 + "\n")
    # las líneas de configuración van antes de la primera señal
    i = next((n for n, l in enumerate(lineas) if l.startswith(("@", "-", "tt_"))), len(lineas))
    with open(salida, "w", encoding="utf-8") as f:
        f.writelines(lineas[:i] + extra + lineas[i:])


if __name__ == "__main__":
    main()
