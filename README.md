# 0x800706D9 – EPT_S_NOT_REGISTERED

**Feedback Hub diagnostics, RPC endpoint registration, DiagTrack startup, and Control Flow Guard (CFG).**

`0x800706D9` is the HRESULT form of Win32 error 1753 (EPT_S_NOT_REGISTERED). It is a symptom of an unavailable RPC endpoint, not a diagnosis of a specific service.

This case study documents a long-running Feedback Hub diagnostic-data failure on Windows Insider build 26340. The Connected User Experiences and Telemetry service (DiagTrack) remained START_PENDING even though diagnostic data collection and viewing were enabled. A controlled trace established an access-denied process-information syscall during early service initialization; a scoped, supported CFG configuration corrected it.

## Evidence and result

| Before | After |
|---|---|
| ServiceMain returned in 176 µs; DLL unloaded | Service reached RUNNING in 143.039 ms |
| Third NtSetInformationProcess returned 0xC0000022 | Three matching initial calls succeeded; all 64 set-information calls in the observed initialization interval succeeded |
| DDV warned that the telemetry service was not running | DDV read-only check returned enabled, without the warning |
| Default disposable process: CFG flags 0x0; request 0x7 failed with Win32 error 5 | CFG + export suppression at creation: flags 0x3; same request succeeded, readback 0x7 |

Both controlled trace pairs recorded zero lost events or buffers. No system-wide CFG setting was changed.

**Do not assume all instances of 0x800706D9 have this cause.** Confirm the affected endpoint, service state, diagnostic settings and causal trace first. The corrective override applies to newly launched instances of the specified svchost executable, not only to DiagTrack.

- [Case findings](EVIDENCE/verified-case.md)
- [Diagnostic playbook](PLAYBOOK/diagnostic-playbook.md)
- [Feedback Hub report](FEEDBACK/feedback-report.txt)
- [Collected trace excerpts and validation](Logs-and-Evidence/)
- [Read-only collection helper](SCRIPTS/Collect-DiagTrackBaseline.ps1)
- [Evidence provenance and verification](EVIDENCE/provenance.md)

Original machine-specific evidence was preserved privately. The shared package contains narrowly scoped, redacted excerpts, not unrelated process histories or telemetry payloads.
