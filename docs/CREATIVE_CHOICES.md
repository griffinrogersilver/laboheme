# Creative choices waiting for the owner

Overnight of 21 December 2026. For each decision: the alternatives (at least three), which
one is built now as the placeholder, and what a swap would take. The owner answers in the
morning; the answer is then built and the entry moved to "Settled".

## Open

Afternoon of 21 December 2026 (owner away 15:40–19:40). Each is built and playable; the owner
picks later.

### 13. Gallery encores (new mechanic)
- **A (built): less time.** 80% or more offers an encore with a quarter less time, twice.
- B: the same level faster (more steamers, quicker wind, more lamps), same time.
- C: a remix: the same level in the next era's colours with new rules (e.g. the Starry Night at dawn).
- D: no encores; a medal (bronze/silver/gold) on the Gallery list instead.
Swap: one function per level (`_setup` reads `hard`); about an hour for all of them.

### 14. The seven original Gallery levels (concepts)
- **Morrison** — SETTLED (owner, 21:12): *The Rehearsal Room* (rhythm, invented music) **and** *Dawn at
  Père-Lachaise* (exploration), both kept; *Pages in the Wind* dropped. The other six were played as
  browser sketches (artifact "Bohemian Paris: the Gallery") and await picks.
- **Beauvoir** — built: *A Table at the Flore* (keep writing, fend off visitors). Alt: a typing game
  with invented lines; a debate game (pick arguments); a cycling tour of 1940s France.
- **Sartre** — built: *The Lecture* (crowd squeeze, Club Maintenant 1945). Alt: a café-table chess
  game; a "nausea" perception puzzle (spot the odd object); a newspaper-selling run (Libération).
- **Colette** — built: *Cats at Dusk* (gather the cats at Saint-Tropez). Alt: a music-hall mime act
  (rhythm); a garden-tending game; a letter-sorting game at the Palais-Royal.
- **Kiki** — built: *The Pose* (balance while painters sketch). Alt: singing at the Jockey (rhythm);
  a darkroom game with Man Ray's methods (invented images); painting her own naive canvas.
- **Baker** — built: *Sheet Music* (stealth past inspectors). Alt: a Revue nègre-era dance (invented
  music); running Les Milandes (a small management game); flying (she was a pilot in the war).
- **Kerlan** — built: *Kan ha diskan* (call-and-response memory). Alt: leading a fest-noz chain
  dance; recording her album (mixing faders); a ferry crossing to the islands.
Swap: each is one file in `scripts/gallery/`; a replacement is a morning's work.

### 15. Colette 1947: the raft decision
Sent to the owner in full on 22 December 2026 (they asked to read the options first):
- **A (built):** memories / *Gigi* on stage and screen (Commerce 4) / answer the letters (Charm 4).
- B: **The Goncourt vote.** On the jury since 1945, she sends her December vote from the raft by
  Maurice: vote for the favourite, Jean-Louis Curtis's *Les Forêts de la nuit* (the real 1947
  winner); vote for a young unknown whose manuscript moved her (invented, Charm 3); or abstain and
  write a sharp paragraph about prizes (Prose 4).
- C: **Cocteau next door.** Her Palais-Royal neighbour climbs the stairs to propose writing for the
  stage together: dictate scenes from the raft; say no but let him draw her; or send him away with
  a story he can keep (Prose 3). They never wrote a play together: it would be labelled invented.
- D: no decision; keep the chapter as it was.
- **Settled 22 December 2026: A + B.** The raft decision stays, and the Goncourt vote is built as a
  second decision after the Goncourt lunch (step `vote`).

Night of 24–25 December 2026, while building the ten ideas (`docs/design/TEN_IDEAS.md`). Each is built and
playable as **A**; the others are what it could have been.

### 16. The villain of the café's own story (What Survives)
- **A (built): Madame Personne**, who tidies away what nobody asked for. She was a painter, everybody has
  forgotten her, and she can't bear anybody else to be remembered. You can win by asking her name.
- B: Tic-Tac, as before: a thief of hours. Clear, but it has nothing to do with making anything.
- C: nobody at all: the enemy is damp, moth and removal vans. Truest, and hard to argue with.
- D: a collector who buys up everything and shows it to nobody.
Swap: `data/plots/lost_hours.json` and her entry in `data/npcs.json`; two or three hours.

