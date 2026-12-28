# History in the game

*For players: [FACT_AND_FICTION.md](FACT_AND_FICTION.md) summarises what's fact, interpretation and fiction. This file is the working record with sources.*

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

### Beauvoir

- **1943 — Remembering the Occupation** (after step `louisiane`)
- **25 August 1944 — Liberation** (after step `family`)
- **1949 — The Second Sex** (after the story ends)
- **December 1954 — The Mandarins** (after the story ends)
- **5 April 1971 — The 343** (after the story ends) · choice
- **19 April 1980 — Sartre's funeral** (after the story ends)
- **14 April 1986 — Montparnasse** (after the story ends)

### Sartre

- **1940–1941 — Remembering the camp** (after step `upstairs`)
- **1944 — No Exit** (after step `castor`)
- **1952 — The break with Camus** (after the story ends)
- **4 January 1960 — Camus** (after the story ends)
- **October 1964 — The Nobel Prize** (after the story ends) · choice
- **20 May 1968 — The Sorbonne** (after the story ends)
- **15 April 1980 — The funeral** (after the story ends)

### Picasso

- **June 1932 — Retrospective** (after the story ends)
- **26 April 1937 — Guernica** (after the story ends) · choice
- **June 1940 — Occupation** (after the story ends) · choice
- **October 1944 — After the Liberation** (after the story ends)
- **April 1949 — The Dove** (after the story ends)
- **8 April 1973 — Mougins** (after the story ends)

### Dali

- **June 1931 — Soft watches** (after the story ends)
- **February 1934 — The trial** (after the story ends)
- **August 1936 — Lorca** (after the story ends)
- **August 1940 — America** (after the story ends)
- **28 September 1974 — Figueres** (after the story ends)
- **23 January 1989 — The end** (after the story ends)

### World

- **1872 — After the Commune** (era 1872 from day 2)
- **28 January 1887 — The tower** (era 1887 from day 2)
- **April 1925 — Arts Décoratifs** (era 1925 from day 2)
- **29 October 1929 — Black Tuesday** (era 1929 from day 10)
- **January 1947 — The coldest winter** (era 1947 from day 2)
- **1971 — Les Halles** (era 1971 from day 2)

## v3.1 lives and eras (days 102–105)

Beauvoir, Sartre (1947), Picasso (1925) and Dalí (1929), the 1929 and 1947 eras and their
people. Facts checked against these, with the less certain ones looked up on 19 December 2026:

- Beauvoir: Deirdre Bair, *Simone de Beauvoir* (1990); Beauvoir, *America Day by Day* (1948),
  *Force of Circumstance* (1963); the 343 manifesto, *Le Nouvel Observateur*, 5 April 1971.
- Sartre: Annie Cohen-Solal, *Sartre* (1985). The radio series *La Tribune des Temps modernes*
  began on 20 October 1947 and was cancelled after six weeks (A. Moody, "Conquering the
  virtual public", Bloomsbury, 2014). *Les Mains sales*, Théâtre Antoine, April 1948.
- Camus: 18 rue Séguier, 1946–1950 (Paris walking-tour records; paris.fr Camus walk); left
  *Combat* in June 1947; *La Peste*, June 1947 (Larousse).
- Vian: 98 rue du Faubourg-Poissonnière from 1942 (paris.fr, "Le Paris enjazzé de Boris Vian");
  Le Tabou, 33 rue Dauphine.
- Picasso: John Richardson, *A Life of Picasso*, vol. III (2007); Musée Picasso chronology.
- Dalí: Ian Gibson, *The Shameful Life of Salvador Dalí* (1997); Fundació Gala-Salvador Dalí
  catalogue raisonné (Galerie Goemans, 20 November–5 December 1929, eleven works, Breton's
  preface; Centre Pompidou notice for *Parfois je crache par plaisir sur le portrait de ma mère*).
- 1929 and 1947 Paris: Musée Carnavalet; the Galerie Maeght opened in December 1945.

Where a source was unsure (Gréco's and Éluard's 1947/1929 addresses, Buñuel's room), the game
gives the quarter only.

## History during play (day 107)

Cards that arrive mid-story or on a given day of an era: Fantin-Latour's *Un coin de table*
(Rimbaud), Manet and Renoir at Argenteuil (Monet), the Hiroshige copies (Van Gogh), Pamplona
(Hemingway), *L.A. Woman* (Morrison); and for everyone in an era, the German occupation until
1873, the new Opéra, the Opéra-Comique fire (25 May 1887, 84 dead) and General Boulanger at the
Gare de Lyon, *La Revue nègre*, the 1947 strikes, and the Beaubourg competition (Piano and
Rogers chosen in July 1971; Centre Pompidou). The fire and Beaubourg were looked up on
19 December 2026; the rest are standard facts.

## The countryside (days 109–111)

- **Argenteuil** (eras 1872 and 1874): Monet lived there from late 1871 to 1878 — first the
  Maison Aubry, then from 1874 the pink house with green shutters; his floating studio-boat;
  the regattas, the road bridge and the railway bridge he painted; the poppy fields. Renoir
  painted beside him in the summer of 1874. The inn and its keeper are invented.
- **Giverny** (eras 1925 and 1929): Monet's house from 1883, the water garden dug from 1893,
  the big studio of 1915 where he painted the water-lily panels that went to the Orangerie in
  1927; his cataract operation in 1923; Clemenceau's visits; Blanche Hoschedé-Monet keeping the
  house; the Hôtel Baudy. Monet's six full-time gardeners and the one who washed the lilies from
  a boat, and the road he paid to have tarred against the dust, were looked up on 19 December
  2026 (MoMA; Fondation Monet history). The gardener Gaspard is invented.
- Giverny is not offered in 1887, though Monet lived there then: the water garden that is the
  heart of the scene didn't exist yet.

## Montmartre (day 113)

1874 and 1887. The windmills and the Moulin de la Galette's dance hall; the cabaret on rue des
Saules, called the Cabaret des Assassins until André Gill's rabbit sign (dated 1875 or 1880 by
different sources) made it the "Lapin à Gill"; Suzanne Valadon living with her mother and son at
7 rue Tourlaque, where Lautrec had the top-floor studio (both looked up on 19 December 2026);
the Sacré-Cœur, begun in 1875. Fernande and Barnabé are invented.

## Auvers-sur-Oise (day 114)

1872 and 1874. Cézanne arrived in September 1872 and lived at 66 rue Rémy with Hortense and
their son; Dr Gachet bought his house in April 1872, kept a printing press (signing his own
prints "Paul van Ryssel") and Cézanne made five etchings on it in 1873; *The Hanged Man's House*
(1873) was in the first Impressionist exhibition and was Cézanne's first sale; Pissarro, at
Pontoise, painted beside him in 1873–74; Daubigny lived in Auvers and painted from his
studio-boat, the *Botin*, and had resigned from the Salon jury in 1870 over Monet's rejection.
Looked up on 19 December 2026 (Art Institute of Chicago; Musée d'Orsay; Yokohama Museum of Art;
National Gallery of Art). Van Gogh's weeks in Auvers (1890) fall outside the game's eras.

## Suzanne Valadon and Josephine Baker (days 117–118)

- **Valadon** (1887): the circus fall, modelling as "Maria" for Puvis de Chavannes, Renoir and
  Lautrec, the name "Suzanne" from Lautrec, Degas's "You are one of us" (dated about 1890 by
  some sources, 1894 by others, so the game says "a few years later"), five drawings at the
  Salon of the Société Nationale des Beaux-Arts in 1894 with Bartholomé's support, and etching
  on Degas's press (Aware Women Artists; LRB; Time). Satie, Mousis, rue Cortot and her funeral
  are standard facts.
