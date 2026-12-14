# 1. Instalación del entorno

Este capítulo deja listo un computador con **Windows (WSL)**, **Ubuntu** o **Debian** para correr todo el repositorio: simulación con Icarus Verilog y cocotb, formas de onda con GTKWave, compilación del firmware RISC-V, síntesis con Yosys, implementación en la FPGA Tang Primer 20K y generación del GDS con el flujo de Tiny Tapeout.

Los pasos se hacen en orden. Cada sección indica cómo comprobar que quedó bien antes de pasar a la siguiente. Al final, [`verificar_entorno.sh`](verificar_entorno.sh) revisa todo de una vez.

## Contenido

1. [Qué se instala y para qué](#11-qué-se-instala-y-para-qué)
2. [Preparar el sistema operativo](#12-preparar-el-sistema-operativo)
3. [Clonar el repositorio](#13-clonar-el-repositorio)
4. [OSS CAD Suite](#14-oss-cad-suite)
5. [Python y cocotb](#15-python-y-cocotb)
6. [Compilador RISC-V](#16-compilador-risc-v)
7. [Herramientas adicionales](#17-herramientas-adicionales)
8. [Entorno de Tiny Tapeout (GDS)](#18-entorno-de-tiny-tapeout-gds)
9. [Conectar la Tang Primer 20K](#19-conectar-la-tang-primer-20k)
10. [Verificar la instalación](#110-verificar-la-instalación)
11. [Problemas frecuentes](#111-problemas-frecuentes)

---

## 1.1 Qué se instala y para qué

| Herramienta | Para qué se usa en el repositorio | Necesaria para |
|---|---|---|
| **OSS CAD Suite** | Trae en un solo paquete Icarus Verilog, GTKWave, Yosys, nextpnr, gowin_pack, Verilator y openFPGALoader | Todo |
| Icarus Verilog (`iverilog`, `vvp`) | Compila y ejecuta los testbenches en Verilog | Simulación |
| GTKWave | Muestra las formas de onda (`.vcd`) que dejan las simulaciones | Simulación |
| Yosys | Síntesis: convierte el Verilog en compuertas | Síntesis y FPGA |
| nextpnr-himbaechel, gowin_pack | Ubican y enrutan el diseño en la FPGA GW2A y generan el bitstream | FPGA |
| openFPGALoader | Carga el bitstream en la Tang Primer 20K | FPGA |
| **Python + cocotb** | Pruebas automáticas del procesador escritas en Python | Simulación con cocotb |
| **xPack RISC-V GCC** | Compila los programas (firmware) que ejecuta el procesador | Firmware |
| Gowin EDA | Place & route con la herramienta del fabricante, para el femto_UN completo en la FPGA | FPGA (`femto_UN/fpga`) |
| **Docker + LibreLane** | Flujo físico de Tiny Tapeout: del Verilog al layout (GDS) | GDS |
| netlistsvg | Diagramas del circuito que genera Yosys | Opcional |

Las simulaciones no necesitan Docker, Gowin ni el PDK. Para empezar basta con las secciones 1.2 a 1.6; las demás se instalan cuando se llegue a esa parte del flujo.

**Versiones probadas:** todas las simulaciones del repositorio funcionan con Icarus Verilog 12 y 13 (ver [`design/RESULTADOS_SIMULACION.md`](../../design/RESULTADOS_SIMULACION.md)). Se recomienda **Ubuntu 24.04 o 26.04** o **Debian 12/13**: traen Python 3.11 o superior, que es lo que pide el flujo de Tiny Tapeout. La guía se probó en Windows 11 con WSL 3.0.5 y **Ubuntu 26.04.1 LTS** (Python 3.14).

---

## 1.2 Preparar el sistema operativo

### Windows: instalar WSL con Ubuntu

WSL (Windows Subsystem for Linux) ejecuta un Ubuntu real dentro de Windows. Todo el resto de la guía se hace **dentro de esa terminal de Ubuntu**, igual que en un computador con Linux.

1. Abrir **PowerShell como administrador** (clic derecho en el menú Inicio → *Terminal (Administrador)*).
2. Instalar WSL con Ubuntu (instala la última versión LTS; en diciembre de 2026 es la 26.04):

   ```powershell
   wsl --install -d Ubuntu
   ```

   Para una versión concreta se usa su nombre, por ejemplo `wsl --install -d Ubuntu-24.04`. `wsl --list --online` muestra las disponibles.

3. Reiniciar Windows si lo pide.
4. Abrir **Ubuntu** desde el menú Inicio. La primera vez pide un nombre de usuario y una contraseña para Linux (la contraseña se usa con `sudo`).
5. Comprobar que es WSL 2:

   ```powershell
   wsl --version
   wsl -l -v
   ```

   Resultado esperado (los números pueden ser más nuevos):

   ```text
   Versión de WSL: 3.0.5.0
   Versión de kernel: 6.18.58.1-1
   Versión de WSLg: 1.0.79
   ...
     NAME      STATE           VERSION
   * Ubuntu    Running         2
   ```

   La columna `VERSION` debe decir `2`. Si dice `1`: `wsl --set-version Ubuntu 2` (con el nombre que aparezca en la columna `NAME`).

   ![wsl --version y wsl -l -v en PowerShell](img/cap01/01_powershell_wsl.png)

> **Archivos entre Windows y Ubuntu.** Los archivos de Ubuntu se ven desde el Explorador de Windows en `\\wsl$\Ubuntu\home\<usuario>`. Se recomienda trabajar siempre dentro de `/home/<usuario>` (no en `/mnt/c/...`): ahí las simulaciones corren mucho más rápido.

> **Ventanas gráficas.** En Windows 10 (21H2 o superior) y Windows 11, WSL abre programas gráficos como GTKWave sin configurar nada (WSLg). Si GTKWave no abre, actualizar WSL con `wsl --update` desde PowerShell.

### Ubuntu y Debian (y Ubuntu en WSL): paquetes base

En la terminal de Ubuntu o Debian:

```bash
sudo apt update
sudo apt install -y build-essential git make curl wget xz-utils \
                    python3 python3-venv python3-pip
```

| Paquete | Para qué |
|---|---|
| `build-essential`, `make` | Compilar y ejecutar los Makefiles del repositorio |
| `git` | Clonar el repositorio |
| `curl`, `wget`, `xz-utils` | Descargar y descomprimir las herramientas |
| `python3`, `python3-venv`, `python3-pip` | Entornos de Python para cocotb y Tiny Tapeout |

Comprobar la versión de Ubuntu y de Python (debe ser 3.11 o superior para el flujo de Tiny Tapeout):

```bash
lsb_release -a
python3 --version
```

Resultado esperado en Ubuntu 26.04:

```text
Distributor ID: Ubuntu
Description:    Ubuntu 26.04.1 LTS
Release:        26.04
Codename:       resolute
Python 3.14.4
```

Si `apt install` responde `is already the newest version`, el paquete ya estaba instalado y no hay que hacer nada más.

![lsb_release y python3 en Ubuntu](img/cap01/02_ubuntu_paquetes.png)

---

## 1.3 Clonar el repositorio

```bash
cd ~
git clone https://github.com/Femto-UN/riscv-vlsi.git
cd riscv-vlsi
```

Dos cosas que conviene saber de los Makefiles del repositorio:

- **No tienen rutas absolutas:** funcionan en cualquier carpeta y en cualquier usuario.
- **Las simulaciones tienen límite y guardan todo fuera del repositorio:** cada simulación del procesador termina sola cuando el programa cumple su objetivo (más un margen de ciclos) o al llegar a un máximo, y los ejecutables y formas de onda se guardan en la carpeta `OUT` que define cada Makefile al principio (por ejemplo `OUT ?= /tmp/$(TOP)`, que da `/tmp/tt_um_femto`). Se cambia con `make sim OUT=/tmp/otra`. Las formas de onda se abren con `make ver`. Ver [`design/vlsi/sim_common/README.md`](../../design/vlsi/sim_common/README.md).

---

## 1.4 OSS CAD Suite

El [OSS CAD Suite](https://github.com/YosysHQ/oss-cad-suite-build) es una distribución de herramientas libres de diseño digital ya compiladas. Con descomprimirla y agregarla al `PATH` quedan disponibles `iverilog`, `vvp`, `gtkwave`, `yosys`, `nextpnr-himbaechel`, `gowin_pack`, `verilator` y `openFPGALoader`, todas en versiones recientes y compatibles entre sí.

1. Descargar la versión para Linux x64 y descomprimirla en la carpeta personal (son unos 720 MB):

   ```bash
   cd ~
   wget https://github.com/YosysHQ/oss-cad-suite-build/releases/download/2026-12-02/oss-cad-suite-linux-x64-20261202.tgz
   tar -xzf oss-cad-suite-linux-x64-20261202.tgz
   rm oss-cad-suite-linux-x64-20261202.tgz
   ```

   La guía usa la versión **2026-12-02**, la probada con este repositorio (simulaciones y carga de la Tang Primer 20K desde WSL). Sale una versión nueva cada día y las anteriores se conservan; para usar otra, se cambia la fecha en los tres lugares (ver la [página de versiones](https://github.com/YosysHQ/oss-cad-suite-build/releases)).

2. Agregar la carpeta `bin` al `PATH` en cada terminal nueva:

   ```bash
   echo 'export PATH="$HOME/oss-cad-suite/bin:$PATH"' >> ~/.bashrc
   source ~/.bashrc
   ```

   Con esto quedan disponibles las herramientas en cualquier terminal, sin cambiar el Python del sistema. El entorno completo del OSS CAD Suite (`source ~/oss-cad-suite/environment`), que también cambia el Python, solo hace falta para cocotb (sección 1.5).

3. Comprobar:

   ```bash
   iverilog -V 2>&1 | head -n 1
   yosys -V
   gtkwave --version | head -n 1
   openFPGALoader -V
   ```

   Cada comando debe mostrar una versión. `which iverilog` debe responder `/home/<usuario>/oss-cad-suite/bin/iverilog`.

> **Si ya había un OSS CAD Suite instalado**, no hace falta descargarlo otra vez: basta con que `which iverilog` apunte a `~/oss-cad-suite/bin`. El repositorio también se probó con una versión más nueva (Icarus Verilog 14.0 devel, Yosys 0.71, GTKWave 4.0 prealpha) en Windows 11 + WSL, con el mismo resultado que con Icarus 12 y 13.

> **Si había un Icarus instalado con `apt`**, el del OSS CAD Suite tiene prioridad porque va primero en el `PATH`. Lo compilado con una versión de Icarus no lo ejecuta otra; al cambiar de versión se borra lo anterior con `make clean` en la carpeta de cada simulación.

**Para actualizar** el OSS CAD Suite más adelante: borrar `~/oss-cad-suite` y repetir el paso 1.

### Primera prueba: simular el procesador

Con el OSS CAD Suite listo ya se puede correr la simulación del femto_UN (el procesador RISC-V del chip) y ver sus señales:

```bash
cd ~/riscv-vlsi/design/vlsi/tinytapeout
make sim
make ver
```

`make sim` compila el procesador con Icarus Verilog, ejecuta el programa de la memoria flash y muestra lo que el procesador escribe por la UART. Termina con una línea como esta:

```text
[tb_limite] OK: llegó "Hello World" (22 caracteres en total), terminó en 97003 ciclos
```

![Final de make sim](img/cap01/05_make_sim.png)

`make ver` abre GTKWave con las señales ya organizadas por grupos: reloj y reset, procesador, bus SPI, controlador `MappedSPIBus`, memorias, la frase guardada en la RAM y la UART. El capítulo 2 explica cómo leerlas.

![GTKWave abierto con make ver](img/cap01/06_gtkwave.png)

Los mensajes `VCD warning: array word ... will conflict with an escaped identifier` y `WARNING: Glycin running without sandbox` son normales y no afectan el resultado.

---

## 1.5 Python y cocotb

[cocotb](https://www.cocotb.org/) permite escribir los testbenches en Python: Python genera los estímulos (reloj, reset, datos por la UART, modelos de las memorias SPI) y revisa los resultados con `assert`, mientras Icarus simula el Verilog. En este repositorio lo usan `design/vlsi/tinytapeout` (`make cocotb`), `design/femto_UN_fabricated/verification` y `design/femto_UN_fabricated/test`.

**El OSS CAD Suite ya trae cocotb**, con su propio Python. No hay que instalar nada más; solo activar su entorno antes de correr una simulación con cocotb.

1. Crear un atajo para activar el entorno del OSS CAD Suite:

   ```bash
   echo "alias cocotb='source ~/oss-cad-suite/environment'" >> ~/.bashrc
   source ~/.bashrc
   ```

   Desde ahora, en cada terminal nueva se escribe `cocotb` antes de correr una simulación con cocotb. El inicio de la línea de comandos muestra `⦗OSS CAD Suite⦘` mientras el entorno está activo. Para salir de él, se cierra la terminal.

2. Comprobar:

   ```bash
   cocotb
   which python3 cocotb-config
   cocotb-config --version
   ```

   Resultado esperado (la versión cambia según la fecha del OSS CAD Suite):

   ```text
   /home/<usuario>/oss-cad-suite/py3bin/python3
   /home/<usuario>/oss-cad-suite/bin/cocotb-config
   2.1.0.dev0+41564633
   ```

   ![cocotb del OSS CAD Suite](img/cap01/07_cocotb_version.png)

3. Correr las pruebas automáticas del procesador:

   ```bash
   cd ~/riscv-vlsi/design/vlsi/tinytapeout
   make cocotb
   ```

   Son 10 pruebas (instrucciones, saltos, memorias, UART, interrupciones y el programa de la FPGA) y tardan cerca de un minuto y medio. Al final aparece la tabla de resultados con `TESTS=10 PASS=10 FAIL=0 SKIP=0`. El capítulo 4 explica cómo funcionan.

   ![Resultado de make cocotb](img/cap01/08_make_cocotb.png)

> **¿Por qué no un entorno virtual (`venv`) con el Python del sistema?** Los programas de `~/oss-cad-suite/bin` son scripts que fijan `PYTHONHOME` y las bibliotecas del OSS CAD Suite antes de arrancar. Si cocotb se instala con `pip` en un `venv` del sistema, `vvp` mezcla los dos Python y la simulación se detiene con `Failed to import encodings module`. El `venv` solo sirve cuando Icarus Verilog **no** viene del OSS CAD Suite (instalado con `apt` o compilado desde el código fuente); en ese caso: `python3 -m venv ~/venvs/cocotb`, `source ~/venvs/cocotb/bin/activate` y `pip install cocotb pytest`.

---

## 1.6 Compilador RISC-V

El femto_UN ejecuta programas RV32I que se compilan en el computador y se cargan en la memoria flash (simulada o real). Se usa el compilador **xPack GNU RISC-V Embedded GCC** (`riscv-none-elf-gcc`): viene ya compilado, incluye la biblioteca de C y funciona igual en Ubuntu, Debian y WSL.

1. Descargar la última versión y descomprimirla:

   ```bash
   cd ~
   URL=$(curl -s https://api.github.com/repos/xpack-dev-tools/riscv-none-elf-gcc-xpack/releases/latest \
         | grep -o 'https://[^"]*linux-x64\.tar\.gz' | head -n 1)
   echo "$URL"
   wget -O riscv-gcc.tar.gz "$URL"
   mkdir -p ~/riscv-toolchain
   tar -xzf riscv-gcc.tar.gz -C ~/riscv-toolchain --strip-components=1
   rm riscv-gcc.tar.gz
   ```

   Si el `echo` no muestra ninguna dirección, descargar a mano `xpack-riscv-none-elf-gcc-<versión>-linux-x64.tar.gz` desde la [página de versiones](https://github.com/xpack-dev-tools/riscv-none-elf-gcc-xpack/releases/latest).

2. Agregarlo al `PATH`:

   ```bash
   echo 'export PATH="$HOME/riscv-toolchain/bin:$PATH"' >> ~/.bashrc
   source ~/.bashrc
   ```

3. Comprobar:

   ```bash
   riscv-none-elf-gcc --version | head -n 1
   ```

   Resultado esperado (la versión puede ser más nueva):

   ```text
   riscv-none-elf-gcc (xPack GNU RISC-V Embedded GCC x86_64) 15.2.0
   ```

   ![Versión del compilador RISC-V](img/cap01/09_riscv_gcc.png)

**Compilar el programa de ejemplo.** El programa que ejecuta `make sim` está en `design/vlsi/tinytapeout/firmware/asm/test_ram_load.S`: guarda la frase `Hello World` en la RAM SPI y la envía por la UART. Los Makefiles de firmware esperan compiladores con nombres como `riscv32-unknown-elf-gcc`; con xPack se indica el prefijo al llamar a `make`:

```bash
cd ~/riscv-vlsi/design/vlsi/tinytapeout/firmware/asm
make CROSS=riscv-none-elf
git -C ~/riscv-vlsi status --short
```

`make` ensambla el programa, genera la imagen de la flash (`firmware_flash.hex`) y la copia a `design/vlsi/tinytapeout/`, donde la leen las simulaciones. Como el programa no cambió, `git status` no debe mostrar nada: los archivos intermedios (`.o`, `.elf`, `.lst`, `.bin`...) no se guardan en el repositorio. Si se modifica el `.S`, la siguiente `make sim` ya ejecuta el programa nuevo.

![Compilación del firmware](img/cap01/10_firmware.png)

En `design/femto_UN_fabricated/verification/firmware` el prefijo lleva el guion final: `make CROSS=riscv-none-elf-`.

> El firmware que usan las simulaciones ya viene compilado en el repositorio; compilarlo solo hace falta para cambiar el programa. `firmware_words_src/firmware_words` es una herramienta ya compilada que usa el Makefile; no hace falta compilarla.

---

## 1.7 Herramientas adicionales

Estas herramientas son **opcionales**: no hacen falta para simular, compilar firmware ni cargar el LED blink. Se instalan solo al llegar a la parte del flujo que las usa (se probaron en Fedora, ver el [anexo](anexo_fedora.md)).

### Gowin EDA (implementación en la Tang Primer 20K)

El ejemplo `design/fpga_tang20k/led_blink` se implementa solo con el OSS CAD Suite. El femto_UN completo en la FPGA (`design/vlsi/femto_UN/fpga`, `make bitstream`) usa `gw_sh`, la herramienta de línea de comandos de Gowin EDA, que hay que instalar aparte.

1. Descargar **Gowin EDA Education** para Linux desde [gowinsemi.com](https://www.gowinsemi.com/en/support/download_eda/), pestaña *Software for Linux*. Hay que crear una cuenta gratuita e iniciar sesión; la edición Education no necesita licencia.
2. Descomprimir en la carpeta personal (el nombre del archivo cambia con la versión):

   ```bash
   mkdir -p ~/gowin
   tar -xzf ~/Descargas/Gowin_V*_Education_Linux.tar.gz -C ~/gowin
   ```

   En WSL, el archivo descargado con el navegador de Windows queda en `/mnt/c/Users/<usuario_windows>/Downloads/`.

3. Agregar `gw_sh` al `PATH` y comprobar:

   ```bash
   echo 'export PATH="$HOME/gowin/IDE/bin:$PATH"' >> ~/.bashrc
   source ~/.bashrc
   which gw_sh
   ```

   Los Makefiles del repositorio ya ponen `QT_QPA_PLATFORM=offscreen`, que permite correr `gw_sh` sin ventana. Si falla al cargar bibliotecas de Qt, ver [Problemas frecuentes](#111-problemas-frecuentes).

### netlistsvg (diagramas del netlist)

Lo usan los objetivos `make svg` para dibujar el circuito que genera Yosys:

```bash
sudo apt install -y nodejs npm
npm install -g --prefix ~/.local netlistsvg
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
which netlistsvg
```

### flashrom (grabar la flash de la placa tester)

Solo para la prueba en FPGA con la flash de la placa femto_UN tester (`make flash` en `design/vlsi/femto_UN/fpga`), con un programador CH341A:

```bash
sudo apt install -y flashrom
```

En WSL, el CH341A se pasa con `usbipd` como la Tang (sección 1.9), con su identificador `1a86:5512`.

### arduino-cli (emulador de flash en el ESP32-C6)

Solo para la prueba en FPGA con el ESP32-C6 emulando la memoria flash (`make esp-upload` en `design/vlsi/femto_UN/fpga`):

```bash
curl -fsSL https://raw.githubusercontent.com/arduino/arduino-cli/master/install.sh | BINDIR=~/.local/bin sh
arduino-cli core update-index --additional-urls https://espressif.github.io/arduino-esp32/package_esp32_index.json
arduino-cli core install esp32:esp32 --additional-urls https://espressif.github.io/arduino-esp32/package_esp32_index.json
```

---

## 1.8 Entorno de Tiny Tapeout (GDS)

El GDS es el archivo con el layout del chip, el que se envía a fabricar. Lo genera **LibreLane** (antes OpenLane 2) con el PDK **sky130A** de SkyWater 130 nm, dentro de **Docker**. Esta sección solo instala el entorno; cómo generar el GDS se explica en el [capítulo 8](08_gds.md).

### Docker

```bash
sudo apt install -y docker.io
sudo usermod -aG docker $USER
```

Cerrar la sesión y volver a entrar (en WSL: cerrar la terminal y en PowerShell ejecutar `wsl --shutdown`) para que el cambio de grupo tenga efecto. Comprobar:

```bash
docker run --rm hello-world
```

Debe imprimir `Hello from Docker!` sin pedir `sudo`.

> En WSL, Docker funciona porque Ubuntu 24.04 y 26.04 traen `systemd` activado (`ps -p 1 -o comm=` debe responder `systemd`). Si `docker run` responde que no encuentra el servicio, ejecutar `sudo systemctl enable --now docker`.

### Entorno del chip fabricado (TTSKY25b)

El script [`design/vlsi/Docs/create_SDK_TinyTapeOut.sh`](../../design/vlsi/Docs/create_SDK_TinyTapeOut.sh) prepara exactamente el entorno con el que se fabricó `tt_um_femto` en el shuttle TTSKY25b (LibreLane 2.4.2, la misma versión de `tt-support-tools` y del PDK). Instala lo que falte y deja todo en `~/ttsky25b-sdk/docker/`:

```bash
cd ~/riscv-vlsi/design/vlsi/Docs
./create_SDK_TinyTapeOut.sh docker info    # muestra versiones y rutas, no instala nada
./create_SDK_TinyTapeOut.sh docker setup   # prepara el entorno
```

El `setup` hace tres cosas:

1. Clona el proyecto del chip y `tt-support-tools` en las versiones fijadas.
2. Crea un entorno de Python con las herramientas de Tiny Tapeout y LibreLane 2.4.2. Esas versiones son de 2025 y no se instalan con Python 3.13 o más nuevo (Ubuntu 26.04 trae 3.14): en ese caso el script instala solo un **Python 3.12** en el usuario con `uv`, sin `sudo`, y lo usa para el entorno.
3. Si no está Docker, lo instala desde el repositorio oficial y **se detiene** con `ERROR: Docker was installed ... Log out and back in, then rerun this script`. Es lo esperado: en WSL, ejecutar `wsl --shutdown` en PowerShell, abrir Ubuntu, comprobar `docker run --rm hello-world` y volver a correr el mismo `setup`.

Termina con `==> SDK setup complete`. El PDK y la imagen de Docker de LibreLane (varios GB) se descargan después, la primera vez que se genera el GDS (capítulo 8).

### Paquetes para la imagen del layout

```bash
sudo apt install -y librsvg2-bin pngquant
```

---

## 1.9 Conectar la Tang Primer 20K

openFPGALoader carga el bitstream por el depurador USB del Dock, que Linux ve como un FTDI (`0403:6010`). Esta sección deja la placa lista y la prueba con el ejemplo [`design/fpga_tang20k/led_blink`](../../design/fpga_tang20k/led_blink/), que solo usa el OSS CAD Suite:

```
Verilog ──► Yosys ──► nextpnr-himbaechel ──► gowin_pack ──► openFPGALoader ──► FPGA
  .v      (síntesis)   (place & route)       (bitstream .fs)    (carga por USB)
```

> [!WARNING]
> **Antes de cargar, poner el switch 1 del DIP switch de 5 posiciones del Dock en ON (hacia abajo).** Con los cinco arriba la carga falla (`FAIL`) o se queda detenida en `Erase SRAM`.

### Windows (WSL): pasar el USB a Ubuntu

WSL no ve los USB del computador por defecto; se usa **usbipd-win**.

1. **Una sola vez**, en PowerShell como administrador, instalar usbipd:

   ```powershell
   winget install usbipd
   ```

   Cerrar PowerShell, abrirlo de nuevo como administrador, conectar la placa y compartirla:

   ```powershell
   usbipd bind --hardware-id 0403:6010
   ```

2. **Cada vez que se use la placa**, con una ventana de Ubuntu abierta, en PowerShell (no necesita administrador):

   ```powershell
   usbipd attach --wsl --hardware-id 0403:6010 --auto-attach
   ```

   Dejar esa ventana abierta: mientras lo esté, la placa pasa sola a WSL cada vez que se conecta.

   Resultado esperado: `usbipd list` muestra la placa como *USB Serial Converter A, USB Serial Converter B* (`0403:6010`) en estado `Shared`, y el `attach` termina con `Device ... is now attached`:

   ![usbipd list y attach en PowerShell](img/cap01/11_usbipd.png)

Si `--hardware-id` no funciona en la versión de usbipd instalada, se usa el `BUSID` de la placa: `usbipd list` muestra los dispositivos (el que aparece al conectar la placa es la Tang, que se ve como *USB Serial Converter A/B*), y luego `usbipd bind --busid <BUSID>` y `usbipd attach --wsl --busid <BUSID> --auto-attach`. El `BUSID` cambia si se usa otro puerto USB.

Mientras la placa está conectada a WSL, Windows no la puede usar. Para devolverla: `usbipd detach --hardware-id 0403:6010`. El mismo procedimiento sirve para el adaptador USB-UART (FTDI) y el ESP32-C6, cada uno con su propio identificador.

### Ubuntu, Debian y WSL: permisos del USB

Para usar openFPGALoader sin `sudo`, se agrega una regla de `udev` (una sola vez):

```bash
echo 'ATTRS{idVendor}=="0403", ATTRS{idProduct}=="6010", MODE="0666"' \
  | sudo tee /etc/udev/rules.d/99-tang.rules
sudo udevadm control --reload
sudo udevadm trigger
```

Desconectar y volver a conectar la placa.

### Probar con el LED blink

```bash
cd ~/riscv-vlsi/design/fpga_tang20k/led_blink
make detect   # debe mostrar GW2A(R)-18(C)
make prog     # sintetiza, enruta, genera build/blink.fs y lo carga en la FPGA
```

Al final, openFPGALoader muestra `Load SRAM: [====] 100.00%` y `DONE`. Los avisos `UserWarning: Numpy is not available, performance will be degraded` (también `Msgspec` y `fastcrc`) salen de `gowin_pack` y no afectan el bitstream.

![make prog: carga del LED blink](img/cap01/12_led_blink.png)

Los 6 LEDs del Dock deben empezar a parpadear, cada uno a la mitad de la velocidad del anterior.

![LEDs del Dock parpadeando con el LED blink](img/cap01/13_placa.jpg)

La carga en SRAM se borra al apagar la placa; `make flash` la deja permanente. El [README del ejemplo](../../design/fpga_tang20k/led_blink/README.md) explica el diseño y cómo usar la carpeta como plantilla.

---

## 1.10 Verificar la instalación

El script [`verificar_entorno.sh`](verificar_entorno.sh) revisa cada herramienta y, al final, corre la simulación del Hello World con Icarus y la suite de cocotb del procesador:

```bash
cd ~/riscv-vlsi
bash docs/guide/verificar_entorno.sh
```

Al final muestra un resumen: `OK` para lo que funciona, `FALTA` para lo que no está instalado y `ERROR` para lo que está pero falla. Las herramientas marcadas como opcionales solo hacen falta para la parte del flujo que las usa.

Tarda cerca de dos minutos. Resultado en Windows 11 + WSL (Ubuntu 26.04) con las secciones 1.2 a 1.6 y 1.9 instaladas; Gowin, Docker y netlistsvg aparecen como `FALTA (opcional)` porque todavía no se necesitan:

![Resultado de verificar_entorno.sh](img/cap01/14_verificar_entorno.png)

---

## 1.11 Problemas frecuentes

| Síntoma | Causa y solución |
|---|---|
| `iverilog: command not found` | El `PATH` no incluye el OSS CAD Suite. Revisar la línea de la sección 1.4 en `~/.bashrc` y abrir una terminal nueva. |
| `VVP input file 12.0 can not be run with run time version 13.0` | Quedó un archivo compilado con otra versión de Icarus. Ejecutar `make clean` en esa carpeta y volver a simular. |
| `cocotb-config: command not found` o `No module named cocotb` | El entorno de cocotb no está activo. Escribir `cocotb` (o `source ~/oss-cad-suite/environment`). |
| `Failed to import encodings module` al correr `make cocotb` | cocotb se instaló en un `venv` con el Python del sistema y choca con el `vvp` del OSS CAD Suite. Cerrar el `venv` (`deactivate`) y usar el cocotb del OSS CAD Suite (sección 1.5). |
| GTKWave no abre en WSL | Actualizar WSL: `wsl --update` en PowerShell y luego `wsl --shutdown`. Requiere Windows 10 21H2 o Windows 11. |
| `riscv32-unknown-elf-gcc: command not found` al compilar firmware | Falta indicar el prefijo de xPack: `make CROSS=riscv-none-elf`. |
| `gw_sh` falla al cargar Qt o `libfreetype` | Gowin trae bibliotecas propias que chocan con las del sistema. Probar `QT_QPA_PLATFORM=minimal` y `LD_LIBRARY_PATH=$HOME/gowin/IDE/lib`. Más detalle en el [anexo de Fedora](anexo_fedora.md). |
| openFPGALoader: `unable to open ftdi device` | La placa no está en Linux: en WSL repetir el `usbipd attach` y comprobar con `lsusb \| grep 0403` (`sudo apt install usbutils`); en Linux, revisar la regla de `udev` (sección 1.9). |
| `There is no WSL 2 distribution running` | Abrir una ventana de Ubuntu antes del `usbipd attach`. |
| `Device is not shared` | Repetir el `usbipd bind` en PowerShell como administrador. Si sigue igual con el dispositivo en estado *Persisted*: `usbipd unbind --guid <GUID>` y volver a hacer el `bind`. |
| Avisos `Numpy/Msgspec/fastcrc is not available` al generar el bitstream | Son inofensivos; se pueden ignorar. |
| openFPGALoader se queda en `Erase SRAM` o responde `FAIL` | Poner el switch 1 de la Dock abajo (ON). |
| `permission denied ... docker.sock` | El usuario no está en el grupo `docker`. Ejecutar `sudo usermod -aG docker $USER` y cerrar sesión (en WSL, `wsl --shutdown`). |
| El script de Tiny Tapeout dice que necesita Ubuntu o Debian | El script solo instala dependencias en esas distribuciones. En otra distribución, instalar Docker y Python a mano y usar `TT_INSTALL_DEPS=0`. |

La instalación en **Fedora**, con sus particularidades (Gowin, celdas de simulación de ECP5), está en el [anexo de Fedora](anexo_fedora.md).
