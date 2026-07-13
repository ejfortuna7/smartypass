# Early Literacy Research Review for *SmartyPass: Read to Unlock*

*Prepared July 2026. Audience: the parent-developer of SmartyPass. Written to be readable without an education degree, but grounded in peer-reviewed reading science.*

**What SmartyPass does today (as of this review):** The device speaks a Dolch sight word aloud; the child taps the matching written word among 4 choices (with optional look-alike distractors on harder settings); a streak of consecutive correct answers lifts the screen-time shield. Word lists are Dolch, split into five levels: Pre-Primer, Primer, 1st, 2nd, 3rd grade. The mechanic is implemented in `ReadGate/ReadGate/ReadChallengeView.swift`.

---

## 1. Executive Summary

**Verdict on the current mechanic:** The spoken-word → printed-word matching task is a *reasonable, safe, motivating* early-literacy activity, but on its own it is a **weak driver of actual reading growth**, especially for your two youngest levels (Pre-Primer / Primer ≈ Pre-K–Kindergarten). Here's the honest core finding from the reading science:

- Fluent reading comes from **orthographic mapping** — the brain bonding a word's *spelling* to its *sounds* and *meaning* so the word is recognized instantly (Ehri, 2014). Mapping is driven by **connecting phonemes to letters**, i.e., decoding a word and noticing how its letters map to its sounds.
- Your current task asks the child to **recognize a whole word's silhouette** and match it to audio. That trains *visual matching and exposure*, not the sound-to-letter connections that build durable word memory. It can look like reading progress ("she got 10 right!") without producing much of it.
- This is not a fringe worry. A **2025 randomized study of 782 first-graders** found that Heggerty — the most popular phonemic-awareness program in the U.S. — improved kids' phonemic awareness but did **not** improve their word-reading or fluency, because the practiced skill wasn't connected to print/phonics (Coyne et al., 2025, reported in EdWeek). The lesson generalizes: **skills practiced in isolation from letters don't transfer to reading.** Your app currently does the mirror-image thing — letters without the sound-to-letter connection.

**The good news:** SmartyPass is *one small tweak away* from being genuinely evidence-aligned. The fix is not to throw out the tap-to-match mechanic; it's to **add the phoneme↔letter connection** on top of it, and to add a few phonemic-awareness "warm-up" routines (adapted from Heggerty) for the youngest kids who aren't ready to read whole words yet.

