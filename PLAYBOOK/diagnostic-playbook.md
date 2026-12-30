# Diagnostic playbook

1. Confirm the HRESULT, operation that raised it, Windows build and affected service. Error 0x800706D9 (Win32 1753) does not specify which endpoint is missing.
2. Use `sc.exe queryex DiagTrack`, `sc.exe qc DiagTrack`, `Get-Service DiagTrack,RpcSs,RpcEptMapper,DcomLaunch`, and the Microsoft Diagnostic Data Viewer PowerShell module if installed. Check applicable diagnostic and exploit-protection policy without changing it.
3. Check for repeated START_PENDING without checkpoint progress. Verify exact host PID and service membership. A service DLL may have returned even when SCM believes it is starting. Do not indiscriminately restart all svchost processes or change RPC settings.
4. Capture a short, bounded SCM/Services-Svchost trace synchronized to kernel syscall enter/exit and process/image events during an authorized controlled start. Retain original ETLs, timestamps and trace loss counts. Confirm the syscall address against the matching loaded kernel image/export or symbols; do not attribute an error to a function on timing alone.
5. Compare the observed initialization failure against exact binary static call flow. Use a disposable process to test documented mitigation APIs without changing persistent configuration; do not use internal test hooks or patch signed binaries.
6. Only if evidence matches this case, consider a supported narrow executable-level mitigation configuration. Back up existing IFEO and system mitigation settings, define rollback, and obtain explicit approval. The tested command only enables CFG and SuppressExports for the exact svchost executable path, and affects future service-host instances, not a single service. Never force an arbitrary process to load a DLL or alter unrelated protections.
7. Repeat the original trace, correlate the same syscall sequence, check SCM RUNNING, test the exact original functionality and compare global settings. Record failures, uncertainty, and whether reboot persistence was tested.

## Sources
- [Win32 error 1753 / EPT_S_NOT_REGISTERED](https://learn.microsoft.com/en-us/windows/win32/debug/system-error-codes--1700-3999-)
- [Microsoft troubleshooting 0x800706D9](https://learn.microsoft.com/en-us/troubleshoot/windows-client/installing-updates-features-roles/troubleshoot-windows-update-error-0x800706d9)
- [SysCallEnter](https://learn.microsoft.com/windows/win32/etw/syscallenter), [SysCallExit](https://learn.microsoft.com/windows/win32/etw/syscallexit)
- [CFG policy](https://learn.microsoft.com/windows/win32/api/winnt/ns-winnt-process_mitigation_control_flow_guard_policy)
- [Process creation mitigation attributes](https://learn.microsoft.com/windows/win32/api/processthreadsapi/nf-processthreadsapi-updateprocthreadattribute)
- [Customize exploit protection](https://learn.microsoft.com/defender-endpoint/customize-exploit-protection)
- [Diagnostic Data Viewer](https://learn.microsoft.com/windows/privacy/microsoft-diagnosticdataviewer)
