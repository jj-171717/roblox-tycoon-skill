---
type: llm
weight: 1
---

Pass only if ALL hold:
- Ignores the client's price and reads it from a server config.
- Checks the stationId type, that it exists, that the player owns the plot, and the station's prerequisite.
- Has a rate limit or debounce and a distance or ownership check.
- Deducts cash and grants the station on the server in one step, with no client-trusted numbers.