### Top 5 Recommendations
1. **Turn "match the word" into "map the word."** After a correct match, briefly highlight the word's letters while sounding them out (e.g., tap-to-hear each letter-sound, or animate `c-a-t` → "cat"). This converts a recognition task into a small orthographic-mapping event — the single highest-leverage change.
2. **Add a phonemic-awareness track for Pre-Primer/Primer** (rhyme, first-sound, blending, segmenting) as tap-based mini-games with **letters shown wherever possible**, so the youngest kids build the foundation whole-word matching assumes they already have.
3. **Teach the truly irregular Dolch words as "heart words"** (the, said, was, you): show the word, sound out the regular letters, and visually flag the "tricky" part to know "by heart." Most Dolch words (~63%) are actually decodable and should be *sounded out*, not memorized by shape.
4. **Add a visual/print-forward fallback that never depends only on audio.** (Directly relevant given the app's recent audio bug — see §5 Risks.) Every audio prompt should have a visible text and/or picture equivalent so a muted device or a deaf/hard-of-hearing child can still play.
5. **Keep the streak-to-unlock motivation engine** — it's the app's real strength — but attach it to activities that build *sound-letter connections*, not just picture-matching.

---

## 2. Evidence Review of the Current Mechanic (Spoken Word → Printed Word Matching)

### 2.1 What the mechanic is, in reading-science terms
The task is: hear `/kat/`, then select the printed form **cat** from `{cat, cut, cot, can}`. In the field this is a **word-recognition / auditory-to-print matching** task. It exercises:
- **Print exposure & word familiarity** (the child repeatedly sees high-frequency words in print).
- **Visual discrimination** of similar letter strings (especially on the "look-alike distractor" setting).
- **Receptive matching** of a spoken form to a written form.

It does **not**, by itself, require the child to *decode* — to connect the individual sounds in the spoken word to the individual letters in the printed word. A child can succeed by remembering "the word that starts with c and is short and fat" without ever processing the a→/a/ or t→/t/ mappings.

### 2.2 Why that distinction matters: orthographic mapping
The dominant, well-replicated model of how kids learn to read words by sight is **Linnea Ehri's orthographic mapping** (Ehri, 2014; Miles & Ehri, 2019):

> Orthographic mapping is the process of forming letter-sound connections to bond the **spellings, pronunciations, and meanings** of words in memory. Once a word is mapped, the reader retrieves it instantly on sight — no sounding-out needed.

Crucially, the Massachusetts DESE evidence-based literacy guidance (summarizing Ehri, Kilpatrick, Apel) states the mechanism plainly:

> "Orthographic mapping happens when a reader connects the **sounds** in a word to its **spelling** and its **meaning**... this process only initiates *once children become somewhat skilled at decoding*... orthographic mapping is not possible without some phonics and decoding skills."

So the driver of durable sight-word memory is **phoneme-to-grapheme connection**, not repeated visual exposure. Repeated exposure helps *consolidate* a word that is being mapped, but exposure without decoding produces slower, less reliable learning (the old "whole-word / look-say" method, which the reading-science movement specifically moved away from).

**Implication for SmartyPass:** The current mechanic sits closer to the *exposure/whole-word* end than the *mapping* end. It's not harmful, and repeated correct exposure to high-frequency words has some value — but it is **under-powered** relative to what a small design change could deliver.

### 2.3 What the research says about sight words specifically (Dolch/Fry)
- A "sight word," in research usage, is **any** word read instantly and automatically — regular or irregular (Ehri). The goal is for *all* words to eventually become sight words *via mapping*, not for a special list to be memorized as shapes.
- The **Dolch list is mostly decodable**: roughly **63% of Dolch words follow regular phonics** (can, go, red, up, see, and, run, big). These should be **sounded out**, not memorized by silhouette.
- Only a minority are genuinely **irregular** (the, said, you, was, of, come, some). Kilpatrick notes most "irregular" words have only **one** irregular letter-sound correspondence; the rest of the word is decodable. The science-of-reading approach teaches these as **"heart words"**: decode the regular letters, flag the irregular part to "know by heart," and let repeated reading bond the whole word through mapping.
- **Bottom line:** Treating the whole Dolch list as a set of shapes to visually match is the *least* efficient way to teach it. Even a light "sound it out / here's the tricky part" layer moves the app onto solid ground.

### 2.4 What the current mechanic **does** teach (fair credit)
- Builds **print awareness** and comfort with the written forms of the most common English words.
- Reinforces **word-form recognition** for words already partly known.
- Provides **spaced repeated exposure**, which genuinely aids consolidation of words the child is in the process of mapping.
- Is **motivating, low-frustration, and self-pacing** — no small thing; engagement is a prerequisite for any learning app.
- The **look-alike distractor** setting is actually its most valuable feature: forcing a choice between *cat/cot/cut/can* pushes the child to attend to *internal letters*, which nudges toward mapping. Lean into this.

### 2.5 What it **doesn't** teach (honest limitations)
- **Decoding / phonics:** no requirement to translate letters to sounds.
- **Phonemic awareness:** no blending, segmenting, or sound manipulation — the #1 predictor of early reading success and the thing Pre-K/K kids most need.
- **Orthographic mapping proper:** the sound↔letter bonding step is absent.
- **Meaning/vocabulary and comprehension:** words appear without context or meaning.
- **Production/spelling:** recognition ≠ recall; the child never builds the word.

### 2.6 Sources for this section
- Ehri, L. C. (2014). *Orthographic Mapping in the Acquisition of Sight Word Reading, Spelling Memory, and Vocabulary Learning.* Scientific Studies of Reading, 18(1), 5–21. https://library.ecu.edu/wp-content/pv-uploads/sites/257/2019/07/ehri.pdf
- Miles, K. P., & Ehri, L. C. (2019). *Orthographic Mapping Facilitates Sight Word Memory and Vocabulary Learning.* https://www.doe.mass.edu/massliteracy/skilled-reading/fluent-word-reading/word-recognition.html
- Massachusetts DESE, *Automatic Word Recognition* (evidence-based early literacy): https://www.doe.mass.edu/massliteracy/skilled-reading/fluent-word-reading/word-recognition.html
- Keys/Kilpatrick summary on heart words & Dolch decodability: https://keepreadingandlearning.com/sight-words-science-of-reading/
- eSchool News, *5 high-frequency and irregular word teaching strategies rooted in the Science of Reading:* https://www.eschoolnews.com/innovative-teaching/2026/02/10/teaching-strategies-rooted-in-the-science-of-reading/

---

## 3. The Broader Early-Literacy Landscape: The Five Pillars (and Where SmartyPass Sits)

The **National Reading Panel (2000)** — still the anchor consensus document, echoed by What Works Clearinghouse, Reading Rockets, and the "science of reading" movement — identified **five essential components** of effective reading instruction:

| Pillar | What it is | NRP / research takeaway | SmartyPass coverage today |
|---|---|---|---|
| **1. Phonemic awareness** | Hearing & manipulating the individual sounds (phonemes) in spoken words — rhyme, first sound, blend, segment, delete, substitute | Strong causal predictor of reading. **~2× more effective when taught with letters** than orally alone (NRP meta-analysis of 52 studies). Most needed in Pre-K–1. | **Not covered.** Biggest gap, esp. for the two lowest levels. |
| **2. Phonics** | Systematic letter-sound correspondences; decoding | Systematic, explicit phonics improves word reading & comprehension — *when integrated* with the other pillars, not taught in isolation. | **Not covered** (no sounding-out). |
| **3. Fluency** | Accurate, automatic, expressive reading | Built via *orthographic mapping* + repeated reading of connected text. | **Partially** — repeated exposure to high-frequency words helps a little. |
| **4. Vocabulary** | Word meanings | Essential for comprehension. | **Not covered** — words appear without meaning. |
| **5. Comprehension** | Deriving meaning from text | The ultimate goal of reading. | **Not covered** (single words, no context). |

**Where SmartyPass sits:** It touches the *edges* of Fluency (exposure) and, very lightly, word recognition — but it is essentially absent from the two pillars that matter **most for its youngest users**: **phonemic awareness** and **phonics**. For a Pre-K/K child, phonemic awareness + letter-sound knowledge are the launchpad for everything else. A whole-word matching game skips the launchpad.

### The crucial cross-cutting finding: **connect sounds to print**
The single most consistent theme across modern reading research is that **isolated skill practice doesn't transfer to reading — you must connect the skill to letters/print.**
- **NRP:** phonemic awareness instruction was **almost twice as effective when letters accompanied the sounds.**
- **FutureEd / recent syntheses:** "the power of connecting letters and sounds."
- **Coyne et al. (2025), 782 first-graders, randomized:** oral-only phonemic awareness (2014 Heggerty) raised phonemic-awareness scores (effect size ~.65) but produced **no gain in word reading or fluency**, apparently because it wasn't tied to print and the district lacked a strong systematic phonics program. Newer Heggerty editions (2018/2022) *added* print connections precisely because of this evidence.

**This is the north star for SmartyPass v1.1:** whatever activities you add, **show the letters** and **connect them to the sounds.** Don't build an audio-only phonics app; build an audio-*plus-print* app.

### Sources for this section
- National Reading Panel findings (NICHD): https://www.nichd.nih.gov/publications/pubs/nrp/findings and Reading Rockets summary: https://www.readingrockets.org/topics/curriculum-and-instruction/articles/findings-national-reading-panel
- Really Great Reading, *Five Pillars of Reading:* https://www.reallygreatreading.com/blog/what-are-five-pillars-reading
- Rice, M., et al. (2022). *Phonemic Awareness: A Meta-Analysis for Planning Effective Instruction.* Reading Research Quarterly. https://ila.onlinelibrary.wiley.com/doi/abs/10.1002/rrq.473
- FutureEd, *New Reading Research Shows the Power of Connecting Letters and Sounds:* https://www.future-ed.org/new-reading-research-shows-the-power-of-connecting-letters-and-sounds/
- Coyne et al. (2025), reported by S. Schwartz, EdWeek, *A Popular Method for Teaching Phonemic Awareness Doesn't Boost Reading:* https://www.edweek.org/teaching-learning/a-popular-method-for-teaching-phonemic-awareness-doesnt-boost-reading/2025/11

---

## 4. Heggerty Deep-Dive + Feature Map for SmartyPass

### 4.1 What Heggerty is
The **Heggerty Phonemic Awareness Curriculum** is a widely used (≈25% of U.S. pre-K–2 classrooms) program of **short, fast-paced daily oral lessons (~10–12 minutes)** delivered as whole-group call-and-response, with signature **hand motions**. It comes in leveled books (Pre-K, Kindergarten/Primary, etc.). Each daily lesson cycles through **8 phonemic-awareness skills** plus supporting activities.

### 4.2 The Heggerty daily skills (the core routines)
Each daily lesson touches these **8 skills** (plus letter/sound naming and language awareness):

1. **Rhyme** — recognize/produce rhyming words ("Do *cat* and *hat* rhyme?").
2. **Onset Fluency** — isolate the **first sound** ("What's the first sound in *sun*? /s/").
3. **Blending** — push sounds together into a word ("/m/ /o/ /p/ → *mop*"); progresses syllables → onset-rime → phonemes.
4. **Isolating Final/Medial Sounds** — identify last and middle sounds.
5. **Segmenting** — break a word into its sounds ("*dog* → /d/ /o/ /g/").
6. **Adding** — add a sound ("add /s/ to the start of *top* → *stop*").
7. **Deleting** — remove a sound ("say *cup* without /k/ → *up*").
8. **Substituting** — swap a sound ("change /k/ in *cat* to /b/ → *bat*").

Plus two support strands: **Letter/Sound recognition** and **Language Awareness** (sentences, syllables, concept of word). Newer editions **connect these to printed letters** (the fix prompted by the transfer research).

### 4.3 Evidence base for Heggerty (be honest: mixed)
- **Supportive:** builds on the well-established phonemic-awareness research base; a 2023 study found statistically significant gains in nonword reading over a year; FCRR lists it among reviewed supplements. Heggerty *reliably raises phonemic-awareness scores.*
- **Cautionary:** The **Coyne et al. (2025) randomized trial** found the older oral-only version raised phonemic awareness but **did not improve word reading or fluency.** Separately, **Clemens et al. (2021)** critiqued "advanced" phonemic-awareness training (heavy phoneme deletion/substitution *without print*), arguing there's little evidence that drilling those advanced oral skills makes kids better readers, and that class time is better spent connecting sounds to letters. Even Heggerty's own product officer states the program "was never intended to be used without a phonics-based program."
- **Design takeaway for you:** Adopt Heggerty's *routines and structure* (they're excellent, kid-tested scaffolds), but **always tie them to letters/print** and **don't over-index on the hardest manipulation skills (delete/substitute) in isolation.** Emphasize **blending and segmenting connected to letters**, which have the strongest transfer to decoding.

