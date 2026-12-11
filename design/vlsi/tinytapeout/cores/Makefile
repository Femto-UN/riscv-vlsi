# Corre todas las simulaciones de los periféricos y muestra el resultado de cada una.
#   make          todas, con su línea de OK o ERROR
#   make clean    borra las salidas de todas
SIMS = mult:sim mult:sim_per div:sim div:sim_per \
       mult_ASM:sim mult_ASM:sim_control \
       divider_ASM/div_16:sim divider_ASM/div_16:sim_control divider_ASM:sim_per \
       dpRAM:sim_per spi_flash:sim

.PHONY: todas clean
todas:
	@for s in $(SIMS); do \
	  d=$${s%%:*}; t=$${s##*:}; \
	  r=$$($(MAKE) -s -C $$d $$t 2>&1 | grep -a -E "^(OK|ERROR)|^lectura 1" | head -n 1); \
	  printf '%-20s %-12s %s\n' "$$d" "$$t" "$${r:-(sin resultado: revisar con make -C $$d $$t)}"; \
	done

clean:
	@for s in $(SIMS); do $(MAKE) -s -C $${s%%:*} clean; done
