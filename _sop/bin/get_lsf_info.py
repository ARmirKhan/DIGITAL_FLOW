#!/usr/bin/env python3

import subprocess
import re
import logging

class HostGroup:
    def __init__(self, line):
        self.logger = logging.getLogger("HostGroup")
        self.logger.debug("'{}'".format(line))
        (self.name, self.status, slots) = re.split(r' +', line)
        self.slots = int(slots)
        self.hosts = list()
        if self.status == "ok":
            self.GetHosts()


    def __str__(self):
        s = "{0.name} slots={0.slots}, hosts={1}".format(self, len(self.hosts))
        
        return s

    def GetHosts(self):
        cmd = ["bhosts", "-noheader", "-o", "host_name status max", "-X", self.name]
        rslt = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, check=True)
        all_hosts = re.split(r'\n', rslt.stdout)
        for host_line in all_hosts:
            if host_line:
                (hname, status, slots) = re.split(r' +', host_line)
                if status == "ok":
                    x = Host(hname, slots)
                    self.hosts.append(x)
        
        

class Host:
    def __init__(self, hname, slots):
        self.logger = logging.getLogger("Host")
        self.name = hname
        self.slots = int(slots)
        self.GetHostInfo()
            

    def __str__(self):
        s = "{0.name}: slots={0.slots} {0.nprocs}x{0.ncores}x{0.nthreads}={0.ncpus} mem={0.maxmem}G disk={0.maxtmp}M".format(self)
        return s

    def GetHostInfo(self):
        cmd = ["lshosts", "-o", "hname model nprocs ncores nthreads ncpus maxmem ndisks maxtmp", self.name]
        rslt = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, check=True)
        lines = re.split(r'\n', rslt.stdout)
        self.logger.debug(lines[1])
        info = re.split(r' +', lines[1])
        self.hname    = info[0]
        self.model    = info[1]
        self.nprocs   = int(info[2])
        self.ncores   = int(info[3])
        self.nthreads = int(info[4]) 
        self.ncpus    = int(info[5])
        self.maxmem   = int(info[6].replace("G", ""))
        self.ndisks   = int(info[7])
        self.maxtmp   = int(info[8].replace("M", ""))
    
        


if __name__ == "__main__":
    import argparse
    import teelog
    ap = argparse.ArgumentParser(parents=[teelog.AP,],
                                 add_help=True)

    args = ap.parse_args()
    teelog.Setup(args)

    cmd = ["bhosts", "-noheader", "-o", "host_name status max"]

    rslt = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, check=True)

    all_host_groups = re.split(r'\n', rslt.stdout)

    hg = list()
    for host_group in all_host_groups:
        if host_group:
            x = HostGroup(host_group)
            if x.status == "ok":
               hg.append(x) 


    with open("lsf.csv", 'w') as CSV:
        CSV.write(", ".join(["Host Group", "Num of Hosts", "Slots"]))
        CSV.write(", ")
        CSV.write(", ".join(["hname", "processor", "core/processor", "thread/core", "cpu", "slots", "memory", "ndisk", "space"]))
        CSV.write("\n")
                  
        for g in hg:
            CSV.write("{0.name}, {1}, {0.slots}\n".format(g, len(g.hosts)))
            for h in g.hosts:
                CSV.write(" , , , {0.name}, {0.nprocs}, {0.ncores}, {0.nthreads}, {0.ncpus}, {0.maxmem}, {0.ndisks}, {0.maxtmp}\n".format(h))
                
                      
