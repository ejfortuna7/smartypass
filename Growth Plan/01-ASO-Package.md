# SmartyPass — App Store Metadata Package (DRAFT — nothing submitted)

Copy-paste ready for App Store Connect. Live listing untouched. Character counts noted; ASC shows a live counter — trust it over mine.

---

## Verdict on the current listing

Your title and subtitle are already good — "Read to Unlock" is the exact phrase the niche searches, and no kids-focused competitor owns it (the two apps squatting on it target adults). The changes below are refinements, not rescues. **The one suspected emergency: screenshots.** Apple's API returns zero screenshot URLs and the listing's social-preview image is an Apple placeholder. Open App Store Connect → SmartyPass → App Store tab and check. If screenshots are missing or bare, that's the single biggest conversion leak — fix before any traffic push. The repo already has 6 iPhone + iPad captures to build from.

## Title (30 chars max) — KEEP

```
SmartyPass: Read to Unlock
```
26 chars. Brand + exact niche phrase. Don't spend a version update changing it.

## Subtitle (30 chars max) — CHANGE

Current: `Kids read to earn screen time` (wastes "read"/"unlock" overlap with title)

```
Sight words earn screen time
```
28 chars. Adds "sight words" — the highest-volume term where zero blocker apps compete (only flashcard games rank there). Keeps "earn screen time," the phrase the whole category targets.

## Keyword field (100 chars max) — NEW

```
app blocker,parental control,kids,dolch,phonics,kindergarten,reader,learning,lock,limit,focus,abc
```
97 chars. No spaces after commas, no duplicates of title/subtitle words (Apple indexes those for free). Covers the secondary cluster: "kids app blocker," "parental control," grade/phonics terms.

## Promotional text (170 chars max, changeable anytime WITHOUT review)

```
Turn screen-time battles into reading practice. Kids read real sight words to unlock their apps. 2-minute setup. No accounts, no ads, no data collected — ever.
```
~159 chars. Rotate seasonally: back-to-school (Aug), summer-slide (Jun), New Year routines (Jan).

## Description — light revision (first 3 lines do 90% of the work)

```
The screen-time fight ends here: before games and videos open, your child reads. SmartyPass locks the apps you choose and turns every unlock into sight-word practice — real reading, earned screen time, zero nagging.

Here's how it works: SmartyPass locks the apps you pick. To unlock them, your child listens to a sight word and taps the matching word from four choices. String together a streak of correct answers and their apps open for the time you set. When that time is up, iOS locks everything again — automatically.

Setup takes about two minutes:

1. Create a parent PIN. Everything behind the gate stays yours. You also get a recovery code in case you forget it.
2. Choose what to block. Pick individual apps, whole categories, or block everything, using Apple's private app picker.
3. Set the challenge. Choose grade-level word lists, a difficulty, how many words in a row unlock apps (5 to 20), and how long apps stay open (15 minutes to 2 hours).

Then turn on the shield and you're done.

WHY PARENTS LOVE IT

• Reading that actually sticks. Words come from the classic Dolch sight-word lists — the high-frequency words kids need to read fluently — organized from Pre-K through 3rd grade.
• Learn by ear and eye. Each word is spoken aloud on-device, then your child finds it among four choices. Harder difficulties mix in look-alike words (was/saw, there/their) to sharpen real reading.
• Guess-proof. One wrong answer resets the streak — with four choices and a 10-word streak, guessing through is about a one-in-a-million shot. Kids slow down and actually read.
• You stay in control. Settings live behind your PIN. Adjust word lists, difficulty, streak length, and unlock time any time.
• Tamper-resistant by design. The lock is enforced by Apple's Screen Time system — not by keeping the app open. Force-quitting or restarting the phone won't lift it.
• Every child, their own pace. Install SmartyPass on each child's device; each keeps its own settings.

PRIVACY FIRST

SmartyPass collects nothing. No accounts, no ads, no analytics, no tracking. The word audio is generated on-device, so nothing your child hears or taps ever leaves the phone.

FREE & PREMIUM

The free plan blocks one app with the Pre-Primer word list. SmartyPass Premium unlocks unlimited apps and categories and every grade-level word list, with a 7-day free trial on the annual plan. One subscription covers your whole family.

Turn the daily screen-time struggle into reading time — one word at a time.

Questions? Email ejfortuna7@gmail.com

Terms of Use (EULA): https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
Privacy Policy: https://ejfortuna7.github.io/smartypass/privacy
```
Changes from live: new opening line (pain-first hook), "Guess-proof" bullet with the one-in-a-million line (memorable, differentiating), "7-day" made explicit. Everything else preserved — it was already well-written.

## Screenshot storyboard (iPhone 6.9" set; captions as large overlay text)

Repo captures in `AppStoreScreenshots/` are the raw material. Order = the argument:

1. **"They read. Then they play."** — child challenge screen, word choices visible. The whole pitch in 4 words.
2. **"Locks the apps you choose"** — parent settings / Block Everything toggle.
3. **"Real reading — guessing doesn't work"** — challenge with streak gauge mid-run ("7/10 in a row").
4. **"Unlocks for the time YOU set"** — the "You did it!" countdown screen.
5. **"iOS re-locks automatically"** — Lock Screen / Dynamic Island countdown Live Activity (unique — no competitor has this; show it off).
6. **"Set up in 2 minutes"** — welcome/PIN screen with 1-2-3 setup framing.
7. **"No accounts. No ads. No data. Ever."** — privacy label capture or clean branded card.
8. **"One subscription, whole family"** — paywall with annual anchored.

Style: big rounded sans-serif caption top third, device frame bottom two-thirds, brand purple (from the new icon) background alternating with white. iPad set: same 8, iPad frames.

## App preview video script (~25 sec, no voiceover needed, on-screen text)

1. 0-3s: Kid reaching for iPad, apps locked (shield screen). Text: "Screen time is a battle."
2. 3-8s: SmartyPass speaks a word ("...find!"), kid taps the right card, confetti. Text: "What if they had to READ first?"
3. 8-13s: Streak gauge fills 8, 9, 10 — unlock burst. Text: "10 in a row = apps unlock."
4. 13-18s: Countdown Live Activity on Lock Screen. Text: "You set the time. iOS re-locks. Automatically."
5. 18-23s: Parent settings montage (word lists, PIN). Text: "2-minute setup. No accounts. No data."
6. 23-25s: Icon + name. Text: "SmartyPass — they read to unlock."

## Category & IAP display names

Category: keep **Education (primary) + Utilities (secondary)** — correct as-is.

IAP display names (shown on the listing's In-App Purchases section):
- `SmartyPass Premium` ($4.99) → **`Premium Monthly`** (current name looks like the flagship, anchoring people to $4.99)
- `SmartyPass Premium Annual` ($29.99) → **`Premium Annual — 7-Day Trial`** (put the trial where browsers can see it)
- `Lifetime Unlock` ($49.99) → keep.

## Naming-collision note (decision made)

Earlier concern about "SmartyPass" colliding with SmartPass Inc. (schools), smartypass.com (event passes), and the Brains On! kids' podcast pass: with the full title "SmartyPass: Read to Unlock" + the subtitle above, the listing wins its niche queries without a rename. No action needed now; revisit only if search console data shows brand-term bleed.
