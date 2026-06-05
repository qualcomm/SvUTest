.PHONY: install

INSTALL_DIR ?= $(HOME)/SvUTest

install:
	@echo "Installing to $(INSTALL_DIR)"
	cd doc      && find . -type f -exec install -m 640 -D {} $(INSTALL_DIR)/doc/{} \;
	cd examples && find . -type f -exec install -m 640 -D {} $(INSTALL_DIR)/examples/{} \;
	cd src      && find . -type f -exec install -m 640 -D {} $(INSTALL_DIR)/src/{} \;
	install -m 640 -D .gitignore $(INSTALL_DIR)/.gitignore
	install -m 640 -D CODE-OF-CONDUCT.md $(INSTALL_DIR)/CODE-OF-CONDUCT.md
	install -m 640 -D CONTRIBUTING.md $(INSTALL_DIR)/CONTRIBUTING.md
	install -m 640 -D LICENSE.txt $(INSTALL_DIR)/LICENSE.txt
	install -m 640 -D README.md $(INSTALL_DIR)/README.md
	install -m 640 -D SECURITY.md $(INSTALL_DIR)/SECURITY.md
	find $(INSTALL_DIR) -type d -exec chmod 750 {} \;
