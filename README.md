# Olam: The Game

A turn-based RPG inspired by the book "Olam: A Terra das Sombras" by L. L. Wurlitzer. The game is set in a world where light and darkness clash constantly, and players must navigate through a series of battles and challenges to uncover the secrets of the land.

## Play it (demo): [itch.io](https://neek-negoer.itch.io/olam-the-game)

![Choosing skills: the arrows show who each shadow is going to attack](images/battle-choice.png)

![Tzizah clashing with a shadow](images/battle-clash-new.png)

## Why I made it
I have read the Olam books about six times, and I always wanted to walk around in that world. So I am making the game I wanted to play. I also want to bring the vision, the philosophy and the story of Olam to more people, and I hope this game will do that.

## How to play
The game opens with a "How to play" screen. You can open it again anytime with the **?** button in the top-right corner.

Your party (Ben and Tzizah, on the left) fights the shadows (on the right). Each round, everyone picks one skill.

1. The shadows choose first. The purple arrows show who each one is going to attack.
2. Pick a skill card for each ally, in any order, then click the enemy you want to attack. Click a skill again to cancel it.
3. When everyone is ready, press **Fight!**
4. Attacking an enemy always intercepts it: that enemy turns to you and you **clash**. If two allies pick the same enemy, only the first one clashes, and the second one hits directly.
5. An enemy that nobody picks hits its original target directly.

**Controls:** mouse only.

### How a clash works
- Each skill has a **base power** and a number of **sparks**.
- Every lit spark adds the skill's **bonus** to its power. Some skills have a negative bonus, so the fewer sparks lit, the better.
- The side with more power wins the round, and the loser loses a spark.
- Whoever runs out of sparks first loses the clash, and the winner hits with the sparks it has left.

### Light and Vigor
- **Light** (from -30 to +30) changes the chance of each spark lighting up. Losing clashes lowers your Light. The battlefield has its own **Field Light** too.
- **Vigor** is your energy. At 0 you are **Extinguished**.
- Win by extinguishing every shadow.

## What works now
- 2 vs 2 turn-based battles, with all characters on stage and Vigor and Light under each one
- Arrows that show every attack before the round starts
- Skill cards with sparks, power range and stone color
- Choosing skills in any order, and canceling them, before pressing Fight!
- Interception: every enemy attack can be intercepted and turned into a clash
- Clashes with sparks, power numbers and hit animations
- Light per character and on the battlefield, Vigor and Extinguished state
- Damage types (slash, blunt, pierce) for each spark
- Body parts for big enemies (each part with its own Vigor and skills)
- Skills with negative bonuses
- In-game "How to play" screen
- Characters and skills saved as data files, with an editor in progress
- A debug scene to test the clash system with adjustable parameters

## What's next
- Damage effects (Bleed, Rupture, Burn, Concussion)
- Stagger, area attacks and enemy waves
- Finish the character and skill editor
- Virtues and sins, Shoham Stones and their colors
- Enosh, the Old Man, as narrator and a character in the story
- Art for all characters, skills and UI

Built with Godot 4.7 and GUT for testing. To run it from the source, open the project in Godot 4.7 and press Play.

Art: Ben drawn by my friend Caleb.

**AI use:** I typed all the game code myself, and the character art is drawn by hand. I used AI (Claude) as a tutor and reviewer: it explained Godot, gave me small code examples when I got stuck, and reviewed and tested my code. AI also wrote the automated tests and helped with the English texts (this README, the itch page and the in-game instructions).
