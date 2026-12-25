# Changelog

## 1.0.0-rc1 — Server release candidate

This is the feature-complete standalone HIVE build, prepared for dedicated-server acceptance testing.

### World infection and structures
- Finalised four complementary infection strains: Biomass, Core, Blight and Vein.
- Autonomous seeding in already-loaded chunks with bounded search and configurable pacing.
- Core-driven Nest and Resonance Spire construction.
- Nest-grown tendrils, carapace ribs and defensive Bastions.
- Four persistent native organisms: Crawler, Reaper, Brute and Siege Breaker.
- Spore-focused combat priorities and gradual Proto dome / remnant reclamation.

### Player safety and administration
- Players are hostile targets by default.
- Persistent UUID whitelist with add, remove, list and clear commands.
- Costly Nullfield Anchor with 3×3 chunk coverage.
- Anchor ownership enforced for player breaking; operators can administer any Anchor.
- Pistons cannot move Nullfield Anchors.
- Ward lookup uses a compact cached protected-chunk index.
- Multiple redstone Control Ports aggregate as independent emergency stop sources.
- Legacy owner SavedData migration corrected so clearing the old owner remains effective after restart.

### Server readiness
- Added missing Reaper loot table, HIVE Ichor item model/texture and Control Port recipe.
- Added a wider configurable per-colony organism cap to reduce mob population spikes.
- Added Gradle resource validation for all block/item/entity registrations, JSON resources, block recipes, loot tables and translations.
- Reworked installation, dedicated-server deployment and acceptance-test documentation.
- Updated mod version to 1.0.0-rc1.

### Validation limits
- CI verifies compilation, data/resource completeness, JSON parsing, metadata and JAR packaging.
- Live multi-player combat balance, Spore 2.2.0j behaviour and sustained TPS on the target modpack still require in-game acceptance testing.
