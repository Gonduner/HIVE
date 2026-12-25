# HIVE — Autonomous World Infection

**Standalone server release candidate: 1.0.0-rc1**  
**Branch:** `standalone-hive` · **Minecraft:** 1.21.1 · **Java:** 21 · **NeoForge:** 21.1.268+  
**Module:** `standalone-mod/`

HIVE is a standalone techno-organic machine infection. It autonomously seeds the world, spreads black biomass, builds structures, breeds hostile organisms and wages a gradual siege against recognised Spore colonies. No CC:Tweaked, turtles, wireless modems, Advanced Peripherals or Queen computer are required.

## Download

[Download HIVE Standalone NeoForge 1.21.1](downloads/HIVE-Standalone-NeoForge-1.21.1.jar)

Install the exact same JAR on the dedicated server and every client. Do not install the older companion JAR at the same time: both use mod ID `hive`.

## What is included

- Four adaptive infection strains: Biomass, Core, Blight and Vein.
- Autonomous seed placement in already-loaded areas around active players.
- Gradual Core / Nest construction with cable tendrils, carapace, Resonance Spires and Bastions.
- Four native organisms: Crawler, Reaper, Brute and Siege Breaker.
- Hostile player targeting by default, with a persistent UUID whitelist.
- Costly Nullfield Anchor protecting a 3×3 chunk area from HIVE changes and hostile HIVE targeting.
- Owner/operator-only Anchor removal, persisted protection records and boundary-aware HIVE AI.
- Global growth pause, autonomous seeding pause and multiple aggregate redstone Control Ports.
- Persistent Spore colony reclamation and server-side configuration.
- Content-validation task that checks registered blocks, items, entities, recipes, loot tables, translations and JSON resources before CI succeeds.

## Server protection

Players are hostile targets by default. Before opening the server, whitelist all trusted players:

```text
/hive whitelist add <online player>
/hive whitelist list
```

The **Nullfield Anchor** protects the anchor's chunk and all eight surrounding chunks (48×48 blocks). Its recipe uses four Echo Shards, four Netherite Scraps and one Diamond Block. Only the recorded owner or an operator can remove it. HIVE organisms cannot enter the protected zone and attack targets there. Existing HIVE blocks are not deleted by placing the Anchor.

## Getting started

1. Back up the world and install the JAR on the server and each client.
2. Start the server once to create `<world>/serverconfig/hive-server.toml`.
3. Whitelist the server owner and trusted players.
4. Check `/hive infection status`, `/hive growth status` and `/hive help`.
5. Test the Nullfield Anchor and emergency Control Port in a copied world.
6. Start a controlled survival test using the defaults before increasing infection rates.

See [HIVE_TUTORIAL.md](HIVE_TUTORIAL.md) for the full step-by-step player guide, recipes, defence strategies and complete command reference. See [SERVER_DEPLOYMENT.md](SERVER_DEPLOYMENT.md) for dedicated-server operations and [TEST_PLAN.md](TEST_PLAN.md) for the acceptance checklist.

## Release status

`1.0.0-rc1` is the feature-complete server release candidate. GitHub Actions compiles the Java sources, validates HIVE data/assets, verifies NeoForge metadata and publishes the JAR. This is not a claim that every modpack combination or large multiplayer world has passed live gameplay testing. Back up worlds and complete the test matrix before a public server launch.

The separate CC:Tweaked project remains on `main`. This branch is the standalone mod.
