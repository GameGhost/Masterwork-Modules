# The Count

The original authors' notes on the Count, in their own words. Words in [brackets] were added where the script had
code or broke off.

## The Count's story

Man sees the unfortunate wretches. It is most certainly unfair, but it is the way the world works. He is basically
Count Dracula.

> For me it is so much easier.

He desires faithful servants, but they are so, well, not expendable.

> The asylum is financially precarious. If they offer you an opportunity to invest, simply refuse and I will
> provide free labor for your troubles. Good help is difficult to find, yes?

Businessman offers to invest in privatization of the Asylum. If he can get control of the system. Easily can double
the occupancy. Cheap labor.

This will result in a free Servant from Lost at the start of every round.

### The meeting

Passages: [`Gen2_Creature_CountMeeting_01_SignIn`](../passages/Gen2_Creature_CountMeeting_01_SignIn.mws.yaml),
[`Gen2_Creature_CountMeeting_02_Proposal`](../passages/Gen2_Creature_CountMeeting_02_Proposal.mws.yaml)

Description of home and meeting.

> "It is so difficult these days to procure good servants, am I correct? There was once a time where a man could
> provide lodging for one of the unfortunate wretches and he would be called a kind-hearted soul. Now there are far
> too many papers to sign."
>
> "The Asylum is in a financially precarious position. If they offer you an opportunity to invest, simply refuse and
> I will provide free labor for your troubles."

(locks in the player as "free labor" if they refuse.)

**Draw a Compulsion card** _(do not move on the Sanity Track)_**.**

### The cure

Passages: [`Gen2_Creature_CountMeeting_06_CureQuestion`](../passages/Gen2_Creature_CountMeeting_06_CureQuestion.mws.yaml),
[`Gen2_Creature_R3_GenerationEnd_04_CureRequest`](../passages/Gen2_Creature_R3_GenerationEnd_04_CureRequest.mws.yaml)

Storybook token: Asks the player for assistance in secret. Cure the visiting Count of his affliction.

[If the player agrees to cure him:]

> I understand that this will take some time to procure, but waiting is not something to which I am unaccustomed. I
> will be here if you wish to talk of other business in the future.

**Special Setup:** Return the Storybook token to the supply.

Cure him by gifting him a C-Level Occult Experiment at the End of the Generation.

Would you like to offer a cure to the Count for his affliction?

- Yes. _(You will donate a completed C-Level Occult Experiment.)_
- No. _(You must choose this option if you do not have a completed C-Level Experiment.)_

#### Cure Yes

Passages: [`Gen2_Creature_R3_GenerationEnd_05_CureGiven`](../passages/Gen2_Creature_R3_GenerationEnd_05_CureGiven.mws.yaml)

> "Thank you for what you have brought me. Upon being confronted with the reality of the situation, I must confess
> that the thought fills me with both trepidation and comfort."

Offers the BLESSING of STRIGOI. A Maladjustment card.

- 2 Creepy at start. Your Self instead gains 3X the benefit of any Location in Town. Your Self instead can perform
  any Estate Action 2X with one placement.
- 2 Creepy at start. $3 at start of the Generation.

(Count does not appear in the next Generation.)

#### Cure No

Passages: [`Gen2_Creature_R3_GenerationEnd_05_CureDenied`](../passages/Gen2_Creature_R3_GenerationEnd_05_CureDenied.mws.yaml)

> "Perhaps it is for the best."

(Count appears in the next Generation.)

### The next Generation

Passages: [`Gen3_Privatized_R1_Intro_06_CountsInvestment`](../passages/Gen3_Privatized_R1_Intro_06_CountsInvestment.mws.yaml),
[`Gen3_Liberal_AsylumVisit_06_CountAssessmentResults`](../passages/Gen3_Liberal_AsylumVisit_06_CountAssessmentResults.mws.yaml)

Count Mad Max

- Appears at start to offer a free Servant to all.
- Is well aware and leaves an ominous warning.

> "I caution you to not value their assistance too strongly. It is [unfinished]

Count Asylum

- Becomes the head doctor of the Asylum. Appears youthful and full of energy.

Original: [`WhatifWampyre`](../.source/FearoftheUnknown_Eng_v15.cs#L22615)

## After the donations

Passages: [`Gen2_Creature_R3_GenerationEnd_03_ContributionTotals`](../passages/Gen2_Creature_R3_GenerationEnd_03_ContributionTotals.mws.yaml)

[If the Count was given more money than the Asylum:]

> **The Count Gains a Foothold**
>
> I have money. I am not motivated by such things. I wanted allegiance and I have gained it.

[Otherwise:]

> **The Count Vanishes**
>
> I have no use for such things. Here is your paltry sum returned before I remove myself.

### SPLIT

BLOODSMITH

- [If the Count was given more money:] Happy until the 2nd round. The land and the people are tainted.
- [Otherwise:] Becomes the Asylum Owner/Doctor

[The player asked to cure the Count]

- [If they refused:] penalty to the [player]
- [If they cured him:] thanks to the [player]

### House

Passages: [`Gen3_Privatized_R1_Intro_05_HouseOnTheHill`](../passages/Gen3_Privatized_R1_Intro_05_HouseOnTheHill.mws.yaml),
[`Gen3_Liberal_R1_Intro_02_HouseOnTheHill`](../passages/Gen3_Liberal_R1_Intro_02_HouseOnTheHill.mws.yaml)

[The owner] gains **The House on the Hill** tile and places it face-up near their Estate.

**The House on the Hill** is a Location that only [the owner] can visit, but otherwise follows all placement rules
of a Town Location.

Original: [`NoteonDracula`](../.source/FearoftheUnknown_Eng_v15.cs#L28158)
