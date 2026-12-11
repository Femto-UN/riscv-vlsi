#!/usr/bin/env bash
# Revisa las herramientas del entorno de riscv-vlsi y corre dos simulaciones
# de prueba (Hello World con Icarus y la suite de cocotb del procesador).
#
#   bash docs/guide/verificar_entorno.sh          revisión completa
#   bash docs/guide/verificar_entorno.sh --rapido solo herramientas, sin simular

REPO="$(cd "$(dirname "$0")/../.." && pwd)"
TT="$REPO/design/vlsi/tinytapeout"
VENV="${COCOTB_VENV:-$HOME/venvs/cocotb}"
OK=0; FALTA=0; ERROR=0

verde()  { printf '\033[32m%s\033[0m' "$1"; }
rojo()   { printf '\033[31m%s\033[0m' "$1"; }
amar()   { printf '\033[33m%s\033[0m' "$1"; }

# revisar <nombre> <obligatoria|opcional> <programa> [comando que imprime la versión]
revisar() {
    local nombre=$1 tipo=$2 prog=$3; shift 3
    local salida
    if ! command -v "$prog" >/dev/null 2>&1; then
        if [ "$tipo" = obligatoria ]; then
            printf '  %-22s %s\n' "$nombre" "$(rojo FALTA)"; FALTA=$((FALTA+1))
        else
            printf '  %-22s %s\n' "$nombre" "$(amar 'FALTA (opcional)')"
        fi
        return
    fi
    [ $# -eq 0 ] && set -- echo "$(command -v "$prog")"
    if salida=$("$@" 2>&1 | grep -v -e '^\s*$' -e 'WARNING' | head -n 1) && [ -n "$salida" ]; then
        printf '  %-22s %s  %s\n' "$nombre" "$(verde OK)" "$salida"; OK=$((OK+1))
    else
        printf '  %-22s %s  %s\n' "$nombre" "$(rojo ERROR)" "$salida"; ERROR=$((ERROR+1))
    fi
}

echo "== Herramientas =="
revisar "Icarus Verilog"   obligatoria iverilog       iverilog -V
revisar "vvp"              obligatoria vvp            vvp -V
revisar "GTKWave"          obligatoria gtkwave        gtkwave --version
revisar "Yosys"            obligatoria yosys          yosys -V
revisar "nextpnr (Gowin)"   opcional    nextpnr-himbaechel nextpnr-himbaechel --version
revisar "gowin_pack"       opcional    gowin_pack
revisar "openFPGALoader"   opcional    openFPGALoader openFPGALoader -V
revisar "Verilator"        opcional    verilator      verilator --version
revisar "make"             obligatoria make           make --version
revisar "git"              obligatoria git            git --version
revisar "Python 3"         obligatoria python3        python3 --version
revisar "RISC-V GCC"       opcional    riscv-none-elf-gcc riscv-none-elf-gcc --version
revisar "Gowin (gw_sh)"    opcional    gw_sh
revisar "Docker"           opcional    docker         docker --version
revisar "netlistsvg"       opcional    netlistsvg

# Python >= 3.11 (lo pide el flujo de Tiny Tapeout)
if command -v python3 >/dev/null && ! python3 -c 'import sys; sys.exit(sys.version_info < (3, 11))'; then
    printf '  %-22s %s\n' "" "$(amar 'aviso: Tiny Tapeout pide Python 3.11 o superior')"
fi

# Icarus del OSS CAD Suite primero en el PATH
case "$(command -v iverilog)" in
    *oss-cad-suite*) ;;
    "") ;;
    *) printf '  %-22s %s\n' "" "$(amar "aviso: iverilog no es el del OSS CAD Suite ($(command -v iverilog))")" ;;
esac

echo
echo "== cocotb =="
# cocotb: el del OSS CAD Suite; si Icarus no viene del OSS CAD, un venv en $VENV
OSS_ENV="$(dirname "$(dirname "$(command -v iverilog 2>/dev/null || echo /x/x)")")/environment"
if [ -f "$OSS_ENV" ] && [ -x "$(dirname "$OSS_ENV")/bin/cocotb-config" ]; then
    # shellcheck disable=SC1090
    source "$OSS_ENV" >/dev/null 2>&1
    revisar "cocotb (OSS CAD)" obligatoria cocotb-config cocotb-config --version
elif [ -f "$VENV/bin/activate" ]; then
    # shellcheck disable=SC1091
    source "$VENV/bin/activate"
    revisar "cocotb (venv)" obligatoria cocotb-config cocotb-config --version
elif command -v cocotb-config >/dev/null; then
    revisar "cocotb" obligatoria cocotb-config cocotb-config --version
else
    printf '  %-22s %s  (ni en el OSS CAD Suite ni en %s)\n' "cocotb" "$(rojo FALTA)" "$VENV"; FALTA=$((FALTA+1))
fi

if [ "$1" != "--rapido" ] && command -v iverilog >/dev/null; then
    echo
    echo "== Simulaciones de prueba (design/vlsi/tinytapeout) =="
    SAL=$(mktemp -d)

    if make -s -C "$TT" sim OUT="$SAL/sim" >"$SAL/sim.log" 2>&1 </dev/null && grep -aq '\] OK' "$SAL/sim.log"; then
        printf '  %-22s %s  %s\n' "make sim" "$(verde OK)" "$(grep -a '\] OK' "$SAL/sim.log" | sed 's/.*OK: //')"; OK=$((OK+1))
    else
        printf '  %-22s %s  (ver %s)\n' "make sim" "$(rojo ERROR)" "$SAL/sim.log"; ERROR=$((ERROR+1))
    fi

    if command -v cocotb-config >/dev/null; then
        if make -s -C "$TT" cocotb OUT="$SAL/cocotb" >"$SAL/cocotb.log" 2>&1 </dev/null && grep -aq 'FAIL=0' "$SAL/cocotb.log"; then
            printf '  %-22s %s  %s\n' "make cocotb" "$(verde OK)" "$(grep -ao 'TESTS=[0-9]* PASS=[0-9]* FAIL=[0-9]*' "$SAL/cocotb.log" | tail -n 1)"; OK=$((OK+1))
        else
            printf '  %-22s %s  (ver %s)\n' "make cocotb" "$(rojo ERROR)" "$SAL/cocotb.log"; ERROR=$((ERROR+1))
        fi
    fi
fi

echo
echo "Resumen: $(verde "$OK OK"), $(rojo "$FALTA FALTA"), $(rojo "$ERROR ERROR")"
[ $((FALTA+ERROR)) -eq 0 ]