- **Baker** (1925): landing at Cherbourg on 22 September 1925; *La Revue nègre* at the Théâtre
  des Champs-Élysées on 2 October; the Folies Bergère from 1926 (sources date the banana skirt
  1926 or 1927, so the game gives no year); Chez Joséphine on rue Fontaine, 1926, with Pepito
  Abatino; French citizenship by marrying Jean Lion in 1937; the Resistance; the Panthéon on
  30 November 2021 (France 24; paris.fr; ministère des Armées; PBS). Looked up 19 December 2026.

## Toulouse-Lautrec (day 119)

1887: the studio at 27 rue Caulaincourt (the corner of rue Tourlaque); Cormon's studio and Van
Gogh; Aristide Bruant's Le Mirliton, which hung his work and for which he made his first
lithograph in 1887; Valadon; Theo van Gogh buying *Poudre de riz* for Goupil; eleven works with
Les XX in Brussels in February 1888 at Octave Maus's invitation; the 1890 challenge to Henry de
Groux in Van Gogh's defence; the clinic at Neuilly in 1899; his death at Malromé on 9 September
1901 (looked up 19 December 2026: EBSCO; Encyclopaedia Britannica; Museo Thyssen). The Moulin
Rouge opening (6 October 1889) and the Albi museum (1922) are standard facts.

## Erik Satie (day 121)

1887: leaving his father's house for the foot of Montmartre and the cabaret pianist's life;
calling himself a "gymnopédiste"; the Sarabandes (1887) and Gymnopédies (1888); the bohemian
costume; Henri Rivière's shadow theatre at the Chat Noir. Then 6 rue Cortot (1890), the
Auberge du Clou and Debussy, Valadon (1893), Arcueil (1898), *Parade* (1917), his death on
1 July 1925 (looked up 19 December 2026: EBSCO; Larousse; Clef Notes, Illinois Public Media).
When he started at the Chat Noir (late 1887 or 1888) differs between sources; the game doesn't say.

## Street detail, Montparnasse and Les Halles (days 122–123)

Captions on street furniture, era by era (looked up 19 December 2026):
- Wallace fountains: the first installed in August 1872, boulevard de la Villette (paris.fr;
  Wallace Collection). Guimard's Métro entrances, 1900–1913 (Wikipedia). Faivre's "On les
  aura!", the 2nd National Defence Loan, 1916 (Library of Congress). The Citroën lights on the
  Eiffel Tower, 4 July 1925 to 1934 (toureiffel.paris; Stellantis/Citroën press, 2025). Work on
  the tower began in January 1887; artists' protest in *Le Temps*, February 1887.
