# Windows-Errors evidence-led investigation

- Establish the actual failing service and endpoint before choosing a fix.
- Label claims as observed, reported, documented, inferred or unresolved. The HRESULT alone does not establish causality.
- Preserve original logs; write derived artifacts separately with source SHA-256, timing, command, result and independent verification.
- Do not repeat a previously falsified branch without a new material observation.
- The public case contains narrow evidence excerpts; never publish raw system-wide traces, diagnostic payloads, tokens, private paths or unrelated command histories automatically.
- No blanket mitigation changes, internal test hooks, binary patching, service-host termination, service configuration or reboot without specific operator authorization. Read-only collection first.
- The svchost override has wider scope than DiagTrack. The documented intervention is case-specific, not an automatic repair prescription.
