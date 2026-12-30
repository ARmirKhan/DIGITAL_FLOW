# 使用说明
# 请首先执行module load命令
# 命令格式，以SMCP为例
# make filelist module=SMCP_system_wrapper
# flow_cfg请根据需求往里面加

MAKEFLAGS += -s

# 提取setup名字
#SETUP_NAME = $(shell echo $(module) | awk -F'_' '{print $$1}' | tr A-Z a-z)
#SETUP_FILE = ./design/modulefiles/$(SETUP_NAME).setup

.PHONY: filelist


filelist:
	@echo ">> module加载: $(SETUP_FILE)"
	@echo ">> 生成filelist开始"
	(run_cmd() { "$$@"; rc=$$?; if [ $$rc -ne 0 ]; then echo "[FAIL] $$1" >> .filelist_fail.log; fi; }; \
	run_cmd make -f $(RTL_SOP_HOME)/makefile/Makefile create_dv_filelist module=$(module) flow_cfg=asic_dv & \
	run_cmd make -f $(RTL_SOP_HOME)/makefile/Makefile create_fpga_filelist module=$(module) flow_cfg=fpga & \
	run_cmd make -f $(RTL_SOP_HOME)/makefile/Makefile create_syn_filelist module=$(module) flow_cfg=asic_syn & \
	run_cmd make -f $(RTL_SOP_HOME)/makefile/Makefile create_emu_filelist module=$(module) flow_cfg=emu & \
	wait; \
	if [ -s .filelist_fail.log ]; then cat .filelist_fail.log; rm .filelist_fail.log; false; fi; \
	echo ">> 全部命令执行完成"; \
	)