- Montparnasse: Le Dôme 1898, La Rotonde 1911, Le Select 1923, La Coupole 20 December 1927 with
  its basement dance hall from December 1928, the Closerie des Lilas 1847 (Wikipedia; Christie's;
  Sortir à Paris). The Jockey, November 1923 at 146 boulevard du Montparnasse, moved across the
  boulevard in 1932 (Reid Hall, Columbia University). Rodin's *Balzac* at the carrefour Vavin,
  July 1939 (Larousse; the Met). Foujita came in 1913; Calder in 1926.
- Les Halles: Baltard's pavilions finished between the 1850s and 1874; the market moved to Rungis
  in March 1969; demolition began in 1971 (Larousse; Wikipedia; Paris Zigzag). The forts des
  Halles and their wide hats; onion soup at dawn. Zola thought of *Le Ventre de Paris* (1873)
  while walking through Les Halles with Paul Alexis in 1872 (Vizetelly's introduction).
- Dropped rather than guessed: when the tin cups were taken off the Wallace fountains; when
  Au Pied de Cochon opened; a Guimard entrance at Vavin in particular.
- Liberties: each quarter is compressed onto one screen (the Closerie sits closer to Vavin
  than it is; the Coupole faces the Select across the boulevard, as in life, but every façade
  faces the viewer); Saint-Eustache is drawn small; Hélène, Bastien, Mère Josette, Émile and
  Lisette are invented.

## The Latin Quarter (day 124)

Looked up 19 December 2026: the Hemingways at 74 rue du Cardinal-Lemoine, January 1922 to
August 1923, above a bal musette (Lonely Planet; Paris Insider's Guide, quoting the plaque);
his writing room at 39 rue Descartes, the hotel where Verlaine died in January 1896
(World in Paris; Sortir à Paris); Joyce at 71 (Lonely Planet; Fodor's). The Panthéon a
mausoleum for good with Victor Hugo's funeral in 1885, followed by some two million people
(Historical Marker Database; Apollo); before that it changed between church and temple with
the regimes (Hérodote). After May 1968, rue des Écoles, rue Saint-Jacques and the boulevard
Saint-Michel were asphalted (Time); Paris notes that such conversions stayed marginal
(paris.fr), so the caption names only those streets.
- Liberties: the bal musette is assumed still open in 1925 and 1929; Hemingway's Café des
  Amateurs is given its name in the 1920s only; the Panthéon stands on the square, which in
  life is a few streets up the hill.

## Street detail in Montmartre and the villages (day 125)

Looked up 19 December 2026: Argenteuil's road and railway bridges were both blown up by
retreating French troops in 1870–71 and were being rebuilt when Monet arrived; he painted the
road bridge under repair in 1872 and the rebuilt bridges repeatedly in 1873–74, and the railway
bridge's iron was forged locally (Christie's; Smarthistory; Musée d'Orsay). Monet's Water Lilies
opened at the Orangerie on 17 May 1927, a few months after his death (Wikipedia; EBSCO).
Montmartre's captions (the Commune beginning over the cannons on the Butte on 18 March 1871,
the basilica voted in 1873 and begun in 1875, Le Chat Noir opened in 1881 per paris.fr) are
common knowledge checked against those sources. Giverny's memorial stands for the near-universal
village memorials of the 1920s, not a surveyed copy of Giverny's own.

## Paul Cézanne (day 130)

Looked up 19 December 2026: his son Paul born 4 January 1872; Pontoise from autumn 1872 and
Auvers from September 1872 with Hortense and the baby, painting beside Pissarro; Dr Gachet let
him work in his studio and was his first buyer; *The Hanged Man's House* (1873) shown at the
first independent exhibition, April 1874, and his first painting sold to a collector; sixteen
paintings in 1877; his father found out about his family in 1878; Vollard's show, November
1895 (World History Encyclopedia; Art Institute of Chicago; Crystal Bridges; Wikipedia).
His death in October 1906 after a storm caught him painting is common knowledge.
Left out where sources disagree: the year he married Hortense (1882 or 1886).

## Colette (day 133)

Looked up 19 December 2026: *L'Enfant et les sortilèges* premiered at Monte Carlo on 21 March
1925, libretto by Colette, music by Ravel; she met Maurice Goudeket, a pearl dealer, in 1925 and
married him on 3 April 1935; he was arrested by the Gestapo in Paris (1941) (Wikipedia;
Encyclopaedia Universalis; Encyclopedia.com; Orlando, Cambridge). *La Fin de Chéri* (1926), *Sido*
(1929), the Académie Goncourt (1945), her death at the Palais-Royal on 3 August 1954 and the
state funeral are standard facts. Her divorce from Jouvenel is dated 1924 or April 1925, so the
game doesn't date it. Her affair with her stepson is left out.

## The Iron Tower (day 134)

The artists' protest against the tower (*Le Temps*, 14 February 1887; Garnier, Gounod, Maupassant,
Dumas fils among the signers; "inutile et monstrueuse"), the tower's completion in March 1889
and Hugo's burial in the Panthéon (1885) are standard facts. Riveting teams and Eiffel's safety
rails are described in general terms. Théo Barrault is invented.

## After the Fire (day 135)

Looked up 19 December 2026: the law of March 1872 on transporting condemned Communards to New
Caledonia, the first convoy (the *Danaé*, 3 May 1872), about 3,800 deported in twenty convoys
1872–1878, and the amnesty voted in 1880 (paris.fr, "Les 150 ans de la Commune"; Lissagaray);
the Hôtel de Ville burned on 24 May 1871; the Tuileries ruins stood for twelve years (American
University, Mapping the Impressionist Imprint). Jeanne and Gabriel Fabre are invented.

## Biguine (day 137)

La Coupole's basement dance hall opened on 24 December 1928, with Filiberto Rico's Creole band
as its main orchestra (Wikipedia, La Coupole). The Jockey (to 1932), Calder's circus (Paris,
1926–1930s) and the Wall Street crash (October 1929) are covered above or standard facts.
Léon Dorval is invented; the biguine is described in general terms.

