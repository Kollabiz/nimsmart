import internal/ioctl, internal/nvmeparse, posix, std/strformat

export NvmeSmartData
# NvmeSmartData BigInt getters
export dataRead, dataWritten, hostReads, hostWrites, busyTime, powerCycles
export powerOnHours, unsafeShutdowns, mediaErrors, errorLogEntries

## A simple library for reading SMART data
##
## Important: this library is only intended for use on POSIX systems and
## requires root priveleges as raw I/O is root-only

proc readNvmeSmartData*(deviceFd: cint): NvmeSmartData
  {.raises: [IOError], tags: [ReadIOEffect].}  =
  ## Returns SMART data reported by the NVMe block device under the `deviceFd` file descriptor
  ##
  ## Intended to be used with posix.open or File.getFileHandle
  ##
  ## Requires root priveleges
  let smartData = readRawNvmeSmartData(deviceFd)
  return castNvmeSmartData(smartData)

proc readNvmeSmartData*(device: File): NvmeSmartData
  {.raises: [IOError], tags: [ReadIOEffect].} =
  ## Returns SMART data reported by the NVMe block `device`
  ##
  ## Requires root priveleges
  return readNvmeSmartData(device.getFileHandle)

proc readNvmeSmartData*(device: string="/dev/nvme0"): NvmeSmartData
  {.raises: [IOError], tags: [ReadIOEffect].} =
  ## Opens an NVMe block `device` file and returns the SMART data it reported
  ##
  ## An example `device` string: "/dev/nvme0"
  ##
  ## Requires root priveleges
  let fd = posix.open(device, O_RDONLY)
  if fd < 0:
    raise newException(IOError, fmt"could not open device {device}")
  defer: discard fd.close()
  return readNvmeSmartData(fd)
