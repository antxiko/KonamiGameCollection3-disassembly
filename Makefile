# Konami Game Collection Vol. 3 (RA008) - mapa del disquete, cotejo de cada juego con su cartucho
# y lo nuevo del disco desensamblado.
# El disco no se distribuye: disk/vol3.dsk (sha1 en disk/SHA1SUMS).

all: test

comprueba:
	cd disk && sha1sum -c SHA1SUMS

mapa:
	python tools/mapa.py

juegos:
	python tools/juegos.py

# LO NUEVO DEL DISCO, DESENSAMBLADO, y sus juegos contra sus cartuchos. Los dos Nemesis se cotejan con los
# bancos 0-3 del desensamblado de Nemesis de la serie (../NEMESIS_DISAM): `make nemesis` los junta en
# work/nemesis_0_3. El orden: ejecutar el disco y
# apuntar por donde pasa (cobertura, unos minutos; deja src/*.ejecutado) -> trazar cada modulo
# (trace) -> listado de cada modulo con sus notas (listado) -> reensamblar cada uno y rehacer
# el disco por sha1 (verify).
DISCO ?= vol3
MODS := $(shell python tools/modulos.py $(DISCO))
TITULO = Konami Game Collection - $(DISCO)
ORG = $(shell python tools/modulos.py $(DISCO) org $(1))

nemesis:
	python tools/nemesis_0_3.py

cobertura:
	python tools/cobertura.py $(DISCO)

trace: nemesis
	python tools/traza.py $(DISCO)

define REGLA_LISTADO
listado_$(1): trace
	@python tools/mkasm.py work/$(DISCO)_$(1).bin $(call ORG,$(1)) work/$(DISCO)_$(1).trace.json \
	    src/$(DISCO)_$(1).notes tools/msx.sym src/$(DISCO)_$(1).asm \
	    "$(TITULO) - $(1) (se ejecuta en $(call ORG,$(1)))" | tail -1
verify_$(1):
	@sh tools/verify_build.sh src/$(DISCO)_$(1).asm work/$(DISCO)_$(1).bin $(call ORG,$(1)) \
	    work/$(DISCO)_$(1).out.bin > work/verify_$(DISCO)_$(1).log 2>&1 \
	    || { cat work/verify_$(DISCO)_$(1).log; exit 1; }
endef
$(foreach m,$(MODS),$(eval $(call REGLA_LISTADO,$(m))))

listado: $(foreach m,$(MODS),listado_$(m))

verify: $(foreach m,$(MODS),verify_$(m))
	@echo "OK: los modulos de $(DISCO) reensamblan byte a byte"
	@python tools/rehace_dsk.py $(DISCO)

densidad:
	@for m in $(MODS); do echo "-- $$m"; python tools/densidad.py src/$(DISCO)_$$m.asm | tail -2; done

test:
	python -m unittest discover -s tests -v

.PHONY: all comprueba mapa juegos nemesis cobertura trace listado verify densidad test web

# la web: Jekyll en local (en GitHub Pages lo hace Pages); check_enlaces sobre lo construido
JEKYLL ?= C:/msys64/mingw64/bin/ruby C:/msys64/mingw64/bin/jekyll
web:
	python tools/jekyll.py docs
	python tools/make_web.py docs/imagenes docs/index.html en
	python tools/make_web.py docs/imagenes docs/es/index.html es
	rm -rf work/_site
	$(JEKYLL) build -s docs -d work/_site
	python tools/check_enlaces.py work/_site
