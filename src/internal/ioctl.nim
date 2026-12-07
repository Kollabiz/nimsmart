# IOCTL bindings
import posix, std/strformat

proc ioctl*(fd: cint, request: culong): cint {.importc, header: "<sys/ioctl.h>", varargs.}

# Some constants
const
  HDIO_DRIVE_CMD = 0x031F'u64
  NVME_ADMIN_CMD = 0xC0484E41'u64
  IOCTL_SMART_CMD = 0xB0'u8
  IOCTL_READ_CMD = 0xD0'u8


# NVMe specific stuff

type NVMePassthroughCmd* {.packed.} = object
  opcode, flags: uint8
  rsvd1: uint16
  nsid: uint32
  cdw2, cdw3: uint32
  metadata, buffAddr: uint64
  metadataLen, dataLen, cdw10: uint32
  cdw11, cdw12, cdw13, cdw14, cdw15, timeout_ns, res: uint32

proc readRawNvmeSmartData*(device: cint): array[512, byte] =
  assert(sizeof(result) == 512)
  let numd = uint32(sizeof(result) / 4 - 1)
  # Try to open the device
  let cmd = NVMePassthroughCmd(
    opcode:0x02,
    cdw10:0x02'u32 or (numd shl 16),
    buffAddr: cast[uint64](addr result[0]),
    dataLen: uint32(sizeof(result))
  )
  let code = ioctl(device, NVME_ADMIN_CMD, addr cmd)
  if code < 0:
    raise newException(CatchableError, fmt"ioctl failed")