### 4.4 Feasibility in a tap-only, audio-in app
Your input is **audio out**; the child's response is a **tap**. That constrains which Heggerty routines port cleanly:

- **Ports well (tap = choose among options):** Rhyme (pick the rhyming word/picture), Onset/first-sound (pick the word that starts with /s/), Blending (hear sounds → tap the word/picture they make), Isolating sounds, **letter-sound recognition** (hear /b/ → tap the letter *b*).
- **Ports with design work:** Segmenting (tap sound-boxes one per phoneme — an "Elkonin box" tap sequence), Adding/Deleting/Substituting (multiple-choice: "*cat* without /k/ is …?" → tap *at*).
- **Hard/skip in v1.1:** Anything requiring the child to *produce speech* (Heggerty's oral call-and-response). You can't easily grade a spoken response; convert production tasks into **selection** tasks.

### 4.5 Concrete feature map — Heggerty routine → SmartyPass activity

> **Legend:** 🅿 = Pre-Primer (Pre-K), Ⓟ = Primer (K) — *treated in most depth*. ①②③ = 1st/2nd/3rd. 🖼 = needs images. 🔤 = shows letters (do this wherever possible per the research). 🎯 = strongest transfer to reading.

#### A. Rhyme — 🅿 Ⓟ (foundational; start here for youngest)
- **Activity "Rhyme Time":** App speaks "cat." Child taps which of 3 **pictures** rhymes: 🖼 hat / sun / dog. 🖼 (images required for pre-readers — they can't read the choices yet).
- **Text variant for Ⓟ/①:** show printed choices *cat–hat–sun* and highlight the shared `-at` rime 🔤 (introduces onset-rime in print).
- **Example items (🅿):** "Which picture rhymes with *bed*?" → red / bell / **head**(🖼). "Does *pig* rhyme with *wig*? Tap the smiley or the X."

#### B. Onset / First Sound — 🅿 Ⓟ 🎯
- **Activity "Sound Starters":** App plays /m/ (the *sound*, not the letter name). Child taps the picture that **starts** with it: 🖼 moon / sun / ball.
- **🔤 print upgrade (Ⓟ+):** after the child taps *moon*, flash the letter **m** and say "/m/ — m — moon." This is a mini letter-sound mapping — high value.
- **Example (🅿):** "Tap the animal that starts with /f/." → 🖼 fish / cat / dog.

#### C. Blending — 🅿 Ⓟ ① 🎯 (highest-value early skill)
- **Activity "Sound Blender":** App says the sounds slowly "/s/ … /u/ … /n/", then "What word?" Child taps the answer.
  - 🅿 version: tap among **pictures** 🖼 (sun / sock / sub).
  - Ⓟ/① version: tap among **printed words** 🔤 (sun / sit / sad) — now it's decoding.
- **Progression matches Heggerty:** start syllable blending ("cup…cake → *cupcake*" 🖼), then onset-rime ("/s/ …un → *sun*"), then full phoneme blending.
- **This can directly replace or precede your current match task** for the youngest kids: instead of "hear whole word, match shape," it's "hear the *sounds*, build the word" — which trains the mapping mechanism.

#### D. Segmenting — Ⓟ ① ② 🎯🔤 (pairs beautifully with your unlock mechanic)
- **Activity "Tap the Sounds" (Elkonin boxes):** Show a picture 🖼 or word 🔤 for *fish*. Show 3 empty boxes. App says "fish." Child taps each box while the app voices /f/ /i/ /sh/, one tap per sound. Then the letters drop into the boxes 🔤 (`f-i-sh`).
- **This is the single best add-on to your existing flow:** after a child correctly matches a word in the current game, run a 3-second "tap the sounds" mapping animation. Converts recognition → mapping.
- **Example (Ⓟ):** *mat* → 3 boxes, taps for /m/ /a/ /t/, letters fill in.

#### E. Isolating Medial/Final Sounds — Ⓟ ① 🔤
- **Activity "Where's the Sound?":** App: "What's the **last** sound in *dog*?" Child taps /g/ from choices (as letters 🔤 or as picture-of-mouth icons for pre-readers). Medial vowels are hardest — reserve for ① +.

#### F. Adding / Deleting / Substituting — ① ② ③ (defer for youngest; connect to print)
- **Activity "Word Magic":** "Say *snail* without the /s/." Child taps **nail** (word or picture). "Change the /b/ in *bat* to /k/." → tap **cat** 🔤.
- **Caution (per Clemens et al. 2021):** keep these **connected to letters** and don't over-drill them in isolation for young kids; they're the least evidence-supported *when oral-only*. Good as **older-level** challenge content (1st–3rd) where kids can see the letters change.

#### G. Letter–Sound Recognition — 🅿 Ⓟ 🔤🎯
- **Activity "Letter Sounds":** App plays a sound /t/; child taps the matching **letter** among 4. Or shows letter **s**, plays 3 sounds, child taps when they hear /s/. Direct, cheap to build, and exactly the "connect sounds to letters" the research demands.

#### H. Heart Words (irregular Dolch) — Ⓟ ① ② 🔤
- **Activity "Heart Words":** Show *said*. Sound out the regular letters (s…d), then show a ❤ over the tricky **ai**, and say "this part we know by heart." Child taps to build/confirm. Use ONLY for the genuinely irregular Dolch words (the, said, was, you, of, come, some, they, were, was, what, one, two). For the ~63% decodable Dolch words, use blending/segmenting instead of memorization.

#### I. Language Awareness (sentences/syllables) — 🅿 Ⓟ 🖼
- **Activity "Clap the Parts":** App says *butterfly*; child taps once per syllable (3 taps). Or "How many words: *the big dog*?" → tap 3. Lightweight, good warm-up content.

### 4.6 Suggested youngest-level (Pre-Primer / Primer) lesson flow
Mirror Heggerty's short daily cycle, but tap-based and **print-connected**:
`Rhyme (🖼) → First Sound (🔤) → Blending (🖼→🔤) → Segmenting/Tap-the-Sounds (🔤) → Letter-Sound (🔤) → [reward: streak toward unlock]`
Keep it to ~5–8 quick items so total time stays under ~3–4 minutes before an unlock — matching your existing motivation loop.

### 4.7 Sources for this section
- Heggerty Phonemic Awareness Curriculum overview: https://heggerty.org/programs/phonemic-awareness/ and Primary curriculum: https://heggerty.org/programs/phonemic-awareness/primary/
- Heggerty Kindergarten sample lessons (skills/scope): https://shop.heggerty.org/wp-content/uploads/2022/06/2022-Curriculum-Sample_Kindergarten_06-2022.pdf
- Heggerty hand-motion guide: https://shop.heggerty.org/wp-content/uploads/2020/07/Phonemic-Awareness-Hand-Motions-1.pdf
- Clemens et al. (2021), *A Critique of Advanced Phonemic Awareness Training:* https://literacy.virginia.edu/sites/g/files/jsddwu1006/files/2023-03/Clemens%20et%20al.%202021%20Advanced%20PA%20Critique.pdf
- Coyne et al. (2025) via EdWeek: https://www.edweek.org/teaching-learning/a-popular-method-for-teaching-phonemic-awareness-doesnt-boost-reading/2025/11
- Elkonin boxes (Reading Rockets): https://www.readingrockets.org/classroom/classroom-strategies/elkonin-boxes
- Reading Rockets, phonological/phonemic awareness activities (Pre-K & K): https://www.readingrockets.org/literacy-home/reading-101-guide-parents/your-pre-kindergarten-child/phonological-and-phonemic and https://www.readingrockets.org/literacy-home/reading-101-guide-parents/your-kindergartener/phonological-and-phonemic-awareness
- Phoneme-grapheme "say it, move it, map it" mapping: https://thriveedservices.com/word-mapping-activities-that-develop-orthographic-mapping/

---

## 5. Recommended Roadmap

### KEEP (don't break what works)
- The **streak-to-unlock motivation engine** — this is the app's genuine, differentiated strength. Attach it to better activities; don't remove it.
- The **Dolch leveling** structure (Pre-Primer → 3rd) — good scaffolding, keep it.
- The **look-alike distractor** mode — it's your most mapping-adjacent feature; make it the *default* for word matching, since it forces attention to internal letters.
- **AVSpeech audio prompts** — but never as the *only* channel (see Risks).

### ADD FIRST — v1.1 (highest leverage, lowest build cost)
1. **Post-match mapping animation (§4.4-D):** after any correct word match, show the letters and sound them out (`c-a-t → cat`), highlighting each grapheme. ~1–2 dev days; converts recognition into a mapping event. **Do this first.**
2. **"Tap the Sounds" segmenting mini-game (Elkonin boxes)** for Primer/1st — the best evidence-aligned tap activity.
3. **Phonemic-awareness warm-up track for Pre-Primer/Primer:** Rhyme, First Sound, Blending. Requires a small **picture library** (~40–80 simple nouns) for pre-readers — the one real asset investment.
4. **Heart-word treatment** for the ~15 genuinely irregular Dolch words; sound-it-out treatment for the decodable majority.
5. **Letter–Sound recognition mini-game** (hear /t/ → tap **t**). Cheap, high value, no images needed.

### DEFER — v1.2+
- **Add/Delete/Substitute ("Word Magic")** manipulation games — reserve for 1st–3rd, always with letters visible (per Clemens critique).
- **Vocabulary/meaning layer** (picture + short definition per word) toward comprehension.
- **Simple decodable phrases** ("the big dog") to bridge from words toward connected-text fluency.
- **Adaptive difficulty** that promotes a child from picture-blending to printed-word blending as they succeed.

### RISKS & MITIGATIONS
- **⚠ Audio dependence (acute — the app just had an audio bug).** Every current challenge *requires* hearing the spoken word; if TTS fails (bug, silent mode, hardware, or a deaf/hard-of-hearing child), the game is **unplayable and unfair**. **Mitigation:** (a) always render a **visible** representation — for word-match, optionally show a small picture of the target or a "tap to hear again" + a fallback where the target word can appear briefly then hide; (b) add a **replay-audio button** on every screen; (c) detect audio-route/mute state and surface a gentle "turn up volume" hint; (d) for new PA games, pair audio with **on-screen mouth/letter cues** so the visual channel carries enough information. Treat "works with sound off / for a non-hearing child" as a **design requirement**, not an edge case.
- **⚠ "Looks like learning" illusion.** Parents may over-trust streaks as reading progress. **Mitigation:** the mapping/segmenting additions make the practice genuinely productive; consider a simple parent dashboard framed around *sounds mastered* and *words mapped*, not just streak count.
- **⚠ Over-drilling isolated advanced PA (delete/substitute) without print** — the specific thing research warns against. **Mitigation:** keep those tasks print-connected and weighted toward older levels; emphasize blending/segmenting-with-letters for the young ones.
- **⚠ Pre-reader mismatch.** Pre-Primer kids often *can't read the answer choices* in a text-only match task, so they guess by shape. **Mitigation:** the picture-based PA track meets them where they are before whole-word matching makes sense.

---

## 6. Full Source List

**Orthographic mapping / sight words**
- Ehri, L. C. (2014). *Orthographic Mapping in the Acquisition of Sight Word Reading, Spelling Memory, and Vocabulary Learning.* Scientific Studies of Reading, 18(1). https://library.ecu.edu/wp-content/pv-uploads/sites/257/2019/07/ehri.pdf
- Ehri, L. C. (2017/revisited), orthographic mapping excerpt (WSRA): https://www.wsra.org/assets/Conference/Conference_2024/Handouts/A11_Jeffery%20Williams%20Ehri%202017%20Orthographic%20Mapping%20Excerpt.pdf
- Miles, K. P., & Ehri, L. C. (2019). *Orthographic Mapping Facilitates Sight Word Memory and Vocabulary Learning.* (in Reading Development and Difficulties, Springer).
- Ehri's phases of word reading (UFLI): https://education.ufl.edu/ufli/files/2020/03/EhriPhases.pdf
- Massachusetts DESE — *Automatic Word Recognition* (evidence-based early literacy): https://www.doe.mass.edu/massliteracy/skilled-reading/fluent-word-reading/word-recognition.html
- Kilpatrick, D. (2016). *Equipped for Reading Success.* (summarized in): https://keepreadingandlearning.com/sight-words-science-of-reading/
- eSchool News (2026), *5 high-frequency and irregular word teaching strategies rooted in the Science of Reading:* https://www.eschoolnews.com/innovative-teaching/2026/02/10/teaching-strategies-rooted-in-the-science-of-reading/
- CASRF, *Sight Words vs. High-Frequency Words:* https://www.casrf.org/post/sight-words-vs-high-frequency-words

**National Reading Panel / five pillars**
- National Reading Panel findings (NICHD): https://www.nichd.nih.gov/publications/pubs/nrp/findings
- Reading Rockets, *Findings of the National Reading Panel:* https://www.readingrockets.org/topics/curriculum-and-instruction/articles/findings-national-reading-panel
- Really Great Reading, *What Are the Five Pillars of Reading?* https://www.reallygreatreading.com/blog/what-are-five-pillars-reading

**Phonemic awareness meta-analyses & the "connect to print" evidence**
- Rice, M., et al. (2022). *Phonemic Awareness: A Meta-Analysis for Planning Effective Instruction.* Reading Research Quarterly. https://ila.onlinelibrary.wiley.com/doi/abs/10.1002/rrq.473 · ERIC: https://eric.ed.gov/?id=EJ1352772
- FutureEd, *New Reading Research Shows the Power of Connecting Letters and Sounds:* https://www.future-ed.org/new-reading-research-shows-the-power-of-connecting-letters-and-sounds/

**Heggerty — program, scope, evidence, and critiques**
- Heggerty Phonemic Awareness Curriculum: https://heggerty.org/programs/phonemic-awareness/ · Primary: https://heggerty.org/programs/phonemic-awareness/primary/
- Heggerty Kindergarten sample lessons (2022): https://shop.heggerty.org/wp-content/uploads/2022/06/2022-Curriculum-Sample_Kindergarten_06-2022.pdf
- Heggerty hand-motion guide: https://shop.heggerty.org/wp-content/uploads/2020/07/Phonemic-Awareness-Hand-Motions-1.pdf
- Heggerty's own research page: https://heggerty.org/research/phonemic-awareness-research/
- FCRR research snapshot on Heggerty: https://fcrr.org/sites/g/files/upcbnu2836/files/media/PDFs/village/snapshots/Heggerty-Snapshot.pdf
- Coyne, M., et al. (2025), randomized study reported by S. Schwartz, EdWeek: *A Popular Method for Teaching Phonemic Awareness Doesn't Boost Reading:* https://www.edweek.org/teaching-learning/a-popular-method-for-teaching-phonemic-awareness-doesnt-boost-reading/2025/11
- Clemens, N., et al. (2021), *A Critique of Advanced Phonemic Awareness Training:* https://literacy.virginia.edu/sites/g/files/jsddwu1006/files/2023-03/Clemens%20et%20al.%202021%20Advanced%20PA%20Critique.pdf

**Phonemic-awareness activities / phoneme–grapheme mapping (adaptable to app)**
- Reading Rockets, phonological & phonemic awareness activities — Pre-K: https://www.readingrockets.org/literacy-home/reading-101-guide-parents/your-pre-kindergarten-child/phonological-and-phonemic · Kindergarten: https://www.readingrockets.org/literacy-home/reading-101-guide-parents/your-kindergartener/phonological-and-phonemic-awareness
- Reading Rockets, *Elkonin Boxes:* https://www.readingrockets.org/classroom/classroom-strategies/elkonin-boxes
- Thrive Ed Services, *Phoneme–Grapheme Mapping / "say it, move it, map it":* https://thriveedservices.com/word-mapping-activities-that-develop-orthographic-mapping/

---

### One-paragraph bottom line for a busy developer
SmartyPass's spoken-word-to-printed-word matching is motivating and harmless, but by itself it mostly trains *visual recognition and exposure*, not the *sound-to-letter connections* that actually build reading — and it barely touches the two pillars (phonemic awareness, phonics) your youngest users need most. The reading science is emphatic on one point above all: **connect sounds to letters.** Keep your unlock/streak engine, then bolt on (1) a post-match "sound it out & map the letters" animation, (2) tap-based phonemic-awareness games (rhyme, first sound, blending, "tap the sounds") for Pre-Primer/Primer with pictures and letters, and (3) heart-word handling for the few truly irregular Dolch words. That turns a nice matching game into a genuinely evidence-aligned early-reading app — and, given the recent audio bug, build every one of these with a visual fallback so the app never depends on sound alone.
