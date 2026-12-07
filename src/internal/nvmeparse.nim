# Parser for NVMe SMART data
import bigints

type NvmeSmartData* {.packed.} = object
  ## An object that holds SMART data reported by an NVMe drive.
  ## Contains the fields found in the corresponding ioctl struct.
  ##
  ## As some fields are uint128, there are BigInt getters. You still can
  ## get the uint64 parts via the *Hi and *Lo fields.
  criticalWarningMask*: uint8    ## critical_warning
  compositeTemperature*: uint16  ## temperature
  availableSpare*: uint8         ## avail_spare
  spareThreshold*: uint8         ## spare_thresh
  wearEstimate*: uint8           ## percent_used
  critWarningSummary*: uint8     ## endu_grp_crit_warn_sumry
  rsvd7*: array[25, byte]
  dataReadLo*: uint64            ## data_units_read
  dataReadHi*: uint64
  dataWrittenLo*: uint64         ## data units written
  dataWrittenHi*: uint64
  hostReadsLo*: uint64           ## host_reads
  hostReadsHi*: uint64
  hostWritesLo*: uint64          ## host_writes
  hostWritesHi*: uint64
  busyTimeLo*: uint64            ## ctrl_busy_time
  busyTimeHi*: uint64
  powerCyclesLo*: uint64         ## power_cycles
  powerCyclesHi*: uint64
  powerOnHoursLo*: uint64        ## power_on_hours
  powerOnHoursHi*: uint64
  unsafeShutdownsLo*: uint64     ## unsafe_shutdowns
  unsafeShutdownsHi*: uint64
  mediaErrorsLo*: uint64         ## media_errors
  mediaErrorsHi*: uint64
  errorLogEntriesLo*: uint64     ## num_err_log_entries
  errorLogEntriesHi*: uint64
  warnTempTime*: uint32          ## warning_temp_time
  critTempTime*: uint32          ## critical_comp_time
  tempSensors*: array[8, uint16] ## temp_sensor
  temp1TransCount*: uint32       ## thm_temp1_trans_count
  temp2TransCount*: uint32       ## thm_temp2_trans_count
  temp1TotalTime*: uint32        ## thm_temp1_total_time
  temp2TotalTime*: uint32        ## thm_temp2_total_time
  rsvd232*: array[280, byte]


proc castNvmeSmartData*(buffer: array[512, byte]): NvmeSmartData =
  result = cast[NVMeSmartData](buffer)


# Some getter funcs for convenience
template makeBigIntGetter(field: untyped) =
  func `field`*(self: NvmeSmartData): BigInt =
    self.`field "Lo"`.initBigInt() or (self.`field "Hi"`.initBigInt() shl 64)

makeBigIntGetter(dataRead)
makeBigIntGetter(dataWritten)
makeBigIntGetter(hostReads)
makeBigIntGetter(hostWrites)
makeBigIntGetter(busyTime)
makeBigIntGetter(powerCycles)
makeBigIntGetter(powerOnHours)
makeBigIntGetter(unsafeShutdowns)
makeBigIntGetter(mediaErrors)
makeBigIntGetter(errorLogEntries)
