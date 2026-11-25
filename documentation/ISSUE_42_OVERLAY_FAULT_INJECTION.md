# Issue 42 — Android overlay shutdown fault injection

## Purpose and scope

Validate the production native overlay's emergency shutdown when microphone release cannot be confirmed. The injected faults interrupt the actual capture lifecycle before the underlying recorder stop call. The native watchdog and process termination code are unchanged. These are controlled debug-device tests, not a simulation of a malfunctioning Android audio subsystem.

**Never merge this test branch into any production branch or distribute its binaries.** Use a test device and expendable script/recording session. Termination discards the in-memory session.

## Reproducible checkpoint

- Production branch at time of testing: `issue-42-transparent-android-overlay`.
- Production base: `feb8d17597806b0b9df414ed05a67e5bcc2129bc`.
- Historical test branch: `issue-42-shutdown-fault-injection`.
- Fault-injection commit: `7ddac64bf9c417c1fff6874c600bb76baaf0580f`.
- Modified file: `lib/speech/audio_capture_lifecycle.dart` only.
- Test device: Oppo CPH2791, internal microphone; English (en-GB) script; Android debug build. Blackmagic Camera with audio capture disabled is the reference overlay configuration.
- Validation date: 25 November 2026.

## Setup

Prepare the normal development models and permissions first. Run `git status`; commit or stash any local changes before switching. For an exact historical reproduction, use a detached checkout of the test commit (the named branch is retained for discovery).

```bash
git fetch origin &&
git switch --detach 7ddac64bf9c417c1fff6874c600bb76baaf0580f &&
mkdir -p ErrorLogs
```

Alternatively, use the named fault-injection branch after checking that its HEAD matches the recorded test commit. Substitute the device ID if using another development phone.

## Test A — persistent shutdown error

```bash
flutter run -d CPH2791 \
  --dart-define=ISSUE42_SHUTDOWN_FAULT=error \
  2>&1 | tee ErrorLogs/issue-42-fault-error-01.log
```

Load a script, activate the transparent overlay over the silent camera application, read until recognition follows, then press Hide teleprompter. The injected error prevents recorder shutdown on both the compact-mode attempt and terminal retry. The compact control must not become operational. The service should remove the overlay and terminate its own process when release is still unconfirmed. Reopen the app and verify that it starts at the load-script screen.

Observed log sequence (selected events):

```text
TP_FAULT|event=stop_error_injected
TP_FAULT|event=stop_error_injected
TP_OVERLAY|event=audio_release_unconfirmed
event=stop_failed|code=AUDIO_RELEASE_UNCONFIRMED
event=fail_closed|reason=shutdown_error
Sending signal. PID: 3190 SIG: 9
Lost connection to device.
```

Result: PASS for error escalation, process termination, overlay removal and relaunch (maintainer observation and runtime log). The `stop_completed` timing event following the first failed stop does not prove capture release; the explicit release result governs acknowledgement.

## Test B — missing shutdown acknowledgement

```bash
flutter run -d CPH2791 \
  --dart-define=ISSUE42_SHUTDOWN_FAULT=timeout \
  2>&1 | tee ErrorLogs/issue-42-fault-timeout-01.log
```

Repeat the same interaction. The injected stop awaits an unresolved future. The serialized speech lifecycle cannot complete the terminal stop either. The native COLLAPSING watchdog should remove the disabled compact button after about ten seconds, enter STOPPING, then terminate the process after a further ten-second watchdog interval. Reopen the app and verify the load-script screen.

Observed log sequence (selected events):

```text
TP_FAULT|event=stop_timeout_injected
event=transition_timeout|phase=COLLAPSING
event=hidden
event=transition_timeout|phase=STOPPING
event=fail_closed|reason=shutdown_timeout
Sending signal. PID: 13614 SIG: 9
Lost connection to device.
```

Result: PASS for both watchdog stages, process termination, overlay removal and relaunch. Maintainer observed the compact button disappearing after about ten seconds. Exact total termination time was not measured; the native log entries lack timestamps.

## Restore normal operation

Stop any active debug run. Check the working tree, then return to the production issue branch and reinstall without either fault parameter. After the issue branch is merged/deleted, use the appropriate normal production branch instead.

```bash
git status &&
git switch issue-42-transparent-android-overlay &&
git pull --ff-only &&
git status &&
flutter run -d CPH2791 2>&1 | tee ErrorLogs/issue-42-post-fault-01.log
```

Verify conventional recognition, activate overlay, hide/restore, manually reposition, close overlay and return to normal presentation. Maintainer reported normal operation. The post-fault log confirms seven successful microphone starts and seven completed stops in alternating order, startup times 340–648 ms, three full hide/restore cycles, four compact entries after confirmed shutdown, two manual repositions, one terminal closure, and recognition restart in the conventional Activity. No injected fault, transition timeout, emergency termination or fatal/unhandled exception was found. Result: PASS.

## Evidence and limitations

Automated capture lifecycle tests in `test/speech/audio_capture_lifecycle_test.dart` cover failed stop, retry, rejected restart, pending stop and failed-start cleanup. The maintainer reported the full 175-test suite passing at the production base, with no analyzer warnings/errors and two known informational diagnostics.

Device logs retained locally under ignored `ErrorLogs/`: `issue-42-fault-error-01.log`, `issue-42-fault-timeout-01.log`, `issue-42-post-fault-01.log`. Only selected diagnostic events are reproduced above; raw logs are not committed.

Both fault tests prove that the native service invokes process termination on the tested failure paths. Android is expected to reclaim the dead process's audio resources, but immediate microphone release after termination was not independently measured using system audio state or privacy indicators. Successful capture in the subsequent normal build demonstrates recovery, not exact release timing. The tests do not establish behaviour if the native main thread itself becomes unresponsive, or across all Android devices and OS versions.

## Future reuse

Retain the test branch as a historical fixture, not an actively maintained feature branch. Do not merge it, including when the production issue closes. Review changes since the recorded production base before relying on this evidence; for changed lifecycle logic, create a new isolated branch from the new baseline and reapply only the minimal injection. Record new evidence and restore the normal build afterwards.
