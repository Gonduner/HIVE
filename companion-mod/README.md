# HIVE Infection companion mod

NeoForge 1.21.1 companion module for the HIVE CC:Tweaked colony.

It registers two custom blocks:

- `hive:hive_biomass`: slow random-tick spread into selected natural terrain and Spore biomass.
- `hive:hive_core`: tougher, brighter anchor with a faster growth rate and up to two conversion attempts per successful tick.

Growth runs only in loaded chunks, never replaces block entities/fluids/unknown blocks, and pauses when a player is within 24 blocks of either the source or destination.

Build with Java 21 and Gradle 8.10.2:

```sh
gradle --no-daemon clean build
```

The JAR is generated in `build/libs/`. The root repository workflow builds and uploads the JAR automatically.
