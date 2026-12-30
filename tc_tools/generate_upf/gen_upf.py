#!usr/bin/env python3

#### This script is used to generate UPF file
import xlrd
import argparse
import sys
import os
import datetime

## Parameters
parser = argparse.ArgumentParser()
parser.add_argument('--version', '-v', default='2.1'           ,  help='Specify UPF version')
parser.add_argument('--input'  , '-i', default='power_table.xls', help='Input power table'  )
parser.add_argument('--output' , '-o', default='tile.upf'      ,  help='Output UPF file'    )
args = parser.parse_args()

## Open power spec table
if not args.input:
    sys.exit()
else:
    if os.path.exists(args.input):
        workbook = xlrd.open_workbook(args.input)
        print("\033[32mInput file is : ", args.input, "\033[0m")
    else:
        print("\033[5m\033[31mERROR!!!: Input file doesn't exist\033[0m")
        sys.exit()


## Open UPF file
file = open(args.output, "w", encoding="utf-8")
print("\033[32mOutput file is: ", args.output, "\033[0m")
print("####", datetime.datetime.now().strftime('%Y-%m-%d %H:%M:%S %A'), file=file)
print("upf_version", args.version, file=file)
print("", file=file)
## Functions
#
def handle_power_port (sheet_name):
    print("#### define power ports ####", file=file)
    power_sheet = workbook.sheet_by_name(sheet_name)
    power_sheet_row = power_sheet.nrows
    power_sheet_col = power_sheet.ncols
    counter_row =1
    while counter_row < power_sheet_row:
        counter_col =0
        power_dict = {}
        while counter_col < power_sheet_col:
            power_dict[power_sheet.cell_value(0,counter_col)]=power_sheet.cell_value(counter_row,counter_col)
            counter_col += 1
        print("create_supply_port  {:<8} {:<12} {}".format(power_dict['#PORT'], "-direction", power_dict['#DIRECTION']), file=file)
        print("create_supply_net   {:<8}".format(power_dict['#PORT']), file=file)
        print("connect_supply_net  {:<8} {:<12} {}".format(power_dict['#PORT'], "-ports", power_dict['#PORT']), file=file)
        counter_row += 1
    print("", file=file)
    return
#
def handle_logic_port (sheet_name):
    print("#### define logic ports ####", file=file)
    power_sheet = workbook.sheet_by_name(sheet_name)
    power_sheet_row = power_sheet.nrows
    power_sheet_col = power_sheet.ncols
    counter_row =1
    while counter_row < power_sheet_row:
        counter_col =0
        power_dict = {}
        while counter_col < power_sheet_col:
            power_dict[power_sheet.cell_value(0,counter_col)]=power_sheet.cell_value(counter_row,counter_col)
            counter_col += 1
        print("create_logic_port   {:<8} {:<12} {}".format(power_dict['#PORT'], "-direction", power_dict['#DIRECTION']), file=file)
        print("create_logic_net    {:<8}".format(power_dict['#NET']),  file=file)
        print("connect_logic_net   {:<8} {:<12} {}".format(power_dict['#NET'], "-ports", power_dict['#PORT']),  file=file)
        counter_row += 1
    print("", file=file)
    return
#
def handle_supply_set (sheet_name):
    print("#### define supply sets #####", file=file)
    power_sheet = workbook.sheet_by_name(sheet_name)
    power_sheet_row = power_sheet.nrows
    power_sheet_col = power_sheet.ncols
    counter_row =1
    while counter_row < power_sheet_row:
        counter_col =0
        power_dict = {}
        while counter_col < power_sheet_col:
            power_dict[power_sheet.cell_value(0,counter_col)]=power_sheet.cell_value(counter_row,counter_col)
            counter_col += 1
        print("create_supply_set  {:<10} {} {:<10} {} {} {} {} {} {:<10} {} {} {} {}".\
            format(power_dict['#NAME'], \
            "-function { power ", power_dict['#POWER'], "}", \
            "-function { ground ", power_dict['#GROUND'], "}", \
            "-function { nwell ", power_dict['#POWER'], "}", \
            "-function { pwell ", power_dict['#GROUND'], "}"), file=file)
        counter_row += 1
    print("", file=file)
    return