## The Hanging (day 138)

The first independent exhibition, 15 April–15 May 1874 at 35 boulevard des Capucines (looked up
for Cézanne, day 130); Louis Leroy's "L'Exposition des impressionnistes" in *Le Charivari*,
25 April 1874, named after Monet's *Impression, soleil levant*; Monet and Renoir at Argenteuil
in summer 1874 (above). "Some thirty painters" and the red walls are standard descriptions.
Jules and his master are invented.

## Montparnasse in 1971 (day 139)

The Dôme, Rotonde, Select, Coupole, Closerie and Grande Chaumière were all still open in 1971;
the Tour Montparnasse was built 1969–1973 (210 m). Émile and Lisette, invented, stay on.

## The Marais (day 141)

Looked up 19 December 2026: Victor Hugo lived at 6 place des Vosges from 1832 to 1848, and the
Maison de Victor Hugo opened there on 30 June 1903 (Maisons de Victor Hugo; slash-paris); the
Marais became Paris's first secteur sauvegardé in 1964 under Malraux (Wikipedia; Musée du
Patrimoine). Hugo's return in 1870, his funeral in 1885, Louis XIII's statue, rue des Rosiers
as the Pletzl and Morrison on rue Beautreillis in 1971 are standard facts. Left out: the date
of the Jewish martyr's memorial, which I couldn't confirm. Madame Bonnet and Pierre are invented.

## Kiki de Montparnasse (day 145)

Looked up 19 December 2026: born 2 October 1901; with Man Ray 1921–1929; the Jockey from 1923;
the sold-out 1927 show at the Galerie au Sacre du Printemps; crowned Queen of Montparnasse at a
gala at Bobino in 1929, aged 28, by Henri Broca; memoirs with Foujita's preface (1928 or 1929 —
sources differ) and the 1930 English edition with Hemingway's introduction; her cabaret Babel
(1937); her death on 29 April 1953 and the inscription on her grave at Thiais (Met, Leonard A.
Lauder Research Center; Wikipedia; paris.fr; Artnet; The Spectator). Her arrest and
internment later in life are left out.

## Pierre-Auguste Renoir (day 146)

Looked up 19 December 2026: *La Loge* at the first exhibition (Courtauld; culture.gouv.fr's list
of his exhibits); painting beside Monet at Argenteuil in summer 1874, joined by Manet on
22 July (Art Institute of Chicago); 35 rue Saint-Georges, where the 1877 show was organised
(culture.gouv.fr); the *Bal du moulin de la Galette* (1876) at the third exhibition (1877).
His porcelain-painting start, the boating party at Chatou (1880–81) and his death at Cagnes on
3 December 1919 are standard facts. The number of works he showed in 1874 differs by source.

## Life threads (day 147)

Bonds, allowances and debts per life (data/life_threads.json; see docs/LIFE_DEPTH.md). The
episodes they paraphrase are standard biography: Rimbaud's return to Charleville in spring 1872
while Verlaine tried to reconcile with Mathilde; Verlaine's mother's money; Monet's debts and
loans from Manet at Argenteuil; Cézanne's allowance from his father, who didn't know about his
family until 1878; Pissarro's "our Cézanne" (letter of September 1872, Art Institute of
Chicago); Theo and Vincent at 54 rue Lepic and Theo's letter to their sister in 1887 about how
hard it was; Lautrec's mother's support and his 1887 pastel of Van Gogh; Hadley's trust fund
and Pauline Pfeiffer of Vogue in 1925; Fitzgerald's advances from Scribner's; Picasso and Olga
at 23 rue La Boétie. Hadley and Olga join the game as people you can meet in 1925.

## The café card deck (data/cards.json)

The face cards' one-line bios. The less familiar claims were looked up on 19 December 2026:

- Anna de Noailles: the first woman made a commander of the Légion d'honneur, on 11 January
  1931 (annadenoailles.org; Encyclopedia of World Biography).
- Édith Piaf: found in October 1935 by Louis Leplée, owner of Le Gerny's, singing at the corner
  of rue Troyon and avenue Mac-Mahon, near the Étoile (paris.fr Piaf walk; Encyclopædia
  Universalis).
- Berthe Morisot: in seven of the eight Impressionist exhibitions, missing only 1879 after her
  daughter's birth (National Gallery, London; Musée d'Orsay).

