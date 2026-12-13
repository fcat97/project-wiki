# Writing standard

The wiki is read by **new developers and product managers** who don't know
the project yet. Write for a smart reader with zero context. If a sentence
only makes sense to someone who has read the code, it's the wrong sentence.

## The rules

1. **Name the product.** Every page's brief says what product this is about
   ("Tiffin is an office lunch-ordering app…"). Readers arrive from links and
   searches, not only from the home page.
2. **Answer first.** The first paragraph answers the reader's first question:
   what does this do, for whom, and what's the main limit? Background comes
   after.
3. **Business language in the body.** Talk about shoppers, orders, menus and
   refunds, not controllers, repositories and DTOs. Technical names belong in
   "Where it lives", "Sources" and diagrams. The same goes for endpoints,
   HTTP status codes, file names, ports, build flags and tooling: put them in
   "Where it lives", "Sources" or the "For developers" list, not in briefs,
   journeys or rules. Platform and build features still get a plain-language
   brief and journey ("the Linux app ships as a single file you can run").
4. **Explain every term** the first time it appears, in plain words, or link
   it to the glossary. Spell out acronyms on first use.
5. **Concrete beats abstract.** Use real screen labels and example values:
   "an order placed at 11:40 for the 12:30 slot", not "orders are scheduled
   against slots".
6. **Short paragraphs, plain sentences.** One idea per paragraph. Prefer
   active voice: "the kitchen confirms the order", not "the order is
   confirmed".
7. **Say why, with its source.** A rule without its reason gets broken. Cite
   the doc that gives the reason; if no doc does, tag your reading
   `*(unconfirmed)*`.
8. **Never overstate, and never upgrade a guess into a fact.** "Fully
   offline" is wrong if one platform needs the internet; say "offline,
   except …". What the code shows is fact. Why the business wants it is a
   guess unless a doc says so.
9. **Close the obvious next question.** After a rule, ask what a reader would
   ask next ("what if the kitchen never confirms?") and answer it in a
   sentence.
10. **Don't pad.** No "This page describes…", no summary of the summary, no
    restating the heading.
11. **No code walkthroughs.** Explain behaviour in words. Follow the code
    policy in `wiki-format.md`.

## Before and after

**1. A feature brief.**

Agent style (don't):

> `OrderController.create()` validates the `CreateOrderDto`, calls
> `SlotService.reserve(slotId)` and publishes `OrderPlaced` to the
> `orders` topic. `KitchenConsumer` handles it.
>
> ```kotlin
> fun create(dto: CreateOrderDto) = slotService.reserve(dto.slotId).let { … }
> ```

Wiki style (do):

> Tiffin lets office staff order lunch from the day's menu and pick it up at
> a chosen time slot. When someone places an order, Tiffin first holds a
> place in their slot, so a full slot can't be overbooked, then tells the
> kitchen to start preparing it. If the slot fills up while they're
> ordering, they're asked to pick another one; nothing is charged.

The class names are still useful, but they go in "Where it lives", each with
a sentence on its role.

**2. A guessed reason.**

Don't:

> Orders over £50 skip manager approval to speed up corporate accounts.

Do:

> Orders over £50 skip manager approval. This looks intended to speed up
> large team orders from corporate accounts *(unconfirmed)*.

The rule is in the code; the reason is a reading of it, so it's tagged.

## Self-check

Before finishing a page, read it as a newcomer and confirm:

1. Could a product manager new to this product explain what this feature
   does and for whom, from the brief alone?
2. Could a new developer say which files to open first?
3. Is every guess about intent tagged `*(unconfirmed)*`?

If any answer is no, rewrite until it's yes.
