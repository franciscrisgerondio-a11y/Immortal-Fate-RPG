# Research library for combat AI

The latest revision of the second CSC 171 submission is available in [PDF](CSC-171/Short/CSC-171-Gerondio-2-Revised.pdf) and [Word](CSC-171/Short/CSC-171-Gerondio-2-Revised.docx). It revises selected prose in 46 paragraphs of the edited manuscript. The comparison below covers the earlier edit only.

The [before-and-after comparison](CSC-171/Short/CSC-171-Gerondio-2-Edits.md) lists all 70 prose edits to the second CSC 171 submission in manuscript order.

The edited second CSC 171 submission is available in [PDF](CSC-171/Short/CSC-171-Gerondio-2-Edited.pdf) and [Word](CSC-171/Short/CSC-171-Gerondio-2-Edited.docx). It follows the submitted version’s longer abstract and uses the illustrated edition’s 22 references, including RLCard [21].

The PDF-based edition explains Group A’s action selection in Section IV.A and includes a Use of Generative AI section before the acknowledgement. Its [reference guide](CSC-171/DOI.md) identifies the edition-specific citation for RLCard.

The previous revision follows the [illustrated PDF](CSC-171/Short/CSC-171-Gerondio-Short-Illustrated.pdf). Its [eight-page PDF](CSC-171/Short/CSC-171-Gerondio-Short-Illustrated-PDF-Based.pdf), [editable Word copy](CSC-171/Short/CSC-171-Gerondio-Short-Illustrated-PDF-Based.docx), [earlier Word-based revision](CSC-171/Short/CSC-171-Gerondio-Short-Illustrated-Revised.docx) and [working manuscript](CSC-171/Short/CSC-171-Gerondio-Short-Illustrated.docx) remain separate.

The seven-page CSC 171 edition is available in [Word](CSC-171/Short/CSC-171-Gerondio-Short.docx) and [PDF](CSC-171/Short/CSC-171-Gerondio-Short.pdf). It reports the same five repetitions as the full edition. The short paper numbers its 22 references independently.

The [reference verification list](CSC-171/DOI.md) links all 53 manuscript citations to DOI records or direct sources and distinguishes arXiv versions from published editions.

