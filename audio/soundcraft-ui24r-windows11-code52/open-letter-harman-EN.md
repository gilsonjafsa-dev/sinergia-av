# Finally: get your Soundcraft Ui24R working as an audio interface on Windows 11 (Code 52 fixed)

### It was never Windows — it was always **HARM**an. And the real fix costs them about **$450**.

**Soundcraft Ui24R / Signature MTK on Windows 11, "Code 52 — Windows cannot verify the digital signature," device won't work as an audio interface for multitrack recording?** Here's the fast fix — and why HARMAN could end this for everyone for about $450 but hasn't, for years.

---

## ✅ Fix your machine (5 minutes, permanent, survives reboots)

The popular advice — *boot to Advanced Startup, press F7, "Disable Driver Signature Enforcement"* — disables security for your **whole OS** and resets **every boot**. Skip it. Sign **only** the Soundcraft driver instead, with a key generated on your own PC.

**Requirements:** Secure Boot **OFF** (UEFI) + Test signing **ON** (`bcdedit /set testsigning on` → leaves a "Test Mode" watermark).

Run [`Fix-SoundcraftDriver.ps1`] as admin:
```
powershell -ExecutionPolicy Bypass -File .\Fix-SoundcraftDriver.ps1
```
It creates a local cert, signs the **original** HARMAN `.sys` files already on your disk, and re-enables the device → **Status OK, Problem 0**. `-Revert` undoes it. Re-run after any driver update.

> It's still a workaround (you redo it per-PC, per-update). The *only* real fix is HARMAN signing the driver. Read on.

---

## 🧨 Why it's HARMAN's fault, not Windows'

Windows is doing its job. The driver is **unsigned and from 2015**. Check any affected machine:

| File | Status |
|---|---|
| `SoundcraftUSBAudio*.cat` | Valid, signer *Harman Music Group Inc.* — **2015** |
| `SoundcraftUSBAudio_x64.sys` / `...ks_x64.sys` | **NotSigned** |

`pnputil /enum-drivers` → `3.20.0.0, 09/03/2015, Attributes: Legacy`. Modern Windows rejects that old catalog for kernel-mode, and the `.sys` files have no signature of their own → **Code 52**. It's **100% reproducible**, not "some users." **The error has their name in it — the *harm* is HARMan's.**

## 💸 The real fix costs them about one XLR cable a year

HARMAN just needs to push the **existing** driver through Microsoft's attestation signing: an EV certificate (**~$450/yr**) + the Partner Center account they already have. No recompile, no code change. That permanently fixes it for **every** Ui24R / MTK owner — no Test Mode, no scripts.

> **If $450 is the holdup, we'll crowdfund it.** Picture the headline: *"Soundcraft users pass the hat to buy the certificate the manufacturer won't."* Half joking.

## 📢 What you can do

- **Upvote / share** so HARMAN can't call it a fringe complaint.
- **Email HARMAN:** *"Please attestation-sign the Ui24R/MTK USB driver — Code 52 on Windows 11."*
- Comment that the fix worked + your Windows version.

**Renew the cert. Sign the driver. Ship it.** Or a guy from Brazil keeps doing your job for you.

---

*🇧🇷 Root-caused, fixed, and written up by a Brazilian Ui24R owner / software architect. A billion-dollar conglomerate couldn't be bothered; one guy with a mixer and a terminal could. States verifiable facts + opinion; the script signs only your own installed files and redistributes no HARMAN software.*