### 17. How a work of yours lasts
- **A (built): one roll, kept secret.** Whether a thing lasts is settled when it's made and by where it
  goes (a friend keeps better than a stall; a risk is remembered longer than a safe one). You see chances
  in words ("will last", "is in danger"), never numbers, and only 1971 tells.
- B: show the odds as percentages. Fairer, and less like life.
- C: no luck: good enough work lasts. Then nothing you do with it matters.
Swap: `Legacy.word()` for B; `Legacy.odds()` for C. Under an hour.

### 18. The Saturday judges
- **A (built): 21 invented judges**, three to an era, each wanting one thing and hating one thing (a
  colonel, four compositors, the cabmen, nine people and a goat).
- B: real critics of the day (Leroy, Fénéon, Vauxcelles…). Tempting, but it would put words in their mouths every week.
- C: the friends at your table judge, and nobody else. Smaller and kinder.
Swap: `data/verdict.json`.

### 19. What the demon wants
- **A (built): your night.** It offers three hours of work for your sleep; the work is always a little worse by
  daylight, and you can catch it out.
- B: your friends: it asks you to skip the table.
- C: your body: drink. Left out on purpose; the drink demon already exists, and this one shouldn't sell anything.
Swap: `data/bargain.json`, and the three small rules in `systems/bargain.gd`.

### 20. The evenings: which nine
- **A (built):** the room in Brussels; the night before the first Impressionist show; Van Gogh's canvas in the
  corner; Satie at three in the morning; the flames; Un Chien Andalou; the Vians' party; Chez Joséphine
  (invented); a bench in 1971 (invented).
- Others that would work: the banquet for the Douanier Rousseau in 1908 (Picasso, Stein); the shadow theatre at
  the Chat Noir (Satie, Lautrec); Colette's kiss at the Moulin Rouge in 1907; Beauvoir and Sartre in the
  crowd on 26 August 1944; Kiki and Hemingway, who wrote the introduction to her memoirs.
Swap: each evening is one entry in `data/evenings.json` and one set in `art/evening_sets.gd`; about an hour.

### 21. The ending
- **A (built): an exhibition in the café's back room** in 1971, with empty frames for what's lost.
- B: a museum: grander, and it would have to be a real one.
- C: an auction: everything you made, in lots, with what it goes for. Funny, and it makes money the measure.
Swap: `ui/exhibition_screen.gd` is one wall; C would be half a day.

### 22. The first ten minutes
- **A (built): the flea market.** 1971, a tray of radishes, something in a frame, and three things behind it (a bill
  for paint, a blue page, a feather). An hour into the life you see what it was.
- B: begin in the life itself, and find the frame at the end. Quicker; then the first hour has no question in it.
- C: begin at the exhibition, on an empty wall with your name over it.
- The three offered lives are Van Gogh, Colette and Baker (a picture, a page, a song). Rimbaud, Satie or
  Valadon could stand in for any of them.
Swap: `data/prologue.json`; the three things are drawn in `art/prologue_sets.gd`.

### 23. The rent, for somebody with nothing to hang (day 249)

A painter who can't pay can offer the concierge a picture. Four of the six careers couldn't, and an ordinary
player of a singer or a writer was on the landing on day 15.

- **A.** *(built)* An evening's work for the concierge, once every three weeks: her letters, verses for her
  niece's wedding, singing at it, painting the stairs, carrying the coal, tea with her cousins.
- **B.** The municipal pawnshop, "chez ma tante": your overcoat goes in on Monday and has to come out by winter.
  Truer to all of them, and a small system of its own.
- **C.** A round of the friends at your table, who each lend a little, and remember it.
- **D.** No way out: the landing on day 15 is the lesson.

Swap: A is one file, `data/rent_by_hand.json`, and thirty lines in `systems/pay_in_kind.gd`.

### 24. The journal and the opening pages (day 250)
- **A (built): a carnet.** Cream paper; the front page has three goals (now, by Monday, this life) and five doors; a door
  opens a list, and a line in the list says more. The opening pages of a life are written on the same paper.
