# Programar la Tang Primer 20K desde Windows (WSL)

Guía corta para compilar y cargar diseños en Verilog a la **Sipeed Tang Primer 20K Dock** desde Windows, usando WSL (Ubuntu) y el [OSS CAD Suite](https://github.com/YosysHQ/oss-cad-suite-build). Todo el flujo es de código abierto; no hace falta Gowin EDA.

```
Verilog ──► Yosys ──► nextpnr-himbaechel ──► gowin_pack ──► openFPGALoader ──► FPGA
  .v      (síntesis)   (place & route)       (bitstream .fs)    (carga por USB)
```

**Requisitos:** Windows 10/11 con WSL 2 y Ubuntu instalados (`wsl --install` en PowerShell, si aún no lo tienes).

> [!WARNING]
> **Antes de cargar, pon el switch 1 del DIP switch del Dock en ON (hacia abajo).** Si no, la carga falla (`FAIL` o se queda detenida en `Erase SRAM`).

## 1. Instalación (una sola vez)

**Windows — PowerShell como administrador.** Instala usbipd, que pasa el USB de Windows a WSL:

```powershell
winget install usbipd
```

Cierra PowerShell, ábrelo de nuevo como administrador, conecta la placa y compártela:

```powershell
usbipd bind --hardware-id 0403:6010
```

**Ubuntu (WSL).** Instala el OSS CAD Suite y da permisos al USB de la placa, en una sola línea:

```bash
sudo apt update && sudo apt install -y make curl && curl -L https://github.com/YosysHQ/oss-cad-suite-build/releases/download/2026-12-02/oss-cad-suite-linux-x64-20261202.tgz | tar -xz -C ~ && echo 'export PATH="$HOME/oss-cad-suite/bin:$PATH"' >> ~/.bashrc && echo 'ATTRS{idVendor}=="0403", ATTRS{idProduct}=="6010", MODE="0666"' | sudo tee /etc/udev/rules.d/99-tang.rules && sudo udevadm control --reload && sudo udevadm trigger && source ~/.bashrc
```

La descarga son unos 720 MB. Para comprobar que quedó instalado: `yosys -V`.

> La línea usa la versión **2026-12-02** de la suite, que es la probada con esta guía. Sale una versión nueva cada día; para usar otra, cambia la fecha en los dos lugares de la URL (ver [releases](https://github.com/YosysHQ/oss-cad-suite-build/releases)).

## 2. Conectar la placa (cada vez que la uses)

Con una ventana de **Ubuntu abierta**, en PowerShell (no necesita administrador):

```powershell
usbipd attach --wsl --hardware-id 0403:6010 --auto-attach
```

Deja esa ventana abierta: mientras esté abierta, la placa se pasa sola a WSL cada vez que la conectes.

## 3. Compilar y cargar

```bash
git clone https://github.com/Femto-UN/riscv-vlsi.git && cd riscv-vlsi/disenos/fpga_tang20k/led_blink_oss && make prog
```

Los 6 LEDs del Dock deben empezar a parpadear, cada uno a la mitad de la velocidad del anterior.

| Comando | Qué hace |
|---|---|
| `make` | Sintetiza, enruta y genera `build/blink.fs` |
| `make detect` | Verifica que la FPGA está conectada (debe mostrar `GW2A(R)-18(C)`) |
| `make prog` | Carga en SRAM (se borra al apagar la placa) |
| `make flash` | Graba en la flash de la placa (queda permanente) |
| `make clean` | Borra `build/` |

Para un diseño propio, copia la carpeta [`led_blink_oss/`](../disenos/fpga_tang20k/led_blink_oss/) y cambia `TOP`, `SRC` y `CST` en el `Makefile`.

## Problemas comunes

| Mensaje | Solución |
|---|---|
| `There is no WSL 2 distribution running` | Abre una ventana de Ubuntu antes del `usbipd attach`. |
| `unable to open ftdi device` | La placa no está en WSL: repite el `usbipd attach` y comprueba con `lsusb \| grep 0403`. |
| `Device is not shared` | Repite el `usbipd bind` (paso 1) en PowerShell como administrador. |
| `FAIL` o se queda en `Erase SRAM` | Revisa que el switch 1 del DIP switch esté en ON. |
| Avisos `Numpy/Msgspec/fastcrc is not available` | Son inofensivos; se pueden ignorar. |

Mientras la placa está conectada a WSL, Windows no la ve. Para devolvérsela: `usbipd detach --hardware-id 0403:6010`.
