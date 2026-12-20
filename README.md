# Olam: The Game

A turn-based RPG inspired by the book "Olam: A Terra das Sombras" by L. L. Wurlitzer. The game is set in a world where light and darkness clash constantly, and players must navigate through a series of battles and challenges to uncover the secrets of the land.

## Play it (demo): [itch.io](https://neek-negoer.itch.io/olam-the-game)

![Ben clashing with a shadow](images/battle-clash.png)

## How to play
The game opens with a "How to play" screen. You can open it again anytime with the **?** button in the top-right corner.

Your party (Ben and Tzizah, on the left) fights the shadows (on the right). Each round, everyone picks one skill.

1. The shadows choose first, so you can see what each one is going to do (for example `-> Tempt on Ben`).
2. On your turn, choose a skill on the bottom bar, then click the enemy action you want to attack.
3. Attacking an enemy action always intercepts it: that enemy turns to you and you **clash**. If two allies pick the same action, only the first one clashes, and the second one hits directly.
4. An enemy action that nobody picks hits its original target directly.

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
- 2 vs 2 turn-based battles, with enemy intents shown before you choose
- Interception: every enemy attack can be intercepted and turned into a clash
- Clashes with sparks, power numbers and hit animations
- Light per character and on the battlefield, Vigor and Extinguished state
- Body parts for big enemies (each part with its own Vigor and skills)
- Skills with negative bonuses
- In-game "How to play" screen
- A debug scene to test the clash system with adjustable parameters

## What's next
- Damage types (slash, blunt, pierce) and their effects (Bleed, Rupture, Burn, Concussion)
- Stagger, area attacks and enemy waves
- An in-game skill editor
- Virtues and sins, Shoham Stones and their colors
- Enosh, the Old Man, as narrator and a character in the story
- Art for all characters, skills and UI

Built with Godot 4.7 and GUT for testing.

Art: Ben drawn by my friend Caleb.

AI use: Game code is all mine. AI wrote the GUT tests, taught me how to use Godot, explained some concepts, reviewed the code and helped me revise this README.
