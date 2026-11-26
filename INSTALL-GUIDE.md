# Get SolaireOS onto a USB stick and boot it

You'll need: a **USB stick of 8 GB or more** (it will be wiped), a free
**GitHub account**, and your Windows PC.

## 1. Build the ISO online (no Arch Linux needed)

GitHub builds it for free on their servers.

1. Sign in at [github.com](https://github.com) and click **New repository**.
   Name it `solaireos`, choose **Public**, and create it. (Private
   repositories on a free account only get 500 MB of storage for build
   results, which is too small for the ISO. The repository only contains build
   scripts, nothing personal.)
2. On the new repository page, click **uploading an existing file**.
   Unzip `solaireos.zip` on your PC, open the `solaireos` folder, select
   **everything inside it** (including the `.github` folder) and drag it in.
   Click **Commit changes**.
   - Windows hides folders starting with a dot: in File Explorer choose
     View → Show → Hidden items so `.github` is visible.
3. Open the **Actions** tab. If asked, click **I understand my workflows,
   enable them**.
4. Click **Build SolaireOS ISO** on the left → **Run workflow** → **Run workflow**.
5. Wait for the green tick (roughly 30–60 minutes). Click the finished run,
   scroll to **Artifacts** and download **solaireos-iso**. It's a zip; unzip it
   to get `solaireos-1.0-….iso` (about 3 GB).

If the run fails (red cross), open it, click the failed step, copy the last
lines of the log and send them to me.

## 2. Flash it to the USB stick (Windows)

1. Download **Rufus** from [rufus.ie](https://rufus.ie) and open it.
2. **Device:** your USB stick. Double-check, as it will be erased.
3. **Boot selection:** click **SELECT** and pick the SolaireOS `.iso`.
4. Leave **Partition scheme = GPT** and **Target system = UEFI**.
5. Click **START**. When Rufus asks, choose **Write in DD Image mode**, then OK.
6. Wait until it says **READY**, then close Rufus.

(Alternative: [balenaEtcher](https://etcher.balena.io): pick the ISO, pick
the USB stick, Flash.)

## 3. Prepare Windows (dual boot)

1. **Back up** anything important.
2. **Turn off Fast Startup:** Control Panel → Power Options → *Choose what the
   power buttons do* → *Change settings that are currently unavailable* →
   untick **Turn on fast startup** → Save.
3. **BitLocker:** if your drive is encrypted, open *Manage BitLocker* and
   click **Suspend protection** (or have your recovery key ready).
4. Optional but tidy: shrink Windows yourself in *Disk Management*
   (right-click C: → Shrink Volume) to leave free space for SolaireOS. The
   installer can also do this for you.

## 4. BIOS settings (ASUS ROG Strix B850-A)

1. Restart and press **Delete** repeatedly to enter the BIOS. Press **F7** for
   **Advanced Mode**.
2. **Boot → Secure Boot → OS Type:** set to **Other OS** (Secure Boot off).
   The NVIDIA driver in v0.1 isn't signed for Secure Boot.
3. **Boot → CSM:** **Disabled** (pure UEFI).
4. **Boot → Fast Boot:** **Disabled** (so USB sticks are detected reliably).
5. Optional, for the 9950X3D V-Cache control: **Advanced → AMD CBS → SMU
   Common Options → CPPC Dynamic Preferred Cores → Driver**. (Names vary a
   little between BIOS versions.)
6. Press **F10** to save and exit.

## 5. Boot from the USB stick

1. Plug the USB stick into a **rear USB port** on the motherboard.
2. Restart and press **F8** repeatedly to open the **boot menu**.
3. Pick the entry starting with **UEFI:** and your USB stick's name.
4. The SolaireOS installer starts full screen (with quiet music: use the
   **Music** button at the bottom to turn it off).
5. Choose **Install alongside Windows**, drag the slider, and follow the
   steps. When it's done, remove the USB stick and restart.

Each time you turn on the PC, a menu lets you choose **SolaireOS** or
**Windows**. If Windows doesn't show up, start SolaireOS, open Konsole and run:
`sudo grub-mkconfig -o /boot/grub/grub.cfg`

## Getting back to Windows-only

In the BIOS, move **Windows Boot Manager** to the top of the boot order. To
remove SolaireOS entirely, delete its partitions in Windows Disk Management and
extend C:.
