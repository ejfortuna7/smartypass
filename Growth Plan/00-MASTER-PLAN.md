# SmartyPass: Read to Unlock — Growth Master Plan
*July 12, 2026 · Live app protected throughout: nothing submitted, posted, sent, or spent.*

---

## Ground Truth (Phase 0)

**The app:** [SmartyPass: Read to Unlock](https://apps.apple.com/us/app/smartypass-read-to-unlock/id6787551682) (id 6787551682), by Eric Fortuna. Kids read Dolch sight words to unlock apps blocked via Apple's Screen Time system; iOS re-locks automatically. Three targets (app + DeviceActivity monitor + widgets), StoreKit 2, PIN-gated parent settings, Live Activity countdown. Genuinely differentiated: **no competitor serves emergent readers (ages 4–7) with a sight-word unlock.**

**The listing (baseline, captured Jul 12):** released **July 9, 2026** — three days ago. v1.0, Free + IAP, Education (primary) + Utilities, iOS 17+, EN, 4 MB, privacy label "Data Not Collected," Family Sharing on. Title: "SmartyPass: Read to Unlock." Subtitle: "Kids read to earn screen time." **Ratings: 0.** IAPs shown: Premium $4.99/mo, Premium Annual $29.99 (7-day trial), Lifetime Unlock $49.99.

**Flags (listing vs. repo vs. brief):**
1. 🔴 **Screenshots suspected missing/placeholder** — Apple's API returns zero screenshot URLs and the social-preview image is an Apple placeholder graphic. Verify in App Store Connect immediately; screenshots are the biggest single conversion lever. (Repo has 6 iPhone + iPad captures ready to polish.)
2. 🟡 Brief said "monthly and yearly" — a **$49.99 Lifetime** IAP is also live. Fine strategically (kept in plan), just noting the disagreement.
3. 🟡 Support email mismatch: listing + paywall say **ejfortuna7@gmail.com**; repo docs say ericfortuna1@gmail.com. Pick one; the feedback code currently matches the listing (ejfortuna7).
4. 🟡 The folder had **no git repo** (now fixed — see below). `github-pages/` is its own deploy-on-push repo; untouched and excluded.
5. ⚪ Stale `App/` and `MonitorExtension/` folders are pre-refactor copies not in the build (per CLAUDE.md) — left alone.

**Competitive picture** (full report in chat; highlights): closest is **ReDirect** (read book passages to unlock; live June 2026, 3 ratings, free/pre-monetization, targets *fluent* readers). **1Question** (21 ratings, 3.0★, stale since 2023). **Read to Unlock: App Blocker** and **ReadBlock** squat on the phrase but target adults. **Carrots&Cake** (funded, 68 ratings, 3.1★, $59.99/yr) does chores, not reading. **Read with Ello** ($139/yr reading tutor, no blocking) proves parents pay for this outcome. **The whole category's ratings leader has 21 ratings — 40 honest ratings would make SmartyPass the most-rated app in its niche.** Pricing at $29.99/yr undercuts every paid competitor.

---

## What's already DONE (on the `growth-plan` branch — build/ship when you choose)

Your folder is now a git repo: **`main` = untouched snapshot of the live shipped state** (your protected baseline), **`growth-plan` = 3 commits of new work**, currently checked out:

1. **Ratings engine** (`ReviewRequestManager.swift`, `FeedbackPromptView.swift`) — store prompt fires only in the PIN-gated Parent Settings (a parent is provably holding the phone — child accounts can't rate anyway), only after ≥5 successful child unlocks, never within 7 days of a failure, max 3/year, 60-day spacing, once per version, never at launch. Feedback gate routes happy parents → store, unhappy parents → email to you.
2. **Funnel counters** (`GrowthAnalytics.swift`) — on-device only, consistent with your "Data Not Collected" label: setup, unlocks, paywall views, purchases by plan, restores.
3. **Paywall: yearly-first** — annual (your best plan: 50% of 12× monthly + trial) now renders first with "Best value · about $2.50 per month"; was sorted cheapest-first, anchoring everyone to monthly. No purchase logic touched.

New files land in the Xcode targets automatically (project uses synchronized folders — no pbxproj edits were made).

## Phase deliverables (all in this `Growth Plan/` folder)

- **`01-ASO-Package.md`** — copy-paste title/subtitle/keywords/promo/description, 8-screenshot storyboard with captions, 25-second preview script, IAP display-name changes, category verdict. Headline changes: subtitle → "Sight words earn screen time"; new 97-char keyword field; keep the title.
- **`02-90-Day-Distribution-Plan.md`** — week-by-week calendar, named communities with ready-to-post drafts, 10 video concepts, 5 SEO outlines, Apple Search Ads verdict (yes, but $10/day and not before week 7), 10 outreach targets with a draft email.
- **`landing-page-draft.md`** — drop-in `index.md` for your GitHub Pages repo. Not deployed.
- **`RevenueModel.xlsx`** — live prices loaded, 3 scenarios, 12-month projection, weekly scorecard tab. Base case (1,000 downloads/mo, 8% trial-start, 40% trial→paid, 8% churn): ~250 paid subs and ~$900 net MRR at month 12, ~$6.8K year-1 net. Conservative ≈ ⅓ of that; optimistic ≈ 3×. **Sensitivity: trial→paid conversion moves revenue most; downloads second; price barely (it's a multiplier, not a lever, at this scale).**

**Pricing verdict (Phase 3, decided with Eric Jul 12):** keep Monthly $4.99 and Annual $29.99 (annual at exactly 50% of monthly×12, trial on annual); **cut Lifetime $49.99 → $19.99** as the impulse-friendly pay-once option for parents who feel a simple app shouldn't be a subscription — without capping recurring revenue (one-time-only at $4.99 modeled to ~25% of subscription revenue). Staged in `ReadGate/ReadGate.storekit` on the branch for local Xcode testing; the live ASC price change is Eric's action (queue #10). Revisit raising monthly to $6.99 only after 100+ subscribers of data. Verify **Small Business Program** enrollment in ASC (85% vs 70% payout — the cheapest revenue lever that exists).

**Measurement (Phase 5):** App Store Connect gives impressions → page views → downloads → proceeds → ratings; `GrowthAnalytics` (Diagnostics section) gives setup → unlocks → paywall views → purchases. Fill the scorecard tab every Monday, 5 minutes.

## Top 10 actions — revenue impact vs. effort

1. **Check screenshots in App Store Connect today** (5 min; possibly the whole ballgame).
2. **Verify Small Business Program enrollment** (5 min; +21% on every dollar forever).
3. **Build & TestFlight the `growth-plan` branch** (1 hr; unlocks ratings + better paywall).
4. **Upload the 8-screenshot set** per storyboard (2–3 hrs with Canva/Figma).
5. **Submit ASO metadata changes** with the same version (30 min of pasting).
6. **Ask 5 real users (Mandy + external testers' parents) for honest reviews** once the version ships (0 ratings → 5 changes everything; never incentivize, just ask).
7. **Post the two community drafts** (r/Parenting thread + one FB group) in week 3.
8. **Publish the landing page + article #2 (Dolch lists)** — the evergreen SEO magnet.
9. **Film videos #1, #2, #5** (the standoff, guess-proof, 2-min setup) — 3 hrs, reusable everywhere.
10. **Send the MacStories/9to5Mac and Melissa & Lori pitches** (week 5+, once ratings exist).

## Awaiting Approval queue (everything staged, nothing executed)

| # | Item | Asset ready | Your action |
|---|---|---|---|
| 1 | Screenshot verification | storyboard in 01-ASO | Check ASC, then approve screenshot production |
| 2 | growth-plan build | 3 commits on branch | Build in Xcode, TestFlight, submit |
| 3 | ASO metadata | 01-ASO-Package.md | Paste into ASC with next version |
| 4 | IAP display renames | 01-ASO-Package.md | Edit in ASC → Subscriptions |
| 5 | Community posts | drafts in 02-Plan | Post as yourself, weeks 3+ |
| 6 | Outreach emails ×10 | template + targets in 02-Plan | Personalize first lines, send |
| 7 | Landing page | landing-page-draft.md | Copy into github-pages repo, push |
| 8 | Apple Search Ads | structure in 02-Plan | Create only after week-7 gate (≥15 ratings) |
| 9 | Email address decision | — | Standardize ejfortuna7 vs ericfortuna1 |
| 10 | Lifetime price cut | ReadGate.storekit staged | In ASC: Lifetime Unlock $49.99 → $19.99 |

## How to ship the growth-plan branch (when you're ready)

Open the project in Xcode (branch `growth-plan` is already checked out), confirm the three new Swift files appear in the ReadGate target, build to your device and smoke-test: unlock flow, Parent Settings (new Feedback section), paywall order (annual first). Per your own workflow doc: bump `CURRENT_PROJECT_VERSION` (6 spots in pbxproj), Product → Archive (project window key), Distribute → App Store Connect, TestFlight to Mandy + the kids' iPads, then submit with **phased release ON**. Only after the version is Ready for Sale: `git checkout main && git merge growth-plan`. If anything looks wrong before then, `git checkout main` instantly restores today's shipped state.