- B: a desk: the letters, the rent book, the notebook and the paper lying on it, each one picked up.
- C: no pages at all: the concierge tells you how things stand when you ask her.
Swap: B is a new front page over the same lists (`systems/journal_book.gd`), about a morning.

### 25. Which gift and which challenge (day 250)
Each is one line of data with its reason (`data/natures.json`), and any can be changed in a minute. The ones with a real
alternative: **Lautrec** (built: every drink costs him his health; or: he tires on a long walk), **Baker** (built: tires
faster; or: gives her money away), **Kiki** (built: no good before noon; or: never has a sou), **Morrison** (built: company
does him less good; or: the bottle), **Verlaine** (built: can't be alone; or: the green hour).

### 26. Which lives are kind to a beginner (day 250)
- **A (built):** Van Gogh, Verlaine, Colette, Baker and Stein: one for each craft, with an income, a friend or a
  name to start from.
- B: the three out of the back of the frame only (Van Gogh, Colette, Baker).
- C: your own bohemian first, with nobody's history to live up to.
Swap: one line in `scripts/ui/title_screen.gd` (`KIND`).

## Settled

Answered by the owner at 12:30 on 21 December 2026: the built version kept for **every** choice,
with two additions:

- **#2 After the Fire:** keep the petition (A) **and** add the dead man's library (D) as a second
  decision (built, day 205: buy and sell them on, leave them, or (Charm 3) give the notebooks to
  his family first).
- **#11 Rozven:** keep the house above the beach, with a proper low granite-cottage front
  (built, day 205: a new `cottage` façade, granite blocks and a slate roof).

The full alternatives as they were offered:


#### 1. Annie Kerlan: a second decision in her story (story direction; invented life)

Where: `data/plots/kerlan.json`, a new step after the fest-noz. Kerlan's story had one decision
(which record to make); the owner's guideline is 1–2 per chapter.

- **A. A letter from Brest** *(built as the placeholder)*. Her mother asks her to come home
  to the family's fishing-tackle shop. Go home for the summer (and write her best songs
  there), send a letter instead, or (friendship with Yann 40) ask Yann to go in her place.
  Ties her Paris career to the Breton family she left.
- **B. The demonstration.** 1971: the Breton cultural movement holds a rally in Paris for
  teaching Breton in schools. Sing for it (risking the record company), stay away, or (Music 6)
  write a song for it. More political; fits the period's real Breton revival.
- **C. Yann.** Yann has loved her since Brest and finally says so. Say yes, say not now, or
  (Charm 5) find a way to keep the duo and the friendship. A love story; changes the tone of
  her ending at Bobino.
- **D. The English producer.** Before the label decision, a London producer offers to take
  her to England for a year. Go, refuse, or (Commerce 4) negotiate a single in Breton on the
  B-side. Sharpens the "sing in English?" theme that runs through her story.

Swap: replace the `letter_home` step (one JSON object); about ten minutes, plus a test run.

#### 2. After the Fire (1872, Jeanne Fabre): a decision for the guest story

Where: `data/plots/after_the_fire.json`, after the letter to her deported brother.

- **A. The petition** *(built)*. Sign a petition for mercy for the deported Communards with
  her, tell her to wait, or (Charm 4) speak for Gabriel to a deputy's office.
- **B. A fugitive at the stall.** One of Gabriel's comrades, still wanted, asks to hide
  among her book crates. Hide him, turn him away, or find him a way out of Paris.
- **C. A proposal.** A widowed grocer offers to marry Jeanne and keep the family. Advise her
  to accept, to refuse, or to bargain for the stall to stay hers.
- **D. A dead man's library.** She's offered the books of a Communard shot in May. Buy them,
  refuse, or find his family first.

#### 3. The Hanging (1874, Jules the framer's apprentice)

Where: `data/plots/the_hanging.json`, after Le Charivari's review.

- **A. Jules's master** *(built)*. The master forbids Jules to help "the laughing-stocks".
  Stand by the painters, keep the job, or (Commerce 3) make the painters pay their bills.
- **B. A cheap offer.** A dealer offers to buy the most jeered-at picture for almost nothing.
  Take it for the painter, refuse, or (Charm) talk him up.
