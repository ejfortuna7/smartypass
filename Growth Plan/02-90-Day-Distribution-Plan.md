# SmartyPass — 90-Day Distribution Plan (drafts only; you post, I never do)

Audience (from Phase 0): US parents of kids ~4–9 who are (a) fighting daily screen-time battles and (b) anxious about reading progress. Two overlapping tribes reach them: the **Science of Reading movement** (huge, passionate, underserved by apps) and **screen-time-guilt parents**. Everything below targets those two.

---

## The calendar at a glance

**Weeks 1–2 — Fix the store first.** Verify/upload screenshots (the #1 leak), ship the ratings-engine build through TestFlight → App Review, publish landing page, set up the weekly scorecard habit. No promotion yet — traffic sent to a broken page is wasted.

**Weeks 3–6 — Community seeding.** 2 community posts/week from the list below (rotate, never spam), 3 short-form videos/week, first SEO article live, ask 5 friendly parents for honest reviews after real use. Goal by week 6: 15+ ratings, first organic keyword rankings.

**Weeks 7–12 — Scale what worked.** Double down on the 2 channels with best response, start Apple Search Ads test, send all 10 outreach emails (below), publish remaining SEO articles, pitch 2 podcasts. Goal by week 12: 40+ ratings, 1,000+ downloads/mo run rate.

Post cadence: Tue/Thu mornings for Reddit/FB (parent scroll time), videos any day but consistent.

## Organic channels (specific, with draft copy)

**Reddit** — r/Parenting (3.9M), r/kindergarten, r/ECEProfessionals, r/ScienceBasedParenting (strict — comment, don't self-promote), r/homeschool, r/ScreenTime. Rules first; most allow "I built this" posts in designated threads.

Draft (r/Parenting, self-promo-allowed thread):
> **I got tired of the iPad standoff, so my kids now read sight words to unlock their apps. I built the app that does it.**
> Dad of two here. The daily fight in our house wasn't screen time itself — it was that screen time was *free*. So I built SmartyPass: it locks the apps you pick using Apple's Screen Time system, and to unlock them my daughters listen to a sight word and tap the right one — 10 in a row and their apps open for the window I set, then iOS re-locks automatically. Wrong answer resets the streak, so guessing is pointless. The free version is genuinely usable (one blocked app, Pre-K words). No accounts, no ads, it collects zero data — it's just me, not a startup. Happy to answer anything about how the Screen Time API works, or take feature requests on the chin.

**Facebook groups** — search + join: "Science of Reading — What I Should Have Learned in College" (~230k, no direct promo: participate, answer sight-word questions, app in profile), "Kindergarten Parents," "Homeschooling with dyslexia," local moms groups. FB groups convert best of any channel for this demo but punish drive-by promo — budget 2 weeks of genuine participation first.

Draft (where promo allowed):
> Sharing something I made as a dad, in case it helps another family: an iPhone app where kids earn their screen time by reading Dolch sight words. It locks games/videos with Apple's built-in Screen Time system; 10 words in a row unlocks them for the time you choose, then it re-locks itself. Free to try (no account, no ads, collects nothing). Would love brutal feedback from parents in the trenches.

**Other:** Hacker News "Show HN" (solo-dev + Screen Time API angle plays well; drives press, not customers), Product Hunt launch (week 5, after ratings exist), Mumsnet apps board, teacher-adjacent: ask 3 kindergarten teachers you know to mention it in class newsletters (parents ask teachers "what app should we use" constantly).

## Content engine — 10 short-form video concepts (TikTok/Reels/Shorts)

1. **The Standoff** — kid begs for iPad; parent hands it over silently; app asks "find *jump*"; kid reads, unlocks, both happy. Text: "We don't fight about screens anymore."
2. **Guess-proof** — adult tries to guess through 10 words randomly, fails at 3, streak resets. "4 choices × 10 in a row = 1-in-a-million. They HAVE to read."
3. **POV: you're 6** — screen recording of the whole child flow with kid narration, confetti, countdown.
4. **The re-lock** — timelapse: apps unlock, timer runs out, iOS slams the shield back with no parent touching anything. "The app doesn't even need to be open."
5. **2-minute setup** — real-time setup speedrun with timer overlay.
6. **Sight words explained in 30s** — pure value, no pitch: what Dolch words are, why fluency depends on them. (Science-of-Reading audience magnet.)
7. **was/saw** — the look-alike-words difficulty demo; teachers will share this one.
8. **Screen time guilt** — talking head: "Pediatricians say limit screens. Nobody says how to stop the fight. Here's what worked in our house."
9. **My daughters are the QA team** — solo-dad-builds-app story arc; kids testing on iPad minis. People buy from people.
10. **Free vs Premium honesty** — "the free version actually works; here's exactly what $30/year adds." Disarming transparency performs.

Repurpose each across all three platforms; hook in first 1.5s; captions always on.

## SEO — 5 article topics (publish on the landing page / GitHub Pages blog)

1. "How to make kids earn screen time on iPhone (no third-party spyware)" — targets *earn screen time iPhone*; walk through Screen Time API approach, position SmartyPass.
2. "Dolch sight words by grade: printable lists + how to actually practice them" — targets *dolch sight words list*; huge evergreen volume; app is the CTA.
3. "Apple parental controls: what Screen Time can and can't do in 2026" — targets *apple parental controls loopholes*; honest audit, SmartyPass fills the gap.
4. "Apps that lock games until kids read: the honest comparison" — targets *read to unlock apps*; compare ReDirect, 1Question, Carrots&Cake, SmartyPass fairly (fair = credible = converts).
5. "Screen time and early readers: what the research says" — targets informational queries; cites the early-literacy research doc already in this repo.

Format each: 1,200–1,800 words, H2s matching related searches, FAQ block, one screenshot, CTA to the App Store.

## Apple Search Ads — recommendation: small YES, but not before week 7

At 0 ratings, paid traffic converts terribly — fix ratings first. From week 7 (once ≥15 ratings and real screenshots):
- **Campaign 1 — Brand defense:** exact match "smartypass", "smarty pass". $3/day. Cheap insurance.
- **Campaign 2 — Niche exact:** exact match "read to unlock", "earn screen time reading", "kids earn screen time", "reading app blocker". $7/day, target CPA ≤ $3.
- **Skip broad/discovery campaigns** entirely at this budget. Kill anything with CPA > $5 after 2 weeks. Total: ~$300/month test. Do not create campaigns until the week-7 gate is met.

## Partnerships & PR — 10 outreach targets (drafts; you send)

Template (personalize the first line per target):

> Subject: A solo dad-built app your readers might love — kids read to unlock their screen time
>
> Hi [name] — [personal line: reference their recent piece/episode on X].
> I'm Eric, a dad of two and solo developer. I built SmartyPass because the screen-time fight in our house was really a reading-practice problem in disguise: it locks the apps parents choose using Apple's Screen Time system, and kids unlock them by reading sight words — 10 in a row, then it re-locks automatically. No accounts, no ads, zero data collected.
> Happy to send a promo code, a 2-minute demo video, or answer anything about why most "screen time" apps are trivially bypassed by kids (fun rabbit hole). Either way, thanks for the work you do.
> — Eric Fortuna, ericfortuna1@gmail.com · App Store: https://apps.apple.com/us/app/smartypass-read-to-unlock/id6787551682

Targets:
1. **Techmomogy** (parenting-tech blog) — app roundups for parents.
2. **Common Sense Media** — submit for app review (their reviews rank forever).
3. **The Mom Hour podcast** — screen-time episodes recur.
4. **Melissa & Lori Love Literacy podcast** — Science of Reading flagship; pitch the sight-word angle, not the app.
5. **Reading Rockets** (WETA literacy org) — tools/apps listings.
6. **Cool Mom Picks / Cool Mom Tech** — indie-app friendly.
7. **9to5Mac / MacStories weekend app picks** — the Screen Time API + Live Activity implementation is genuinely nerdy enough to pitch; MacStories loves indie craft.
8. **r/apple "indie app of the week" style threads + AppAdvice** — low effort, occasional big spikes.
9. **A kindergarten-teacher influencer** (e.g., large #scienceofreading TikTok/IG accounts — pick 2-3 whose content matches; offer lifetime unlock, no strings).
10. **Moms Demand… local PTA newsletters** (2-3 local schools) — tiny reach, highest trust; often the first 10 paying customers.

## Landing page — draft ready

`landing-page-draft.md` in this folder is written to drop into your existing GitHub Pages repo (`github-pages/`) as `index.md`. I did NOT touch that repo — it deploys live on push. Copy it in yourself when ready.
