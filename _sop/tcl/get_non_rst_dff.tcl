proc get_non_rst_dff {} {
    get_cells -hierarchical -filter "ref_name =~ DFD* || ref_name =~ DFND* || ref_name =~ DFMD* || ref_name =~ DFMQD* || ref_name =~ DFND* || ref_name =~ DFQD* || ref_name =~ EDFD* || ref_name =~ EDFQD* || ref_name =~ SDFD* || ref_name =~ SDFND* ||  ref_name =~ SDFMD* || ref_name =~ SDFMQD* || ref_name =~ SDFND* || ref_name =~ SDFQD* || ref_name =~ SEDFD* || ref_name =~ SEDFQD*"
}