- **C. Jules paints.** Jules admits he wants to paint, not frame. Encourage him, warn him,
  or take him to watch Pissarro work.
- **D. The critic.** A critic mocks the pictures to the painters' faces at the show. Answer
  him, ignore him, or get him to look again.

#### 4. The Iron Tower (1887, Théo Barrault the riveter)

Where: `data/plots/iron_tower.json`, after the artists' protest.

- **A. The strike** *(built; historical: the tower's workers struck in 1888 and won a raise
  and a bonus for staying to the end)*. Strike, keep working, or (Prose 4) put the men's case
  to the engineers in writing.
- **B. A safer job.** His mother wants him in a factory, on the ground. Tell him to stay on
  the tower, to take the job, or to ask for work in the drawing office.
- **C. A girl at the Galette.** Théo falls for a dancer who thinks the tower is ugly.
  Encourage, tease, or take them both up the scaffolding to see the view.
- **D. The opening.** Jump to the 1889 opening: climb the tower with him on the first day, or
  watch from the Trocadéro.

Swap for 2–4: replace the one decision step in each guest story (one JSON object each).

#### 5. Left Bank (1925, Ruth Ames): a decision for the guest story

Where: `data/plots/lost_generation.json`, after she takes the room.

- **A. Six months' money** *(built)*. The money runs out early: cable home, proofread nights
  at the Paris Tribune, or (Prose 4) sell the paper a sketch of Paris under her own name.
- **B. The married writer.** A famous married writer takes an interest in Ruth's pages, and
  in Ruth. Warn her off, let her decide, or make sure she keeps the pages.
- **C. The cable.** Her father cables: come home or be cut off. Go, stay, or wire a reply in
  French that he can't read.
- **D. French.** Ruth decides to write in French. Discourage her, encourage her, or find her
  a tutor at the Sorbonne.

#### 6. Biguine (1929, Léon Dorval)

Where: `data/plots/biguine.json`, after the Jockey.

- **A. The contract** *(built)*. A Champs-Élysées bandleader offers a jazz season, no biguine.
  Stay with the biguine, take the money, or (Music 5) write a tune that's both.
- **B. Rue Blomet.** The Bal Nègre on rue Blomet, where the Caribbean community dances,
  against La Coupole where the tourists do. Where should Léon play?
- **C. Home.** A letter from Fort-de-France: his mother is ill. Go home, send money, or
  persuade the band to raise a collection.
- **D. The record label.** A label wants to record him but rename the band something
  "exotic". Accept, refuse, or negotiate his own name on the label.

#### 7. Contact Sheets (1947, Odile Marchal)

Where: `data/plots/contact_sheets.json`, after the Latin Quarter.

- **A. The magazine** *(built)*. A picture magazine wants posed pictures of young Paris.
  Shoot only what she sees, give them what they want, or (Painting 4) find real moments that
  look as good as staged.
- **B. Her brother.** Her brother comes home from forced labour in Germany, changed. Photograph
  his return, leave the camera at home, or let him take the pictures.
- **C. The studio job.** A portrait studio offers steady work: weddings and communions. Take
  it, refuse, or do both.
- **D. The famous face.** A famous writer at the Flore asks her not to publish a photo of
  him. Destroy the negative, keep it, or show him the print first.

Swap for 5–7: replace the one decision step in each guest story.

#### 8. Kiki's later chapter (1947): story direction

Where: `data/plots/kiki_1947.json` (new). History fixes the frame: after the war Kiki sang in
Montparnasse cafés, Man Ray was in Hollywood (1940–51) and Foujita in Japan; she died in 1953.

- **A. Queen without a court** *(built)*. Singing the old songs café to café; the 1947
  guest-story photographer Odile photographs her; a decision whether to write to Man Ray
  (friendship option: send him the photograph); painting again; an honest ending.
- **B. Letters to Hollywood.** The whole chapter as a correspondence with Man Ray: each step
  a letter and what it brings back (memories as playable flashback beats).
- **C. Kiki the painter.** She aims for a second show of her paintings; the steps are making
  the pictures, finding a gallery, and the opening.
