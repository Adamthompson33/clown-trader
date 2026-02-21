# Clown Trader — Architecture Spec v0.1

## Jester System — The Collectible Unit

**Entity stats:** Luck (0-100), Charm (0-100), Intelligence (0-100), Chaos (0-100)

**Rarity tiers:** Common, Rare, Epic, Legendary, Mythic

**Gender:** Male and female variants. Rarity does not determine gender — any tier can be either. Doubles the character design pool and drives collector appeal. Personality + gender combinations create unique favourites (chaotic female who always bets against the crowd, cautious male who never risks more than 5%).

**Personality types:** Contrarian, Risk-Averse, Copycat, Gambler — determines mission behaviour.

**Academy easter eggs (subtle, not explicit):**
- "The Prophet" — always bets against the crowd
- "The Fox" (Sakura) — finds hidden deals nobody else sees
- "The Watcher" (Sentry) — reports what other Jesters are doing

Stored server-side in DataStore per player.

## Mission System — Core Game Loop

Two mission types: **Trade Run** and **Royal Court**. Each has a cooldown timer.

### Trade Run (weighted by Intelligence + Luck)
- Great trade → loot multiplier
- Fair trade → small gain
- Bad trade → lose some items
- Jester special event → screenshot moment (barrel trade, rubber chicken, etc.)

### Royal Court (weighted by Charm + Chaos)
- King mood: generous / neutral / grumpy (rotates on timer via MemoryStore — shared across server)
- Performance types randomised from Jester's move pool
- King laughs → gold reward
- King neutral → small reward
- King rages → Jester jailed (cooldown, can pay to release)
- King reputation track — improves with consistent good performances

## Natural Selection
- Every 10 rounds, worst performer flagged
- Goes to Retirement Farm (not deleted — secondary market)
- Players can recruit from other players' farms
- One save token per cycle (monetisation hook)

## Technical Decisions

### Client/Server Split
- **Server-side:** All mission logic, outcome calculation, inventory, economy transactions. NO EXCEPTIONS.
- **Client-side:** UI, animations, input only.
- Exploiters will hack client-side calculations within hours.

### DataStore vs MemoryStore
- **DataStore:** Player inventory, Jester collection (persistent)
- **MemoryStore:** King mood (rotates, shared across server — social mechanic)
- **DataStore (capped 50 entries):** Paper ledger / mission history
- **OrderedDataStore:** Leaderboard (built-in Roblox support)

### Monetisation
- **Developer Products (repeatable):** Eggs, save tokens, jail release
- **Game Passes (permanent):** VIP court, premium market access
- **NOT pay-to-win** — cosmetic and convenience only

## MVP Scope (Day One)

1. 1 Jester from free egg on first join
2. Trade Run missions (3 outcome tiers + 1 comedy special event)
3. Royal Court missions (King with 3 moods)
4. Basic inventory and Jester stats display
5. One egg tier purchasable with in-game currency
6. Leaderboard (most gold earned)

## Post-Launch (Add Based on Traction)

- Player-to-player Jester trading (complex — scam prevention, trade UI)
- Natural selection + retirement farm
- King reputation system
- Premium eggs and save tokens
- Additional rarities and personality types
- Customisation (hats, outfits, props)

## Build Order

1. Server-side Jester spawner
2. Mission logic
3. Outcome calculator
4. Basic UI
5. Leaderboard

## Launch Strategy

Launch standalone. Zero Academy branding. "Clown Trader" is its own brand.
Academy connection becomes a reveal moment later if the game builds an audience.

## Dev Pipeline

Taylor writes Lua on Mac Mini → Rojo syncs to Studio → SI tests in Studio.
Sub-agents handle isolated scripts with tight scope.
