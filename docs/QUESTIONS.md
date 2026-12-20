# Questions for the owner

Questions saved instead of asked (owner's instruction, day 152: "be more autonomous … save
questions"). Each has the default I've gone ahead with; nothing waits on an answer.

| # | Day | Question | What I did meanwhile |
|---|---|---|---|
| 1 | 152 | **Publish a release?** v3.1.0 and v3.2.0 are both ready on `main`. Publishing is your call. | Nothing published. To publish: `git push origin main:release/v3.2.0` (includes everything in v3.1). |
| 2 | 152 | **Later chapters: one more era per life, or more?** Each life now has at most one later chapter (Monet 1925, Cézanne 1874, Renoir and Verlaine 1887, Valadon 1925, Colette and Picasso 1947, Beauvoir and Sartre 1971). Some could have a third (e.g. Picasso 1971 would be wrong, he left Paris; Colette 1947 is her last). | Stopped at one per life; none of the others has a documented Paris life in another of the game's eras without a stretch. |
| 3 | 152 | **Lives with no later chapter** (Rimbaud, Van Gogh, Lautrec, Satie, Stein, Hemingway, Fitzgerald, Dalí, Kiki, Baker, Morrison) either died before the next era or left Paris. Should they get a deeper first story instead (more steps, more choices)? | Next work: more choices with lasting effects inside those first stories. |
| 4 | 152 | **Bob Dylan post-game career** from the v3 brief stays out: CLAUDE.md says living people stay out. Want a fictional 1960s folk singer instead? | Left out; no substitute built. |
| 5 | 152 | **Paloma Picasso and Sylvie Le Bon de Beauvoir** are alive, so they don't appear (Paloma's 1949 birth is mentioned only as "a daughter"). OK? | Kept out. |
| 6 | 152 | **Montmartre in 1925** reuses the maquis corner of the map as 12 rue Cortot. A dedicated 1925 map of the Butte (avenue Junot, the Lapin Agile, the vineyard planted 1933 is too late) would be more accurate. Worth a pass? | Reused the existing map with era names, descriptions and props. |
| 7 | 152 | **Windows editor** has been closed since day 141. When you next open Godot, a smoke run is queued and the `.uid` files for three new scripts will be generated; I'll bring them back into the repo. | CI (headless Godot 4.8) runs every test on every push meanwhile. |

## Answers (day 159, interview before a 4–5 hour study block)

| Topic | Owner's answer | Taken as |
|---|---|---|
| Release | Publish v3.2.0. | `release/v3.2.0` pushed on day 159 (#1 closed). |
| Focus, in order | Deeper first stories; play-quality pass; a proper Montmartre 1925 map; more later chapters. | Work plan for days 159+. (#2, #3, #6 answered.) |
| Dylan slot | An invented 1960s folk singer. | (#4) Where was not answered. Default: a playable invented life in the 1971 era on the Left Bank, clearly marked as invented in FACT_AND_FICTION. |
| Godot on the PC | Yes, and it needn't be minimized; the owner studies on another computer. | Open the editor on the PC to run in-engine tests and smoke screenshots. (#7) |
| Story depth | Not answered. | Default: 2–4 more steps per life from real events, and 1–2 more choices with lasting effects. |
| Tone for hard parts | Not answered. | Default: honest but not graphic, as the ending cards already are. |
| Balance | Not answered. | Default: tune with the 30-day simulator toward a steady challenge. |
| Working while away | Scheduled follow-up runs in the chat, about every 30–45 minutes, for about 5 hours. | Each run commits, tests in CI, merges, syncs. |
| Notifications | Only on problems. | Push only when tests fail or something blocks. |

| 8 | 159 | ~~**Godot can't be opened from the cloud.**~~ **Closed:** the owner opened the editor at 08:50 PT; in-engine tests 4889/4889 and smoke (38 screens) passed on the PC. It's a portable `C:\Tools\godot\godot.exe`, not an installed app, so the computer-use tools don't list it, and any computer-use step would wait for your approval anyway. | CI keeps running every engine test headless. When you next open Godot yourself, the queued smoke run fires; or pin Godot to the Start menu so it shows up as an app. |
| 9 | 169 | ~~**Montmartre 1925 map**~~ **Done day 170.** (owner's focus item 3) needs maps that change by era, which the engine doesn't have yet. | Deferred, with a full plan in docs/PLAN-montmartre-1925.md; it's the next task. No answer needed unless you'd rather skip it. |