- **D. A cabaret of her own.** Kiki fronts a small Montparnasse cabaret: hiring, the opening
  night, keeping it afloat. More invented, more management play.

Swap: replace the steps in one JSON file (an hour or so, with tests).

#### 9. Dalí's later chapter: era and direction (asked about by the owner at 04:00)

- **A. 1971, the Meurice** *(built)*. Dalí holds court in his suite at the Hôtel Meurice,
  walks his ocelot in the Tuileries, paints for the new Morse museum in Ohio (opened March
  1971), decides how to approach Gala at Púbol (written invitation only; friendship option:
  send a painting), and plans the Figueres Theatre-Museum (opened 1974). Adds a new life place,
  the Meurice. All documented except the dialogue.
- **B. 1925, a prequel.** Dalí's first visit to Paris (April 1926, compressed into 1925):
  meeting Picasso ("I came to see you before the Louvre"), the Louvre, Miró. Short and
  documented; plays before his 1929 story rather than after it.
- **C. 1947, a visit from America.** He lived in the US 1940–48; a mostly invented trip to
  postwar Paris to see what's left of the Surrealists, who had expelled him. Most invention.
- **D. 1971, but about Gala.** The same year, centred on Púbol and the marriage rather than
  fame: written invitations, the castle, his jealousy, her independence.

Swap: B, C or D replace `data/plots/dali_1971.json` (and B or C drop the Meurice place).

#### 10. The Meurice: how the new place looks (art)

Where: `data/scenes/meurice.json`.

- **A. Street and garden** *(built)*. The hotel's long façade along the top, the rue de Rivoli
  with a white Cadillac at the kerb, and the Tuileries below as formal gravel walks between
  rows of trees, with a basin and a Maillol bronze.
- **B. Inside the suite.** An interior map like the backstage place: the gilded salon,
  the bedroom, a canvas on an easel by the window, the corridor to the lift.
- **C. The arcade.** Only the rue de Rivoli under its arcades: shops, the hotel's door,
  traffic; the Tuileries as a strip of trees at the bottom edge.
- **D. Tuileries only.** The garden alone, larger (the Grand Bassin, the terrace by the
  Orangerie), with the hotel just an exit at the top.

Swap: redraw one scene file; about half an hour with a screenshot check.

#### 11. Three new places' looks (art): Vallauris, Rozven, Brest

Where: `data/scenes/vallauris.json`, `rozven.json`, `brest.json`.

**Vallauris (Picasso, 1947)**
- **A.** *(built)* A street of potters' workshops (Madoura on the left, the house he's
  staying in on the right) above a square of plane trees, with stacks of unfired plates.
- **B.** Inside Madoura: wheels, the kiln, shelves of drying pots, the Ramiés at work.
- **C.** The hillside: terraces of clay pits and kiln chimneys, the sea at Golfe-Juan below.

**Rozven (Colette, 1925)**
- **A.** *(built)* A house in a garden above a sand beach and the sea. Note: the game has no
  Breton-cottage façade yet, so the house is drawn with the plaster style and looks more like a
  town building than a low stone house; a granite-cottage façade would fix it (an art job).
- **B.** The cliff path: heather, the house small in the distance, rock pools below.
- **C.** Inside the house: the writing table by the window, sand on the floor, the garden door.

**Brest (Kerlan, 1971)**
- **A.** *(built)* A grey rebuilt street of shops and a bar above the stone quay and the
  harbour; fish boxes on the quay.
- **B.** Recouvrance's old streets, the part of Brest that survived the bombing, steep and
  crooked down to the river Penfeld.
- **C.** The harbour itself: warships, fishing boats, cranes, the bar at the end of the jetty.

Swap: redraw the scene file; half an hour each with a screenshot check.

#### 12. Essoyes: how the new place looks (art)

Where: `data/scenes/essoyes.json` (Renoir, 1887).

- **A.** *(built)* A village lane with two timber-and-plaster houses (Aline's family's), the
  Ource below with its washhouse, and vines with poppies on the slope.
- **B.** The riverbank close up: the washhouse, women at the water, willows, the bridge.
- **C.** The vineyard at harvest: pickers, carts of barrels, the village roofs in the distance.

Swap: redraw the scene file; half an hour with a screenshot check.


