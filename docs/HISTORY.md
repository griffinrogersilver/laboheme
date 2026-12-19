# History in the game

Every life runs into the real history around it. Cards live in `data/history/<character>.json`
(and `world.json` for everyone) and are shown by `scripts/systems/history.gd` as dated story
cards after the plot step they follow, or after the life's story ends. Where a card offers a
choice, the real person's choice is among the options and the outcome text says what really
happened. Living people (Bob Dylan, planned) get documented public events only.

## How to add or correct an event

Edit the JSON: `date` (as printed), `year` (sorts the cards), `title`, `text`, `after`
(`{"plot": id, "step": id}`, `{"plot_done": id}` or `{"era": id, "day": n}`), and
optional `choices` (`id`, `label`, `outcome`, `rewards`). `tests/validate_data.py` checks the links.

## Sources

Standard biographies and reference works were used for dates; check any card against them before
changing it:

- Stein: Janet Malcolm, *Two Lives* (2007); Stein, *Wars I Have Seen* (1945) and *Everybody's Autobiography* (1937).
- Hemingway: Carlos Baker, *Ernest Hemingway: A Life Story* (1969); *A Moveable Feast* (1964).
- Fitzgerald: Matthew J. Bruccoli, *Some Sort of Epic Grandeur* (1981).
- Rimbaud and Verlaine: Graham Robb, *Rimbaud* (2000); the Brussels police and court records of July–August 1873.
- Monet: Daniel Wildenstein, *Monet, or the Triumph of Impressionism* (1996); the Musée de l'Orangerie.
- Van Gogh: the Van Gogh Museum's letters edition (vangoghletters.org).
- Morrison: Paris police report of 3 July 1971 as reported in the press.
- Paris: the Commune (1871), the Eiffel Tower works (1887), the 1925 Exposition, Les Halles (1971): Musée Carnavalet.

## The cards

### Stein

- **1933 — The Autobiography of Alice B. Toklas** (after step `auto`)
- **October 1934 — America, after thirty years** (after the story ends) · choice
- **3 September 1939 — War again** (after the story ends)
- **14 June 1940 — The Germans enter Paris** (after the story ends) · choice
- **1943 — Culoz** (after the story ends)
- **September 1944 — The Americans arrive** (after the story ends) · choice
- **27 July 1946 — What is the answer?** (after the story ends)

### Hemingway

- **October 1926 — The Sun Also Rises** (after step `sun`)
- **March 1928 — Leaving Paris** (after the story ends)
- **March 1937 — Spain** (after the story ends) · choice
- **25 August 1944 — Paris is liberated** (after the story ends) · choice
- **October 1954 — The Nobel Prize** (after the story ends)
- **1964 — A Moveable Feast** (after the story ends)

### Fitzgerald

- **October 1929 — The Crash** (after the story ends)
- **April 1930 — Zelda** (after the story ends) · choice
- **April 1934 — Tender Is the Night** (after step `tender`)
- **July 1937 — Hollywood** (after the story ends)
- **21 December 1940 — The Last Tycoon** (after the story ends)

### Rimbaud

- **10 July 1873 — Brussels** (after step `leave`) · choice
- **Autumn 1873 — A Season in Hell** (after the story ends)
- **1875 — The end of poetry** (after the story ends) · choice
- **1880 — Aden and Harar** (after the story ends)
- **10 November 1891 — Marseille** (after the story ends)

### Verlaine

- **30 October 1871 — Georges** (after step `letters`)
- **10 July 1873 — Brussels** (after the story ends) · choice
- **1884 — The accursed poets** (after the story ends)
- **1894 — Prince of Poets** (after the story ends)
- **8 January 1896 — Rue Descartes** (after the story ends)

### Monet

- **15 April 1874 — Impression, soleil levant** (after step `impressionists`)
- **5 September 1879 — Camille** (after the story ends)
- **April 1883 — Giverny** (after the story ends)
- **August 1914 — The war** (after the story ends)
- **12 November 1918 — A gift to France** (after the story ends) · choice

### Van Gogh

- **February 1888 — Arles** (after step `south`)
- **23 December 1888 — Gauguin** (after the story ends)
- **May 1889 — Saint-Rémy** (after the story ends)
- **29 July 1890 — Auvers** (after the story ends)

### Morrison

- **3 July 1971 — Rue Beautreillis** (after the story ends)

### World

- **1872 — After the Commune** (era 1872 from day 2)
- **28 January 1887 — The tower** (era 1887 from day 2)
- **April 1925 — Arts Décoratifs** (era 1925 from day 2)
- **1971 — Les Halles** (era 1971 from day 2)

## Known liberties

- Cards after a story ends arrive together as an epilogue ("the years pass"); the map stays in the life's own era.
- Choices change stats and flags only; the history itself doesn't change.
