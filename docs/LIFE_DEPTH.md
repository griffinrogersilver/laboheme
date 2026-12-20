# Depth in the lives (from day 147)

The owner's direction (19 December 2026): stop adding artists; make the existing lives deeper —
mechanics that grow out of each person's real life, and fuller storylines. Three phases, each
built as small, data-driven parts that can be changed or removed on their own.

## Phase 1 — Life threads (day 147)

`scripts/systems/life_threads.gd`, data in `data/life_threads.json`. The pressures that shaped
each life run alongside its story:

| Kind | What it does | Lives |
|---|---|---|
| **bond** | The person who mattered most. Friendship drifts if you stay away; at set levels it tells its story in cards; close, it keeps you inspired; neglected, it weighs on you and says why. | Rimbaud↔Verlaine, Monet↔Camille, Renoir↔Monet, Cézanne↔Pissarro, Van Gogh↔Theo, Lautrec↔Van Gogh, Valadon↔Lautrec, Stein↔Toklas, Hemingway↔Hadley, Fitzgerald↔Zelda, Picasso↔Olga, Dalí↔Gala, Beauvoir↔Sartre, Colette↔Goudeket, Kiki↔Man Ray |
| **allowance** | Money from home every so many days — only if you've written since the last payment, where the real person had to keep writing for it. | Verlaine (his mother), Cézanne (his father, kept in the dark about his family), Lautrec (his mother), Van Gogh (Theo), Hemingway (Hadley's trust fund) |
| **debt** | What you owe, growing weekly until paid; while it's worse than when you started, your reputation suffers. | Monet at Argenteuil, Fitzgerald's advances from Scribner's, Satie's landlord and piano hire, Kiki's rent |

Amounts are game numbers scaled by each era's prices, not historical sums. Bond beats and
strains paraphrase documented episodes (Rimbaud's spring 1872 in Charleville; Theo's letter
about living with Vincent; Pauline Pfeiffer's arrival in Hadley's life).

## Phase 2 — Later chapters (next)

Where a person was still alive and in Paris in another of the game's eras, finishing their
story opens a second chapter there, reached through the café clock. Planned: Monet at Giverny
(1925), Cézanne at the first exhibition (1874), Renoir and Verlaine in 1887, Valadon on rue
Cortot (1925), Picasso in 1947, Colette at the Palais-Royal (1947), Baker after the war (1947),
Beauvoir and Sartre in 1971. Each is a plot with `"character"` and its own `"era"`, so the story
engine needs no change; facts are checked chapter by chapter.

## Phase 3 — Choices with consequences (after that)

More decision points inside the existing stories, each saying what really happened, with
consequences that last: flags that change later dialogue and bond values, not just a stat bump.
