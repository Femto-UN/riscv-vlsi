# Anexo: instalación en Fedora

El [capítulo 1](01_instalacion.md) está escrito para Windows (WSL), Ubuntu y Debian. En **Fedora Linux 44** los pasos son los mismos; este anexo indica solo lo que cambia: los paquetes se instalan con `dnf`, la placa se conecta directo por USB (sin `usbipd`) y Gowin EDA necesita un ajuste de bibliotecas.

## Resumen

| Sección del capítulo 1 | En Fedora |
|---|---|
| 1.2 Paquetes base | `dnf` en lugar de `apt` (abajo) |
| 1.3 Clonar el repositorio | Igual |
| 1.4 OSS CAD Suite | Igual. Trae Icarus Verilog, GTKWave, Yosys, nextpnr, gowin_pack y openFPGALoader: no hace falta compilar nada |
| 1.5 cocotb | Igual (el del OSS CAD Suite, con el alias `cocotb`) |
| 1.6 Compilador RISC-V | Igual (xPack `riscv-none-elf-gcc`); el paquete de Fedora no sirve (abajo) |
| 1.7 Herramientas adicionales | Gowin necesita un ajuste (abajo); netlistsvg y flashrom con `dnf` |
| 1.8 Tiny Tapeout | Docker con `dnf` y el script con `TT_INSTALL_DEPS=0` (abajo) |
| 1.9 Tang Primer 20K | Sin `usbipd`: solo la regla de `udev`; el FTDI necesita `kernel-modules-extra` (abajo) |
| 1.10 Verificar | Igual: `bash docs/guide/verificar_entorno.sh` |

## Paquetes base

```bash
sudo dnf install -y gcc gcc-c++ make git curl wget xz python3 python3-pip
```

## Compilador RISC-V

El paquete de Fedora `gcc-riscv32-linux-gnu` **no sirve** para programas sin sistema operativo: no trae `stdint.h` ni las bibliotecas de C. Se usa el compilador de xPack, como en la [sección 1.6](01_instalacion.md#16-compilador-risc-v), y los Makefiles se llaman con `CROSS=riscv-none-elf`.

## Gowin EDA

Se descarga y se agrega al `PATH` como en la [sección 1.7](01_instalacion.md#17-herramientas-adicionales). En Fedora, `gw_sh` puede fallar al arrancar porque Gowin trae sus propias copias de algunas bibliotecas, más viejas que las del sistema. Hay dos soluciones probadas, según el error:

- **Choque con `libfreetype` o `libstdc++`:** mover las copias de Gowin a una carpeta de respaldo para que use las del sistema (para deshacerlo, se devuelven a `lib/`):

  ```bash
  cd ~/gowin/IDE
  mkdir -p lib_backup
  mv lib/libfreetype.so.6 lib/libstdc++.so.6 lib_backup/
  ```

- **Choque de versiones de Qt** (Qt de Gowin frente a Qt del sistema): arrancar `gw_sh` con las bibliotecas de Gowin primero y la plataforma `minimal`:

  ```bash
  LD_LIBRARY_PATH=~/gowin/IDE/lib QT_QPA_PLATFORM=minimal gw_sh build.tcl
  ```

## netlistsvg y flashrom

```bash
sudo dnf install -y nodejs npm flashrom
mkdir -p ~/.npm-global
npm config set prefix "$HOME/.npm-global"
echo 'export PATH="$HOME/.npm-global/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
npm install -g netlistsvg
```

Sin el prefijo `~/.npm-global`, `npm install -g` falla por permisos.

## Tiny Tapeout (GDS)

El script del entorno instala solo los paquetes de Ubuntu y Debian. En Fedora se instalan antes Docker y las dependencias, y el script se corre con `TT_INSTALL_DEPS=0`:

```bash
sudo dnf install -y moby-engine jq librsvg2-tools pngquant libffi-devel openssl-devel
sudo systemctl enable --now docker
sudo usermod -aG docker $USER          # cerrar la sesión y volver a entrar
docker run --rm hello-world

cd ~/riscv-vlsi/design/vlsi/Docs
TT_INSTALL_DEPS=0 ./create_SDK_TinyTapeOut.sh docker setup
```

Fedora 44 trae Python 3.14; igual que en Ubuntu 26.04, el script instala solo un Python 3.12 con `uv` para el entorno de LibreLane.

## Tang Primer 20K, FTDI y CH341A

La placa se conecta directo por USB; solo hace falta la regla de `udev` de la [sección 1.9](01_instalacion.md#19-conectar-la-tang-primer-20k). Si el adaptador FTDI de la UART no aparece como `/dev/ttyUSB0`, falta su controlador:

```bash
sudo dnf install -y kernel-modules-extra
sudo modprobe ftdi_sio
```

## Instrumentos

| Herramienta | Instalación | Uso |
|---|---|---|
| tio | `sudo dnf install tio` | Terminal serie para la UART (alternativa a `minicom`) |
| minicom | `sudo dnf install minicom` | Terminal serie para la UART |
| PulseView | `sudo dnf install pulseview sigrok-firmware-fx2lafw` | Analizador lógico (capturas del bus SPI) |
| Digilent Adept Runtime y WaveForms | Paquetes `.rpm` de [digilent.com](https://digilent.com/reference/software/waveforms/waveforms-3/start): `sudo dnf install ./digilent.adept.runtime-*.rpm ./digilent.waveforms-*.rpm` | Analog Discovery 2 |
| KiCad | `sudo dnf install kicad` | Diseño de la placa femto_UN tester |
