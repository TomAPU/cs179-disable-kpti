# CS179 Project 2: Disabling KPTI

This script is for **CS179 Project 2**. It disables Kernel Page Table Isolation (KPTI) on your virtual machine, which is required to perform a `ret2usr` attack.

## Usage

1. Make the script executable:

   ```bash
   chmod +x disable_pti.sh
   ```

2. Run it as root:

   ```bash
   sudo ./disable_pti.sh
   ```

   > The default password for the CS179 machine is `12345`.

## What It Does

- Checks `/proc/cmdline` for the `nopti` flag.
- If `nopti` is already present, exits without making changes.
- Otherwise, adds `nopti` to the GRUB kernel command line.
- Runs `update-grub` to apply the change.
- Reboots the machine.

## Verification

After the machine reboots, verify that KPTI is disabled:

```bash
cat /proc/cmdline
```

You should see `nopti` in the output.