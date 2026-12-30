# temporary disable "Can't find lib_cells matching"
set_app_var check_error_list [lremove "$check_error_list" UID-109]

# Latch]
set_dont_use [get_lib_cell */LH*]
set_dont_use [get_lib_cell */LN*]

# Delay Cell]
set_dont_use [get_lib_cell */DEL*]

# Clock Buffer]
set_dont_use [get_lib_cell */CK*]
set_dont_use [get_lib_cell */DCCKB*]
set_dont_use [get_lib_cell */DCCKN*]

# Bus Holder]
set_dont_use [get_lib_cell */BHD*]
set_dont_use [get_lib_cell */BUFT**]

# Antenna Diode]
set_dont_use [get_lib_cell */ANTENNA*]

# Tie-high / Tie-low cell]
set_dont_use [get_lib_cell */TIEH*]
set_dont_use [get_lib_cell */TIEL*]

#  Filler Cell for Core]
#set_dont_use [get_lib_cell */FILL*]
set_dont_use [get_lib_cell */DF*]
set_dont_use [get_lib_cell */EDF*]

# Decoupling Cell Made of I/O Devices]
set_dont_use [get_lib_cell */OD*CAP*]

# Decoupling Cell Made of Core Devices]
set_dont_use [get_lib_cell */DCAP*]

# small cell]
set_dont_use [get_lib_cell */*D0*]

# bigcell cell]
set_dont_use [get_lib_cell */*D24*]
set_dont_use [get_lib_cell */*D32*]

# ECO Cell]
set_dont_use [get_lib_cell */G*]
set_dont_use [get_lib_cell */*DF*OPT*]

set_dont_use [get_lib_cell */*D0BWP*]
#set_dont_use [get_lib_cell */*D1BWP*]
#set_dont_use [get_lib_cell */*D1P*BWP*]
#set_dont_use [get_lib_cell */*D2P*BWP*]
#set_dont_use [get_lib_cell */AOI*]
#set_dont_use [get_lib_cell */IAO*]
#set_dont_use [get_lib_cell */OR*]
set_dont_use [get_lib_cell */AO222D*BWP*]
set_dont_use [get_lib_cell */AO221D*BWP*]
set_dont_use [get_lib_cell */AO211D*BWP*]
set_dont_use [get_lib_cell */RCI*]
set_dont_use [get_lib_cell */*D2?BWP*]
set_dont_use [get_lib_cells */DEL*BWP*]
set_dont_use [get_lib_cells */CK*]
set_dont_use [get_lib_cells */XNR*BWP* ]
set_dont_use [get_lib_cells */FA1*BWP* ]
set_dont_use [get_lib_cells */HA1*BWP* ]
#set_dont_use [get_lib_cells */FCI*BWP* ]
set_dont_use [get_lib_cells */XOR*BWP* ]
#set_dont_use [get_lib_cells */HCOSCIN*BWP*]
set_dont_use [get_lib_cells */LHCND*BWP*]
#set_dont_use [get_lib_cells */BMLD*BWP*]
set_dont_use [get_lib_cells */MOAI22D*BWP*]
#set_dont_use [get_lib_cells */FCSICIND*BWP*]
#set_dont_use [get_lib_cells */FICIND*BWP*]
#set_dont_use [get_lib_cells */CMPE42D*BWP*]
#set_dont_use [get_lib_cells */LHCSNDD*BWP*]
#set_dont_use [get_lib_cells */LNCSNDD*BWP*]

set_dont_use [ get_lib_cells */AO221*BWP* ]
set_dont_use [ get_lib_cells */MAOI222*BWP* ]
set_dont_use [ get_lib_cells */MAOI22*BWP* ]
set_dont_use [ get_lib_cells */MOAI22*BWP* ]
set_dont_use [ get_lib_cells */AO32*BWP* ]
set_dont_use [ get_lib_cells */AO222*BWP* ]
set_dont_use [ get_lib_cells */AO33*BWP* ]
set_dont_use [ get_lib_cells */AOI222*BWP* ]
set_dont_use [ get_lib_cells */AOI222X*BWP* ]
set_dont_use [ get_lib_cells */AOI33*BWP* ]
set_dont_use [ get_lib_cells */AOI33X*BWP* ]
set_dont_use [ get_lib_cells */OA222*BWP* ]
set_dont_use [ get_lib_cells */OA33*BWP* ]
set_dont_use [ get_lib_cells */OAI222*BWP* ]
set_dont_use [ get_lib_cells */OAI222X*BWP* ]
set_dont_use [ get_lib_cells */OAI33*BWP* ]
set_dont_use [ get_lib_cells */OAI33X*BWP* ]
set_dont_use [ get_lib_cells */INR3*BWP* ]



lappend check_error_list UID-109
