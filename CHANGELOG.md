# Changelog for dhfun2

## v2026.12.11.1 - 2026-12-11

- **Fixed**: `dh.trialfun_general` failed with "Unable to perform assignment because the size
  of the left side is 1-by-1 and the size of the right side is 2-by-1" when an align trigger
  fell into two overlapping trialmap windows (a trial ending after the next one started).
  The trigger is now assigned to the trial that started last before it. Reported, with a
  first fix, by Tim Thörner.
- **Added**: Release workflow: pushing a tag `vYYYY.MM.DD` checks the versions, runs the
  tests, packages `dhfun2.mltbx` and creates the GitHub release (see README, "Releasing").

## v2026.12.11 - 2026-12-11

- **Added**: Reading and writing of TD01 trial descriptor datasets with `createtd`,
  `writetd`, `readtd` and `gettdsize` (`DH.CREATETD`, `DH.WRITETD`, `DH.READTD` and
  `DH.GETTDSIZE`), which previously raised "Not implemented yet". This lets BrainBox's
  `mcd2daqhdf` conversion and `PPclass.trimTDR`/`writeTrialMap` run with dhfun2 (e.g. on
  Linux, where the legacy dhfun MEX file does not load).
- **Note**: `writetd` rounds double times to the nearest nanosecond, as `writeev2` does. The
  legacy dhfun truncated them, so a TD01 time and the EV02 event of the same sample could
  differ by 1 ns.
- **Fixed**: `dh.version` returned `2023.10.20` instead of the release version.

## v2026.01.19 - 2026-01-19

- **Added**: Full write support for CONT blocks with `writecont` and `writecontindex` functions
- **Added**: Complete write support for SPIKE blocks with `createspike`, `writespike`, `writespikecluster`, and `writespikeindex` functions
- **Added**: Writing WAVELET data including `createwavelet`, `writewavelet`, and `writewaveletindex` functions
- **Added**: Writing events with `createev2` and `writeev2` functions for EV02 datasets
- **Added**: Writing of trial maps with `settrialmap` function for TRIALMAP datasets
- **Added**: Operation logging functionality in `dh.close` for tracking file modifications
- **Added**: `createfile` function to generate minimal valid DAQ-HDF5 files with required attributes
- **Added**: `createoperation` function for creating operation log entries
- **Added**: `forceDelete` option to `dh.open` for automatic file deletion without confirmation when opened with `'w'`
- **Added**: DAQ-HDF5 specification document (`doc/spec.md`) including a new section on WAVELET data
- **Fixed**: Allow CONT id equal to 0
- **Fixed**: Added try/catch for closing HDF5 groups to prevent errors
- **Fixed**: Test dependencies issues 

## v2025.01.21 - 2025-01-21

- **Fixed**: The indices returned by `readcontindex` and `readwaveletindex` were given out
  zero-based (as stored in the HDF5 file) and not one-based (as in dhfun version 1 and 
  promised in the documentation).

## v2023.10.19 - 2023-10-19

- **Added**: `dh.ft_read_cont` for reading continuous data from `CONT` blocks as Fieldtrip
  `ft_datatype_raw` including event triggers and trial information.

## v2023.07.11 - 2023-07-11

- Initial release of `dhfun2` providing functions for reading DH5 files and an API that can
  act as a drop-in replacement for the legacy `dhfun`.
