# Status Check Reminder (Mock Demo)

A small PowerShell automation demo for reducing repetitive manual status checks. It models an external portal with a local JSON feed, checks that feed on a schedule, and records only status transitions. It does not connect to or scrape TCS NextStep.

## Project files

- `Check-Status.ps1` — compares the current feed status with the previous state and logs changes.
- `Set-MockPortalStatus.ps1` — simulates the external system changing a status.
- `Show-StatusHistory.ps1` — displays the recorded transitions.
- `mock-status.json` — fictional portal feed for the demo.
- `mock-state.json` — latest status observed by the checker; created at runtime.
- `mock-history.csv` — append-only transition history; created at runtime.

## Demo it

Run the checker once. First run records the starting status:

```powershell
./Check-Status.ps1
```

Change the simulated portal status and check again:

```powershell
./Set-MockPortalStatus.ps1 -Status 'Action required'
./Check-Status.ps1
./Set-MockPortalStatus.ps1 -Status Approved
./Check-Status.ps1
./Show-StatusHistory.ps1
```

Running `Check-Status.ps1` again without changing the feed reports “No change” and does not add duplicate history rows.

## Schedule automatic checks

Create a Task Scheduler task named `Status Feed Checker`:

1. Select **Run only when user is logged on**.
2. Add a daily trigger at a time you choose. For a short demo, you can set it to repeat every 5 minutes, then change it back to daily afterward.
3. Set the action program to `powershell.exe`.
4. Set arguments to:

   ```text
   -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "C:\Users\Admin\Documents\StatusCheckReminder\Check-Status.ps1"
   ```

5. Save and test with **Run**.

The task reads the feed and appends a CSV row only when the status changes. The mock setter is only for demonstrating a transition; a real integration would need an official API, webhook, or supported notification feed from the service.

## Design points

- No credentials, OTPs, portal scraping, or account changes.
- Configurable input, state, and history paths on the checker.
- Validates feed JSON and allowed statuses before writing.
- Keeps current state separate from transition history.
- Repeated checks are idempotent when the status has not changed.

## Limitations

The feed is local simulation data. Task Scheduler cannot discover a real website status unless the service exposes an approved data source. The project demonstrates the polling, change detection, scheduling, and audit-history pattern only.
