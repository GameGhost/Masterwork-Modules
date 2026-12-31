# Naming vocabulary

How the rename batches spell words in variable names and restext keys, so the same thing gets the same
name in every module. Every batch reads this file before drafting its map and adds the choices it makes
to it, in the same pull request. The rules themselves are the naming convention, `docs/naming-convention.md`
in the Masterwork repo; this file holds the word choices the convention leaves open.

## Game nouns

A game noun is spelled the way the term bases spell it in English, in PascalCase in a key
(`Building_PetStore`) and camelCase in a variable (`estateUpgradeCountA`). Apostrophes and punctuation
drop out (`Hunter's Lodge` → `HuntersLodge`), `&` becomes `And`, and where a term lists alternatives
(`bid / bidding`) the first is used.

The table was seeded from the English side of the term bases: the shared one in
`tools/translate-verify/terms.fr.yaml` and each scenario's `.source/terms.fr.yaml`, leaving out the
titles and headings. Add a noun when a batch names one that isn't here.

| Term | In names | Term base |
|---|---|---|
| A Fabric That Cannot Become Stained | `AFabricThatCannotBecomeStained` | FotU |
| A Robot Servant That Prepares Meals with Lasers | `ARobotServantThatPreparesMealsWithLasers` | FotU |
| Acceptance | `Acceptance` | FotU |
| Achievements | `Achievements` | shared |
| action space | `ActionSpace` | CoD |
| Advanced Ingredient | `AdvancedIngredient` | ATOW |
| Advanced Weaponry | `AdvancedWeaponry` | ATOW |
| Advisor | `Advisor` | ATOW |
| Agility | `Agility` | FotU |
| alienist | `Alienist` | FotU |
| alignment (a faction's good or evil) | `Alignment` | none (batch 08) |
| Angry Mob | `AngryMob` | shared |
| Animal (a resource a Masterwork costs) | `Animal` | none (batch 10) |
| animal token | `AnimalToken` | ATOW |
| assessment (the Asylum's questions to a patient) | `Assessment` | none (batch 14) |
| Assistant | `Assistant` | shared |
| Asylum | `Asylum` | shared, FotU |
| Asylum Labor Union | `AsylumLaborUnion` | none (batch 14) |
| Asylum Program | `AsylumProgram` | FotU |
| Asylum Share | `AsylumShare` | FotU |
| B or C-Level Experiment | `BOrCLevelExperiment` | CoD |
| B-Level Experiment | `BLevelExperiment` | CoD |
| Ball & Chain | `BallAndChain` | FotU |
| Ball and Chain | `BallAndChain` | FotU |
| Bank | `Bank` | ATOW, FotU |
| Bank & Library | `BankAndLibrary` | FotU |
| Bar-venture | `Barventure` | none (batch 08) |
| Barracks | `Barracks` | ATOW |
| Battle | `Battle` | ATOW, FotU |
| Battle card | `BattleCard` | ATOW |
| Battledome | `Battledome` | FotU |
| Battledome Warrior | `BattledomeWarrior` | FotU |
| Battledome Warrior tile | `BattledomeWarriorTile` | FotU |
| battlefield | `Battlefield` | ATOW |
| Believe the Hunters | `BelieveTheHunters` | CoD |
| benevolence | `Benevolence` | ATOW |
| Benevolence Bonus | `BenevolenceBonus` | ATOW |
| Benevolent | `Benevolent` | ATOW |
| bid / bidding | `Bid` | shared |
| Biology | `Biology` | ATOW, CoD, FotU |
| Biology award | `BiologyAward` | CoD |
| Biology Experiment | `BiologyExperiment` | FotU |
| Blacksmith | `Blacksmith` | ATOW, CoD, FotU |
| Blacksmith's Apprentice | `BlacksmithsApprentice` | none (batch 14) |
| Blessing of the Strigoi | `BlessingOfTheStrigoi` | FotU |
| Book Store | `BookStore` | CoD |
| Bottle | `Bottle` | CoD |
| Brick | `Brick` | FotU |
| Brick token | `BrickToken` | FotU |
| Bride | `Bride` | FotU |
| Builder's Office | `BuildersOffice` | FotU |
| Building | `Building` | CoD |
| Building tile | `BuildingTile` | CoD |
| Bunker | `Bunker` | ATOW |
| Businessman | `Businessman` | FotU |
| Butcher | `Butcher` | FotU |
| Butcher's Apprentice | `ButchersApprentice` | none (batch 14) |
| C-level Experiment | `CLevelExperiment` | ATOW |
| C-Level Occult Experiment | `CLevelOccultExperiment` | FotU |
| Cabinet of Curiosities | `CabinetOfCuriosities` | FotU |
| Campaign | `Campaign` | ATOW |
| Caravan | `Caravan` | FotU |
| caretaker | `Caretaker` | ATOW, CoD, FotU |
| Carpathian Mountains | `CarpathianMountains` | ATOW |
| Case Number | `CaseNumber` | FotU |
| Cemetery | `Cemetery` | CoD, FotU |
| Charitable Church | `CharitableChurch` | ATOW, CoD |
| Charity Memorial | `CharityMemorial` | CoD |
| Chemicals | `Chemicals` | shared |
| Chemistry | `Chemistry` | ATOW, CoD, FotU |
| Chemistry and Biology Master's Study | `ChemistryAndBiologyMastersStudy` | CoD |
| Chemistry Experiment | `ChemistryExperiment` | FotU |
| Church | `Church` | ATOW, CoD, FotU |
| Clue | `Clue` | FotU |
| Collaboration token | `CollaborationToken` | FotU |
| Collaborative Experiment | `CollaborativeExperiment` | FotU |
| Commemorative Mayoral Coin | `CommemorativeMayoralCoin` | CoD |
| Commemorative Statue | `CommemorativeStatue` | ATOW |
| Complete | `Complete` | FotU |
| Completed Experiment | `CompletedExperiment` | ATOW, FotU |
| Compulsion | `Compulsion` | shared |
| Confront the Hunters | `ConfrontTheHunters` | CoD |
| Count | `Count` | FotU |
| Count Vlad III Dracula | `CountVladIIIDracula` | FotU |
| cousin | `Cousin` | ATOW |
| cousins | `Cousins` | ATOW |
| Creature | `Creature` | FotU |
| Creepy | `Creepy` | shared |
| crest | `Crest` | none (batch 03) |
| crossroads (a Creepy Track space) | `Crossroads` | none (batch 14) |
| crown | `Crown` | ATOW |
| Crown token | `CrownToken` | ATOW |
| Curious Supply Room | `CuriousSupplyRoom` | CoD |
| cursed witch | `CursedWitch` | FotU |
| Damage | `Damage` | FotU |
| deck | `Deck` | ATOW |
| decree | `Decree` | ATOW |
| Deepen | `Deepen` | FotU |
| Deepen Obsession | `DeepenObsession` | FotU |
| Demonic Creature | `DemonicCreature` | CoD |
| Director Vlad III | `DirectorVladIII` | FotU |
| Discharge Report | `DischargeReport` | FotU |
| Disease card | `DiseaseCard` | CoD |
| Disease event | `DiseaseEvent` | CoD |
| Disease Experiment | `DiseaseExperiment` | CoD |
| Dr. Vlad Dracula | `DrVladDracula` | FotU |
| Drug (a Masterwork type) | `Drug` | none (batch 11) |
| Dubious Bartering | `DubiousBartering` | CoD |
| Duel | `Duel` | ATOW |
| Early Years | `EarlyYears` | shared |
| electrical grid | `ElectricalGrid` | CoD |
| Empire | `Empire` | ATOW |
| Endings | `Endings` | shared |
| Engineering | `Engineering` | CoD, FotU |
| Engineering Experiment | `EngineeringExperiment` | FotU |
| Engineering Master's Study | `EngineeringMastersStudy` | CoD |
| Entry Report | `EntryReport` | FotU |
| essential salts | `EssentialSalts` | FotU |
| Estate | `Estate` | shared |
| Estate action | `EstateAction` | FotU |
| Estate Affairs | `EstateAffairs` | ATOW |
| Estate board | `EstateBoard` | CoD |
| Estate plot | `EstatePlot` | CoD |
| estate tax | `EstateTax` | ATOW |
| Estate Upgrade | `EstateUpgrade` | shared |
| Expedition | `Expedition` | FotU |
| Experiment | `Experiment` | shared |
| Experiment deck | `ExperimentDeck` | ATOW, CoD |
| Exposed | `Exposed` | CoD |
| faction | `Faction` | CoD |
| Family Plot | `FamilyPlot` | FotU |
| Family Plot Upgrade | `FamilyPlotUpgrade` | FotU |
| Farmer's Apprentice | `FarmersApprentice` | FotU |
| Farmer's Market | `FarmersMarket` | CoD |
| Final Battle | `FinalBattle` | ATOW |
| Final Scoring | `FinalScoring` | shared |
| Final Taxation | `FinalTaxation` | none (batch 11) |
| First Player token | `FirstPlayerToken` | shared |
| For Fame, For Knowledge, For Science, For Revenge, For Respect, For Entertainment (the Obsession cards) | `ForFame` … `ForEntertainment` | none (batch 19) |
| Flag card | `FlagCard` | ATOW |
| Flag token | `FlagToken` | ATOW |
| Fortune Teller | `FortuneTeller` | CoD |
| Fraternity | `Fraternity` | CoD |
| Fraternity of Hunters | `FraternityOfHunters` | CoD |
| Friendly Pet Store | `FriendlyPetStore` | CoD |
| Game End | `GameEnd` | ATOW |
| gas (the World Conquest vote) | `Gas` | none (batch 07) |
| Gear | `Gear` | CoD |
| General Hospital | `GeneralHospital` | CoD |
| General Store | `GeneralStore` | CoD |
| Generation | `Generation` | shared |
| Generation Bonus | `GenerationBonus` | CoD |
| gentleman | `Gentleman` | CoD |
| gentlewoman | `Gentlewoman` | CoD |
| Giant Love Potion | `GiantLovePotion` | ATOW |
| Giant Masterwork | `GiantMasterwork` | ATOW |
| Giant Spider Chariot | `GiantSpiderChariot` | ATOW |
| Giant Teleportation Device | `GiantTeleportationDevice` | ATOW |
| gift | `Gift` | ATOW |
| Great War | `GreatWar` | FotU |
| Hardware Store | `HardwareStore` | CoD |
| Heart token | `HeartToken` | CoD |
| Helmet-Mounted Flamethrower | `HelmetMountedFlamethrower` | ATOW |
| Hereditary Disease | `HereditaryDisease` | CoD |
| Hereditary Disease Experiment | `HereditaryDiseaseExperiment` | CoD |
| hex | `Hex` | FotU |
| hex / hexed | `Hex` | FotU |
| Holy Water | `HolyWater` | CoD |
| Hospital Board of Trustees | `HospitalBoardOfTrustees` | CoD |
| House on the Hill | `HouseOnTheHill` | FotU |
| HP | `HP` | FotU |
| Hungarian | `Hungarian` | ATOW |
| Hungary | `Hungary` | CoD |
| Hunt | `Hunt` | CoD, FotU |
| Hunt token | `HuntToken` | FotU |
| Hunter | `Hunter` | CoD |
| Hunter token | `HunterToken` | CoD |
| Hunter's Haven | `HuntersHaven` | CoD |
| Hunter's Lodge | `HuntersLodge` | CoD |
| Hunter's Rest | `HuntersRest` | none (batch 11) |
| Hunters | `Hunters` | CoD |
| II | `II` | CoD |
| III | `III` | CoD |
| Immortality | `Immortality` | CoD |
| Immortality card | `ImmortalityCard` | CoD |
| In Memoriam | `InMemoriam` | ATOW |
| Incentive | `Incentive` | ATOW |
| Infamous | `Infamous` | CoD |
| Infamy (an Obsession card) | `Infamy` | FotU |
| Ingredient | `Ingredient` | shared |
| Ingredient Bonus | `IngredientBonus` | ATOW |
| Injecting an Agitated Gorilla with Hormones and Radium | `InjectingAnAgitatedGorillaWithHormonesAndRadium` | FotU |
| Insanity | `Insanity` | shared |
| Insidious | `Insidious` | CoD |
| International Fraternity of Hunters | `InternationalFraternityOfHunters` | CoD |
| International Order of St. Hubertus | `InternationalOrderOfStHubertus` | CoD |
| Iron Fist | `IronFist` | ATOW |
| Iron Fist Bonus | `IronFistBonus` | ATOW |
| Jail | `Jail` | FotU |
| Journal Entry | `JournalEntry` | FotU |
| Journal Track | `JournalTrack` | shared |
| Jr. | `Jr` | CoD |
| Junk Palace | `JunkPalace` | FotU |
| Key to the Asylum | `KeyToTheAsylum` | none (batch 14) |
| Knowledge | `Knowledge` | shared |
| Knowledge Bonus | `KnowledgeBonus` | none (batch 05) |
| Laborer's Union | `LaborersUnion` | ATOW, CoD, FotU |
| Late Years | `LateYears` | shared |
| Lecture Series | `LectureSeries` | CoD |
| Legendary | `Legendary` | CoD |
| Letter | `Letter` | CoD |
| Letter card | `LetterCard` | CoD |
| Letter from | `LetterFrom` | FotU |
| Level | `Level` | FotU |
| Library | `Library` | CoD |
| Life | `Life` | FotU |
| Location | `Location` | FotU |
| Lost | `Lost` | ATOW, CoD, FotU |
| Lycanthropic Strength | `LycanthropicStrength` | CoD |
| Major Deleterious Effect | `MajorDeleteriousEffect` | CoD |
| Maladjustment | `Maladjustment` | ATOW, CoD, FotU |
| Maladjustment card | `MaladjustmentCard` | CoD |
| Manticore | `Manticore` | CoD |
| Marker | `Marker` | ATOW |
| Market token | `MarketToken` | FotU |
| Martial Law | `MartialLaw` | none (batch 03) |
| Master's Study | `MastersStudy` | CoD |
| Masterful | `Masterful` | CoD |
| Masterwork | `Masterwork` | shared |
| Masterwork Cost | `MasterworkCost` | CoD |
| Masterwork Upgrade | `MasterworkUpgrade` | CoD |
| Mayor | `Mayor` | CoD |
| Medicine (a Masterwork type) | `Medicine` | none (batch 11) |
| Memorial | `Memorial` | FotU |
| Memorial Brick | `MemorialBrick` | FotU |
| Memorial Wall | `MemorialWall` | FotU |
| Menagerie | `Menagerie` | FotU |
| Messenger | `Messenger` | ATOW |
| Middle Years | `MiddleYears` | shared |
| Monarch Reign | `MonarchReign` | none (batch 03) |
| Monarchists | `Monarchists` | shared |
| Monarchy | `Monarchy` | ATOW |
| Monetary VOTE | `MonetaryVOTE` | FotU |
| money | `Money` | ATOW |
| Moon Sickness | `MoonSickness` | CoD |
| Moonlight Presence | `MoonlightPresence` | CoD |
| My Father's Work | `MyFathersWork` | shared |
| Nasty Rumor | `NastyRumor` | CoD |
| Nationalist | `Nationalist` | FotU |
| Nefarious | `Nefarious` | CoD |
| New Meat | `NewMeat` | ATOW |
| newspaper | `Newspaper` | none (batch 14) |
| Newsprint | `Newsprint` | FotU |
| Night of the Hunt | `NightOfTheHunt` | CoD |
| Obsession | `Obsession` | FotU |
| Obsession Deepens | `ObsessionDeepens` | FotU |
| Obsession Penalty | `ObsessionPenalty` | FotU |
| Occult | `Occult` | shared |
| Office of Public Relations | `OfficeOfPublicRelations` | ATOW |
| Order | `Order` | CoD |
| Order of St. Hubertus | `OrderOfStHubertus` | CoD |
| Outpost | `Outpost` | ATOW |
| Panacea | `Panacea` | CoD |
| Panacea: Cure for all Ailments | `PanaceaCureForAllAilments` | CoD |
| Paradox | `Paradox` | shared |
| Park | `Park` | ATOW, FotU |
| patient | `Patient` | none (batch 14) |
| Penalty | `Penalty` | FotU |
| Personal Library | `PersonalLibrary` | CoD |
| Pet Store | `PetStore` | CoD |
| Phenomenal | `Phenomenal` | CoD |
| piece | `Piece` | ATOW |
| play area | `PlayArea` | ATOW |
| player | `Player` | shared |
| player piece | `PlayerPiece` | ATOW, CoD |
| Player token | `PlayerToken` | FotU |
| Pledge of Support | `PledgeOfSupport` | ATOW |
| plot | `Plot` | CoD, FotU |
| Pricolici | `Pricolici` | CoD |
| Priest | `Priest` | CoD |
| program | `Program` | FotU |
| Public Relations | `PublicRelations` | ATOW |
| Publish / Patent | `Publish` | CoD |
| Puppy | `Puppy` | FotU |
| Quartering | `Quartering` | ATOW |
| Quarters | `Quarters` | ATOW, CoD, FotU |
| Queen | `Queen` | ATOW |
| Reading Room | `ReadingRoom` | CoD |
| Red diamond | `RedDiamond` | FotU |
| Regal title | `RegalTitle` | ATOW |
| Regional Advisor | `RegionalAdvisor` | ATOW |
| rehabilitation program | `RehabilitationProgram` | FotU |
| Rehabilitation token | `RehabilitationToken` | FotU |
| remain silent / accuse | `RemainSilent` | ATOW |
| research marker | `ResearchMarker` | CoD |
| Research Track | `ResearchTrack` | CoD |
| Resistance | `Resistance` | ATOW |
| Resource | `Resource` | shared |
| REVEAL | `REVEAL` | shared |
| Revenge Plot | `RevengePlot` | none (batch 14) |
| Rising Star (an Obsession card) | `RisingStar` | FotU |
| Ritual (a Masterwork type) | `Ritual` | none (batch 11) |
| Robot (a Masterwork type) | `Robot` | none (batch 11) |
| Romani | `Romani` | FotU |
| Romani token | `RomaniToken` | FotU |
| Romania | `Romania` | FotU |
| Round | `Round` | shared |
| royal advisor | `RoyalAdvisor` | ATOW |
| Royal Decree | `RoyalDecree` | ATOW |
| royalty | `Royalty` | ATOW |
| rulebook | `Rulebook` | ATOW |
| Sanatorium | `Sanatorium` | FotU |
| scenario | `Scenario` | none (batch 02) |
| scenario box | `ScenarioBox` | ATOW, CoD, FotU |
| School for Hybridized Individuals | `SchoolForHybridizedIndividuals` | none (batch 11) |
| scientific duel | `ScientificDuel` | ATOW |
| Score Track / VP track | `ScoreTrack` | shared |
| Score Track Marker | `ScoreTrackMarker` | ATOW |
| Sealed Envelope card | `SealedEnvelopeCard` | CoD |
| second home | `SecondHome` | FotU |
| secret laboratory | `SecretLaboratory` | ATOW |
| Self | `Self` | ATOW, CoD, FotU |
| Self piece | `SelfPiece` | FotU |
| Self token / Self piece | `SelfToken` | FotU |
| Separatist token | `SeparatistToken` | ATOW |
| Separatists | `Separatists` | shared |
| Servant | `Servant` | shared |
| Shambling Wight | `ShamblingWight` | CoD |
| Shield | `Shield` | ATOW |
| Shrine | `Shrine` | CoD |
| Sickle | `Sickle` | ATOW |
| Smuggler's Dock | `SmugglersDock` | FotU |
| Spare Parts | `SpareParts` | shared |
| Spawning Pods | `SpawningPods` | CoD |
| Special Event | `SpecialEvent` | FotU |
| Special Experiment | `SpecialExperiment` | FotU |
| spot (a building location on the Village Chronicle) | `Spot` | none (batch 08) |
| Spouse | `Spouse` | shared |
| Stables | `Stables` | CoD |
| Start of a Generation phase | `StartOfAGenerationPhase` | FotU |
| Stasis Chamber | `StasisChamber` | CoD |
| Stat | `Stat` | FotU |
| Steal Resources | `StealResources` | FotU |
| Stone Golem | `StoneGolem` | CoD |
| Storage Shed | `StorageShed` | ATOW, CoD |
| Stored Experiments | `StoredExperiments` | ATOW, CoD |
| Storybook | `Storybook` | shared |
| Storybook App | `StorybookApp` | ATOW |
| Storybook token | `StorybookToken` | none (batch 14) |
| Strength | `Strength` | FotU |
| Stricter Citizenship and Funding Cuts | `StricterCitizenshipAndFundingCuts` | FotU |
| Strigoi | `Strigoi` | CoD |
| strongly-worded letter | `StronglyWordedLetter` | ATOW |
| Superpower | `Superpower` | CoD |
| supply | `Supply` | ATOW, CoD, FotU |
| Suspicion | `Suspicion` | shared |
| Suspicion Marker | `SuspicionMarker` | none (batch 03) |
| Suspicious Barn | `SuspiciousBarn` | ATOW |
| Suspicious Building tile | `SuspiciousBuildingTile` | CoD |
| Suspicious location | `SuspiciousLocation` | CoD |
| Symposium | `Symposium` | CoD |
| Technician | `Technician` | ATOW |
| Temporary Housing | `TemporaryHousing` | ATOW |
| territory | `Territory` | ATOW |
| The Bloodsmith | `TheBloodsmith` | FotU |
| The Count | `TheCount` | FotU |
| The Creature | `TheCreature` | FotU |
| The Creature Masterwork Experiment | `TheCreatureMasterworkExperiment` | FotU |
| The Creature Masterwork Upgrade | `TheCreatureMasterworkUpgrade` | FotU |
| The Experiment | `TheExperiment` | FotU |
| The Frenzy | `TheFrenzy` | CoD |
| The Grand Contest | `TheGrandContest` | CoD |
| The Hunter's Rest | `TheHuntersRest` | CoD |
| The Order | `TheOrder` | CoD |
| thrall | `Thrall` | FotU |
| tile | `Tile` | ATOW, CoD, FotU |
| Time Conveyance Device | `TimeConveyanceDevice` | ATOW |
| time loop | `TimeLoop` | ATOW |
| Time Machine | `TimeMachine` | ATOW |
| Time Machine Repairs | `TimeMachineRepairs` | ATOW |
| Time Paradox | `TimeParadox` | ATOW |
| Time Shift | `TimeShift` | none (batch 03) |
| Time Travelers | `TimeTravelers` | ATOW |
| timeline | `Timeline` | ATOW |
| token | `Token` | shared |
| Town | `Town` | shared |
| Town Hall | `TownHall` | ATOW, CoD, FotU |
| Town Location | `TownLocation` | ATOW |
| townsperson (an apprentice, as a suspect or where a hex goes) | `Townsperson` | none (batch 14) |
| Transcendent | `Transcendent` | CoD |
| Transylvania | `Transylvania` | FotU |
| Trauma | `Trauma` | shared |
| Traveling Caravan | `TravelingCaravan` | CoD, FotU |
| trial by combat | `TrialByCombat` | FotU |
| Troll | `Troll` | CoD |
| turn order | `TurnOrder` | ATOW |
| Unified Monarchists | `UnifiedMonarchists` | ATOW |
| University | `University` | ATOW, CoD |
| University of Iaşi | `UniversityOfIaI` | FotU |
| Unspeakable | `Unspeakable` | CoD |
| Update card | `UpdateCard` | ATOW |
| Upgrade | `Upgrade` | FotU |
| Utopian Experiment | `UtopianExperiment` | ATOW |
| Utopian Experiments | `UtopianExperiments` | ATOW |
| Vanity Estate Upgrade | `VanityEstateUpgrade` | shared, ATOW, CoD, FotU |
| Vanity Upgrade | `VanityUpgrade` | FotU |
| Vial token | `VialToken` | CoD |
| Village Chronicle | `VillageChronicle` | ATOW, CoD, FotU |
| Vote token | `VoteToken` | shared |
| VP / Victory Points | `VP` | shared |
| war effort | `WarEffort` | ATOW |
| warden (of the Junk Palace) | `Warden` | none (batch 14) |
| Warehouse | `Warehouse` | CoD |
| Warrior | `Warrior` | FotU |
| Wealth Bonus | `WealthBonus` | none (batch 05) |
| Weapon (a Masterwork type) | `Weapon` | none (batch 11) |
| Weapon token | `WeaponToken` | ATOW |
| White diamond | `WhiteDiamond` | FotU |
| Wire Service | `WireService` | CoD |
| witch | `Witch` | FotU |
| Witch's Hex token | `WitchsHexToken` | FotU |
| wolves (the Order of St. Hubertus's side) | `Wolves` | none (batch 12) |
| wooden figure | `WoodenFigure` | ATOW |
| World Conquest | `WorldConquest` | none (batch 03) |
| YAY / NAY | `YAY` | shared |
| Yellow Fever | `YellowFever` | CoD |
| Yellow Fever Inoculation | `YellowFeverInoculation` | CoD |

## Naming choices

The choices a batch made that the convention doesn't settle, with the reason when it isn't obvious. Each
row names the batch that made it.

| Choice | Example | Reason | Batch |
|---|---|---|---|
| A count ends in `Count`. | `playerCount`, `demoWellVisitCount`, `estateUpgradeCountA` | | 01 |
| A `let` that is another value written out in words ends in `Text`. One value turned into words is a text map now, with no `Text` in its name. | `winnerText`; `PlayerCountWord` (was `playerCountText`) ("three") | A text map can only give text. | 01, #214 |
| A player's name was `playerName` and the letter, until every module identified players by letter (#131, #156). | `playerNameA` to `playerNameE`, now `playerName["A"]` | `name` alone could be the town's or a character's. | 01 |
| A value every player has is one map by player letter, with a singular name, and its key goes in brackets. A role a player holds is a player letter, without `Name`. | `playerName["A"]` (was `playerNameA`), `score`, `masterworkCompleted`, `winner` (was `winnerName`) | Read as "the score of player A". The players are identified by letter (#115). | #131 |
| The players who can still win, or who share the win, are `leaders`. | `leaders` (was `winnerA` to `winnerD`) | One of them is only the `winner` when the tie-breaks leave nobody else. | #131 |
| The town's name is `townName`. | `townName` | | 01 |
| A flag says what's true, in the past tense where it's something a player did. | `masterworkCompletedA` | | 01 |
| A variable holding the passage to go to is named after the passage that goes there. | `VarEndingsPassage_next` (was `ending`) | Its value is one of several passage IDs, so it can't be named after where it goes. | 01 |
| `Num` and other abbreviations are written out or dropped. | `demoRound` (was `demoRoundNum`) | | 01 |
| Lets are camelCase too, though the checks don't read them. | `maxScore`, `rankedPlayers`, `topScore` | Translators and editors read them the same way as variables. | 01 |
| A list of records is named for what each record is. | `playerScores` (name and points per player), `rankedPlayers` | | 01 |
| `winnerA` to `winnerD`, `winnerCount`, `scoreA` to `scoreD` and `demoEnding` keep their names. | | They already say what they hold. `winnerA` is "player A is one of the winners". | 01 |
| A shared key in a group (`Setup_`, `Preparations_`, `Showcase_`) whose strings are read in order gets a word for what each says, not a number. | `Preparations_Body_StandardSetup`, `Preparations_Body_ScenarioBox` | A shared key is never numbered, and the group prefix isn't a passage ID, so these can't be a run. `Showcase_Letter_*` already named its paragraphs this way. | 01 |
| Random alternatives in a shared key are named for what each says. | `Setup_Greeting_Welcome`, `Setup_Greeting_DearSibling` | Same reason: a shared key can't be a random pool, which needs a passage ID. | 01 |
| A player letter follows its own `_`. | `Setup_NameEntry_Label_A` (was `LabelA`) | Matches `Setup_PassBook_A` and the convention's bare capital letter. | 01 |
| A key with a passage ID stem uses the pool shape for any random draw, not only a `_rnd_` let: a `.shuffled()` pick, a `rand_between` switch, a shuffled list a `foreach` reads. | `Demo_Well_Flavor_1`, `Demo_Well_Encounter_1`, `Demo_Rumors_Rumor_1` | | 01 |
| Strings picked by game state get that state as their detail. | `Demo_Hub_Narrative_WellNoVisits` … `_WellManyVisits` | | 01 |
| A popup's trigger label, okay and cancel are `Button`; a link's label is `Click`. | `Demo_SurveyResult_Button_GotIt`, `Demo_Hub_Click_VisitWell` | | 01 |
| A checkpoint's timeline label is a shared key, `Checkpoint_` and a description. | `Checkpoint_DemoVisitedWell` | No role word fits a label shown in the timeline rather than on the page. | 01 |
| An ending's name, assigned to a variable, is a logic value named after the variable's noun. | `DemoEnding_WellDepths` | | 01 |
| A number that names a passage or is the string's meaning stays. | `Scoring_TieBreaker1_Subtitle` (passage `TieBreaker1`), `Scoring_Rank_1st`, `Countdown_Three` | Not a number that tells near-identical strings apart. | 01 |
| A shared key's prefix is never a passage ID's key form in any module. | `FinalScoring_Rank_1st` (was `Scoring_Rank_1st`) | Every scenario has a passage `Scoring`, so the naming checks read the template's `Scoring_` group as that passage's keys. | 02 |
| Of near-identical shared strings, the one every scenario uses drops its letter, and a variant is named for what differs. | `Directive_3Player_PassMarker` (was `_A`) | Cost of Disease's `_B` differs only by the hyphen in "3-player". | 02 |
| A suffix that tells shared strings apart by punctuation or case names it. | `Click_HereForSpecialMessage_Period`, `Click_ToContinue_TitleCase` | Matches `Click_Here_Period` and `Choice_Yes_Period`. | 02 |
| A player letter after a description follows its own `_` there too. | `Storybook_HandDeviceToPlayer_A` (was `ToNameA`) | | 02 |
| A scenario's title, as a string, is `Scenario_` and the title. | `Scenario_TheCostOfDisease` | | 02 |
| Where copies of a passage in different modules give one key different roles, it takes the role that keeps one run valid in every copy. | `Scoring_Directive_04`: a rule in Cost of Disease, the Masterwork's name heading the rule in the other two | A key is renamed the same way in every module. | 02 |
| Keys of the deprecated Cradle onboarding and title passages keep their names: `Start2`, `TITLE_SCREEN`, `StoryBook`, `PlayerNameIntro`, `NameEntryA` to `NameEntryE`, `NameEntryTownConfirm`. A scenario's batch skips its other passages of that flow too. | `Start2_003`, `TITLE_SCREEN_002` | The template's setup passages replaced them and nothing live reaches them. The module logic review (Masterwork-Modules#35) removes them, and a key there can mean different strings in different scenarios, which one rename can't name. | 02 |
| A variable that holds a player's name ends in `Name`. One that holds a player letter doesn't (#131). | `blamedPlayerName` (was `blame`), `saboteurName`, `statuePlayerName`; since batch 29 `blamedPlayer`, `saboteur`, `statuePlayer` | Extends batch 01's `playerName` and `winnerName`: `blame` or `heat` alone doesn't say the value is a name. | 03 |
| A flag that lets a hub skip its setup popup when play returns to it is the hub and `SetupShown`. A family of hubs takes the year's digit last. | `timeTravelEarlySetupShown` (was `pg13`), `generationThreeSetupShown` (was `gen3pg`), `worldConquestSetupShown1` (was `pea1`) | | 03 |
| A flag that guards a passage's one-time start effects is what starts and `Started`, not the passage ID. | `martialLawStarted` (was `Martial1`), `monarchReignStarted` | | 03 |
| A hub's done flag, which guards its one-time setup, is the hub's path, round and `SetupDone`, after its passage ID. A path that already has a `Started` flag uses that one on its first hub. | `peaceR2SetupDone` (`Gen3_Peace_R2_Hub`), `warningR3StasisSetupDone` (`Gen3_Warning_R3_HubAfterStasis`), `martialLawStarted` | Replaces the `SetupShown` flags above as each scenario takes on the standard setup pattern (Masterwork-Modules#107). | #135 |
| A number an outcome is compared against ends in `Threshold`, or `Limit` when it caps a count. | `resistanceVictoryThreshold`, `paradoxTokenThreshold`, `timeShiftLimit`, `weaponTokenLimit` | | 03 |
| An amount of VP ends in `VP`, capitalized as in keys. | `decreeBonusVP`, `_rnd_storybookTokenVP`, `_rnd_barracksVPLoss1` | | 03 |
| A flag that a place or person was visited names who was visited. | `guardVisited` (was `rumor1`), `mayorsAssistantVisited` (was `rumor6`) | | 03 |
| The war's two sides are `winningFaction` and `losingFaction`, whose values are `Faction_` keys; what belongs to a side follows its name. | `winningFactionCrest` (was `crest`), `losingFactionCrestSpace` (was `accolade`) | | 03 |
| A logic value that variables of different nouns share is named for what they have in common; one that a single variable holds is named for that variable's noun. | `Player_None` (blamedPlayerName, sabotagedPlayerName), `DuelWinner_Tied`, `TimeMachineRepairCount_Zero` | | 03 |
| A let that a passage draws into twice is named for the draw a translator sees in a restext value. | `_rnd_timeShiftVP` (`TimeWarp_008`), `_rnd_sabotageDamage` | A module has one name, so the two draws can't be told apart. | 03 |
| Lets of the same pool in different passages are told apart by what differs between the passages. | `_rnd_unfinishedPageMiddle`, `_rnd_unfinishedPageLate` | Lets and variables share one name space per module, so two lets can't both become `_rnd_unfinishedPage`. | 03 |
| A generated let that doesn't draw anything still keeps its `_rnd_` prefix. | `_rnd_townHallEventPlayerName` | The tools rely on the prefix. | 03 |
| A declared variable nothing uses is named after its family and marked `# ?` in the map. | `advisorEventSeen9` to `advisorEventSeen16`, `decreeCountA` | The module logic review (Masterwork-Modules#35) decides whether to remove it. | 03 |
| A string a random draw assigns to a session variable is a random pool member, left to the key batch, like a `_rnd_` let's. | `AdvancedWeaponryIntro_006` (`separatistBarracksIncentive1`), `ReignHUB_001` (`choiceEffectText1`) | Batch 01's rule: any random draw uses the pool shape. | 03 |
| `round` keeps its name in every module. | | It says what it holds. | 03 |
| A variable whose name is also a let that a popup binds to a layout property is renamed by hand, beside the map. | `regalTitle` (was `title`), `regalTitle_submitted` | A module has one name space, so a map entry would rename the lets too and empty the layout's property. | 03 |
| A number in a shared key's text is written out in words, so the key doesn't end in digits. | `Title_TidesOfWarTwo` (was `Title_TidesOfWar2`), `Directive_TurnToPageSixteen` | A shared key is never numbered, so the `numbered-key` check flags one that ends in digits. Extends batch 01's `Countdown_Three`. | 04 |
| A shared key named after a variable takes the variable's new name. | `Directive_AsGiftFromLosingFaction_Fragment` (was `…FromWarloser…`), `Directive_BuildingTargetedTurnToSabotagePage` | The old variable name no longer exists anywhere else. | 04 |
| In a passage key too, alternatives that a switch or condition shows in the same place get what tells them apart as their detail, not a run number. | `TakeSides2_Directive_KnowledgeBonus`, `TimeEnd2_Title_Repaired` and `_NotRepaired`, `WarningEvent_Narrative_TwoOtherScientists_Fragment` | Extends batch 01's strings picked by game state. Branches that each tell a longer story stay one run, numbered in reading order. | 04 |
| A passage title also shown as its narration's heading is the passage's `Title`. | `ATimeofWarIntro_Title` | | 04 |
| A short bold line in a text value that heads what follows is a `Heading`. | `TakeEvent_Heading` ("**Vote**"), `ParadoxIntro_Heading` ("**A Brighter Future**") | | 04 |
| A link that answers a question is a `Choice`, and the question is the `Prompt`. A line that introduces links to pick from is a `Prompt` too. | `TimeEnd2_Prompt`, `TimeEnd2_Choice_Zero`, `RumorD_Prompt` ("**I chose to converse with:**") | Matches the shared `Choice_SeparatistsPeriod`, a link label that answers "Which flag do you fly?". | 04 |
| Text in the narrator's voice is `Narrative` even when it states a rule; text addressed to the players is `Directive`. | `RumorD4_Narrative_03` ("I was able to discern … **Any player who supports the Separatists gains 2VP.**"), `AMessenger_Directive` | | 04 |
| A random pool whose let the passage also draws something else into is named for what the pool says. | `TimeWarp_TimeShiftScene_1` (feeds `_rnd_timeShiftVP`, named in batch 03 for the VP drawn later) | A pool named after that let would read as amounts of VP. | 04 |
| A shared key that isn't a score doesn't start with `Score_`. | `Reward_OneWeaponToken` (was `Score_OneWeaponToken`) | It's what each player collects, beside the other `Reward_` keys. | 04 |
| A popup's trigger label that answers a question is a `Choice`, like a link that does. | `ResistEnd2_Choice_WinningFaction` ("The {winningFaction}", answering `ResistEnd2_Prompt`, "Who won the war?") | What the label says to the player matters more than whether it opens a popup. Extends batch 04's `Choice`. | 05 |
| Links that a random draw picks to offer are `Choice`s named for what they offer, not a random pool. | `RumorD6Guns_Choice_Knowledge`, `_Choice_Ingredients`, `_Choice_Money` | The draw picks which options appear, the player picks the one that counts, and later passages name it (`SeedGUNS_Title_KnowledgeBonus`). | 05 |
| When a passage's alternatives of one role get details, its other single string of that role gets a detail too. | `ReignIntro_Narrative_SignGuestBook` beside `_FirstVisit` and `_LaterVisit`, `FinalBattleTime_Directive_MostTokensWin` | A bare `ReignIntro_Narrative` would read as the text the detailed ones vary. A run beside them keeps its numbers (`HowtoWar_Directive_01`). | 05 |
| Alternatives picked by the player count name the count in words. | `HowtoWar_Directive_BattleVP_TwoPlayers`, `_ThreePlayers`, `_FourOrMorePlayers` | | 05 |
| Each piece of a sentence split around alternatives is a `_Fragment` named for what it says. | `BenevolenceBonus_Directive_PlayerWithMost_Fragment`, `_Benevolent_Fragment`, `_IronFist_Fragment`, `_DecreesReceiveBonus_Fragment` | | 05 |
| A per-player line that reports a count is a `Directive` named for what it counts, then the player letter. | `BenevolenceBonus_Directive_BenevolentDecrees_A` ("{playerNameA} : {benevolentDecreeCountA} Benevolent decrees.") | | 05 |
| A placeholder string is named for what its node does. | `Reign10_Choice_Benevolent` ("Choice 1", which counts a benevolent decree) | The text says nothing about it. | 05 |
| A shared key for a word inside a sentence takes that sentence's role, not `Choice_`. | `Directive_Benevolent_Fragment` (was `Choice_Benevolent`) | It's the decree kind in "The player who makes the most **benevolent** decrees", and nothing chooses it. | 05 |
| A Time of War's `TownNameEntry`, its `NameEntryTownConfirm`, belongs to the deprecated onboarding: its keys keep their names, and it suppresses the key checks like the rest of that flow. | `TownNameEntry_001` | Only the unreachable `TownNameEntryIntro` links to it. Batch 02's onboarding list names the other scenarios' passage, which has a different ID here. | 05 |
| A switch on a number the passage draws, whose cases each show one string, is a random pool named after the variable. Its passage keys take the number of the case that shows them, so the cases that show a shared key leave gaps. | `BarracksSimple1_BarracksPenalty_1` and `_3` (cases 2, 4 and the default show `Directive_Receives1LessIncome` and the like) | The number says which draw shows the string. Extends batch 01's `rand_between` switch. | 06 |
| Where each outcome of a draw shows a title and a longer story, the titles are named for the outcome and the stories are one run, like strings picked by game state. | `ParadoxTimeRandom_Title_SurgeOfProductivity`, `ParadoxTimeRandom_Narrative_01` to `_21`; `DuelResolution1b_Title_Death`, `_Title_WoundedPride` | A pool holds one string per draw. Matches batch 04's `TimeEnd2`. | 06 |
| A sentence split around alternatives inside a branch names the branch first, then the alternative. The pieces around the alternatives are `Opening` and `Closing`. | `DuelResolution1b_Narrative_Death_Engineering_Fragment`, `_Death_Opening_Fragment`, `_Wounded_Closing_Fragment` | Extends batch 05's `_Fragment` pieces. | 06 |
| Alternatives picked by the competitive bonus are named for the bonus, as `SeedGUNS` names them. | `RumorD6Confirm_Narrative_KnowledgeBonus`, `GunsAnnouncement_Narrative_WealthBonus_Fragment` | | 06 |
| A player count that covers a range says so in words. | `AfternoonTeaResolutionYAY_Directive_AngryMob_TwoOrThreePlayers`, `AfternoonTeaResolutionNAY_Narrative_ThreeOrMorePlayers` | Extends batch 05's `_FourOrMorePlayers`. | 06 |
| The words around a link that is a `Choice` take their own roles: a lead-in in the narrator's voice is a `Narrative` fragment, an aside to the players after it a `Directive` fragment. | `Player1BeenSabotaged_Narrative_SeekSatisfaction_Fragment` ("I would seek satisfaction "), `_Choice_Duel` ("through a duel."), `_Directive_DuelRisk_Fragment` (" _(This could result in death or loss of VP.)_") | Matches the shared `Narrative_IWould_Fragment`. | 06 |
| A popup's trigger label that picks an outcome the passage has the players work out is a `Choice`, even with no question before it. | `ResistEnd3_Choice_LosingFactionSucceeded` ("Click here if the {losingFaction} were successful") | Extends batch 05's trigger labels that answer a question. | 06 |
| Alternatives by the duel's kind or field are named for the `DuelType_` or `Focus_` value, and the duel's two sides for the variables that hold them. | `AcceptDuel1_Narrative_Science_Fragment`, `DuelResolution1a_Title_Pistols`, `DuelResolution1sci_Choice_Saboteur`, `_Choice_SabotagedPlayer` | | 06 |
| A draw between one clause and nothing isn't a pool: the clause is a `_Fragment` of the string it's inserted into, named for what it adds, and the string it goes into carries its own closing punctuation. | `Sabotage1Now_Directive_DiscardExperiment_Fragment`, drawn with `""` into `Sabotage1Now_Directive` ("… **loses 3VP**{_rnd_sabotageDamage}.") | The draw decides whether a consequence applies, not which of several strings shows. The source drew the clause or "." instead. | 06 |
| A paragraph shown only under a condition, with nothing in its place otherwise, stays in its passage's run. | `ATOW_End1_Narrative_03` (only when the schematics were released) | It isn't one of several alternatives, so there's nothing to tell it apart from. | 07 |
| A string shown more than once in a run keeps one key, numbered where it first appears. | `ATOW_End4_Narrative_03` ("Can you read this?", three times) | A key is the text, not the place, and merging or splitting it would change nothing a player sees. | 07 |
| A number that is a passage key's meaning is written out in words, so the key doesn't end in digits. | `ATOW_End7_Narrative_QuestionOne` ("**1.** Who is …"), `ParadoxGiantCheck_Choice_Four` | Extends batch 04's rule for shared keys: the `numbered-key` check reads a key ending in digits as a run or a pool. | 07 |
| Pieces of one sentence split for any reason other than alternatives are `_Fragment`s named for what each says. | `ATOW_End7_Narrative_QuestionTwo_InWhatYear_Fragment`, `_HowDid_Fragment`, `_WarEffort_Fragment` | The source split question 2 around optional spaces. Extends batch 05's `_Fragment` pieces. | 07 |
| Text above an input whose own label is empty is the input's `Prompt`. | `ATOW_FamineEventYes_Prompt` ("… Please enter the name of the new meat product:"), `Reign7c_Prompt` | It does what the label would. | 07 |
| A draw between a clause and nothing, whose clause other passages insert, is a `_Fragment` with the drawing passage's ID as its stem. | `ReignHUB_Directive_MoveCrownLeft_Fragment` (into `crownMoveLeftText`, which Reign1b to Reign8b show) | A passage key belongs to the passage that uses the key. Extends batch 06's clause drawn with nothing. | 07 |
| The royal advisor's two choices are named for the decree each counts, and the lines that go with them follow: the effect shown beside a choice is its `Result`, the effect applied after it its `Effect`, and the story after it the choice's kind. | `Reign2_Choice_Benevolent`, `Reign2_Directive_BenevolentResult`, `Reign2b_Directive_BenevolentEffect`, `Reign2b_Narrative_IronFist`, shared `Directive_IronFistChoiceEffect` (was `Directive_CrownRCh2_Bare`) | The first choice always counts a benevolent decree and moves the Crown left. Matches batch 05's `Reign10_Choice_Benevolent`. | 07 |
| A string that logic assigns to a player's name is a logic value of `PlayerName`, with the player letter. | `PlayerName_WithRegalTitle_A` ("{regalTitle} {playerNameA}") | Batch 03's rule: a logic value one variable holds is named for that variable's noun. | 07 |
| A next-passage variable whose passage ID isn't a valid name, as one with a hyphen, takes the ID in camelCase as its base. | `gen1InsanityYes_next` (passage `Gen1Insanity-Yes`, was `Gen1Insanity_YesnextPsg`) | The `variable-camel-case` check accepts a `_next` base that is a loaded passage ID or camelCase, and `Gen1Insanity_Yes` is neither. | 08 |
| A variable holding the passage that more than one passage goes to is named for what that passage is, not `_next`. | `huntDirection` (was `direction`; HuntNight1 and HuntNight2 go to it) | `<PassageId>_next` names the one passage that goes there. | 08 |
| A building spot on the Village Chronicle is `spot` and its letter, first; a player letter still comes last. | `spotABuilding` (was `ba`), `spotAExposureCount`, `spotBInvestigatedByA` (was `pAB`) | One name holds two letters, so the spot's goes where it reads as the spot's. | 08 |
| The yes/no logic values that flags of every kind share are `YesNo_Yes` and `YesNo_No`. | `YesNo_Yes` (was `Choice_Yes_Lower`), held by `creepyOfferAccepted`, `hospitalVisitedA`, `universityBuilt` | They're never a choice's label. Batch 03's rule: a value variables of different nouns share is named for what they have in common. | 08 |
| A faction's good or evil is its `Alignment`. | `wolvesAlignment`, `huntersAlignment`, `Alignment_Good`, `Alignment_Evil` (were `Choice_Good_Lower`, `Choice_Evil_Lower`) | | 08 |
| A drawn number that picks one of a passage's outcomes is the event and `Outcome`; one that picks which story is told is the event and `Story`. | `refusalOutcome`, `diseaseEventOutcome1`, `angryMobStory`, `barventureStory1` | Matches batch 03's `duelOutcome` and `paradoxOutcome`. | 08 |
| A flag that a hub's one-time event has been dealt with, so the hub stops offering it, is the event and `Resolved`. | `creepyEventResolved` (was `creepy4`), `sanityEventResolved` (was `sane3`) | | 08 |
| A player's Masterwork details are `masterwork` and what each is, then the player letter. | `masterworkNameA` (was `creationA`), `masterworkTypeA`, `masterworkFocusA`, `masterworkCostKnowledgeA`, `masterworkCostResourceA` | | 08 |
| Values that differ by the direction a player chooses name the direction. | `firstHuntRewardNorth` (was `reward1`) to `secondHuntRewardSouth` (was `reward8`) | | 08 |
| A variable one scenario declares and never uses, shared with one that does, is named for the other's use. | `drawnPlayerName` (was `randomplayer`), `featuredPlayerName` (was `randomname`), used by Fear of the Unknown | | 08 |
| An entry whose new name another module already has, for the same thing, is a per-module entry for the modules that rename into it. | `fever1Start` and `society`: Cost of Disease only, since A Time of War already has `startPlayerName` and `winningFaction` | `replay` reads a flat entry backwards in every module, so it would print the other module's own name back as the old one. | 08 |
| A shared key whose prefix is a passage ID's key form takes its role as its prefix. | `Directive_FirstHospitalVisit_Lead` (was `Hospital_FirstVisit_Lead`), `Directive_ChurchDonationsBuildHospital` | The passage `Hospital` holds the game noun, so the role is the prefix left. Batch 02's rule that a shared key's prefix is never a passage ID. | 09 |
| Of shared strings that differ only by their closing punctuation, the one with none has no suffix. | `Click_HereForSpecialMessage`, beside `_Period` and `_Ellipsis` (were `Click_SpecialMessage_Generic3` and `_Generic2`) | Extends batch 02's punctuation suffixes. | 09 |
| Alternatives that send the players to different Village Chronicle pages are named for the page, in words. | `Hospital1_Directive_TurnToPageFour` and `_TurnToPageFive`, `Devastation1_Directive_PageTwelve_Fragment` | The page is what a translator sees, and the condition (the Mayor's building) is in the passage. Extends batch 07's numbers in words. | 09 |
| A hub card's own heading, lead-in and link are named for the card, even when its heading is a shared key. | `Devastation1_Heading_ClandestineMeetings`, `_Directive_ClandestineMeetings_Fragment`, `_Click_ClandestineMeetings`; `Hospital2_Click_ScientificAdvances` (under `Heading_ScientificAdvances`) | Matches batch 05's `MonarchReign3` cards. A hub's reward links all say "click here for a special reward". | 09 |
| Alternatives by the Mayor's building are `BankBuilt` and `LibraryBuilt`; by the electrical grid vote, `ElectricalGridBuilt` and `ElectricalGridVotedDown`; by the side that lost the war, `HuntersLost` and `WolvesLost`. | `S5Fate1_Narrative_BankBuilt`, `NoUni3_Narrative_ElectricalGridVotedDown`, `LosingOrderAid_Title_HuntersLost` | Extends batch 01's strings picked by game state. The Order of St. Hubertus is the wolves' side, so its win is the hunters' loss. | 09 |
| Links that send the players to the outcome they worked out are `Choice`s named for the outcome's passage, and the conditions before them are `Directive` fragments named the same way. | `SymposiumEvent3_Choice_Middle` (to SymposiumMiddle), `_Choice_Success`, `_Directive_Failure_Fragment`, `_Directive_Success_FourPlayers_Fragment` | Extends batch 06's trigger labels that pick an outcome. | 09 |
| Links that answer which player did something are `Choice`s with the player letter. | `InfinityClick1_Choice_A` ("Dr. {playerNameA}", answering `InfinityClick1_Prompt`) | Batch 04's `Choice`, with the convention's per-player letter. | 10 |
| A passage key that is an alternative to shared keys, or nearly repeats one, takes their description as its detail. | `BuildplayA_Narrative_SpotC_Arrival` (beside `Narrative_Investigate_SpotA_Arrival` and `_SpotB_Arrival`), `HubertusHunters1_Narrative_FraternityIntentExploitative` (`Narrative_Letter_FraternityIntentExploitative` without its comma) | A translator sees which shared strings it goes with. | 10 |
| An outcome's story of one paragraph takes the outcome as its detail, as its title does; stories of several paragraphs stay one run. | `Diseases1_Title_YearOfSickness`, `Diseases1_Narrative_YearOfSickness`, `Diseases1_Directive_YearOfSickness`; `Trigger35Points_Heading_NastyRumors` beside `Trigger35Points_Narrative_01` to `_05` | Batch 04's alternatives shown in one place, beside batch 06's longer stories. | 10 |
| Alternatives by the side that won and whether it is evil are `HuntersWon` or `WolvesWon`, then `Good` or `Evil`. | `DevastationFate1_Narrative_HuntersWon_Evil`, `_WolvesWon_Good` | Extends batch 09's `HuntersLost`, the branch first and then the alternative (batch 06). | 10 |
| Alternatives by a player's Masterwork type are named for the type's `Masterwork_Type_` key. | `MWCreationHubA_Directive_Cost_Superpower` (masterworkTypeA "power"), `_Cost_DemonicCreature` ("demon") | The logic compares short literals the players never see. | 10 |
| A random draw that a condition tests, rather than a switch, is a pool too: the member shown when the condition holds takes the number it tests, the `else` member the other. | `HospitalVisitCheck2_HospitalReportOneEnding_1` (`_rnd_hospitalReportOneEnding == 1`), `_2` | Extends batch 06's switch on a drawn number. | 10 |
| A Village Chronicle spot's letter in a key is `Spot` and the letter; a bare capital letter is a player's. | `Directive_PlaceTile_SpotA` (was `Directive_PlaceTile_A`), `GloomyGothic3_Directive_PlaceTile_SpotA`, batch 10's `Narrative_Investigate_SpotA_Arrival` | Matches batch 08's `spotABuilding`. | 11 |
| Of shared strings that differ only by case, the lowercase one ends in `_Lower`. | `Click_HereToContinue_Lower` (was `Click_ContinueEllipsis_Lower1`), beside `Click_HereToContinue` | Extends batch 02's `_TitleCase`. | 11 |
| Alternatives by whether the University was built are `UniversityBuilt` and `UniversityNotBuilt`. | `S5HospA2_Title_UniversityBuilt`, `S5HospA2_Click_UniversityNotBuilt` | Extends batch 09's `ElectricalGridBuilt`. | 11 |
| A passage key that is an alternative to shared keys and is picked by a player's Masterwork type takes their description, then the type. | `MWCompleteHubA_Narrative_MasterworkCreation_Superpower`, beside `Narrative_MasterworkCreation_Weapon` | Batch 10's two rules together. | 11 |
| Alternatives by the hunters' alignment are `HuntersEvil` and `HuntersGood`, as the ending passages are named. Choices in each branch name the branch first. | `Gen1_CreepyTrackRes_Choice_HuntersEvil_Accept`, `_Choice_HuntersGood_Refuse` | The branches word the same choice differently. Batch 06's branch first, then the alternative. | 11 |
| The result shown beside a `Choice`, as its own line or as an aside after the link, is the choice's name and `Result`. | `Gen1_CreepyTrackRes_Directive_HuntersEvil_AcceptResult` ("(To gain $2.)"), `_35VP_Directive_NastyRumorsResult_Fragment` | Extends batch 07's `Reign2_Directive_BenevolentResult`. | 11 |
| A sentence split around alternatives names the pieces around them `Opening` and `Closing`, in a branch or not. | `EradicateDisease_Narrative_Opening_Fragment`, `_TwoPlayers_Fragment` ("duo"), `_Closing_Fragment` | Extends batch 06's rule for a sentence inside a branch. | 11 |
| Alternatives by the wolves' alignment are `WolvesEvil` and `WolvesGood`, as the ending passages are named. | `RefusalReveal_Narrative_WolvesGood`, `_Narrative_WolvesEvil`, beside `_Narrative_HuntersGood` | Matches batch 11's `HuntersEvil` and `HuntersGood`. | 12 |
| A shared key the extractor numbered (`Common_`) takes its role and what it says. | `Heading_PathwayWasBlocked` (was `Common_002`), `Heading_TownEncounter` (was `Common_004`) | A shared key is never numbered (batch 04). | 12 |
| Of shared strings told apart by a letter, each is named for what differs, here its opening words; a letter that tells nothing apart drops. | `Vote_TallyRule_WhenAllChosen` (was `Vote_TallyRule_A`), `Vote_TieBreakNote` (was `Vote_TieBreakNote_A`) | A bare capital letter is a player's. `_B` ("Once all players have chosen, …") and `_C` (no opening) first appear in batch 13's range. | 12 |
| A shared link label that offers one option beside a `Choice` is a `Choice` too. | `Choice_DoNothingInstead` (was `Directive_DoNothingInstead`), beside `HunterJoin_Choice_PledgeService` | Its role is what the string does, as batch 05 renamed `Choice_Benevolent` to `Directive_Benevolent_Fragment`. | 12 |
| Alternatives by player count name a switch's default `OtherPlayerCount`. | `UniEvent2_UltimateDisease_Narrative_StudyOwner_OtherPlayerCount_Fragment` | The default isn't reached with 2 to 5 players, so it isn't any one count. | 12 |
| Where an outcome of a draw shows more than one string, the outcomes' strings stay in the passage's run, numbered in reading order. | `SymposiumMiddle_Narrative_02` to `_05` (the quotes drawn into `symposiumQuote`; quote 2 is two strings) | A pool holds one string per draw. Extends batch 06's longer stories. | 12 |
| A pool's members in a shuffled list that shared keys also feed take their place in the list as their number, so the shared keys leave gaps. | `HuntSuccess1_SuccessAdjective_1`, `_3`, `_5` (the shared `Masterwork_Adjective_Stunning` and `_Monumental` are 2 and 4) | Extends batch 06's switch whose cases show shared keys. | 12 |
| The line that ends a hunt beast's encounter, before the hunt names the sacrifice, is `Narrative_SacrificeRequired`; a single paragraph before it is `Narrative_Encounter`. | `Pricolici_Narrative_SacrificeRequired` ("The **Pricolici** required a sacrifice: "), `Wight_Narrative_Encounter` | Eight beast passages end the same way. A bare `Wight_Narrative` would read as the text the detailed one varies (batch 05). | 12 |
| Alternatives by whether the Mayor is the most charitable player are `MayorMostCharitable` and `OtherPlayerMostCharitable`; by whether the Yellow Fever cure was published, `YellowFeverCurePublished` and `YellowFeverCureNotPublished`. | `UniCharity_Directive_MayorMostCharitable`, `SymposiumMiddle_Narrative_YellowFeverCurePublished` | Batch 01's strings picked by game state, named after the variables. | 12 |
| Cost of Disease's `TCOD-TownName` belongs to the deprecated onboarding: its keys keep their names, and it suppresses the key checks like the rest of that flow. | `TCOD_TownName_001` | Only NameEntryB to NameEntryE, themselves never reached, link to it. Matches batch 05's `TownNameEntry`. | 12 |
| Of shared strings told apart by their opening words, the one with no opening has no suffix. | `Vote_TallyRule` (was `Vote_TallyRule_C`, "Tally all the votes …"), beside `Vote_TallyRule_WhenAllChosen` and `_OnceAllChosen` (was `_B`) | Extends batch 09's rule for closing punctuation. | 13 |
| A shared link label that answers the result of a vote is a `Choice`, and the line that introduces such links is a `Prompt`. | `Choice_VotedToCleanse` (was `Click_VotedCleanse`), `Choice_DidNotEncourage` (was `Narrative_DidNotEncourage`), `Prompt_ClickOnResultOfYourVote` (was `Heading_ClickOnResultOfYourVote`) | Batch 04's `Choice` and `Prompt`, for shared keys as batch 12's `Choice_DoNothingInstead`. | 13 |
| Of shared strings that differ only by case, an all-caps one ends in `_Caps` and the title-case one has no suffix. | `Title_VoteOutcome` (was `Title_VoteOutcome_Mixed`), beside `Title_VoteOutcome_Caps` ("VOTE OUTCOME") | `_Mixed` didn't say what it was mixed with. Extends batch 11's `_Lower`. | 13 |
| A vote's outcome links are `Choice_YAY` and `Choice_NAY`, unless the label names what was voted for; the conditions before them are `Directive_YAY_Fragment` and `_NAY_Fragment`. | `UniEvent2_UltimateDisease2_Choice_YAY`, `S5SpecialVote2_Directive_NAY_Fragment`; `EvilHunter1Event2_Choice_ConfrontTheHunters` | Matches batch 06's `TakeEventb_Choice_YAY` and batch 09's conditions before a `Choice`. | 13 |
| The hunt's direction choices are named for the direction. | `HuntersChoice1_Choice_North` to `_South` | Matches batch 08's `firstHuntRewardNorth`. | 13 |
| Alternatives by whether the town was overrun are `TownOverrun` and `TownNotOverrun`, after `townOverrun`; the hunt's outcome titles are `Success` and `Failure`, after `huntOutcome`'s values. | `Prosperity3b_Directive_TownOverrun_TurnToPageEighteen`, `HuntSuccessCheck_Title_Failure` ("Overrun By …") | Batch 01's strings picked by game state, named after the variables. | 13 |
| Directives that differ by the Estate Upgrade a branch builds are named for the upgrade, not the branch. | `Gen1Creepy_RefusalBuild_Directive_BuildReadingRoom`, `_ReadingRoomAction`, `_BuildShrine`, `_ShrineAction` | What a translator sees is the upgrade. | 13 |
| A copy of a passage string that differs only in punctuation is named for what differs and marked `# ?` in the map. | `Gen1Creepy_ConcealExpose_Narrative_DebtForgiven_Unquoted`, beside `_DebtForgiven` | Shown only for player B, as the source has it; the module logic review (Masterwork-Modules#35) decides whether to merge them. | 13 |
| Cost of Disease's `AltStartPreviews` and `NoLink` belong to the deprecated title flow: their keys keep their names, and they suppress the key checks. Its Cradle score entry, `ScoreEntryP1` to `ScoreEntryP5`, is renamed like any passage. | `AltStartPreviews_001`, `ScoreEntryP1_Prompt` | Nothing links to AltStartPreviews, and only Start2 to NoLink. ScoreEntryP1 to P5 aren't reached either, but their strings are plain and mean the same in any scenario. | 13 |
| A flag that a Storybook token has been claimed names the milestone the token marks, then `TokenClaimed`. | `tenVPTokenClaimed` (was `fp10vp`), `researchLevelTwoTokenClaimed`, `creepyTokenClaimed` | The hub card shows the milestone. The Obsession that comes with the token goes in the map comment. | 14 |
| What belongs to one Obsession is named for it, as its card names it; a player's Obsession as a number keeps the authors' order. | `fameObsessionPlayerName` (was `fate1`) to `entertainmentObsessionPlayerName` (was `fate6`), `obsessionNumberA` (1 For Fame … 6 For Entertainment) | `fate1` to `fate6` meant nothing without the authors' list. | 14 |
| Values of an event that happens twice name which time: `first` or `second` first, then what it is, then the player letter. | `firstHexLocationA` (was `witA`), `secondHexLocationA` (was `witA2`), `firstHexedLocation` (was `witch1`) | Matches batch 08's `firstHuntPlayerName1`. | 14 |
| What belongs to the apprentice who is suspected beside the players starts with `apprentice`. | `apprenticeSuspect` (was `wsuspect`), `apprenticeFirstHexLocation` (was `witAI`), `apprenticeAccusedPlayerName` (was `pointAI`) | The `AI` in the old names was the apprentice, a suspect the app plays. | 14 |
| A town Location as a logic value is `Location_` and its name; an apprentice is `Townsperson_` and theirs. | `Location_Church` (was `Title_Church`), `Townsperson_BlacksmithsApprentice` (was `ForeignIntro_011`) | Matches Cost of Disease's `Location_*`. One variable, `apprenticeLastHexLocation`, holds either. | 14 |
| The Count is the `businessman` in variable names. | `businessmanDebtA` (was `Acont`), `businessmanDonationTotal`, `businessmanCureAccepted` | `count` in a variable reads as a number, as in `asylumVisitCountA`. | 14 |
| A Battledome Warrior's stats take the stat card's words. | `agilityA`, `strengthA`, `lifeA` (was `hitA`), `warriorNameA` | | 14 |
| Lets that hold the same value in different lines of a passage, or in different passages, are named for where each is shown. | `_rpl_defenderNameHit`, `_rpl_defenderNameDodged`, `_rpl_introWarriorNameA`, `_rpl_survivingWarriorNameA` | A module has one name space, so they can't share a name. Extends batch 03's lets in different passages. | 14 |
| A date drawn in pieces names each piece after what it dates. | `_rnd_letterDay`, `_rnd_letterMonth`, `_rnd_letterYear`, `_rnd_firstReportYearEarly` | Matches batch 08's `_rnd_wolvesLetterMonth1`. | 14 |
| A variable several sign-in passages share is named for what all of them show. | `signedInPlayerName` (was `tempname`), `letterWriterName` (was `tempid`) | The old `temp` said only that the value doesn't last. | 14 |
| A variable the extractor named `<PassageId>nextpsg` that holds a drawn number, not a passage, is named for what the number picks. | `assessmentReport` (was `AsylumTestResultsnextpsg`, 1-5) | `_next` names a variable holding a passage ID. | 14 |
| A date in a shared heading keeps its digits and goes before who wrote the heading, so the key doesn't end in digits; "(cont.)" is `Continued`. | `Heading_Letter_25June1901_FromFeaturedPlayer` (was `Heading_LetterFromRandomname_25June1901`), `Heading_Journal_16Sep1850_OfFeaturedPlayer`, `Heading_Newsprint_13Feb1891_FromNewspaper`, `Heading_LetterFromFeaturedPlayer_Continued` (was `…_Cont`) | A date is what tells the headings apart and reads best as written; the `numbered-key` check flags only a key that ends in digits. | 15 |
| A shared heading that a passage completes with what follows it, such as a date, ends in `_Lead`. | `Heading_LetterFromLetterWriter_Lead` ("**Letter from {letterWriterName} -** ", before the date passage `date1a` shows; was `Heading_LetterFromTempid_Trailing`) | The convention's `_Lead`, which says more than "trailing space". | 15 |
| A setup popup's single directive, beside directives with details, is `Directive_Setup`. | `Isolation_Directive_Setup`, `Privatized2_Directive_Setup` | Batch 05: a bare `Isolation_Directive` would read as the text the detailed ones vary. | 15 |
| An end-of-round popup's own line, the passage key beside the shared `Round_` keys, names the years that ended. | `Mania_Directive_EarlyYearsEnded`, `Mania2_Directive_MiddleYearsEnded`, `Mania3_Directive_LateYearsEnded` | Matches `Round_GenerationII_EarlyEnded` and the rest. | 15 |
| Alternatives by the townsperson burned are `ButcherKilled` and `BlacksmithKilled`, after `killedTownsperson`; by whether the mob overtook a player, `PlayerOvertaken` and `NoPlayerOvertaken`, after `mobOvertookPlayer`. | `S4Witch1_Title_ButcherKilled`, `S4Witch2_Click_NoPlayerOvertaken` | Batch 01's strings picked by game state, named after the variables. | 15 |
| Of shared strings that differ only by an initial capital, the capitalized one ends in `_Capitalized`. | `Click_Here_Capitalized` ("Click here", was `Click_HereBare`), beside `Click_Here_Plain` ("click here") | `Click_Here_Plain` is in every scenario and keeps its name. Extends batch 11's `_Lower` and batch 13's `_Caps`. | 15 |
| Of shared strings that differ by a word, each names its own wording. | `Reward_SecondMostExperiments_WhoHas` ("The player who has …"), `Reward_SecondMostExperiments_With` ("The player with …") | `_HasVariant` and `_WithVariant` read as if the strings had variants. | 15 |
| `_Fragment` follows its own `_`, as every other suffix does. | `Directive_If_Fragment` (was `Directive_IfFragment`) | | 15 |
| A pool drawn into a variable whose name says nothing is named for what the variable holds. | `CreatureIntro_DemandedExperiment_1` to `_3` ("Puppy", "Bride", "Puppy and Bride", drawn into `did1`) | The pool's name is what a translator reads. | 15 |
| A passage key that nearly repeats a shared hub-card line names the card, or the shared key's description. | `Foreign2_Directive_RumorMill_SeeHexedLocation`, `Liberal3_Heading_RehabilitationToken` ("**RehabilitationToken**"), `Privatized_Directive_ExpeditionKillCreature_Fragment` | Batches 09 and 10 together. | 15 |
| A shared string that only ever labels a link answering a prompt is a `Choice`, and the shared line that introduces such links a `Prompt`, whatever role its old name gave it. | `Choice_TheChurch` (was `Title_TheChurch`), `Prompt_IWouldLikeToHex` (was `Heading_IWouldLikeToHex`), `Prompt_IDecidedToInvestigate`, `Prompt_ChooseNameBeginDestiny` | Its role is what the string does. Extends batch 13's `Choice_VotedToCleanse` and `Prompt_ClickOnResultOfYourVote` beyond votes. | 16 |
| A per-player fragment ends in `_Fragment` and then the player letter, which always comes last; the apprentice's own alternative names the apprentice in its description. | `CheckWitches1_Narrative_PlayerHexing_Fragment_A` to `_E`, `CheckWitches1_Narrative_ApprenticeHexing_Fragment` | The convention reads a bare capital letter at the end as a player. | 16 |
| Alternatives by the witch hunt's outcome are `WitchCaught` and `WitchNotCaught`, after `witchHuntOutcome`; by the Memorial Wall, `WallBuilt` and `WallNotBuilt`, after `wallBuilt`. Whether the one the hunt chose was the apprentice or a player is `ApprenticeWitch` and `PlayerWitch` where the witch burns, `ApprenticeAccused` and `PlayerAccused` where an innocent does. | `ConsequencesTense_Narrative_WitchNotCaught`, `WallEvent2_Directive_WallBuilt_BuyBrick`, `Witchres2_Directive_PlayerWitch_SelfToLost`, `Witchres3_Directive_ApprenticeAccused_MoveAngryMob` | Batch 01's strings picked by game state, named after the variables; the branch first, then the alternative (batch 06). | 16 |
| A dated heading split around a drawn year names its pieces `Opening` and the year's draw, after the lets. | `CheckW1_Heading_Opening_Fragment`, `_YearEarly_Fragment` (`_rnd_firstReportYearEarly`), `_YearLate_Fragment` | Batch 11's `Opening`, with batch 14's lets named for what each piece dates. | 16 |
| Where a passage splits two sentences around the same alternatives, each piece names its sentence first. Alternatives by the Collaborative Experiment's field name the field, after `smugglingExperimentField`, even where the string is the Experiment's title. | `SmugEventA_Directive_TokensNeeded_Biology_Fragment`, `SmugEventA_Directive_PlaceExperiment_Biology_Fragment` ("**Injecting an Agitated Gorilla with Hormones and Radium**"), `SmugEventEnd_Narrative_Engineering` | Matches batch 15's `Isolation2_Directive_Experiment_Biology_Fragment`. A title would make an unreadably long key. | 16 |
| The smuggling trial's titles are `Success` and `Failure`; its other alternatives name the outcome, `Convicted` (`trialOutcome` 1) and `CaseDropped` (2). | `S4Con2A_Title_Failure` ("Shameful Display"), `S4Con2A_Directive_CaseDropped` | Matches batch 13's `HuntSuccessCheck_Title_Failure`. | 16 |
| A copy of a passage string that differs only by a typo from the Cradle script, such as a missing space, is renamed with the batch and then folded into the correct key in its own commit after apply, so the replay difference it causes is the only one. | `S4Con2A_Heading_Unspaced` ("**Letter from {letterWriterName}-** …"), folded into `S4Con2A_Heading` | A typo is not an alternative worth a name; batch 13's rule still holds for a copy whose punctuation differs on purpose. | 16 |
| Fear of the Unknown's `IntroNameEntry`, its `PlayerNameIntro`, belongs to the deprecated onboarding: its keys keep their names, and it suppresses the key checks like the rest of that flow. | `IntroNameEntry_001` | Only TITLE_SCREEN, itself never reached, links to it, and it leads to NameEntryA. Matches batch 12's `TCOD-TownName`. | 16 |
| A link that offers an amount of money writes it in words, with `Dollar` or `Dollars`. | `Choice_OneDollar` (was `Dollar_One`), `Choice_ThreeDollars` | Batch 16's `Choice` for a shared link label and batch 07's numbers in words. | 17 |
| A letter of the alphabet that a draw adds to a case or log number is `CaseNumber_Letter` and the letter. | `CaseNumber_LetterA` (was `Letter_A`) | A bare capital letter at the end is a player's, and `Letter` alone reads as a letter someone wrote. | 17 |
| The authors' list of the six Obsessions names each `Obsession_`, its number in words and its card's name. | `Obsession_OneForFame` (was `Score_FamePoint1`) to `Obsession_SixForEntertainment` | Batch 04: a shared key that isn't a score doesn't start with `Score_`, and its number is written in words. Batch 14 names an Obsession for its card. | 17 |
| A shared heading dated in one player's journal puts the date first and `OfPlayer` and the player letter last. | `Heading_Journal_1892_OfPlayer_A` (was `Heading_JournalOfNameA_1892Romania`) | Batch 15's date in a shared heading, with batch 02's player letter after a description. | 17 |
| Alternatives by whether the Count's cure was declined are `CureDeclined` and `CureNotDeclined`, after `businessmanCureAccepted`; by whose donations were larger, `AsylumReceivedMore`, `CountReceivedMore` and `DonationsEqual`. | `BusThanks_Narrative_CureDeclined_Fragment`, `S4CompareTotals_Narrative_CountReceivedMore` | Batch 01's strings picked by game state, named after the variables. The text says "the Count", so the keys do too. | 17 |
| A heading split around a drawn lead and a drawn date names its pieces `Opening`, `WriterAndDate` and `Closing`; a place drawn with nothing is a `_Fragment` named for the place. | `letter1a_Heading_Opening_Fragment`, `_WriterAndDate_Fragment`, `_Romania_Fragment`, `_Closing_Fragment` | Batch 16's dated heading pieces and batch 06's clause drawn with nothing. | 17 |
| A paragraph that ends in the line introducing links is a `Prompt`, though narration comes first. | `BusinessMeet_Prompt` ("Above the door, … **I entered and gave my name to the butler:**") | Batch 04's line that introduces links. Marked `# ?` in the map. | 17 |
| A passage key that copies a shared key but for a Cradle typo, such as a misplaced quote mark, is folded into the shared key after apply, as batch 16 folds a copy of a passage string. | `BusMeetA_Narrative_ForTwoDollarsBallChain_QuoteInItalics`, folded into `Narrative_ForTwoDollarsBallChain` | BusMeetB to BusMeetE already use the shared keys. | 17 |
| Fear of the Unknown's `NameEntryTown` belongs to the deprecated onboarding: its keys keep their names, and it suppresses the key checks like the rest of that flow. | `NameEntryTown_001` | Only NameEntryB to NameEntryE, themselves never reached, link to it. Matches batch 16's `IntroNameEntry`. | 17 |
| Alternatives by the generation's path are named for `generationPath`'s value without its `PE`: `Foreign`, `Creature`, `Isolation`, `Tension`, `Privatized` and `Liberal`. | `PEWitch2_Title_Creature` ("Progression"), `_Title_Foreign` ("Regression"), `PEWitch3_Narrative_Tension` | Batch 01's strings picked by game state, named after the variable's values. The prefix says nothing a translator needs. | 18 |
| Alternatives by the Junk Palace's warden are named for `wardenName`'s value, `TheButcher` or `TheBloodsmith`. | `JunkPalaceMeet1_Narrative_TheButcher`, `_Narrative_TheBloodsmith` | Batch 01's strings picked by game state. The warden is a person, so the article stays, as the `Warden_` keys have it. | 18 |
| Alternatives by `donationOutcome` take batch 17's `AsylumReceivedMore` and `CountReceivedMore`; by whether the Count's cure was accepted (`businessmanCureAccepted` "yes"), `CureAccepted` and `CureNotAccepted`. | `JailEvent1c_Title_AsylumReceivedMore`, `PrivatetoJail_Narrative_CountReceivedMore_Fragment`, `FOTU_End8_Heading_CureAccepted_Fragment` | `donationOutcome` is set from the totals `S4CompareTotals` compares. The cure's test here is "yes", where batch 17's is "no", so the names follow the test. | 18 |
| What a player gains for completing an Obsession or not names the Obsession, then `Completed` or `NotCompleted`. | `PEWitch3b_Directive_Fame_Completed` ("… they gain the **INFAMY** card."), `_Fame_NotCompleted`, `PEWitch3_Directive_ObsessionCompleted` | Batch 14 names an Obsession for its card; batch 06's branch first, then the alternative. | 18 |
| The date passage's string, which completes another passage's `Heading_Lead`, is `date1a_Heading_Date_Fragment`. | `date1a_Heading_Date_Fragment` ("{_rnd_dateDay} {_rnd_dateMonth}, 1{_rnd_dateYear}.") | A passage key belongs to the passage that holds it, though other passages show it (batch 07), and it is a piece of the heading it completes (batch 07's pieces split for any other reason). | 18 |
| In a passage that explains rules section by section, each section's heading and the directive under it are named for the section, not numbered. | `ObsessionFAQ_Heading_Infamy`, `ObsessionFAQ_Directive_Infamy`, `BankLibExplain_Heading_Bank`, `_Directive_Bank` | A translator sees which heading each paragraph belongs to. Matches batch 09's hub cards. A passage with one heading keeps its directives as a run (`PEExplanation1_Directive_01`). | 18 |
| A plain line that heads a paragraph, on its own line before it, is a `Heading`, though it isn't bold. | `SmugEvent2ACont_Heading_Chemistry` ("Experiment Notes - A Fabric That Cannot Become Stained: ") | It does what a bold heading does (batch 04). Marked `# ?` in the map. | 18 |
| A shared string above an input whose own label is empty is a `Prompt`, whatever role its old name gave it. | `Prompt_EnterWarriorName` (was `Directive_EnterWarriorName`), `Prompt_EnterBiologyVP_Agility` | Batch 07's rule for passage keys, for shared keys as batch 16's `Prompt_IWouldLikeToHex`. | 18 |
| A shared key that copies another but for markup the extractor broke, such as an italic marker left open, names what differs and is folded into the other after apply, as batch 17 folds a typo'd copy. | `Heading_LetterFromLetterWriter_OpenItalic_Lead` (was `Heading_LetterFromTempid_Open`, "**Letter from {letterWriterName} - _**"), folded into `Heading_LetterFromLetterWriter_Lead` | The Cradle script wrapped the date in raw `<i>…</i>` tags around an included passage, and the closing tag was lost, so the app showed a stray "_". Every other copy of the heading wraps the date in an italic scope, which the extractor dropped too. | 19 |
| The directive that deals a player an Obsession names the card. Its For Entertainment alternative, a passage key, takes the same description. | `Directive_GainsForFameObsession` (was `Obsession_Fate1Fame`) to `Directive_GainsForRespectObsession`, `PEWitch2PlayerA_Directive_GainsForEntertainmentObsession` | `fate1` to `fate5` were old variable names, and the strings aren't values of an Obsession. Batch 10's alternative to shared keys. | 19 |
| A shared key that is only ever a passage's subtitle starts with `Subtitle_`. | `Subtitle_AssessmentResults` (was `Heading_AssessmentResults`) | Extends batch 18's `Title_PaymentReceived`. | 19 |
| A shared key the extractor named `Common_` without a number takes its role too. | `Choice_Frequently` (was `Common_Frequently`), beside `Choice_Never` | Extends batch 12's numbered `Common_` keys. | 19 |
| Alternatives by the Creature's fate are `CreatureKilled`, after `creatureKilled`, and `CreatureRequestMet`, after `creatureRequestOutcome` 2. | `JunkPalaceMeet_Narrative_CreatureKilled`, `_Narrative_CreatureRequestMet` | Batch 01's strings picked by game state, named after the variables. | 19 |
| An assessment's question is its passage's `Prompt`, and each answer a `Choice` named for what it says; a Roman numeral is written in words. | `AsylumQuestion1_Prompt`, `AsylumQuestion1_Choice_AllOfTheAbove`, `CountQuestion1_Choice_One` ("I") | Batch 04's `Choice` and `Prompt`, batch 07's numbers in words. | 19 |
| The Count's assessment outcomes are `Thrall` (the patient is `businessmanCurePlayerName`), `Desirable` (`assessmentScore` 3 or more) and `Undesirable`, as the Count judges the patient. | `CountTestResults_Narrative_Thrall`, `CountTestResults_Directive_Undesirable` | A score threshold says nothing a translator sees. Marked `# ?` in the map. | 19 |
| Directives that go with a drawn report are named for what each does, not as a pool, when one is shown for more than one draw. | `AsylumTestResults_Directive_GainMaladjustment` (reports 2 and 4), beside `AsylumTestResults_AssessmentReport_1` to `_5` | A pool member takes the one number that shows it (batch 06). | 19 |
| Fear of the Unknown's `IsolationFalseRev`, an unfinished revision draft, keeps its keys and suppresses the key checks; `TensionFalseRev`, whose strings are plain, is renamed. | `IsolationFalseRev_001` ("Pass to"), `TensionFalseRev_Narrative` | Nothing links to either. IsolationFalseRev's strings are the authors' notes ("setup a timebomb:", a date of "xxxxxxx"), as in an authors' note. Matches batch 13's `ScoreEntryP1`. | 19 |
| A let that holds a restext key is named for what the string is, like a variable. | `endingTitle` (was `ending_text`) | Translators see it as a placeholder (`{endingTitle}` in `Common_YouHaveUnlockedEnding`). | 20 |
| A step that ways of different lengths lead to takes the number of the longest, so a chain's files sort in an order it can be played in. | `Gen2_Martial_Duel_07_Outcome` (step 6 with pistols, step 7 after the science result) | | 25 |
| The passages between a generation's last hub and the next generation, or the final scoring, are the chain `GenerationEnd`. A round's own event, such as a vote, keeps its name. | `Gen1_TakeSides_R3_GenerationEnd_04_VillageDefended` | The part `Ending` is the scenario's. | 25 |
| A generation's intro of several passages is the chain `Intro`, and so are the scenario's own. | `Gen2_TimeTravel_R1_Intro_06_ToThePast`, `Intro_01_Foreword` | | 25 |
| A path is named after its first hub's name in the script, without the number. | `Gen2_Martial` (`Martial1`), `Gen3_Warning` (`Warning1`) | The hubs' titles repeat between paths. | 25 |
| A second hub for a round is `Hub` and what makes it differ. | `Gen3_Warning_R3_HubAfterStasis`, `Gen3_Paradox_R3_HubAfterDisaster` | | 25 |
| An event that is a vote with three or four players and a bid with two has the steps `Vote` and `Bid`, then `VoteResult` and `BidResult`. | `Gen2_Martial_R2_AfternoonTea_02_Vote`, `_02_Bid` | | 25 |
| A passage that only explains a rule or a location, linked from hubs, ends in `Rules`. | `Gen2_Martial_OutpostRules` | | 25 |
| The steps where players name who acts are `SignIn` (the player at the device) and `PlayerSelect` (another player). | `Gen2_Martial_Sabotage_02_SignIn`, `_03_PlayerSelect` | | 25 |
| A path name abbreviated in the script is written out. | `Gen3_NoUniversity` (`NoUni1`) | | 26 |
| A step where players choose an option on the device ends in `Select`, and one where the app only decides where to go ends in `Check`. | `Gen1_Fever_R2_MayorElection_04_BuildingSelect`, `Gen2_Hospital_R2_Symposium_04_YellowFeverCheck` | | 26 |
| The passages a chain shows on request, outside its order, take its name and what they are, without a number. | `Gen3_NoUniversity_MasterworkRecipe_Details`, `Gen3_Prosperity_HuntBeast_Golem` | | 26 |
| A piece of text included in other passages is named for what it is, without a chain. | `Shared_DateText`, `Shared_JournalHeading`, `Shared_LetterHeading` | | 27 |
| An included passage that changes a variable and shows nothing is named for the value it leaves. | `Shared_NextDate`, `Shared_NextMonth`, `Shared_FixedDate` (each moves `lastDate`) | | 41 |
| Passages every path of a generation plays between a path's own intro and its first hub are a chain of their own on `Shared`, so a path's `Intro` numbers skip them. | `Gen2_Shared_R1_Obsession_01_Relapse`, between `Gen2_Foreign_R1_Intro_02` and `_03` | | 27 |
| A set of numbered questions keeps the script's numbers. | `Gen3_Liberal_AsylumVisit_AsylumQuestion1` | A question is drawn, so its number is no step. | 27 |
| Of a set of strings that differ only in a player's name, the `_A` key loses its letter and serves every player, with the name read from `playerName[player]`. | `Gen2_TimeTravel_R2_BlameGame_05_Accusation_Choice_Blame` (was `_Blame_A` to `_D`) | The loop over `players` supplies the letter (#115). | 29 |
| Where a role can be nobody, the let that holds the name or its stand-in is the role and `Text`. | `winnerText`, `decreeBonusWinnerText` | As with `playerCountText`: the value written out in words. | 29 |
| Of a set of passages that differ only in the player, the `_A` one loses its letter and serves every player, with a role variable saying whose turn it is. | `Gen2_Devastation_Investigation_02_Discovery` (was `_A` to `_D`), read for `investigator` | As with strings. | 33 |