The others (Van Gogh's Paris years, Monet's *Impression, Sunrise*, Rimbaud, Verlaine,
Baudelaire's 1857 trial, Django Reinhardt's hand, Satie at the Chat Noir, Josephine Baker in
*La Revue nègre* and the Resistance, Colette at the Palais-Royal, Hugo's funeral, Stein and
Durand-Ruel) are standard facts found in any reference. Everyone on a card has died. The deck
itself is invented: Ondine's deck from the Café des Heures Perdues, which is why every era's
café can play it.

## Day 149: later chapters

- Cézanne in 1874: three works in the catalogue, *A Modern Olympia* lent by Gachet, *The Hanged
  Man's House* his first sale to a collector, sixteen works in 1877 (Musée d'Orsay; The History
  of Art, "Cézanne, Pissarro and the Impressionist Years").
- Monet in 1925: road tarring against dust and the gardener in the boat (NGV Monet timeline;
  Fine Arts Museums of San Francisco, "Late Monet"); cataract operation 1923, death 5 December
  1926, Orangerie opened May 1927 (Musée de l'Orangerie).

## Day 150: later chapters (2)

- Valadon at 12 rue Cortot 1912–1926 and *La Chambre bleue* (1923) (Centre Pompidou; Musée de
  Montmartre catalogue "à l'atelier de la rue Cortot, 1912-1926").
- Colette: Académie Goncourt May 1945, president 1949, arthritis, Goudeket and the Œuvres
  complètes 1948–1950, state funeral 1954 (Encyclopædia Universalis; Encyclopedia.com).
- Picasso: Gilot at Grands-Augustins from May 1946, Claude born May 1947, Madoura at Vallauris
  1946–47 (Musée national Picasso-Paris; Centre Pompidou).
- Montmartre in 1925: Sacré-Cœur consecrated 1919; Métro under the Butte (line A, 1910–1912).

## Day 151: later chapters (3)

- Renoir: *The Large Bathers* 1884–87, shown at Georges Petit May–June 1887, unsold two years
  (Clark Art Institute; The Morgan Library); Aline Charigot, Pierre 1885, marriage 1890.
- Verlaine: hospitals from summer 1886, Vanier at 19 quai Saint-Michel (Lepelletier, *Paul
  Verlaine, sa vie, son œuvre*, 1907; 1890s.ca).
- Beauvoir: appeal of the 343, *Le Nouvel Observateur* no. 334, 5 April 1971; Choisir 1971.
- Sartre: *La Cause du peuple* from 1970; *L'Idiot de la famille* 1971–72 (Larousse; Le Temps).

## Days 153–154: lasting choices

- Verlaine left Paris with Rimbaud on 7 July 1872, having gone out to fetch medicine for Mathilde;
  Rimbaud had spent part of the spring of 1872 back in Charleville (Lepelletier 1907).
- Kiki and Man Ray parted in 1929, when Lee Miller became his assistant and companion; accounts
  of the break differ, so both choices say so.
- "Testimony against Gertrude Stein" (Matisse, Braque, Tzara, Salmon, the Jolases), supplement
  to *transition*, February 1935.

## Day 171: Satie in 1925

- Hôpital Saint-Joseph room arranged by Étienne de Beaumont (15 February 1925); the Hôtel Istria;
  Caby, Milhaud, Brancusi as carers; death 1 July 1925; the Arcueil room (Interlude.hk; Robert
  Orledge in *Erik Satie* (Cambridge, 2021 ed.); Gresham College lecture "Erik Satie: Poet,
  Playwright and Composer").

## Day 178: Cadaqués, Pamplona, the hospital

- Dalí's summer of 1929 at Cadaqués with Buñuel, Magritte, Goemans, Éluard and Gala (Fundació
  Gala-Salvador Dalí chronology).
- Hemingway at San Fermín, 1923–27; the 1925 party and Cayetano Ordóñez as the model for Pedro
  Romero (Lesley M. M. Blume, *Everybody Behaves Badly*, 2016).

## Day 179: Asnières, London, the Riviera, Chicago

- Van Gogh at Asnières with Émile Bernard, spring–summer 1887; *Restaurant de la Sirène* (1887,
  Musée d'Orsay and Ashmolean versions) (Van Gogh Museum, letters edition notes).
- Verlaine and Rimbaud at 34 Howland Street from September 1872, in Vermersch's old room;
  Rimbaud's British Museum reader's ticket, 1873 (Graham Robb, *Rimbaud*, 2000).
- The Murphys, Villa America, La Garoupe and the Hôtel du Cap; the Fitzgeralds at Antibes in
  August 1925 (Amanda Vaill, *Everybody Was So Young*, 1998); Picasso at Juan-les-Pins, summer
  1925 (John Richardson, *A Life of Picasso*, vol. 4).
- Beauvoir and Algren: Chicago, February and September 1947; Wabansia Avenue (Beauvoir,
  *Beloved Chicago Man*, letters, 1998).

## Day 181: Arcueil, Saint-Bernard, Malromé, Belley

- Satie at 22 rue Cauchy, Arcueil, 1898–1925 (Robert Orledge, *Satie the Composer*, 1990;
  Ornella Volta, *Satie Seen Through His Letters*, 1989).
- Saint-Bernard (Ain), bought by Utter in 1923 (Musée de Montmartre; June Rose, *Mistress of
  Montmartre*, 1998).
- Malromé, bought by Adèle de Toulouse-Lautrec in 1883; the salon portrait, 1886–87 (Musée
  Toulouse-Lautrec, Albi; Julia Frey, *Toulouse-Lautrec: A Life*, 1994).
- Stein and Toklas at the Hôtel Pernollet, Belley, from 1924; Bilignin from 1929 (Toklas,
  *What Is Remembered*, 1963).

## Day 194: later chapters (Rimbaud 1874, Hemingway 1929, Fitzgerald 1929, Stein 1929, Baker 1947)

- Rimbaud and Germain Nouveau in London, 178 Stamford Street, 1874; two Illuminations in
  Nouveau's hand; teaching in Reading; the manuscript to Verlaine in Stuttgart, 1875; La Vogue
  edition 1886 (Graham Robb, *Rimbaud*, 2000).
- Hemingway at 6 rue Férou with Pauline from 1927; *A Farewell to Arms*, Scribner's, September
  1929; the Callaghan bout and Fitzgerald's long round, June 1929 (Morley Callaghan, *That Summer
  in Paris*, 1963; Hemingway's claim of 39 rewrites, *Paris Review* interview, 1958).
- Zelda with Egorova, 1927–30; breakdown April 1930; Post story fees (Matthew Bruccoli, *Some
  Sort of Epic Grandeur*, 1981).
- Stein and Toklas at Bilignin 1929–43; Plain Edition and *Lucy Church Amiably*, 1930; *The
  Autobiography of Alice B. Toklas*, 1933 (Linda Wagner-Martin, *Favored Strangers*, 1995).
- Baker's Resistance work and Resistance Medal 1946; Les Milandes leased 1937, bought 1947;
  marriage to Jo Bouillon 3 June 1947; the Rainbow Tribe; March on Washington 1963; Bobino and
  death, April 1975; Panthéon, 30 November 2021 (Jean-Claude Baker and Chris Chase,
  *Josephine: The Hungry Heart*, 1993).

## Day 195: Morrison's spring 1971

- Pamela Courson and the flat at 17–19 rue Beautreillis; the trip through Spain to Morocco,
  April 1971; *L.A. Woman* released April 1971; Morrison told the band he would return;
  *An American Prayer* (1978), the surviving Doors setting his 1970 poetry recordings to music
  (Stephen Davis, *Jim Morrison: Life, Death, Legend*, 2004).

## Day 197: decisions in later chapters

- Cézanne and Pissarro painting side by side at Pontoise and Auvers, 1872–74 (Joachim Pissarro,
  *Cézanne and Pissarro: Pioneering Modern Painting*, MoMA, 2005).
- Renoir's "pearly" manner after the dry period (Barbara Ehrlich White, *Renoir*, 1984).
- Picasso's gift of ten paintings to the Musée national d'art moderne, 1947 (Jean Cassou,
  director).
- *L'Idiot de la famille* vol. 3, 1972; no fourth volume.
- The 343 and the insults, Charlie Hebdo cover of 12 April 1971; Beauvoir at 11 bis rue
  Schœlcher.

## Day 201: Kiki in 1947

- Kiki after the war, singing in Montparnasse cafés; Man Ray in Hollywood 1940–51; Foujita in
  Japan until 1949; her death in 1953 and Foujita at the funeral (Billy Klüver and Julie
  Martin, *Kiki's Paris*, 1989). Her 1927 exhibition of paintings at the galerie Au Sacre du
  Printemps sold out.

## Day 202: Dalí in 1971

- Dalí's annual stays at the Hôtel Meurice; his ocelot Babou (1960s–70s); the Morse
  collection's museum at Beachwood, Ohio, opened 7 March 1971; Púbol bought for Gala in 1969
  and visits by written invitation; the Teatre-Museu Dalí, Figueres, opened 28 September 1974;
  Gala's death in 1982; Dalí's in 1989 and burial in the museum (Ian Gibson, *The Shameful
  Life of Salvador Dalí*, 1997; Meryle Secrest, *Salvador Dalí*, 1986).

## Day 203: Vallauris, Rozven, Brest

- Picasso at the Madoura pottery of Suzanne and Georges Ramié, Vallauris, from the summer of
  1946, working there seriously from 1947; staying at Louis Fort's house, Golfe-Juan; La
  Galloise from 1948 (John Richardson; Françoise Gilot, *Life with Picasso*, 1964).
- Colette's house at Rozven, Saint-Coulomb, 1910–1926; her daughter "Bel-Gazou" (Judith
  Thurman, *Secrets of the Flesh*, 2000).
- Brest, rebuilt after 1944; Recouvrance (the Kerlan family and shop are invented).

## Day 204: Essoyes; Pamplona and the Riviera in 1929

- Renoir at Essoyes from summer 1888; house bought 1896; buried there, 1919 (Musée d'Orsay;
  Barbara Ehrlich White, *Renoir*, 1984). Hemingway at San Fermín, July 1929; the Fitzgeralds at
  Cannes, summer 1929 (Bruccoli).

## Day 234: timeline and poster dates looked up

- Kiki's sold-out show of paintings at the Galerie Au Sacre du Printemps, 1927 (Metropolitan
  Museum, Modern Art Index Project; Kunstmuseum Basel).
- Picasso's three first pieces at Madoura, July 1946; sustained work from summer 1947 (Museu
  Picasso, Barcelona; picasso.fr).
