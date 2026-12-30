# Verified case: DiagTrack startup failure — 30 December 2026

## Problem
**Observed:** Windows Insider build 26340, Feedback Hub version 2.2611.203.0. Optional diagnostic data and Diagnostic Data Viewing were enabled; DiagTrack remained START_PENDING, checkpoint 1, wait hint 3000 ms. Earlier Feedback Hub native operations returned HRESULT 0x800706D9. Historical October evidence showed ServiceMain return after 0.448 ms and unloading of the DLL while SCM still reported START_PENDING.

## Controlled investigation
**Observed:** The baseline restart was authorized and bounded to the verified isolated, own-process DiagTrack service host. Two ETW sessions captured SCM and kernel system calls. The fresh pre-fix capture recorded ServiceMain start at SCM-relative 993051 µs, return at 993227 µs and DLL unload at 993228 µs. In the corresponding kernel interval, the third successive NtSetInformationProcess call (thread 48104) returned STATUS_ACCESS_DENIED (0xC0000022). The exact kernel export RVA 0xADF430 was matched using the independently recorded image base and PE checksum/timestamp matching the trace (absolute runtime kernel addresses omitted from the distribution). The kernel binary hash is included.

**Inferred before intervention:** The observed denial is consistent with DiagTrack's initialization calling SetProcessMitigationPolicy for signature (8), dynamic code (2), then Control Flow Guard (7). The third helper requests CFG flags 0x7; the kernel ETW capture does not itself log the user-mode policy argument. The same documented API request failed in a disposable default process when CFG was initially off and passed when CFG + export suppression was enabled at process creation. Those tests changed no persistent settings.

## Intervention
**Observed:** After explicit operator approval, the existing IFEO configuration was backed up. The documented path-specific cmdlet was used:
```powershell
Set-ProcessMitigation -Name 'C:\Windows\System32\svchost.exe' -Enable CFG,SuppressExports
```
Only CFG and SuppressExports were enabled at creation for the exact svchost executable path. DiagTrack handles strict CFG itself. The system-level mitigation object compared unchanged before and after. Existing unrelated IFEO values were preserved. The same isolated service restart procedure was repeated. This intervention is not generic and affects subsequent instances of that svchost executable.

## Outcome
**Observed:** Post-fix ServiceMain started at 731938 µs and SCM reported RUNNING at 874977 µs (143.039 ms). The corresponding three initial NtSetInformationProcess calls all succeeded; all 64 set-information calls in the matched initialization interval returned STATUS_SUCCESS. Both traces recorded zero lost events and buffers. DiagTrack remained RUNNING with exit status zero. DDV no longer reported missing telemetry service. The downloaded utc.tracing.json metadata showed creation at 04:31:45.594 Pacific, 542719 bytes; SHA-256 was recorded without copying the content.
**Reported:** The operator observed Feedback Hub downloading performance data again after roughly a year.

**Conclusion:** The controlled A/B intervention corrected this case. Other causes of EPT_S_NOT_REGISTERED are possible; do not generalize the specific repair to other systems. No reboot persistence test was performed. No diagnostic payload was published.

