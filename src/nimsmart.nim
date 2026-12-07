import internal/ioctl, internal/nvmeparse, posix, std/strformat

export NVMeSmartData
export dataRead, dataWritten, hostReads, hostWrites, busyTime, powerCycles
export powerOnHours, unsafeShutdowns, mediaErrors, errorLogEntries

## A simple library for reading SMART data
##
## Important: this library is only intended for use on POSIX systems and
## requires root priveleges as raw I/O is root-only

proc readNvmeSmartData*(deviceFd: cint): NvmeSmartData =
  ## readNvmeSmartData overalod that reads smart data of an NVMe drive whose
  ## low-level file descriptor was provided
  ## You should use this with either posix.open or File.getFileHandle
  ##
  ## Args:
  ##     deviceFd: cint - low-level file descriptor of the drive
  ## Returns:
  ##     NvmeSmartData - smart data structure
  let smartData = readRawNvmeSmartData(deviceFd)
  return castNvmeSmartData(smartData)

proc readNvmeSmartData*(device: File): NvmeSmartData =
  ## readNvmeSmartData overalod that reads smart data of an NVMe drive whose
  ## File wrapper was provided. Make sure that the file is opened with
  ## fmRead, fmReadWrite or fmReadWriteExisting
  ##
  ## Args:
  ##     device: File
  ## Returns:
  ##     NvmeSmartData - smart data structure
  ##
  ## Note: internally, this proc extracts the low-level file descriptor and
  ## uses it with a readNvmeSmartData overload that accepts those
  return readNvmeSmartData(device.getFileHandle)

proc readNvmeSmartData*(device: string="/dev/nvme0"): NvmeSmartData =
  ## readNvmeSmartData overalod that reads smart data of an NVMe drive whose
  ## POSIX path was provided
  ##
  ## Args:
  ##     device: string - the device path (for example, "/dev/nvme0")
  ## Returns:
  ##     NvmeSmartData - smart data structure
  let fd = posix.open(device, O_RDONLY)
  if fd < 0:
    raise newException(IOError, fmt"could not open device {device}")
  defer: discard fd.close()
  return readNvmeSmartData(fd)