#
def handle_power_domain (sheet_name):
    print("#### define power domain #####", file=file)
    power_sheet = workbook.sheet_by_name(sheet_name)
    power_sheet_row = power_sheet.nrows
    power_sheet_col = power_sheet.ncols
    counter_row =1
    while counter_row < power_sheet_row:
        counter_col =0
        power_dict = {}
        while counter_col < power_sheet_col:
            power_dict[power_sheet.cell_value(0,counter_col)]=power_sheet.cell_value(counter_row,counter_col)
            counter_col += 1
        print("create_power_domain ", power_dict['#NAME'], " \\", file=file)
        print("    -supply { primary", power_dict['#PRIMARY'] ,"} \\", file=file)
        print("    -elements", power_dict['#ELEMENTS'], file=file)
        counter_row += 1
    print("", file=file)
    return
#
def handle_level_shifter (sheet_name):
    print("#### low power strategy: level shifter #####", file=file)
    power_sheet = workbook.sheet_by_name(sheet_name)
    power_sheet_row = power_sheet.nrows
    power_sheet_col = power_sheet.ncols
    counter_row =1
    while counter_row < power_sheet_row:
        counter_col =0
        power_dict = {}
        while counter_col < power_sheet_col:
            power_dict[power_sheet.cell_value(0,counter_col)]=power_sheet.cell_value(counter_row,counter_col)
            counter_col += 1
        print("set_level_shifter ", power_dict['#NAME'], " \\", file=file)
        print("    -domain ", power_dict['#DOMAIN'], " \\", file=file)
        print("    -rule ", power_dict['#RULE'], " \\", file=file)
        print("    -location ", power_dict['#LOCATION'], " \\", file=file)
        print("    -input_supply ", power_dict['#INPUT_SUPPLY'], " \\", file=file)
        print("    -output_supply ", power_dict['#OUTPUT_SUPPLY'], " \\", file=file)
        print("    -source", power_dict['#SOURCE'], " \\", file=file)
        print("    -sink", power_dict['#SINK'], " \\", file=file)
        print("    -applies_to", power_dict['#APPLIES'], file=file)
        #print("",, " \\")
        counter_row += 1
    print("", file=file)
    return
#
def handle_isolation (sheet_name):
    print("#### low power strategy: isolation #####", file=file)
    power_sheet = workbook.sheet_by_name(sheet_name)
    power_sheet_row = power_sheet.nrows
    power_sheet_col = power_sheet.ncols
    counter_row =1
    while counter_row < power_sheet_row:
        counter_col =0
        power_dict = {}
        while counter_col < power_sheet_col:
            power_dict[power_sheet.cell_value(0,counter_col)]=power_sheet.cell_value(counter_row,counter_col)
            counter_col += 1
        print("set_isolation", power_dict['#NAME'], " \\", file=file)
        print("    -domain", power_dict['#DOMAIN'], " \\", file=file)
        print("    -location", power_dict['#LOCATION'], " \\", file=file)
        print("    -source", power_dict['#SOURCE'], " \\", file=file)
        print("    -sink", power_dict['#SINK']," \\", file=file)
        print("    -isolation_supply_set", power_dict['#ISO_SUPPLY']," \\", file=file)
        print("    -isolation_signal", power_dict['#ISO_SIGNAL']," \\", file=file)
        print("    -isolation_sense", power_dict['#ISO_SENSE']," \\", file=file)
        print("    -applies_to", power_dict['#APPLIES_TO']," \\", file=file)
        print("    -clamp_value", str(power_dict['#CLAMP_VALUE']), file=file)
        counter_row += 1
    print("", file=file)
    return
#
def handle_power_switch (sheet_name):
    print("#### low power strategy: power switch #####", file=file)
    power_sheet = workbook.sheet_by_name(sheet_name)
    power_sheet_row = power_sheet.nrows
    power_sheet_col = power_sheet.ncols
    counter_row =1
    while counter_row < power_sheet_row:
        counter_col =0
        power_dict = {}
        while counter_col < power_sheet_col:
            power_dict[power_sheet.cell_value(0,counter_col)]=power_sheet.cell_value(counter_row,counter_col)
            counter_col += 1
        print("create_power_switch", power_dict['#NAME'], " \\", file=file)
        print("    -domain", power_dict['#DOMAIN'], " \\", file=file)
        print("    -input_supply_port", power_dict['#INPUT_PORT'], " \\", file=file)
        print("    -output_supply_port", power_dict['#OUTPUT_PORT'], " \\", file=file)
        print("    -control_port", power_dict['#CONTROL_PORT'], " \\", file=file)
        print("    -on_state", power_dict['#ON_STATE'], " \\", file=file)
        print("    -off_state", power_dict['#OFF_STATE'], " \\", file=file)
        print("    -ack_port", power_dict['#ACK_PORT'], file=file)
        counter_row += 1
    print("", file=file)
    return