The [methodology guide](phase7/README.md#reproducing-the-method) maps Section IV to the original training schedule, paired comparisons and cost analysis.

The [figure and algorithm guide](phase7/README.md#figures-and-algorithms) explains the chart labels and pseudocode conventions in both editions.

Sections II and III of the [paper](CSC-171/) explain how earlier work informs the choice of algorithms and how the game supplies the starting weights. The [implementation notes](phase7/README.md#parameter-sources) identify the relevant code.

The [revised paper](CSC-171/) combines the original three training repetitions with [two audited repetitions](phase6/README.md#independent-repetitions). The five repetitions produced 97,200 training games and 17,280 held-out games.

Section IV.A of the CSC 171 paper identifies Immortal Fate as an unreleased research prototype. The experiment measures simulated combat performance and training cost. It does not assess player experience.

**Evaluating the Performance Gains and Computational Cost of Repeated Genetic Optimization of Minimax in a Turn-Based Card Battle Game** compares standard Minimax with one and three cycles of offline genetic training in Immortal Fate. The [four objectives](../doc/research_roadmap.md#playing-strength-experiment) cover playing strength, the incremental gain from further training, variation across schools and realms, and computational cost.

The original [medium study](phase2/medium.json) completed 58,320 training battles for Fire, Earth and Sword at realms 1, 5 and 9. The 27 runs supplied locked profiles for one 10,368-game evaluation. The [Phase 6 analysis](phase6/README.md) reports all four groups, paired confidence intervals, training cost and limitations. The [Phase 7 review](phase7/README.md) covers the campaign checks, release decision and reproduction of all 17 paper tables.

**CSC 171 – Introduction to Artificial Intelligence** · [Editable Word file](CSC-171/ERDT%20Nat%20Con%202020_R%26D%20Track%20%28GERONDIO%2C%20Francis%20Cris%20P.%29.docx) · [Full PDF](CSC-171/ERDT%20Nat%20Con%202020_R%26D%20Track%20%28GERONDIO%2C%20Francis%20Cris%20P.%29.pdf) · [Findings and scope](SUMMARY.md#csc-171-training-results)

[Theoretical framework and starting weights](SUMMARY.md#theoretical-framework-and-parameter-justification) · [Project documentation](../doc/README.md) · [Current AI](../doc/combat_ai.md) · [School balance](../doc/testing.md#school-balance)

The search probe describes revision `79df295`. Later school tuning changed combat values. The newer match simulations measure wins across decks, while the probe compares individual decisions on fixed boards. See the [current offline seed protocol](../doc/combat_ai.md#experiment-seeds) for separate training, validation and test deals.

[Findings](SUMMARY.md) · [Comparison with the game](COMPARISON.md) · [Catalog as CSV](catalog.csv) · [Combat AI guide](../doc/combat_ai.md) · [Phase 1 report](phase1/README.md) · [Phase 2 protocol](phase2/README.md)

Updated 13 December 2026. The library covers **100 works**. Of these, **73** have a local PDF and **27** have a reference link only. Each note identifies a connection to the game or an experiment worth trying.

Start with [evolving card-game scores](#a01), [Hearthstone Minimax](#b01), [selective pruning](#c03), [hidden-hand sampling](#d01) and [training depth](#e01).

| Section | Works | Local PDFs |
|---|---:|---:|
| [A · Card games and evolutionary optimization](#a01) | 18 | 12 |
| [B · Card-game decisions and competition evidence](#b01) | 17 | 14 |
| [C · Minimax, ordering and selective search](#c01) | 13 | 8 |
| [D · Hidden information and opponent models](#d01) | 12 | 8 |
| [E · Evolving search and position scores](#e01) | 12 | 5 |
| [F · Robust offline selection and diversity](#f01) | 5 | 5 |
| [G · Evaluator training and statistical reliability](#g01) | 4 | 2 |
| [H · Study design and uncertainty](#h01) | 7 | 7 |
| [I · Game search, training budgets and replication](#i01) | 12 | 12 |

The expanded CSC 171 paper cites 53 works from 2017 through 2026. The [citation index](CSC-171/DOI.md) links 46 of these to local PDFs and identifies the seven remaining gaps. Section II groups the literature by question. Sections V and VI separate observations from their interpretation, and Section VII covers limitations.

## How to use the library

The paper title opens the DOI, institutional record or public manuscript. A **PDF** link opens the source of the saved copy. The filename beside it is relative to this directory. The local PDF folder is excluded from Git to avoid republishing third-party files. The CSV gives the source URL and SHA-256 digest of each local copy. A fresh clone contains the research notes, catalog and experiment. Use the source links to retrieve manuscripts individually.

**Reference only** means there is no verified local file. Some publisher pages require a subscription. These entries identify further reading and do not establish experimental results here. Some saved manuscripts are preprints or author versions and can differ from the published text. A local copy indicates availability, not peer review or replication.

## Search and scope

The search combined web searches, [OpenAlex](https://openalex.org/) title queries, bibliographies, and author and publisher archives. Bibliographic checks included [Crossref](https://www.crossref.org/). The OpenAlex queries returned 1,726 distinct candidate records before relevance filtering. Many concerned unrelated meanings of minimax or optimization. Additional sources came from direct web searches.

Searches combined game names such as Hearthstone, Legends of Code and Magic, Magic, Prismata and Dominion with terms including *minimax*, *alpha-beta*, *evaluation function*, *deckbuilding*, *genetic algorithm*, *coevolution*, *opponent modeling*, *determinization* and *search depth*. Adjacent work was included when it informed an identifiable decision in this code, such as pruning a full turn or selecting a noisy tournament winner.

This is a targeted literature search. Index coverage, title matching, language and access restrictions can leave gaps. Different versions of one work generally share an entry. Related reports and follow-up studies remain useful but are not independent replications, particularly the Prismata, Plaat and checkers series. Dates use publication, report or indexed version years. Peer-reviewed articles appear alongside technical reports, theses, preprints and one student project.

## A · Card games and evolutionary optimization

### A01

**[Evolving Evaluation Functions for Collectible Card Game AI](https://doi.org/10.5220/0010806900003116)** (2022)

Radosław Miernik, Jakub Kowalski · International Conference on Agents and Artificial Intelligence (ICAART) · [PDF](https://arxiv.org/pdf/2105.01115) · `PDF/A01-evolving-evaluators.pdf`

The closest match for the six tactical weights. Compares linear features with expression trees and changes the opponent used for fitness. Isolate those choices before enlarging the genome.

### A02

**[Optimizing Hearthstone Agents Using an Evolutionary Algorithm](https://doi.org/10.1016/j.knosys.2019.105032)** (2020)

Pablo García-Sánchez, Alberto Tonda, Antonio J. Fernández-Leiva, Carlos Cotta · Knowledge-Based Systems · [PDF](https://arxiv.org/pdf/2410.19681) · `PDF/A02-hearthstone-agents.pdf`

Co-evolves 21 decision parameters against population peers. Our GA tests candidates against school presets and archived profiles. Try a small peer panel alongside stable controls.

### A03

**[Evolutionary Deckbuilding in Hearthstone](https://doi.org/10.1109/cig.2016.7860426)** (2016)

Pablo García-Sánchez, Alberto Paolo Tonda, Giovanni Squillero, Antonio Miguel Mora, Juan Julián Merelo · IEEE Conference on Computational Intelligence and Games (CIG) · [PDF](https://albertotonda.github.io/publication/garciasanchez-2016-evolutionary/garciasanchez-2016-evolutionary.pdf) · `PDF/A03-evolutionary-decks.pdf`

Evolves complete Hearthstone decks. Our rivals also change cards, but legality, school identity and stat allocation restrict the space.

### A04

**[Automated Playtesting in Collectible Card Games Using Evolutionary Algorithms: A Case Study in Hearthstone](https://doi.org/10.1016/j.knosys.2018.04.030)** (2018)

Pablo García-Sánchez, Alberto Paolo Tonda, Antonio Miguel Mora, Giovanni Squillero, Juan Julián Merelo · Knowledge-Based Systems · [PDF](https://albertotonda.github.io/publication/garciasanchez-2018-automated/garciasanchez-2018-automated.pdf) · `PDF/A04-automated-playtesting.pdf`

Simulated play can favor cards that suit the evaluation bot. Recheck strong training decks with the campaign search budget and inspect card frequencies.

### A05

**[Evolutionary Approach to Collectible Card Game Arena Deckbuilding using Active Genes](https://doi.org/10.1109/cec48606.2020.9185755)** (2020)

Jakub Kowalski, Radosław Miernik · IEEE Congress on Evolutionary Computation (CEC) · [PDF](https://arxiv.org/pdf/2001.01326) · `PDF/A05-active-genes.pdf`

Evolves draft choices around the genes exercised by available picks. A related offline test would perturb only cards and combinations exercised in the last tournament.

### A06

**[Deck Building in Collectible Card Games using Genetic Algorithms: A Case Study of Legends of Code and Magic](https://doi.org/10.1109/ssci50451.2021.9659984)** (2021)

Ya-Ju Yang, Tsung-Su Yeh, Tsung-Che Chiang · IEEE Symposium Series on Computational Intelligence (SSCI) · **Reference only**

A Legends of Code and Magic deckbuilding GA offers a comparison for the rival card operators. Test deck-only evolution with tactics fixed.

### A07

**[Mapping Hearthstone Deck Spaces through MAP-Elites with Sliding Boundaries](https://doi.org/10.1145/3321707.3321794)** (2019)

Matthew C. Fontaine, Scott Lee, Lisa B. Soros, Fernando de Mesentier Silva, Julian Togelius, Amy K. Hoover · Genetic and Evolutionary Computation Conference (GECCO) · [PDF](https://arxiv.org/pdf/1904.10656) · `PDF/A07-deck-maps.pdf`

Uses sliding boundaries to map strong decks across behavioral niches. The current duplicate filter compares parameters, so two distinct genomes can still play alike.

### A08

**[Deep Surrogate Assisted MAP-Elites for Automated Hearthstone Deckbuilding](https://doi.org/10.1145/3512290.3528718)** (2022)

Yulun Zhang, Matthew C. Fontaine, Amy K. Hoover, Stefanos Nikolaidis · Genetic and Evolutionary Computation Conference (GECCO) · [PDF](https://arxiv.org/pdf/2112.03534) · `PDF/A08-surrogate.pdf`

Learns a cheaper proxy for expensive deck evaluations. Consider this for shortlisting only if tournament cost dominates. Verify finalists by simulation.

### A09

**[Evolving the Hearthstone Meta](https://doi.org/10.1109/cig.2019.8847966)** (2019)

Fernando de Mesentier Silva, Rodrigo Canaan, Scott Lee, Matthew C. Fontaine, Julian Togelius, Amy K. Hoover · IEEE Conference on Games (CoG) · [PDF](https://arxiv.org/pdf/1907.01623) · `PDF/A09-meta.pdf`

Adjusts game balance at the level of the metagame. Inspect a school-by-school matchup matrix alongside the single target win rate.

### A10

**[Evolving Card Sets Towards Balancing Dominion](https://doi.org/10.1109/cec.2012.6256441)** (2012)

Tobias Mahlmann, Julian Togelius, Georgios N. Yannakakis · IEEE Congress on Evolutionary Computation (CEC) · [PDF](https://zenodo.org/records/1266109/files/article.pdf) · `PDF/A10-dominion.pdf`

Evolves sets of available Dominion cards. The comparable question here is how a fixed pool shapes viable strategies, outside the individual rival genome.

### A11

**[Deckbuilding in Magic: The Gathering Using a Genetic Algorithm](https://hdl.handle.net/11250/2462429)** (2017)

Sverre Johann Bjørke, Knut Aron Fludal · NVA, thesis · **Reference only**

A Magic deckbuilding thesis for comparison with legal replacements, duplicate counts and simulation cost in the rival GA.

### A12

**[Exploring the Hearthstone Deck Space](https://doi.org/10.1145/3235765.3235791)** (2018)

Aditya Bhatt, Scott Lee, Fernando de Mesentier Silva, Connor W. Watson, Julian Togelius, Amy K. Hoover · International Conference on the Foundations of Digital Games (FDG) · **Reference only**

A deck-space reference for measuring coverage of distinct strategies within a school.

### A13

**[A Profile-Based ‘GrEvolutionary’ Hearthstone Agent](https://doi.org/10.1007/978-3-030-72699-7_22)** (2021)

Alejandro Romero García, Antonio Miguel Mora · Lecture Notes in Computer Science · **Reference only**

Profile-based evolution is relevant to keeping school and role identities separate while optimizing their decisions.

### A14

**[Designing Card Game Strategies with Genetic Programming and Monte-Carlo Tree Search: A Case Study of Hearthstone](https://doi.org/10.1109/ssci47803.2020.9308459)** (2020)

Hao-Cheng Chia, Tsung-Su Yeh, Tsung-Che Chiang · IEEE Symposium Series on Computational Intelligence (SSCI) · **Reference only**

Combines genetic programming and tree search. A possible offline comparison for the fixed shape of our scoring function. Its search controller differs from Minimax.

### A15

**[Decision-Making in Hearthstone Based on Evolutionary Algorithm](https://doi.org/10.5220/0011783900003393)** (2023)

Eiji Sakurai, Koji Hasebe · International Conference on Agents and Artificial Intelligence (ICAART) · [PDF](https://www.scitepress.org/PublishedPapers/2023/117839/117839.pdf) · `PDF/A15-rolling-horizon.pdf`

Evolves action sequences during play. Reuse its action-filtering idea as an offline ordering experiment while retaining Minimax in combat.

### A16

**[A Comparison of Coevolution, Fixed, and Hybrid Training for Evolving Agents that Play Tales of Tribute Videogame](https://doi.org/10.1007/978-3-032-23607-4_33)** (2026)

David Castejón, Juan Julián Merelo, Pablo García-Sánchez · Lecture Notes in Computer Science · **Reference only**

The fixed, coevolution and hybrid comparison is a useful experimental design for opponent panels. No result is inferred from the title.

### A17

**[Artificial Intelligence for Strategy Card Games: Search and Content Generation](https://jakubkowalski.tech/Supervising/Miernik2021ArtificialIntelligence.pdf)** (2021)

Radosław Miernik · University of Wrocław, master’s thesis · [PDF](https://jakubkowalski.tech/Supervising/Miernik2021ArtificialIntelligence.pdf) · `PDF/A17-strategy-card-games.pdf`

This thesis brings together card-game search and content generation. Read alongside the related evaluator work above when separating deck quality from move selection.

### A18

**[GRETIVE: Un Bot Evolutivo para HearthStone basado en Perfiles](https://ceur-ws.org/Vol-2719/paper15.pdf)** (2020)

Alejandro Romero García, Antonio M. Mora García · CEUR Workshop Proceedings · [PDF](https://ceur-ws.org/Vol-2719/paper15.pdf) · `PDF/A18-gretive.pdf`

This Spanish workshop paper explores hero-specific profiles for a greedy Hearthstone agent. Compare specialized school weights with one shared evaluator. It is related to A13.

## B · Card-game decisions and competition evidence

### B01

**[Do Androids Dream of Explosive Sheep?](https://cs229.stanford.edu/proj2017/final-reports/5207482.pdf)** (2017)

Aleksander Dash, Nolan Handali, Franklin Jia · Stanford CS229, student project report · [PDF](https://cs229.stanford.edu/proj2017/final-reports/5207482.pdf) · `PDF/B01-hearthstone-minimax.pdf`

A student project pairs Hearthstone Minimax with a linear evaluator trained using simulations and temporal differences. Our weights come from offline match fitness.

### B02

**[Hierarchical Portfolio Search: Prismata's Robust AI Architecture for Games with Large Search Spaces](https://doi.org/10.1609/aiide.v11i1.12787)** (2015)

David G. Churchill, Michael Buro · AIIDE · [PDF](https://cdn.aaai.org/ojs/12787/12787-52-16304-1-2-20201228.pdf) · `PDF/B02-prismata.pdf`

Searches combinations of strategies for turn phases. Our portfolio keeps lines with different tactical labels. Test a dedicated defensive generator for scarce beam slots.

### B03

**[Hierarchical Portfolio Search in Prismata](https://doi.org/10.4324/9781315151700-30)** (2017)

David G. Churchill, Michael Buro · Game AI Pro 3, chapter · **Reference only**

A related chapter on the same portfolio approach. Use it to design turn decomposition, counting the Prismata work as one research line.

### B04

**[Predicting Opponent Moves for Improving Hearthstone AI](https://doi.org/10.1007/978-3-319-91476-3_51)** (2018)

Alexander Dockhorn, Max Frick, Ünal Akkaya, Rudolf Kruse · IPMU · [PDF](https://adockhorn.github.io/files/papers/2018__IPMU__Predicting_Opponent_Moves_for_Improving_Hearthstone_AI.pdf) · `PDF/B04-move-prediction.pdf`

Uses sequences of observed plays to predict opponent moves. Our broad counters influence scoring and ordering while sampled hands stay uniform.

### B05

**[Deck Archetype Prediction in Hearthstone](https://doi.org/10.1145/3402942.3402959)** (2020)

Markus Eger, Pablo Sauma Chacón · International Conference on the Foundations of Digital Games (FDG) · [PDF](https://slothlab.info/assets/pdf/eger2020fdg.pdf) · `PDF/B05-archetypes.pdf`

Archetype inference suggests testing whether public school and revealed cards improve prediction over the current tendency labels.

### B06

**[Learning to Beat ByteRL: Exploitability of Collectible Card Game Agents](https://doi.org/10.48550/arxiv.2404.16689)** (2024)

Radovan Haluška, Martin Schmid · arXiv preprint · [PDF](https://arxiv.org/pdf/2404.16689) · `PDF/B06-exploitability.pdf`

Tests how a targeted opponent can exploit a strong card agent. An offline adversarial deck can stress a champion that looks balanced on average.

### B07

**[Unsound Search with Policy and Value Networks in Legends of Code and Magic](https://doi.org/10.48550/arxiv.2609.06816)** (2026)

Dustin Rubin · arXiv preprint · [PDF](https://arxiv.org/pdf/2609.06816) · `PDF/B07-unsound-search.pdf`

A preprint on sampled search with policy and value networks in Legends of Code and Magic. Compare its belief assumptions with our known remaining card pool before using any results.

### B08

**[Monte Carlo Tree Search Experiments in Hearthstone](https://doi.org/10.1109/cig.2017.8080446)** (2017)

André José Dos Santos, Pedro A. Santos, Francisco S. Melo · IEEE Conference on Computational Intelligence and Games (CIG) · [PDF](https://kot.rogacz.com/Projects/LOCM/literature/Santos2017MonteCarlo.pdf) · `PDF/B08-monte-carlo-tree-search-experiments-in.pdf`

A stochastic search comparison for identical Hearthstone-like decisions. Equalize time and access to hidden state in any benchmark.

### B09

**[Enhancing Monte Carlo Tree Search for Playing Hearthstone](https://doi.org/10.1109/cig.2019.8848034)** (2019)

Jean Seong Bjorn Choe, Jong-Kook Kim · IEEE Conference on Games (CoG) · [PDF](https://ieee-cog.org/2019/papers/paper_257.pdf) · `PDF/B09-enhancing-monte-carlo-tree-search-for.pdf`

An alternative search reference for experiments on selective exploration. Evaluate the existing Minimax beam under the same action cap first.

### B10

**[Applying Gradient Boosting Trees and Stochastic Leaf Evaluation to MCTS on Hearthstone](https://doi.org/10.1109/icmla51294.2020.00034)** (2020)

Tasos Papagiannis, Georgios Alexandridis, Andreas Stafylopatis · International Conference on Machine Learning and Applications · **Reference only**

A learned leaf model and stochastic evaluation offer controls for the six-weight heuristic. A control can run on saved positions offline.

### B11

**[Improving Collectible Card Game AI with Heuristic Search and Machine Learning Techniques](https://doi.org/10.7939/r34x54w6h)** (2017)

Shuyi Zhang · University of Alberta, MSc thesis · [PDF](https://skatgame.net/mburo/ps/thesis_zhang_2017.pdf) · `PDF/B11-heuristic-search.pdf`

A thesis on heuristic search and learning in card games. Useful for separating errors in candidate generation from errors in scoring.

### B12

**[Analyzing the State-of-the-Art AI in the Game of Hearthstone](https://dodo.is.cuni.cz/bitstream/handle/20.500.11956/193622/120485962.pdf?isAllowed=y&sequence=1)** (2024)

Radovan Haluška · Charles University, thesis · **Reference only**

An academic analysis of Hearthstone AI for comparison with the game's action, hand and deck abstractions.

### B13

**[The Many AI Challenges of Hearthstone](https://doi.org/10.1007/s13218-019-00615-z)** (2019)

Amy K. Hoover, Julian Togelius, Scott Lee, Fernando de Mesentier Silva · Künstliche Intell. · [PDF](https://arxiv.org/pdf/1907.06562) · `PDF/B13-hearthstone-challenges.pdf`

Surveys the distinction between building decks and playing hands. It helps separate the GA’s candidate space from the live solver’s decisions.

### B14

**[A Taxonomy of Collectible Card Games from a Game-Playing AI Perspective](https://doi.org/10.1007/978-3-031-74353-5_12)** (2024)

Ronaldo e Silva Vieira, Anderson Rocha Tavares, Luiz Chaimowicz · Lecture Notes in Computer Science · [PDF](https://arxiv.org/pdf/2410.06299) · `PDF/B14-taxonomy.pdf`

Classifies card games by AI-relevant properties. Check information access, resource rules and action sequencing before transferring a result.

### B15

**[Introducing the Hearthstone-AI Competition](https://doi.org/10.48550/arxiv.1906.04238)** (2019)

Alexander Dockhorn, Sanaz Mostaghim · arXiv preprint · [PDF](https://arxiv.org/pdf/1906.04238) · `PDF/B15-hearthstone-competition.pdf`

A competition framework for testing agents and decks separately. Report both controlled-deck and free-deck performance.

### B16

**[Summarizing Strategy Card Game AI Competition](https://doi.org/10.1109/cog57401.2023.10333181)** (2023)

Jakub Kowalski, Radosław Miernik · IEEE Conference on Games (CoG) · [PDF](https://arxiv.org/pdf/2305.11814) · `PDF/B16-strategy-competition.pdf`

Reviews multiple editions of a strategy card game competition. Preserve rule and engine versions with any local benchmark.

### B17

**[Introducing Tales of Tribute AI Competition](https://doi.org/10.1109/cog60054.2024.10645674)** (2024)

Jakub Kowalski, Radosław Miernik, Katarzyna Polak, Dominik Budzki, Damian Kowalik · IEEE Conference on Games (CoG) · [PDF](https://arxiv.org/pdf/2305.08234) · `PDF/B17-tribute-competition.pdf`

An example of a card-game evaluation environment with deckbuilding during play. Our offline deck construction changes which decisions the solver faces.

## C · Minimax, ordering and selective search

### C01

**[An analysis of alpha-beta pruning](https://doi.org/10.1016/0004-3702(75)90019-3)** (1975)

Donald Ervin Knuth, Ronald W. Moore · Artificial Intelligence · **Reference only**

The foundation for pruning branches with established bounds. It does not guarantee the quality of plans discarded before the recursive search starts.

### C02

**[The history heuristic and alpha-beta search enhancements in practice](https://doi.org/10.1109/34.42858)** (1989)

Jonathan Schaeffer · IEEE Transactions on Pattern Analysis and Machine Intelligence · **Reference only**

A move-ordering reference. Test replaying previously useful replies first and count actual branches skipped separately from terminal wins.

### C03

**[Properties of forward pruning in game-tree search](https://mlanthology.org/aaai/2006/lim2006aaai-properties/)** (2006)

Yew Jin Lim, Wee Sun Lee · AAAI · [PDF](https://static1.1.sqspcdn.com/static/f/520053/5799266/1266424058737/riskmanagement.pdf) · `PDF/C03-forward-pruning.pdf`

Studies how selective omissions propagate through a game tree. Compare the retained root set with an exhaustive solver on tiny hands.

### C04

**[RankCut: a domain independent forward pruning method for games](https://static1.1.sqspcdn.com/static/f/520053/5799267/1266424058770/rankcut.pdf)** (2006)

Yew Jin Lim, Wee Sun Lee · AAAI · [PDF](https://static1.1.sqspcdn.com/static/f/520053/5799267/1266424058770/rankcut.pdf) · `PDF/C04-rankcut.pdf`

Prunes by rank and evidence about later moves. Our fixed beam is simpler and may miss a weak-looking setup that wins a turn later.

### C05

**[Best-first minimax search](https://doi.org/10.1016/0004-3702(95)00096-8)** (1996)

Richard E. Korf, David Maxwell Chickering · Artificial Intelligence · **Reference only**

A search-order comparison for the current depth passes. A budget change should preserve a comparable evaluation of all surviving root plans.

### C06

**[A New Paradigm for Minimax Search](https://doi.org/10.48550/arxiv.1404.1515)** (1994)

Aske Plaat, Jonathan Schaeffer, Wim Pijls, Arie de Bruin · University of Alberta, TR 94–18 · [PDF](https://arxiv.org/pdf/1404.1515) · `PDF/C06-minimax-paradigm.pdf`

Explores repeated narrow-window searches with memory. Our independent samples require comparable scores for the final root ranking.

### C07

**[SSS\* = Alpha-Beta + TT](https://doi.org/10.48550/arxiv.1404.1517)** (1994)

Aske Plaat, Jonathan Schaeffer, Wim Pijls, Arie de Bruin · University of Alberta, TR 94–17 · [PDF](https://arxiv.org/pdf/1404.1517) · `PDF/C07-sss-tt.pdf`

Relates best-first search to alpha-beta with a transposition table. The game currently keeps a per-decision cache without explicit lower and upper bound entries.

### C08

**[Nearly Optimal Minimax Tree Search?](https://doi.org/10.48550/arxiv.1404.1518)** (1994)

Aske Plaat, Jonathan Schaeffer, Wim Pijls, Arie de Bruin · University of Alberta, TR 94–19 · [PDF](https://arxiv.org/pdf/1404.1518) · `PDF/C08-near-optimal.pdf`

Studies how much search work is needed under favorable ordering. Measure generated actions and recursive visits independently here.

### C09

**[A Minimax Algorithm Better Than Alpha-Beta? No and Yes](https://doi.org/10.48550/arxiv.1702.03401)** (1995)

Aske Plaat, Jonathan Schaeffer, Wim Pijls, Arie de Bruin · University of Alberta, TR 95–15 · [PDF](https://arxiv.org/pdf/1702.03401) · `PDF/C09-alpha-beta-alternatives.pdf`

Investigates alternative Minimax drivers with memory. Time the existing shallow trees before introducing extra passes.

### C10

**[Best-First and Depth-First Minimax Search in Practice](https://doi.org/10.48550/arxiv.1505.01603)** (2015)

Aske Plaat, Jonathan Schaeffer, Wim Pijls, Arie de Bruin · arXiv version · [PDF](https://arxiv.org/pdf/1505.01603) · `PDF/C10-best-depth-practice.pdf`

An empirical comparison of best-first and depth-first search. Separate the effect of caching from search order in a fixed-budget replay.

### C11

**[The \*-minimax search procedure for trees containing chance nodes](https://doi.org/10.1016/s0004-3702(83)80015-0)** (1983)

Bruce W. Ballard · Artificial Intelligence · **Reference only**

Explicit chance nodes separate a random draw from an adversarial choice. The current solver samples draws before comparing lines.

### C12

**[Monte Carlo \*-Minimax Search](https://doi.org/10.48550/arxiv.1304.6057)** (2013)

Marc Lanctot, Abdallah Saffidine, Joel Veness, Christopher Archibald, Mark H. M. Winands · IJCAI · [PDF](https://arxiv.org/pdf/1304.6057) · `PDF/C12-mc-star.pdf`

Samples chance outcomes inside a Minimax variant for stochastic games with perfect information. It suggests a draw experiment, while hidden hands still require separate modeling.

### C13

**[ChanceProbCut: Forward Pruning in Chance Nodes](https://doi.org/10.1109/cig.2009.5286476)** (2009)

Maarten P. D. Schadd, Mark H. M. Winands, Jos W. H. M. Uiterwijk · IEEE Conference on Computational Intelligence and Games (CIG) · **Reference only**

Selective pruning at chance nodes is a possible later optimization. First measure the cost and bias of averaging over own draws.

## D · Hidden information and opponent models

### D01

**[Understanding the Success of Perfect Information Monte Carlo Sampling in Game Tree Search](https://doi.org/10.1609/aaai.v24i1.7562)** (2010)

Jeffrey Long, Nathan Sturtevant, Michael Buro, Timothy Furtak · AAAI · [PDF](https://cdn.aaai.org/ojs/7562/7562-13-11092-1-2-20201228.pdf) · `PDF/D01-perfect-information-sampling.pdf`

Studies when solving fully specified sampled worlds can work. The game needs tests where the same observations permit conflicting replies.

### D02

**[Ensemble Determinization in Monte Carlo Tree Search for the Imperfect Information Card Game Magic: The Gathering](https://doi.org/10.1109/tciaig.2012.2204883)** (2012)

Peter Cowling, Colin D. Ward, Edward J. Powley · IEEE Transactions on Computational Intelligence and AI in Games · [PDF](https://eprints.whiterose.ac.uk/75050/1/EnsDetMagic.pdf) · `PDF/D02-magic-ensemble.pdf`

Combines searches across possible Magic deals. Compare allocating more budget to additional hands versus deeper replies in the game.

### D03

**[Information Set Monte Carlo Tree Search](https://doi.org/10.1109/tciaig.2012.2200894)** (2012)

Peter Cowling, Edward J. Powley, Daniel Whitehouse · IEEE Transactions on Computational Intelligence and AI in Games · [PDF](https://eprints.whiterose.ac.uk/id/eprint/75048/1/CowlingPowleyWhitehouse2012.pdf) · `PDF/D03-information-sets.pdf`

Shares search statistics between states indistinguishable to a player. The corresponding Minimax test checks whether a planned action depends on information still hidden.

### D04

**[Determinization and information set Monte Carlo Tree Search for the card game Dou Di Zhu](https://doi.org/10.1109/cig.2011.6031993)** (2011)

Daniel Whitehouse, Edward J. Powley, Peter Cowling · IEEE Conference on Computational Intelligence and Games (CIG) · **Reference only**

A direct comparison of determinization and information sets in a card game. Use it to frame tests of hidden-hand consistency.

### D05

**[Re-determinizing Information Set Monte Carlo Tree Search in Hanabi](https://doi.org/10.48550/arxiv.1902.06075)** (2019)

James Goodman · arXiv preprint · [PDF](https://arxiv.org/pdf/1902.06075) · `PDF/D05-hanabi.pdf`

Resamples hidden information from different participants’ perspectives. Check what each simulated fighter could actually observe in a reply.

### D06

**[Monte Carlo search applied to card selection in Magic: The Gathering](https://doi.org/10.1109/cig.2009.5286501)** (2009)

Colin D. Ward, Peter I. Cowling · IEEE Conference on Computational Intelligence and Games (CIG) · **Reference only**

A card-selection search reference for studying action-level choices separately from full-turn plans.

### D07

**[Search in Imperfect Information Games](https://doi.org/10.48550/arxiv.2111.05884)** (2021)

Martin Schmid · Doctoral thesis, arXiv · [PDF](https://arxiv.org/pdf/2111.05884) · `PDF/D07-imperfect-information.pdf`

A doctoral treatment of imperfect-information search. Distinguish tactical strength against presets from guarantees against an adaptive opponent.

### D08

**[Incorporating Opponent Models into Adversary Search](https://cdn.aaai.org/AAAI/1996/AAAI96-018.pdf)** (1996)

David Carmel, Shaul Markovitch · AAAI · [PDF](https://cdn.aaai.org/AAAI/1996/AAAI96-018.pdf) · `PDF/D08-adversary-models.pdf`

Integrates explicit opponent models into adversary search. In this project a tendency changes evaluation without removing the minimizing reply.

### D09

**[Probabilistic opponent-model search](https://doi.org/10.1016/s0020-0255(01)00133-5)** (2001)

H. H. L. M. Donkers, J. W. H. M. Uiterwijk, H. J. van den Herik · Information Sciences · **Reference only**

A probabilistic alternative for modeling opponent choices. Measure prediction calibration before using inferred tendencies to bias play.

### D10

**[Admissibility in opponent-model search](https://doi.org/10.1016/s0020-0255(03)00046-x)** (2003)

H. H. L. M. Donkers, J. W. H. M. Uiterwijk, H. J. van den Herik · Information Sciences · **Reference only**

Discusses conditions for trusting an opponent model. Include deliberately misleading play histories in tests of the guard and pressure bonuses.

### D11

**[Real-time opponent modelling in trick-taking card games](https://doi.org/10.5591/978-1-57735-516-8/ijcai11-110)** (2011)

Jeffrey D. Long, Michael Buro · International Joint Conference on Artificial Intelligence · [PDF](https://www.ijcai.org/papers11/Papers/IJCAI11-110.pdf) · `PDF/D11-trick-taking.pdf`

Estimates opponent strength from observed play. Compare that objective with the current attack, guard, setup and saving categories.

### D12

**[Evolving explicit opponent models in game playing](https://doi.org/10.1145/1276958.1277367)** (2007)

Alan J. Lockett, Charles L. Chen, Risto P Miikkulainen · Genetic and Evolutionary Computation Conference (GECCO) · [PDF](https://nn.cs.utexas.edu/downloads/papers/lockett-gecco07.pdf) · `PDF/D12-explicit-models.pdf`

Evolves models of opponents. Offline fitting of tendency thresholds could leave the live Minimax decision rule intact.

## E · Evolving search and position scores

### E01

**[Effect of Look-Ahead Depth in Evolutionary Checkers](https://doi.org/10.1007/s11390-012-1280-6)** (2012)

Belal Al-Khateeb, Graham Kendall · Journal of Computer Science and Technology · [PDF](https://www.graham-kendall.com/papers/ak2012a.pdf) · `PDF/E01-search-depth.pdf`

Evolves checkers players under different search depths. This motivates paired training and deployment tests because search budgets differ across the three game modes.

### E02

**[The importance of look-ahead depth in evolutionary checkers](https://doi.org/10.1109/cec.2011.5949894)** (2011)

Belal Al-Khateeb, Graham Kendall · IEEE Congress on Evolutionary Computation (CEC) · **Reference only**

Earlier work from the same checkers research line. Compare a matrix of training depths and playing depths while holding evaluation cost in view.

### E03

**[Evolving Neural Networks to Focus Minimax Search](https://cdn.aaai.org/AAAI/1994/AAAI94-211.pdf)** (1994)

David E. Moriarty, Risto Miikkulainen · AAAI · [PDF](https://cdn.aaai.org/AAAI/1994/AAAI94-211.pdf) · `PDF/E03-focus-minimax.pdf`

Evolves neural move filters for Othello Minimax. The game already evolves beam width. Test learned ordering bonuses while preserving tactical safeguards.

### E04

**[Genetic Algorithms for Evolving Computer Chess Programs](https://doi.org/10.1109/tevc.2013.2285111)** (2014)

Omid E. David, H.J. van den Herik, Moshe Koppel, Nathan S. Netanyahu · IEEE Transactions on Evolutionary Computation · [PDF](https://arxiv.org/pdf/1711.08337) · `PDF/E04-genetic-chess.pdf`

Uses genetic optimization for chess evaluation and search. Evaluate the benefit of jointly tuning weights and beam width against tuning each alone.

### E05

**[Derivative Evaluation Function Learning Using Genetic Operators](https://cdn.aaai.org/Symposia/Fall/1993/FS-93-02/FS93-02-015.pdf)** (1993)

David H. Lorenz, Shaul Markovitch · AAAI Fall Symposium, technical report FS-93-02 · [PDF](https://cdn.aaai.org/Symposia/Fall/1993/FS-93-02/FS93-02-015.pdf) · `PDF/E05-genetic-operators.pdf`

Examines genetic learning of a static evaluation function. Compare position-based feedback against the game’s more expensive whole-match fitness.

### E06

**[Genetic Algorithms Optimizing Evaluation Functions](https://doi.org/10.3233/icg-1991-14303)** (1991)

William Tunstall-Pedoe · ICGA Journal · **Reference only**

An early reference for optimizing evaluation parameters with genetic algorithms. The game has a compact starting point in its tactical weights.

### E07

**[An evolutionary approach for the tuning of a chess evaluation function using population dynamics](https://doi.org/10.1109/cec.2001.934299)** (2001)

Graham Kendall, Glenn Whitwell · IEEE Congress on Evolutionary Computation (CEC) · **Reference only**

A chess population-tuning reference for testing parent selection and preserving variety after stagnant generations.

### E08

**[An evolutionary algorithm for tuning a chess evaluation function](https://doi.org/10.1109/cec.2011.5949706)** (2011)

Eduardo Vázquez-Fernández, Carlos A. Coello Coello, Feliú D. Sagols Troncoso · IEEE Congress on Evolutionary Computation (CEC) · **Reference only**

An additional chess evaluation study. A weights-only baseline would clarify what the larger rival genome contributes.

### E09

**[An evolutionary algorithm with a history mechanism for tuning a chess evaluation function](https://doi.org/10.1016/j.asoc.2013.02.015)** (2013)

Eduardo Vázquez-Fernández, Carlos A. Coello Coello, Féliu D. Sagols Troncoso · Applied Soft Computing · **Reference only**

Uses history in evolutionary tuning. Test whether archived rivals prevent regression against older play styles.

### E10

**[A genetic algorithm to improve an Othello program](https://doi.org/10.1007/3-540-61108-8_46)** (1996)

Jean-Marc Alliot, Nicolas Durand · Lecture notes in computer science · **Reference only**

An Othello example of optimizing a board-game agent genetically. Compare on small fixed games before transferring lessons to hidden hands.

### E11

**[Co-evolving a Neural-Net Evaluation Function for Othello by Combining Genetic Algorithms and Reinforcement Learning](https://doi.org/10.1007/3-540-45718-6_42)** (2001)

Joshua A. Singer · Lecture Notes in Computer Science · [PDF](https://link.springer.com/content/pdf/10.1007%2F3-540-45718-6_42.pdf) · `PDF/E11-neural-othello.pdf`

Combines coevolution and reinforcement learning. It gives a more complex evaluation baseline if hand-designed features eventually plateau.

### E12

**[Evolving players that use selective game-tree search with genetic programming](https://doi.org/10.1145/2330784.2330894)** (2012)

Amit Benbassat, Moshe Sipper · Genetic and Evolutionary Computation Conference Companion (GECCO Companion) · **Reference only**

Evolves selective game-tree players. A relevant question is whether evolved ordering selects better candidates than the current tactical category rules.

## F · Robust offline selection and diversity

### F01

**[Competitive Coevolution through Evolutionary Complexification](https://doi.org/10.1613/jair.1338)** (2004)

Kenneth Owen Stanley, Risto P Miikkulainen · Journal of Artificial Intelligence Research · [PDF](https://jair.org/index.php/jair/article/download/10367/24809) · `PDF/F01-competitive-coevolution.pdf`

Competitive coevolution provides a model for preserving earlier opponents alongside live peers. The current archive is populated manually between runs.

### F02

**[Illuminating search spaces by mapping elites](https://doi.org/10.48550/arxiv.1504.04909)** (2015)

Jean-Baptiste Mouret, Jeff Clune · arXiv preprint · [PDF](https://arxiv.org/pdf/1504.04909) · `PDF/F02-map-elites.pdf`

Stores high-quality solutions by behavior. Compare champion coverage by tempo and combo frequency with the current single winner per role.

### F03

**[MAP-Elites for Noisy Domains by Adaptive Sampling](https://doi.org/10.1145/3319619.3321904)** (2019)

Niels Justesen, Sebastian Risi, Jean-Baptiste Mouret · Genetic and Evolutionary Computation Conference Companion (GECCO Companion) · [PDF](https://pure.itu.dk/ws/files/84783110/map_elites_noisy_justesen.pdf) · `PDF/F03-adaptive-sampling.pdf`

Concentrates repeat evaluations on uncertain comparisons in noisy domains. Spend additional paired seeds where candidates and incumbents are close.

### F04

**[Fast and Stable MAP-Elites in Noisy Domains Using Deep Grids](https://doi.org/10.1162/isal_a_00316)** (2020)

Manon Flageat, Antoine Cully · Conference on Artificial Life (ALIFE) · [PDF](https://arxiv.org/pdf/2006.14253) · `PDF/F04-deep-grids.pdf`

Keeps multiple solutions in behavioral cells under noise. Consider a shortlist per style when repeated seeds change the winner.

### F05

**[A fast and elitist multiobjective genetic algorithm: NSGA-II](https://doi.org/10.1109/4235.996017)** (2002)

Kalyanmoy Deb, Amrit Pratap, S. Agarwal, T. Meyarivan · IEEE Transactions on Evolutionary Computation · [PDF](https://zenodo.org/record/6487417/files/DEB%20NSGA%20ORIGINAL.pdf) · `PDF/F05-nsga-ii.pdf`

Uses nondominated sorting and diversity for multiple objectives. An offline frontier could expose tradeoffs among balance, pace and variety before the existing safety checks.

## G · Evaluator training and statistical reliability

### G01

**[Learning a Shogi Evaluation Function Using Genetic Algorithms](https://doi.org/10.1109/SMC54092.2024.10830979)** (2024)

Jim O’Connor, Russell Kosovsky, Brooke Brandenburger · IEEE International Conference on Systems, Man, and Cybernetics · Reference only

Uses game outcomes to evolve a position evaluator. The shogi representation differs from the six card combat features.

### G02

**[Anytime Performance Assessment in Blackbox Optimization Benchmarking](https://doi.org/10.1109/TEVC.2022.3210897)** (2022)

Nikolaus Hansen, Anne Auger, Dimo Brockhoff, Tea Tušar · IEEE Transactions on Evolutionary Computation · [PDF](https://inria.hal.science/hal-03814997/document) · `PDF/G02-anytime-performance-assessment-in-blackbox-optimization.pdf`

Connects performance to computational effort. The paper compares the same evaluator after two training budgets and measures worker time separately from decision latency.

### G03

**[Optimizing termination decision for meta-heuristic search techniques that converge to a static objective-value distribution](https://doi.org/10.1007/s00291-021-00650-z)** (2022)

Ran Etgar, Yuval Cohen · OR Spectrum · Reference only

Examines stopping under distributional assumptions. The rotating training panel and two evaluated budgets limit claims about when to stop.

### G04

**[Deep Reinforcement Learning at the Edge of the Statistical Precipice](https://proceedings.neurips.cc/paper_files/paper/2021/hash/f514cec81cb148559cf475e7426eed5e-Abstract.html)** (2021)

Rishabh Agarwal, Max Schwarzer, Pablo Samuel Castro, Aaron C. Courville, Marc Bellemare · Advances in Neural Information Processing Systems · [PDF](https://proceedings.neurips.cc/paper_files/paper/2021/file/f514cec81cb148559cf475e7426eed5e-Paper.pdf) · `PDF/G04-deep-reinforcement-learning-at-the-edge.pdf`

Shows why a small number of training runs warrants uncertainty estimates. The card study resamples matched deals within runs to preserve its own experimental design.

## H · Study design and uncertainty

### H01

**[Overtuning in Hyperparameter Optimization](https://proceedings.mlr.press/v293/schneider25a.html)** (2025)

Lennart Schneider, Bernd Bischl, Matthias Feurer · Proc. AutoML, PMLR 293 · [PDF](https://arxiv.org/pdf/2506.19540) · `PDF/H01-overtuning-in-hyperparameter-optimization.pdf`

Repeated selection on noisy validation scores can mislead. Keep the final deals separate.

### H02

**[Recent trends in the use of statistical tests for comparing swarm and evolutionary computing algorithms: Practical guidelines and a critical review](https://doi.org/10.1016/j.swevo.2020.100665)** (2020)

J. Carrasco, S. García, M. M. Rueda, S. Das, F. Herrera · Swarm and Evolutionary Computation, vol. 54, 100665 · [PDF](https://digibug.ugr.es/bitstream/handle/10481/68545/2002.09227.pdf) · `PDF/H02-recent-trends-in-the-use-of.pdf`

Select comparisons that account for the common games and repeated training runs.

### H03

**[Benchmarking in Optimization: Best Practice and Open Issues](https://arxiv.org/abs/2007.03488)** (2020)

Thomas Bartz-Beielstein et al. · arXiv preprint · [PDF](https://arxiv.org/pdf/2007.03488) · `PDF/H03-benchmarking-in-optimization-best-practice-and.pdf`

Fix the benchmark and specify the comparison and cost measure.

### H04

**[Deep Reinforcement Learning That Matters](https://doi.org/10.1609/aaai.v32i1.11694)** (2018)

Peter Henderson et al. · Proc. AAAI · [PDF](https://arxiv.org/pdf/1709.06560) · `PDF/H04-deep-reinforcement-learning-that-matters.pdf`

Replicate training across independent seeds and preserve implementation details.

### H05

**[Empirical Design in Reinforcement Learning](https://www.jmlr.org/papers/v25/23-0183.html)** (2024)

Andrew Patterson, Samuel Neumann, Martha White, Adam White · Journal of Machine Learning Research, vol. 25, no. 318 · [PDF](https://arxiv.org/pdf/2304.01315) · `PDF/H05-empirical-design-in-reinforcement-learning.pdf`

Distinguish tuning and evaluation when designing agent experiments.

### H06

**[Application of the hierarchical bootstrap to multi-level data in neuroscience](https://pubmed.ncbi.nlm.nih.gov/33644783/)** (2020)

Varun Saravanan, Gordon J. Berman, Samuel J. Sober · Neurons, Behavior, Data Analysis, and Theory, vol. 3, no. 5 · [PDF](https://arxiv.org/pdf/2007.07797) · `PDF/H06-application-of-the-hierarchical-bootstrap-to.pdf`

A methodological analogy for resampling training repetitions and then deals within each repetition.

### H07

**[Improving Reproducibility in Machine Learning Research (A Report from the NeurIPS 2019 Reproducibility Program)](https://www.jmlr.org/papers/v22/20-303.html)** (2021)

Joelle Pineau et al. · Journal of Machine Learning Research, vol. 22 · [PDF](https://www.jmlr.org/papers/volume22/20-303/20-303.pdf) · `PDF/H07-improving-reproducibility-in-machine-learning-research.pdf`

Archive code, settings and measured outcomes so readers can reconstruct the comparison.

## I · Game search, training budgets and replication

### I01

**[OpenSpiel: A Framework for Reinforcement Learning in Games](https://arxiv.org/abs/1908.09453)** (2019)

M. Lanctot et al. · arXiv preprint · [PDF](https://arxiv.org/pdf/1908.09453) · `PDF/I01-openspiel-a-framework-for-reinforcement-learning.pdf`

Game description and agent interface.

### I02

**[Design and Implementation of TAG: A Tabletop Games Framework](https://arxiv.org/abs/2009.12065)** (2020)

R. D. Gaina et al. · arXiv preprint · [PDF](https://arxiv.org/pdf/2009.12065) · `PDF/I02-design-and-implementation-of-tag-a.pdf`

Common game models and comparable agents.

### I03

**[The N-Tuple Bandit Evolutionary Algorithm for Game Agent Optimisation](https://arxiv.org/abs/1802.05991)** (2018)

S. M. Lucas, J. Liu, and D. Perez-Liebana · arXiv preprint · [PDF](https://arxiv.org/pdf/1802.05991) · `PDF/I03-the-n-tuple-bandit-evolutionary-algorithm.pdf`

Noisy game-agent configuration search.

### I04

**[Population Based Training of Neural Networks](https://arxiv.org/abs/1711.09846)** (2017)

M. Jaderberg et al. · arXiv preprint · [PDF](https://arxiv.org/pdf/1711.09846) · `PDF/I04-population-based-training-of-neural-networks.pdf`

Reuse of promising states during training.

### I05

**[Hyperband: A Novel Bandit-Based Approach to Hyperparameter Optimization](https://www.jmlr.org/papers/v18/16-558.html)** (2018)

L. Li et al. · Journal of Machine Learning Research, vol. 18, no. 185, pp. 1–52 · [PDF](https://arxiv.org/pdf/1603.06560) · `PDF/I05-hyperband-a-novel-bandit-based-approach.pdf`

Adaptive allocation of candidate evaluation budgets.

### I06

**[BOHB: Robust and Efficient Hyperparameter Optimization at Scale](https://proceedings.mlr.press/v80/falkner18a.html)** (2018)

S. Falkner, A. Klein, and F. Hutter · Proc. ICML, PMLR 80 · [PDF](https://arxiv.org/pdf/1807.01774) · `PDF/I06-bohb-robust-and-efficient-hyperparameter-optimization.pdf`

Model-based search under multiple budgets.

### I07

**[Hyperparameters in Reinforcement Learning and How To Tune Them](https://proceedings.mlr.press/v202/eimer23a.html)** (2023)

T. Eimer, M. Lindauer, and R. Raileanu · Proc. ICML, PMLR 202, pp. 9104–9149 · [PDF](https://proceedings.mlr.press/v202/eimer23a/eimer23a.pdf) · `PDF/I07-hyperparameters-in-reinforcement-learning-and-how.pdf`

Separate tuning and testing seeds.

### I08

**[How Many Random Seeds? Statistical Power Analysis in Deep Reinforcement Learning Experiments](https://arxiv.org/abs/1806.08295)** (2018)

C. Colas, O. Sigaud, and P.-Y. Oudeyer · arXiv preprint · [PDF](https://arxiv.org/pdf/1806.08295) · `PDF/I08-how-many-random-seeds-statistical-power.pdf`

Training repetitions and statistical power.

### I09

**[Accounting for Variance in Machine Learning Benchmarks](https://proceedings.mlsys.org/paper_files/paper/2021/hash/0184b0cd3cfb185989f858a1d9f5c1eb-Abstract.html)** (2021)

X. Bouthillier et al. · Proc. Machine Learning and Systems, vol. 3 · [PDF](https://arxiv.org/pdf/2103.03098) · `PDF/I09-accounting-for-variance-in-machine-learning.pdf`

Sources of variability in benchmarking.

### I10

**[Show Your Work: Improved Reporting of Experimental Results](https://doi.org/10.18653/v1/D19-1224)** (2019)

J. Dodge et al. · Proc. EMNLP-IJCNLP, pp. 2185–2194 · [PDF](https://aclanthology.org/D19-1224.pdf) · `PDF/I10-show-your-work-improved-reporting-of.pdf`

Validation performance as a function of computation.

### I11

**[Best practices for comparing optimization algorithms](https://arxiv.org/abs/1709.08242)** (2017)

V. Beiranvand, W. Hare, and Y. Lucet · arXiv preprint · [PDF](https://arxiv.org/pdf/1709.08242) · `PDF/I11-best-practices-for-comparing-optimization-algorithms.pdf`

Fair comparisons of optimization budgets.

### I12

**[Alpha-Beta Pruning](https://isa-afp.org/entries/Alpha_Beta_Pruning.html)** (2024)

T. Nipkow · Archive of Formal Proofs · [PDF](https://isa-afp.org/browser_info/current/AFP/Alpha_Beta_Pruning/document.pdf) · `PDF/I12-alpha-beta-pruning.pdf`

Pruning guarantees for fixed game trees.