- La Rose Rouge at 53 rue de la Harpe from 1947, at 76 rue de Rennes from September 1948
  (data.bnf.fr; paris.fr). Le Tabou, 33 rue Dauphine, 11 April 1947.
- Colette in the Académie Goncourt, May 1945, president 1949 (Universalis); Judith Gautier the
  first woman there, 1910 (Classiques Garnier).
- Stein's Bilignin lease and her poodle Basket, 1929 (National Portrait Gallery, Smithsonian).
- Púbol: deed dated 1 June 1970; work there from 1969 (Fundació Gala-Salvador Dalí).

## Day 236: All Saints', Saint Catherine's Day, Epiphany

- Chrysanthemums on graves: from the mid-19th century, general after 11 November 1919 (Ville de
  Paris; Guichet du savoir, Lyon, quoting *Le Monde illustré*, 1919).
- Catherinettes in the 1920s: Anne Monjaret, "La fête de la Sainte-Catherine à Paris dans les
  Années folles", *Ethnologia Europaea* 25, 1995; champagne and dancing in the showrooms of the rue
  de la Paix (*Evening Post*, 26 January 1924); a Carven group on the Champs-Élysées, 1959.
- Porcelain beans from 1875 (Fondation Napoléon). Bread ration cut from 250 to 200 grams on
  1 September 1947, against 350–375 under the Occupation (*Press*, 23 and 29 August 1947).

