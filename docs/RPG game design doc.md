# Core loop

At the beginning of a battle, all BattleActors on the field are put inside an array. Then, a move order is created based on the BattleActors' speed stat (or something equivalent) \- highest speed to lowest speed \- and the battle can start.

After each actors' turn, the systems check if the current\_actor whose turn it is is\_player, and if so, the player will then gain control over that actor and get to choose what to do for that move.

When it is a player character's turn, they will have a handful of options for what to do for their turn, like defending themselves, attacking, healing/using an item, or running away.

If the player chooses to attack an enemy, they must decide which enemy to target, if there is more than one target. When the player has chosen a target, they would need to choose a body part on the enemy to attack. This could be a head, arm, torso, left leg, right leg, etc. The point of this is to use your imagination and analyse the enemies design to discern a possible weak point based entirely on appearance. Naturally, if the enemy only has a left leg and a right arm, for example, the player cannot choose to attack the right leg or left arm in that case.

Once all enemies have been defeated by the player team, all team members are revived and they gain experience points based on how much they did in the battle (calculated by how much damage they dealt and took, how much they blocked, how much they healed, etc.)

# Must have (version 1\)

# Planned later

Fights can have up to 4 vs. 8\.   
![][image1]

# Parking lot / ideas

Enemy decisions are affected by a move's "weight", which influences its choice of move and gives the idea that the enemy is "smart" (or dumb if that's the plan).

Await enemy move animations to finish before calling next\_move

Battles should eventually be started from outside (outside battle manager or something)

Battles have three possible outcomes, Lost, Won, and Fled. The "Lost" condition happens if all party members die in battle. "Won" is achieved if all opposing BattleActors are defeated. And "Fled" is achieved by fleeing from a regular battle. The player may not flee from scripted fights or boss-fights.

All characters have 4 CombatActions which are categorized into three different damage types plus a block, those being: Slash, Strike, Pierce, and Defend. Additionally, each character can have up to 4 Skills which can be either Status, Damaging, Defensive, Support, or otherwise. These Skills are unique to each character, and can be swapped around as the player pleases. Some Skills may also be usable depending on a piece of Equipment, whether it be a Sword, Shield, or Armor. Enemies can have more than four skills plus the default four actions. For mages, instead of having Strike, Slash and Pierce, they have elemental attacks: Fire, Frost, and Electric. Of course, they can also Block(Defend). They also have skills, of course, but they can also still do the default three Strike, Slash, and Pierce using damaging skills. Also, if the mage is out of mana, their elemental actions are swapped out with the regular ones, and are forced to use melee attacks with whatever they have, whether it’s a crystal ball or a staff

The player can choose between targeting different body parts of an enemy. This makes the player use their imagination and analyse the enemies' appearance and design to discern a possible weak point. (The current amount of body parts are undecided)  
Possible body parts could be split up into:   
Head, Torso, Upper/Lower Left/Right Arm/Leg/Foot/Hand

Each weapon and equipment is unique, and gives different bonuses or boost to certain things like stats or damage or what have you. 

Enemies and party members have a chance to dodge/avoid damage from an opponent's attack.

Each weapon type is unique to a party member's proficiency. For example, the "Hero" only uses swords, and the "Pirate" only uses quarterstaffs.

## Stats

Each character has these stats:  
HP  
DEF  
MP  
SPE

Each weapon has these stats and/or properties:  
DMG  
CRIT (crit chance)  
SLASH  
THRUST  
STRIKE  
Ranged?

# Open questions

Could the maximum number of enemies in a fight be higher? Or rather, *should* they?  
Pros:

Cons:

How many body parts should arms and legs be split into? Likewise, 1, 2, or 3?

* For simplicity sake and not having too many buttons and options, especially against enemies with several arms and legs, the limb selection will be split into Head, Torso, Left arm, Right arm, Left hand, Right hand, Left Leg, and Right leg respectively. Although this could be changed in the future to add more depth or something

[image1]: <data:image/png;base64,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>