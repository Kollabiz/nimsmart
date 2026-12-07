# nimsmart
A tiny library for reading SMART data, written in Nim.

Usage example:
```nim
import nimsmart, std/strformat

# Read SMART data of an NVMe drive
let smartData: NvmeSmartData = readNvmeSmartData("/dev/nvme0")
echo fmt"Drive temperature: {smartData.compositeTemperature}"
echo fmt"Data written: {$smartData.dataWritten}" # a BigInt getter, since data_written is uint128
echo fmt"Power cycles: {$smartData.powerCycles}" # also a BigInt getter
```

Only works on POSIX systems and requires root privileges, since raw I/O is root-only.

## Dependencies:
- [BigInts](https://github.com/nim-lang/bigints)