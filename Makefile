#
# Copyright (c) 2021 Western Digital Corporation or its affiliates.
#

#
# Here, we use yarn instead of npm to build the site etc.
# Check that yarn is installed.
#
ifneq ($(shell which yarn 2> /dev/null),)
YARN := $(shell which yarn)
else
$(error "yarn is not installed")
endif

all: build

upgrade:
	@echo "Upgrading packages"
	@${YARN} upgrade --latest

dependencies:
	@echo "Checking dependencies"
	@${YARN} install --frozen-lockfile

build: dependencies
	@echo "Building site"
	@${YARN} build

serve:
ifeq ($(shell ls -d build 2> /dev/null),)
	@make -s all
endif
	@echo "Starting local server"
	@${YARN} serve --host 0.0.0.0 --port 3000

clean:
	@echo "Cleaning site"
	@rm -rf build

help:
	@echo "make all"
	@echo "    Build the site"
	@echo "make serve"
	@echo "    Build the site and serve locally on http://0.0.0.0:3000"
	@echo "make clean"
	@echo "    Delete built site locally"
	@echo "make dependencies"
	@echo "    Install package dependencies (automatic when building)"
	@echo "make upgrade"
	@echo "    Upgrade package dependencies to the latest version"
