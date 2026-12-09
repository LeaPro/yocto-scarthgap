SHELL:=/bin/bash
.PHONY: help sdk

BUILD_DIR=$(realpath .)
LEA_DIR=$(realpath ../..)
YOCTO_DIR=${LEA_DIR}/yocto-scarthgap
WEBSOCKETAPI_DIR=${LEA_DIR}/WebsocketAPI
REMY_DIR=${LEA_DIR}/Remora

YOCTO_IMAGE=core-image-minimal
KERNEL_RECIPE=virtual/kernel

SDK_SETUP_DIR:=$(realpath $(BUILD_DIR)/..)/sdk/remy
SDK_SETUP_TARGET:=$(SDK_SETUP_DIR)/.dummy-target

SDK_INSTALLER_DIR:=$(realpath $(BUILD_DIR))/deploy-ti/sdk
SDK_INSTALLER_ARCHIVE:=$(BUILD_DIR)/sdk-installer.tar.bz2

TOOLCHAIN_SETUP:=$(realpath ${SDK_SETUP_DIR}/environment-setup-aarch64-oe-linux)

TMP_RCFILE:=$(shell mktemp)

REQUESTED_GOALS:=$(if $(MAKECMDGOALS),$(MAKECMDGOALS),all)
HOST_SAFE_GOALS:=help print-%

ifneq ($(filter-out $(HOST_SAFE_GOALS),$(REQUESTED_GOALS)),)
ifeq ($(LEA_YOCTO_SCARTHGAP_CONTAINER),)
$(error This Makefile must be run inside the Docker container. Use ./docker-run first)
endif
endif

SUBDIR_TARGETS:=application-server gpioTool fpgaTool kvsTool ipcTool stm32flash FPGA DSP slotIO
ACTIVE_SUBDIR_TARGET:=$(firstword $(filter $(SUBDIR_TARGETS),$(MAKECMDGOALS)))
EXTRA_SUBDIR_GOALS:=$(if $(ACTIVE_SUBDIR_TARGET),$(filter-out $(ACTIVE_SUBDIR_TARGET),$(MAKECMDGOALS)),)

ifneq ($(EXTRA_SUBDIR_GOALS),)
.PHONY: $(EXTRA_SUBDIR_GOALS)
$(EXTRA_SUBDIR_GOALS):
	@:
endif

all: u-boot application-server gpioTool fpgaTool kvsTool ipcTool stm32flash FPGA image
#all: u-boot application-server gpioTool fpgaTool kvsTool ipcTool stm32flash FPGA DSP image

sdk: $(SDK_SETUP_TARGET)