#
def handle_retention (sheet_name):
    print("#### low power strategy: retention #####", file=file)
    power_sheet = workbook.sheet_by_name(sheet_name)
    power_sheet_row = power_sheet.nrows
    power_sheet_col = power_sheet.ncols
    counter_row =1
    while counter_row < power_sheet_row:
        counter_col =0
        power_dict = {}
        while counter_col < power_sheet_col:
            power_dict[power_sheet.cell_value(0,counter_col)]=power_sheet.cell_value(counter_row,counter_col)
            counter_col += 1
        print("", power_dict['#NAME'], " \\")
        counter_row += 1
    print("", file=file)
    return
#
def handle_use_interface_cell (sheet_name):
    print("#### use interface cell #####", file=file)
    power_sheet = workbook.sheet_by_name(sheet_name)
    power_sheet_row = power_sheet.nrows
    power_sheet_col = power_sheet.ncols
    counter_row =1
    while counter_row < power_sheet_row:
        counter_col =0
        power_dict = {}
        while counter_col < power_sheet_col:
            power_dict[power_sheet.cell_value(0,counter_col)]=power_sheet.cell_value(counter_row,counter_col)
            counter_col += 1
        print("use_interface_cell", power_dict['#NAME'], " \\", file=file)
        print("    -strategy", power_dict['#STRATEGY'], " \\", file=file)
        print("    -domain", power_dict['#DOMAIN'], " \\", file=file)
        print("    -lib_cells", power_dict['#LIB_CELLS'],file=file)
        counter_row += 1
    print("", file=file)
    return
#
def handle_map_power_switch (sheet_name):
    print("#### map power switch #####", file=file)
    power_sheet = workbook.sheet_by_name(sheet_name)
    power_sheet_row = power_sheet.nrows
    power_sheet_col = power_sheet.ncols
    counter_row =1
    while counter_row < power_sheet_row:
        counter_col =0
        power_dict = {}
        while counter_col < power_sheet_col:
            power_dict[power_sheet.cell_value(0,counter_col)]=power_sheet.cell_value(counter_row,counter_col)
            counter_col += 1
        print("map_power_switch", power_dict['#NAME'], " \\", file=file)
        print("    -domain", power_dict['#DOMAIN'], " \\", file=file)
        print("    -lib_cell", power_dict['#LIB_CELLS'], file=file)
        counter_row += 1
    print("", file=file)
    return
#
def handle_macro_connection (sheet_name):
    print("#### macro connection #####", file=file)
    power_sheet = workbook.sheet_by_name(sheet_name)
    power_sheet_row = power_sheet.nrows
    power_sheet_col = power_sheet.ncols
    counter_row =1
    while counter_row < power_sheet_row:
        counter_col =0
        power_dict = {}
        while counter_col < power_sheet_col:
            power_dict[power_sheet.cell_value(0,counter_col)]=power_sheet.cell_value(counter_row,counter_col)
            counter_col += 1
        print("connect_supply_net", power_dict['#POWER_NET'], " \\", file=file)
        print("    -elements", power_dict['#ELEMENTS']," \\", file=file)
        print("    -ports", power_dict['#PORTS']," \\", file=file)
        counter_row += 1
    print("", file=file)
    return
#
def handle_port_attribute (sheet_name):
    print("#### port attribute #####", file=file)
    power_sheet = workbook.sheet_by_name(sheet_name)
    power_sheet_row = power_sheet.nrows
    power_sheet_col = power_sheet.ncols
    counter_row =1
    while counter_row < power_sheet_row:
        counter_col =0
        power_dict = {}
        while counter_col < power_sheet_col:
            power_dict[power_sheet.cell_value(0,counter_col)]=power_sheet.cell_value(counter_row,counter_col)
            counter_col += 1
        if len(power_dict['#DRIVER'])==0:
            print("set_port_attributes  -ports ", power_dict['#PORTS'], " -receiver_supply",  power_dict['#RECEIVER'], file=file)
        elif len(power_dict['#RECEIVER'])==0:
            print("set_port_attributes  -ports ", power_dict['#PORTS'], " -driver_supply  ",  power_dict['#DRIVER'],   file=file)
        else:
            print("set_port_attributes  -ports ", power_dict['#PORTS'], " -driver_supply  ",  power_dict['#DRIVER'],  " -receiver_supply",  power_dict['#RECEIVER'], file=file)
        counter_row += 1
    print("", file=file)
    return
