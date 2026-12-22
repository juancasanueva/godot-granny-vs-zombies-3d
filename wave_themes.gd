extends RefCounted

# Waves one to four introduce the horde and the last wave belongs to the boss.
# Every campaign wave in between gets its own theme.
const FIRST = 5
const Cast = preload("res://cast.gd")
const SPITTER = 7
const DISCO = 8
const EXPLODER = 9
const ARMORED = 10
const CLOWN = 14
const SCREAMER = 15
const BURROWER = 16
const MIME = 18

# The horde cycles through a theme's cast as its slots count down. Keep the cast
# length away from multiples of five, where Brutes lead their groups.
const THEMES = {
	dogs = {title="DOG PACK", stars=[Cast.DOG], cast=[Cast.DOG,1,Cast.DOG,2,1,Cast.DOG,1]},
	crawlers = {title="CREEPY CRAWLERS", stars=[Cast.SPIDER,BURROWER], cast=[Cast.SPIDER,1,BURROWER,Cast.SPIDER,2,1]},
	graveyard = {title="GRAVEYARD SHIFT", stars=[Cast.NECROMANCER], cast=[Cast.NECROMANCER,1,1,2,SCREAMER,1,1]},
	robbery = {title="SMASH AND GRAB", stars=[Cast.THIEF], cast=[Cast.THIEF,2,1,2,Cast.DOG,1,2]},
	slime = {title="SLIME TIME", stars=[SPITTER], cast=[SPITTER,1,2,1,SPITTER,1,1]},
	blackout = {title="BLACKOUT", stars=[SCREAMER,Cast.SPIDER], cast=[SCREAMER,1,Cast.SPIDER,2,1,Cast.MAGICIAN,1,SPITTER], dark=true},
	clowns = {title="SEND IN THE CLOWNS", stars=[CLOWN,MIME], cast=[CLOWN,1,MIME,2,1,1]},
	fuse = {title="SHORT FUSE", stars=[EXPLODER], cast=[EXPLODER,1,2,1,EXPLODER,1,Cast.FIREFIGHTER]},
	disco = {title="DANCE FEVER", stars=[DISCO], cast=[DISCO,1,1,2,1,SPITTER,1]},
	metal = {title="HEAVY METAL", stars=[ARMORED], cast=[ARMORED,1,2,ARMORED,1,1,Cast.FIREFIGHTER]},
	surf = {title="SURF'S UP", stars=[Cast.SURFER,Cast.LIFEGUARD], cast=[Cast.SURFER,1,Cast.LIFEGUARD,2,1,1]},
	sale = {title="BLACK FRIDAY", stars=[Cast.SHOPAHOLIC,Cast.SECURITY_GUARD],
		cast=[Cast.SHOPAHOLIC,1,Cast.SECURITY_GUARD,2,1,1]},
}
# One list per district, starting at the fifth wave. Willow Park ends there.
const PROGRAM = [
	[],
	["dogs"],
	["crawlers","graveyard"],
	["robbery","slime","blackout"],
	["clowns","fuse","disco","dogs"],
	["metal","crawlers","robbery","blackout","graveyard"],
	["surf","slime","dogs","disco","blackout","fuse"],
	["sale","robbery","disco","clowns","blackout","metal","dogs"],
]

func at(level, wave):
	var program = PROGRAM[level]
	var index = wave-FIRST
	return THEMES[program[index]] if index >= 0 and index < program.size() else {}

func pick(theme, remaining):
	return theme.cast[remaining % theme.cast.size()]
