# NvLog Block / Unblock

Two PowerShell scripts that stop the NVIDIA display driver service from constantly rewriting its log file, `nvlog.nvlgstg`, which causes needless SSD writes while the PC is idle. This was seen with GeForce drivers 621.14, 621.24 and still under 621.40 that was supposed to address the issue.

## Files

- **Block-NvLog.ps1**: stops NVIDIA from writing the log file.
- **Unblock-NvLog.ps1**: undoes the block and restores normal logging.

## Usage

1. Right-click the script and choose **Run with PowerShell**.
2. Approve the administrator prompt. The script asks for admin rights itself if needed.
3. Press Enter when it says "Done".

After running the block script, check later that the file's `LastWriteTime` hasn't changed. If it hasn't, the block is working.

> [!TIP]
> If you're struggling to run the script, it may be necessary to enable execution in the file's properties.

## What it does

The block script:

- Stops the `NVDisplay.ContainerLocalSystem` service.
- Marks `C:\ProgramData\NVIDIA Corporation\nvtopps\nct\nvlog.nvlgstg` as read-only and denies write/delete access to it.
- Denies creating new files in that folder.
- If the log file doesn't exist, it creates a folder with the same name so the file can't be recreated.
- Starts the service again.

The unblock script removes those restrictions (and the placeholder folder, if there is one), then restarts the service.

## Notes

- Requires Windows and administrator rights.
- Your display will briefly flicker or go black while the service restarts.
- Run the unblock script before updating or reinstalling the NVIDIA driver, in case the installer needs to write to that folder.
- Once NVIDIA fixes the bug in a newer driver, run the unblock script and you can stop using these.
