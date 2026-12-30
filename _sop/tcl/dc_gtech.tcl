# ************************* #
# Necessary DC configuraton #
# ************************* #
ude_analyze_elaborate full_ddc

compile 
write -hierarchy -format verilog -output rslt/$DESIGN.gtech.vg

quit