$(SDK_SETUP_TARGET): $(SDK_INSTALLER_ARCHIVE)
	$(firstword $(wildcard $(SDK_INSTALLER_DIR)/*.sh)) -y -d $(SDK_SETUP_DIR)
	touch $(SDK_SETUP_TARGET)

$(SDK_INSTALLER_ARCHIVE):
	cd ${YOCTO_DIR} && \
	export DISABLE_CUSTOM_SERVICE_BINARIES=1 && \
	export BB_ENV_PASSTHROUGH_ADDITIONS="$$BB_ENV_PASSTHROUGH_ADDITIONS DISABLE_CUSTOM_SERVICE_BINARIES" && \
	source poky/oe-init-build-env $(BUILD_DIR) && \
	DISABLE_CUSTOM_SERVICE_BINARIES=1 bitbake $(YOCTO_IMAGE) -c populate_sdk && \
	cd $(SDK_INSTALLER_DIR) && \
	tar -cjf $(SDK_INSTALLER_ARCHIVE) --exclude=*.tar.bz2 *

u-boot:
	@echo building $@
	cd ${LEA_DIR}/u-boot && ./build_lea_remy.sh
	@cp --update ${LEA_DIR}/u-boot/lea_remy/{tiboot3.bin,tispl.bin,u-boot.img} ${YOCTO_DIR}/meta-lea-remy/recipes-core/sftp-monitor-service/files

application-server:
	@echo building $@
	@source ${TOOLCHAIN_SETUP} && $(MAKE) --directory=${REMY_DIR}/application-server $(EXTRA_SUBDIR_GOALS)
	@if [[ -z "$(EXTRA_SUBDIR_GOALS)" ]]; then cp --update ${REMY_DIR}/application-server/obj/application-server ${YOCTO_DIR}/meta-lea-remy/recipes-core/application-server-service/files; fi

gpioTool:
	@echo building $@
	@source ${TOOLCHAIN_SETUP} && $(MAKE) --directory=${REMY_DIR}/application-server/$@ $(EXTRA_SUBDIR_GOALS)
	@if [[ -z "$(EXTRA_SUBDIR_GOALS)" ]]; then cp --update ${REMY_DIR}/application-server/$@/obj/$@ ${YOCTO_DIR}/meta-lea-remy/recipes-core/application-server-service/files; fi

fpgaTool:
	@echo building $@
	@source ${TOOLCHAIN_SETUP} && $(MAKE) --directory=${REMY_DIR}/application-server/$@ $(EXTRA_SUBDIR_GOALS)
	@if [[ -z "$(EXTRA_SUBDIR_GOALS)" ]]; then cp --update ${REMY_DIR}/application-server/$@/obj/$@ ${YOCTO_DIR}/meta-lea-remy/recipes-core/application-server-service/files; fi

dspTool:
	@echo building $@
	@source ${TOOLCHAIN_SETUP} && $(MAKE) --directory=${REMY_DIR}/application-server/$@ $(EXTRA_SUBDIR_GOALS)
	@if [[ -z "$(EXTRA_SUBDIR_GOALS)" ]]; then cp --update ${REMY_DIR}/application-server/$@/obj/$@ ${YOCTO_DIR}/meta-lea-remy/recipes-core/application-server-service/files; fi

kvsTool:
	@echo building $@
	@source ${TOOLCHAIN_SETUP} && $(MAKE) --directory=${WEBSOCKETAPI_DIR}/kvsTool $(EXTRA_SUBDIR_GOALS)
	@if [[ -z "$(EXTRA_SUBDIR_GOALS)" ]]; then cp --update ${WEBSOCKETAPI_DIR}/kvsTool/obj/kvsTool ${YOCTO_DIR}/meta-lea-remy/recipes-core/application-server-service/files; fi

ipcTool:
	@echo building $@
	@source ${TOOLCHAIN_SETUP} && $(MAKE) --directory=${WEBSOCKETAPI_DIR}/ipcTool $(EXTRA_SUBDIR_GOALS)
	@if [[ -z "$(EXTRA_SUBDIR_GOALS)" ]]; then cp --update ${WEBSOCKETAPI_DIR}/ipcTool/obj/ipcTool ${YOCTO_DIR}/meta-lea-remy/recipes-core/application-server-service/files; fi

stm32flash:
	@echo building $@
	@source ${TOOLCHAIN_SETUP} && $(MAKE) --directory=${WEBSOCKETAPI_DIR}/stm32flash $(EXTRA_SUBDIR_GOALS)
	@if [[ -z "$(EXTRA_SUBDIR_GOALS)" ]]; then cp --update ${WEBSOCKETAPI_DIR}/stm32flash/stm32flash ${YOCTO_DIR}/meta-lea-remy/recipes-core/application-server-service/files; fi

slotIO:
	@echo building $@
	@$(MAKE) --directory=${REMY_DIR}/$@ $(EXTRA_SUBDIR_GOALS)
	@if [[ -z "$(EXTRA_SUBDIR_GOALS)" ]]; then cp --update ${REMY_DIR}/slotIO/obj/slotIO.zip ${YOCTO_DIR}/meta-lea-remy/recipes-core/application-server-service/files; fi
	
FPGA:
	@echo building $@
	@PATH=$(QUARTUS_PATH):$$PATH && $(MAKE) --directory=${REMY_DIR}/$@ $(EXTRA_SUBDIR_GOALS)
	@if [[ -z "$(EXTRA_SUBDIR_GOALS)" ]]; then cp --update ${REMY_DIR}/$@/output_files/fpga.zip ${YOCTO_DIR}/meta-lea-remy/recipes-core/application-server-service/files; fi

DSP:
	@echo building $@
	# note:  on linux cces returns bogus exit code 4 when the build succeeds but 'Failed to regenerate sources' due to a hard-coded check for the Windows-specific file, SourceGen.exe
	( cd ${REMY_DIR}/dspCode && rm -rf RemyDsp/Release-Linux && rm -rf /tmp/remy-dsp-workspace && /opt/analog/cces/2.10.1/Eclipse/cces -application com.analog.crosscore.headlesstools -noSplash -data /tmp/remy-dsp-workspace -project RemyDsp -regensrc -cleanBuild Release-Linux || [ $$? -eq 4 ] )
	( cd ${REMY_DIR}/dspCode/RemyDsp && xsltproc --novalid linker_map_ss1.xsl Release-Linux/RemyDsp.map.xml > Release-Linux/RemyDsp.map.html && echo '<link rel="stylesheet" href="../dark.css">' >> Release-Linux/RemyDsp.map.html )
	@cp --update ${REMY_DIR}/dspCode/RemyDsp/Release-Linux/RemyDsp.ldr ${YOCTO_DIR}/meta-lea-remy/recipes-core/application-server-service/files

DSP-fast:
	@echo building $@
	( cd ${REMY_DIR}/dspCode && /opt/analog/cces/2.10.1/Eclipse/cces -application com.analog.crosscore.headlesstools -noSplash -data /tmp/remy-dsp-workspace -project RemyDsp -build Release-Linux )
	( cd ${REMY_DIR}/dspCode/RemyDsp && xsltproc --novalid linker_map_ss1.xsl Release-Linux/RemyDsp.map.xml > Release-Linux/RemyDsp.map.html && echo '<link rel="stylesheet" href="../dark.css">' >> Release-Linux/RemyDsp.map.html )
	@cp --update ${REMY_DIR}/dspCode/RemyDsp/Release-Linux/RemyDsp.ldr ${YOCTO_DIR}/meta-lea-remy/recipes-core/application-server-service/files

image-quick: dtb
	@echo building $@
	cd ${YOCTO_DIR} && source poky/oe-init-build-env $(BUILD_DIR) && bitbake $(YOCTO_IMAGE)
	mkdir -p ${BUILD_DIR}/postBuild/images
	@cp $(BUILD_DIR)/deploy-ti/images/lea-remy/core-image-minimal-lea-remy.rootfs.tar.xz ${BUILD_DIR}/postBuild/images

image: FPGA DSP application-server gpioTool fpgaTool kvsTool ipcTool stm32flash slotIO image-quick

kernel:
	@echo building $@
	cd ${YOCTO_DIR} && source poky/oe-init-build-env $(BUILD_DIR) && bitbake $(KERNEL_RECIPE)

dtb:
	@echo building $@
	cd ${YOCTO_DIR} && source poky/oe-init-build-env $(BUILD_DIR) && bitbake $(KERNEL_RECIPE) -f -c rebuild_dtb && bitbake $(KERNEL_RECIPE) -f -c deploy

bitbake-shell:
	@echo 'PS1=$$PS1\<bitbake-shell\>$$\ ' > $(TMP_RCFILE)
	@cd ${YOCTO_DIR} && source poky/oe-init-build-env $(BUILD_DIR) && bash --rcfile $(TMP_RCFILE) -i

sdk-shell:
	@cp ${TOOLCHAIN_SETUP} $(TMP_RCFILE)
	@echo 'PS1=$$PS1\<sdk-shell\>$$' >> $(TMP_RCFILE)
	@bash --rcfile $(TMP_RCFILE) -i

# target to print variables; invoked with 'make print-VariableName'
print-%:
	@echo $* = $($*)
	
help:
	@echo "available targets:"
	@echo "  sdk"
	@echo "  u-boot"
	@echo "  application-server"
	@echo "  gpioTool"
	@echo "  fpgaTool"
	@echo "  kvsTool"
	@echo "  ipcTool"
	@echo "  stm32flash"
	@echo "  slotIO"
	@echo "  FPGA"
	@echo "  DSP"
	@echo "  DSP-fast"
	@echo "  image (kernel + device tree binary + rootfs)"
	@echo "  kernel (incremental kernel build)"
	@echo "  dtb (DTB-only kernel task)"
	@echo "  bitbake-shell"
	@echo "  sdk-shell"
