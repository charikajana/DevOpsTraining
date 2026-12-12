# Google Cloud (GCP) Free Account Creation & Safety Guide

This guide walks you through creating a **Google Cloud Platform (GCP) Free Trial (\$300 Credit / 90 Days)** account safely, without accidental billing.

---

## 1. Free Trial vs. Always Free (Know the Difference)

| Plan | What You Get | Duration | Card Charged? |
|---|---|---|---|
| **90-Day Free Trial** | **\$300 USD credit**, multiple VMs (`e2-micro`, `e2-small`, `e2-medium`), up to ~8 vCPUs, any region (including Mumbai `asia-south1` / Delhi `asia-south2`) | **90 days** (or until \$300 is used) | **\$0** — Google does **not** auto-charge after 90 days unless you manually click **Upgrade**. |
| **Always Free Tier** *(only if you upgrade)* | **1 × `e2-micro` VM** (1 GB RAM), **30 GB** standard disk, **1 GB/month** outbound traffic, **US regions only** (`us-west1`, `us-central1`, `us-east1`) | Forever | **\$0** *only* if you stay strictly inside Always Free limits. |

---

## 2. Prerequisites Before You Start

1. **A Google Account** (Gmail or Google Workspace).
2. **A Phone Number** for SMS/voice OTP verification.
3. **A Valid Credit or Debit Card** (Visa / Mastercard):
   - Used for identity & anti-abuse verification.
   - A small temporary authorization hold (e.g., ₹2 or \$1) may appear and is automatically refunded.
   - *(India users)* Ensure **International / Online transactions** are enabled on your card in your banking app (some prepaid/virtual cards are rejected).

---

## 3. Step-by-Step Account Creation

1. Open **https://cloud.google.com/** in your browser and click **Get started for free** (or **Start free**).
2. Sign in with your Google Account.
3. **Step 1 — Account Information:**
   - Select your **Country** (e.g., `India`).
   - Accept the Terms of Service and click **Continue**.
4. **Step 2 — Identity & Payment Verification:**
   - Enter your phone number and verify the OTP.
   - Choose **Account type: Individual** (for personal/training use).
   - Enter your **Name & Address** and add your **Credit/Debit Card** details.
   - Click **Start free** (complete any 3D Secure / bank OTP prompt).
5. **Step 3 — Welcome Survey & First Project:**
   - Answer the quick survey (e.g., *Learning / Education*) or click **Skip**.
   - You will land on the **Google Cloud Console** (`https://console.cloud.google.com/`) with **My First Project** created and **\$300.00 Free Trial credit** active.

---

## 4. Safety Rules to Guarantee \$0 Billing

1. **Do NOT click "Upgrade" / "Activate full account":**
   - Stay on the **Free Trial** during your 90-day training. When the 90 days end (or \$300 runs out), GCP automatically pauses/stops your resources instead of charging your card.
2. **Set a Billing Budget Alert (2 minutes):**
   - In GCP Console, open **Menu (☰) → Billing → Budgets & alerts → Create Budget**.
   - Set **Target amount** to **`$5`** (or `₹100`) and keep alerts at `50%`, `90%`, `100%` so you get an email immediately if anything unexpected happens.
3. **Stop or Destroy VMs When Not Practicing:**
   - Even with \$300 credit, stopping VMs when idle (or running `tofu destroy` at the end of a lab) keeps your \$300 credit lasting the full 90 days.
4. **Before Any Account Upgrade (If You Ever Upgrade):**
   - Delete all VMs in India/non-US regions and keep **at most 1 × `e2-micro`** in `us-west1`, `us-central1`, or `us-east1`.

---

## 5. Verify Your Account & Next Steps

1. In GCP Console, check the top-right **Free Trial status** banner (shows remaining \$300 credit and days left).
2. Enable **Compute Engine API**:
   - Go to **Menu (☰) → Compute Engine → VM instances** and wait ~1 minute for the API to initialize.
3. Optional — Install Google Cloud CLI (`gcloud`) on Windows:
   ```powershell
   winget install --id Google.CloudSDK
   gcloud init
   gcloud auth application-default login
   ```
4. Once `gcloud auth application-default login` is done, you can provision **Nginx VM, App-1 VM, App-2 VM, DB VM, and Monitoring VM** in `asia-south1` (Mumbai) using **OpenTofu (`hashicorp/google` provider)**!