- Whom each life remembers. Looked up: Zaza Lacoin, 25 November 1929 (Penguin; t-online), and the
  attempts to write her story (*Literary Review*); Satie, Debussy and the *Élégie* of 1920; Lautrec's
  brother, 1867–68; Sido, 25 September 1912, and the funeral Colette missed (*Livres Hebdo*); Valadon's
  mother, 1915 (Encyclopedia.com). The others are from general knowledge and not looked up one by one.

## Day 239: the places you travel to

- The giants of Pamplona: eight figures, four pairs of kings and queens, by Tadeo Amorena, 1860
  (Ayuntamiento de Pamplona).
- London pillar boxes: green as standard from 1859; the first red ones in July 1874, and about ten years to
  repaint them all (Wikipedia, "Pillar box" and "Post box").
- The El's cars were brown and orange from about 1939 into the 1950s (chicago-l.org, "Liveries").

## Days 240–248: the ten ideas

Everything the player makes, and everything that happens to it, is invented. These are the facts the ten
ideas stand on, and where they were looked up (24 and 25 December 2026).

**Paying in pictures (day 242).** Père Tanguy took canvases for paint (Musée Rodin's notice of Van Gogh's
portrait of him). Agostina Segatori's Café du Tambourin showed Van Gogh's pictures, and he and Segatori
quarrelled when it failed (vangoghletters.org, letter 571 and its notes). Monet destroyed at least fifteen
canvases before his exhibition of 1909, in May 1908 (press reports of the day): the painted-over and burnt works
of `legacy.json` lean on that habit.

**The bargain (day 245).** "What really happened" is Van Gogh on his almond blossom: perhaps the best and
most patient thing he had done, painted calmly; the next day he fell ill, and could hardly work for two
months (vangoghletters.org, letters 857, 863 and 865, spring 1890). The game takes his side against the
idea that misery makes the work.

**The exhibition of 1971 (day 246).** Invented throughout. A visitors' book entry is signed only by
invented people; nobody living then is quoted.

**The evenings (day 247).** One card at the end of each says what's documented and what isn't.
- *The Room in Brussels:* the police statements and the judgment in translation (mag4.net/Rimbaud, documents of
  10–19 July 1873: the revolver, the wrist, twenty francs for the journey, the withdrawn complaint); the
  hotel and its two rooms (La Libre Belgique, 5 February 2004; the plaque in the rue des Brasseurs). Verlaine
  was let out on 16 January 1875. Rimbaud was eighteen by then and seventeen in the game's 1872; the two are
  shown as poets who quarrel about money and leaving, and nothing else.
- *The Night Before the Opening:* thirty artists, about 165 works, one franc, about 3,500 visitors (National
  Gallery of Art, "1874: The Birth of Impressionism"; World History Encyclopedia; the First Impressionist
  Exhibition on Wikipedia, also for Monet standing up for Cézanne). The hanging, Edmond Renoir's catalogue and
  Count Doria's purchase of *The House of the Hanged Man* are from the standard account (Rewald), not looked up again.
- *A Canvas in the Corner:* what Valadon told a writer in 1928 (Van Gogh Museum, *Contemporaries of Van
  Gogh*, cat. 132, and the notes at artistsvangoghloved.com). Lautrec's offer of a duel was in Brussels in January 1890.
- *Three in the Morning:* 14 January 1893, the proposal, the unsent letters (interlude.hk; Sartle; *The Common
  Reader*, Washington University; Wikipedia, "Erik Satie"). The Auberge du Clou is where they knew each other from.
- *A Question of Flames:* Hemingway's letters to Fitzgerald of about 24 and 28 November 1929 (Cambridge edition's
  dates; texts and context in Bruccoli). By then Stein had parted with Cézanne's apples, so the picture over
  the table is the portrait of Madame Cézanne.
