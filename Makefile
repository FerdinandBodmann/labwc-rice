.PHONY: install uninstall help backup

# Default target
help:
	@echo "Ultimate MangoWM Rice - Make Targets"
	@echo ""
	@echo "  install   - Install rice configuration (backs up existing configs)"
	@echo "  uninstall - Remove installed symlinks"
	@echo "  backup    - Create backup of current configs"
	@echo "  help      - Show this help message"

# Install rice
install:
	@./install.sh

# Uninstall rice (remove symlinks only)
uninstall:
	@echo "=== Uninstalling Ultimate MangoWM Rice ==="
	@echo "Removing Mango symlinks..."
	@rm -f $(HOME)/.config/mango/config.conf \
		$(HOME)/.config/mango/env.conf \
		$(HOME)/.config/mango/theme.conf \
		$(HOME)/.config/mango/input.conf \
		$(HOME)/.config/mango/layout.conf \
		$(HOME)/.config/mango/rules.conf \
		$(HOME)/.config/mango/bind.conf \
		$(HOME)/.config/mango/autostart.conf \
		$(HOME)/.config/mango/autostart.sh \
		$(HOME)/.config/mango/autostart.d
	@rmdir $(HOME)/.config/mango 2>/dev/null || true
	@echo "Removing companion symlinks..."
	@rm -f $(HOME)/.config/waybar $(HOME)/.config/rofi $(HOME)/.config/fuzzel \
		$(HOME)/.config/swaylock $(HOME)/.config/wlogout $(HOME)/.config/mako
	@rm -f $(HOME)/.config/xdg-desktop-portal/mango-portals.conf
	@for script in $(wildcard scripts/*.sh); do \
		script_name=$$(basename $$script .sh); \
		rm -f $(HOME)/.local/bin/$$script_name; \
	done
	@echo "Uninstall complete. Config directories can be restored from backups."
	@echo "Backup locations: $(HOME)/.config.bak.*"

# Create backup
backup:
	@timestamp=$$(date +%Y%m%d_%H%M%S); \
	backup_dir=$(HOME)/.config.bak.$$timestamp; \
	echo "Creating backup in $$backup_dir"; \
	mkdir -p $$backup_dir; \
	for cfg in mango waybar rofi fuzzel swaylock wlogout mako; do \
		if [ -e $(HOME)/.config/$$cfg ]; then \
			cp -r $(HOME)/.config/$$cfg $$backup_dir/ 2>/dev/null && echo "Backed up $$cfg"; \
		fi \
	done