#
def handle_power_spec (sheet_name):
    print("#### power spec #####", file=file)
    power_sheet = workbook.sheet_by_name(sheet_name)
    power_sheet_row = power_sheet.nrows
    power_sheet_col = power_sheet.ncols
    counter_row =1
    while counter_row < power_sheet_row:
        counter_col =0
        power_dict = {}
        while counter_col < power_sheet_col:
            power_dict[power_sheet.cell_value(0,counter_col)]=power_sheet.cell_value(counter_row,counter_col)
            counter_col += 1
        if len(power_dict['#SS'])!=0:
            print("add_power_state", " \\", file=file)
            print("    -supply", power_dict['#SS'], " \\", file=file)
            if (power_dict['#END'] == 'Y'):
                print("    -state {", power_dict['#STATE'],"-supply_expr", power_dict['#SUPPLY_EXPR'], "}",       file=file)
            else:
                print("    -state {", power_dict['#STATE'],"-supply_expr", power_dict['#SUPPLY_EXPR'], "}"," \\", file=file)
        else:
            if (power_dict['#END'] == 'Y'):
                print("    -state {", power_dict['#STATE'],"-supply_expr", power_dict['#SUPPLY_EXPR'], "}",       file=file)
            else:
                print("    -state {", power_dict['#STATE'],"-supply_expr", power_dict['#SUPPLY_EXPR'], "}"," \\", file=file)
        counter_row += 1
    print("", file=file)
    return
#
def handle_power_state (sheet_name):
    print("#### power state #####", file=file)
    power_sheet = workbook.sheet_by_name(sheet_name)
    power_sheet_row = power_sheet.nrows
    power_sheet_col = power_sheet.ncols
    counter_row =1
    while counter_row < power_sheet_row:
        counter_col =0
        power_dict = {}
        while counter_col < power_sheet_col:
            power_dict[power_sheet.cell_value(0,counter_col)]=power_sheet.cell_value(counter_row,counter_col)
            counter_col += 1
        if len(power_dict['#NAME'])!=0:
            print("create_power_state_group", power_dict['#NAME'], file=file)
            print("add_power_state", power_dict['#NAME'], " \\", file=file)
            if (power_dict['#END'] == 'Y'):
                print("    -state ", power_dict['#STATE'], "{ -logic_expr", power_dict['#LOGIC_EXPR'] ,"}",      file=file)
            else:
                print("    -state ", power_dict['#STATE'], "{ -logic_expr", power_dict['#LOGIC_EXPR'] ,"}","\\", file=file)
        else:
            if (power_dict['#END'] == 'Y'):
                print("    -state ", power_dict['#STATE'], "{ -logic_expr", power_dict['#LOGIC_EXPR'] ,"}",      file=file)
            else:
                print("    -state ", power_dict['#STATE'], "{ -logic_expr", power_dict['#LOGIC_EXPR'] ,"}","\\", file=file)
        counter_row += 1
    print("", file=file)
    return
#


# Get the number of all sheets
sheet_num = workbook.nsheets
# search all sheets
counter = 0
while counter < sheet_num:
    sheet = workbook.sheet_by_index(counter)
    sheet_name = sheet.name
    #print("sheet name",sheet_name)
    match sheet.name:
        case "Power Port":
            #print("-------Find power port sheet---------")
            handle_power_port(sheet_name)
        case "Logic Port":
            #print("-------Find logic port sheet---------")
            handle_logic_port(sheet_name)
        case "Supply Set":
            #print("-------Find supply set sheet---------")
            handle_supply_set(sheet_name)
        case "Power Domain":
            #print("-------Find power domain sheet---------")
            handle_power_domain(sheet_name)
        case "Level Shifter":
            #print("-------Find level shifter sheet---------")
            handle_level_shifter(sheet_name)
        case "Isolation":
            #print("-------Find isolation sheet---------")
            handle_isolation(sheet_name)
        case "Power Switch":
            #print("-------Find power switch sheet---------")
            handle_power_switch(sheet_name)
        case "Use Interface Cell":
            #print("-------Find use interface cell sheet---------")
            handle_use_interface_cell(sheet_name)
        case "Map Power Switch":
            #print("-------Find map power switch sheet---------")
            handle_map_power_switch(sheet_name)
        case "Macro Connection":
            #print("-------Find macro connection sheet---------")
            handle_macro_connection(sheet_name)
        case "Port Attribute":
            #print("-------Find port attribute sheet---------")
            handle_port_attribute(sheet_name)
        case "Power Spec":
            #print("-------Find power spec sheet---------")
            handle_power_spec(sheet_name)
        case "Power State":
            #print("-------Find power state sheet---------")
            handle_power_state(sheet_name)
    counter += 1
print("\033[32mUPF is generated!\033[0m")
file.close()

