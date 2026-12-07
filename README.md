# Olam: The Game

A turn-based RPG inspired by the book "Olam: A Terra das Sombras" by L. L. Wurlitzer. The game is set in a world where light and darkness clash constantly, and players must navigate through a series of battles and challenges to uncover the secrets of the land.

## Play it (demo): [itch.io](https://neek-negoer.itch.io/olam-the-game)

## What works now:
- Basic combat system with turn-based mechanics
- Each side lights or snuffs sparks, which accumulate power for the next hit
- Each round, the side with more power wins and the loser loses a spark. Whoever runs out of sparks first loses the clash.
- Winner attacks the loser
- Skills that can have negative bonuses, so the fewer sparks lit, the better the result
- A simple UI for displaying the combat information
- A debug scene to test the clash system with adjustable parameters

## How to play the demo:
- Light is the chance of a spark being lit.
- Power is the base damage of the skill, before any sparks are lit.
- Sparks is the number of sparks that will be rolled. Each round, the side with more power wins and the loser side loses a spark. Whoever runs out of sparks first loses the clash, and the winner hits with the remaining sparks.
- Bonus is how much power is added to the base damage of the skill for each spark that is lit. If the bonus is negative, then the fewer sparks lit, the better the result (like "aperto" from B, that starts at 20 and goes down 6 for each spark lit).

## What's next:
- Virtues and sins system, with colors and engravings
- Shoham Stones, with their colors and effects
- Vigor system, with its cost per skill and effects
- Enosh, the Old Man, as narrator and a character in the story
- Art for the characters, skills, and UI
- More testing and balancing of the combat system

Built with Godot 4.7 and GUT for testing.

AI use: Game code is all mine, Claude wrote the tests for GUT and some fixes for .tscn files, taught me how to use Godot, explained some concepts and reviewed the code.
