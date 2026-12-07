STOW     := stow
PACKAGES := brew fish kitty nvim starship
PIXI_BIN := $(HOME)/.pixi/bin/pixi

.DEFAULT_GOAL := all

all: link pixi

link:
	$(STOW) $(PACKAGES)
	$(STOW) --no-folding pixi

unlink:
	$(STOW) -D $(PACKAGES)
	$(STOW) -D pixi

restow:
	$(STOW) -R $(PACKAGES)
	$(STOW) -R --no-folding pixi

adopt:
	$(STOW) --adopt $(PACKAGES)
	$(STOW) --adopt --no-folding pixi

status:
	$(STOW) -n $(PACKAGES)
	$(STOW) -n --no-folding pixi

pixi:
	@if ! command -v pixi >/dev/null 2>&1 && [ ! -x "$(PIXI_BIN)" ]; then \
		curl -fsSL https://pixi.sh/install.sh | PIXI_NO_PATH_UPDATE=1 sh; \
	fi
	@PIXI=$$(command -v pixi || echo "$(PIXI_BIN)"); \
	"$$PIXI" global sync

clean: unlink

.PHONY: all link unlink restow adopt status pixi clean