- *Stones in His Pockets:* the invited first showing on 6 June 1929 with Man Ray's film, Dalí in Figueres
  (Johns Hopkins, Project MUSE 9780299284732), the stones (Centre Pompidou's focus on the film), the tangos and
  *Tristan* (TCM), and the two makers' indignation at their success in *Mirador*, October 1929.
- *Without a Coat:* the Vians' party of 12 December 1946 and the word "tartine-partie" (accounts after Beauvoir's
  *La Force des choses* and Vian's biographers); Sartre's version from "Merleau-Ponty vivant". His tribute
  to Camus is from *France-Observateur*, 7 January 1960, reworded.
- *Four in the Morning, Rue Fontaine:* Chez Joséphine opened in 1926 (paris.fr). Kiki's exhibition was in
  1927, and Baker's return at Bobino in April 1975.
- *Half a Sandwich:* the "lost Paris tapes" are doubtful, and the card says so (Wikipedia, "The Lost Paris Tapes").

**The first ten minutes (day 248).** The flea market and the café are invented. Tanguy's shop was in the
rue Clauzel; *La Revue nègre* opened at the Théâtre des Champs-Élysées on 2 October 1925, about ten days
after the company landed at Cherbourg; Colette was fifty-two and divorced from Henry de Jouvenel that April; Van
Gogh turned thirty-four in March 1887 and lived with Theo, who sold pictures for Boussod, Valadon & Cie and
couldn't sell his. The potato is an old way of cleaning a dirty picture. Don't: it does harm.

**What they say to your face (day 249).** The second-person lines only change who is spoken to. Changed because
the old ones were wrong: Gertrude Stein no longer owned the *Woman with a Hat* in 1925 (she had sold it to her
brother Michael and his wife Sarah; SFMOMA, "Matisse's Femme au chapeau: From Scandal to Icon"), so her walls have
Juan Gris's *Flowers*, which she bought in 1914 (Metropolitan Museum, 2021.395.3). Suzanne Valadon's mother had been
dead ten years by 1925, and Camille Monet forty-six; their birthdays say so now. Émile Bernard had been sent away from Cormon's
in 1886, and is at Tanguy's shop. From the standard biographies, not looked up again: Fitzgerald's nine pages on
*A Farewell to Arms* and what Hemingway wrote under them (June 1929); Dr Hemingway hoping for nicer people in the
stories (December 1925, reworded); Lautrec pinning up Valadon's drawings and asking whose they were; Blanche
Hoschedé-Monet staying on at Giverny after 1926. The letters from home are invented, for the mothers (and one
father) who were alive to write them.

**Names.** A search for a painter called Honorine Vial (the invented woman behind *What Survives*) found
none. The judges, the paper *Le Clou* and its small ads are invented.

## Day 250: a gift and a challenge for each life

`data/natures.json` says what each does and, in 'because', why. All from the standard biographies and letters, not looked
up again unless noted: Rimbaud's letters of May 1871 and the evening with Carjat's sword-stick (winter 1871–72); Verlaine's
"Art poétique" and "Il pleure dans mon cœur"; Cézanne on Monet ("only an eye", reported by Vollard); the house, garden and
servants at Argenteuil and the begging letters; Renoir's answer to Gleyre; Van Gogh's more than two hundred Paris pictures,
and the letters about bread and coffee; Lautrec's *tremblement de terre*; Degas buying Valadon's drawings; Vollard's 115
sittings and the shirt front; Satie's directions to the player (the nightingale with toothache is from 1913) and the walk
home to Arcueil (from 1898); the Steins' walls, and Gertrude's quarrels; Hemingway's mornings, and *The Torrents of Spring*;
Fitzgerald's "How to Live on $36,000 a Year" (*Saturday Evening Post*, April 1924); Colette at *Le Matin*, and Willy's locked
door, which is her own account; Baker's nights (Chez Joséphine opened in December 1926); Picasso and Paul Rosenberg, next
door in the rue La Boétie; Kiki elected queen of Montparnasse (1929); Dalí's laughing fits and the streets he couldn't cross;
Beauvoir's hours and hotels; Sartre's lecture of 29 October 1945, his roll of banknotes and his tips; Morrison's beard. They
are caricatures with one feature each, as a game has to be.

Who shows whom round on the first morning: Verlaine and Rimbaud, Banville and Verlaine, Renoir and Monet (both ways), Theo
and Vincent, Bernard and Lautrec, Aline Charigot and Valadon, Zola and Cézanne, Toklas and Stein, Hadley and Hemingway, Zelda
and Fitzgerald, Olga and Picasso, Miró and Dalí, Sartre and Beauvoir (both ways) and Pamela Courson and Morrison knew each
other. Lucien, Margot, Jacques, Marcel, Yann and Madame Pipelet are invented. So is everything any of them says.

The pavement of the boulevard is wider than it was, and people keep the hours of what they were (painters with the light,
Sartre and Beauvoir at the Flore in the morning and again from late afternoon); the hours of any one day are invented.

## Known liberties

- Cards after a story ends arrive together as an epilogue ("the years pass"); the map stays in the life's own era.
- Choices change stats and flags only; the history itself doesn't change.
