ifneq ($(filter vc_lp,$(MAKECMDGOALS)),)
enable_upf=1
endif

ifeq ($(filter lp_check_stage,$(MAKECMDGOALS)),)
lp_check_stage = rtl
endif

ifeq ($(filter lp_check_point,$(MAKECMDGOALS)),)
lp_check_point = lp
endif

mapi_strong_dep_en = 1
