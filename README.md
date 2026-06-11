# Stock Movement → Stock Variance — a quick overview

*A 2-minute read for anyone picking this up. What goes in, what we do to it, what comes out.*

## What this is

A small, end-to-end example of how we take raw shop data and turn it into a number the
business actually uses: **stock variance** — i.e. *"the system says we should have X of a
product, but the stock movements add up to Y. Why the gap?"*

It runs for real on Snowflake. Two markets (UK and US) go through it so you can see how we
handle more than one country in the same pipeline.

## Where the data comes from (the sources)

We use Microsoft's **AdventureWorks** sample database as a stand-in for our real shop system
(StarKIS). Four tables do the work:

| Table | What it gives us |
|---|---|
| `TransactionHistory` | every stock movement — things made, sold, or moved between shops |
| `Product` | product names and details |
| `Location` | the shops / storage locations |
| `ProductInventory` | how much stock the system *thinks* each shop has |

Each market lands in its own area, untouched, exactly as it arrives. That's the **Bronze**
layer — the faithful copy of the source.

## What we do to it (the transformations)

We move the data through three tidy stages (the classic Bronze / Silver / Gold pattern).

**Silver — clean it up and line the markets up.**
The two markets don't arrive in the same shape: the UK uses short codes (`P`, `S`, `W`) and
pounds; the US uses longer codes (`PROD`, `SALE`, `XFER`), dollars, and different column
names. So per market, we:
- rename and retype everything into one common format,
- work out whether each movement is stock **going out** or **coming in**,
- convert money to a single reporting currency (GBP),
- then **stack the markets together** into one clean stream.

The clever bit: we sort out each market's quirks *once*, here. Everything downstream sees one
consistent shape, so adding France or Hong Kong later is basically a config change, not a rebuild.

**Gold — build the things people report on.**
- Clean **product** and **location** reference tables (with keys that keep UK and US apart).
- A single **stock movement** table covering all markets.
- The headline number — **stock variance** per product: *expected stock* minus *net movement*
  (made + received − sold − sent out), shown as a quantity and a percentage, with a **flag**
  when it drifts more than 1% (a threshold the business agrees).

This is the layer Power BI and Sigma read. Nothing reports off the raw or in-between stuff.

## How we know the numbers are right

There's a built-in check that asks the obvious question: *"does what leaves shop A match what
arrives at shop B?"* If transfers don't balance, the pipeline **stops** and the bad data never
reaches the reporting layer. There's a second check that makes sure no rows get lost along the
way. Green checks are our sign-off that the output can be trusted.

## The short version

Raw shop data (4 AdventureWorks tables, 2 markets) → cleaned and lined up into one shape →
turned into a product/location/movement model → a stock-variance number with a breach flag,
ready for reporting. Two automatic checks keep it honest.

