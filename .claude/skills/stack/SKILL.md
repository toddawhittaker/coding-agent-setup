---
name: stack
description: Use when the user wants the technology chosen for a project or wants to write or revise docs/STACK.md, once the spec is approved. Asks the user only what they will live with (cost, upkeep, where data is kept), then recommends one set of tools with a plain reason for each and records what was rejected.
---

# Recommending the stack

The stack is the set of tools the product is built with and runs on. A
reader new to software terms does not choose tools and is not asked to
(for one who is fluent, see "For a fluent reader"). They decide what they
will live with: what it costs, who looks after it, where people's data
is kept. You then recommend one stack that fits, explain each choice in
plain words, and they approve it. Say this in one or two sentences before
you begin, unless the `project-setup` skill has just said it.

The stack comes after the spec, because a tool is chosen for what the
product must do. If `docs/SPEC.md` is missing or not approved, say so
and offer the `spec` skill first.

## Steps

1. **Read** the vision, the spec, and CLAUDE.md, "Project rules". Collect
   what they already settle: budget, deadline, who looks after the
   product, how many people use it, what is private, and every idea or
   open question marked for the stack.
2. **Ask what the person will live with.** Call the Skill tool with
   `interview`, for one round, and only for what step 1 left unsettled:
   - what they can pay each month, including nothing;
   - who looks after the product once it is built, and for how long;
   - where the people who use it are, and where their data may be kept;
   - which accounts with outside services they are willing to open.

   Never ask about a language, a framework, a database or any other
   tool.
3. **Draft one stack.** Give the architect agent the documents and the
   answers, and ask for one recommended stack, with the options it
   turned down for each choice. Ask it to check anything that changes
   over time (a price, a free allowance, a current version) on the web
   and to cite it; check one of those claims yourself. The rules it
   works to:
   - package the product as a container (a sealed bundle of the product
     and everything it needs, so it runs the same on every machine),
     unless a project rule says otherwise;
   - prefer common, well-documented tools, because they are the ones the
     agents build with most reliably and the easiest to get help with;
   - prefer fewer parts: every extra service is one more thing to set
     up, pay for and repair;
   - take more care over choices that are hard to change later, such as
     where data is kept, than over ones that are easy;
   - choose nothing the person must program or operate by hand beyond
     what they agreed to in step 2.
4. **Ask only about consequences.** If the draft leaves a real choice
   between things the person would live with differently, ask it in
   those terms, with the current figures: "Free, and the first visitor
   each morning waits half a minute, or five dollars a month and it is
   always ready." If there is no such choice, ask nothing.
5. **Write** `docs/STACK.md` in the shape given in
   [STACK-FORMAT.md](./STACK-FORMAT.md): what the person is agreeing to
   first, then each choice with a one-line plain reason and what was
   rejected, then the notes for the builders. It defines the `make`
   targets, above all `make verify`, the one command that runs the fast
   checks. Do not create the `Makefile`; the first epic does.
6. **Present it.** In the chat, give the "What you are agreeing to"
   section in full, then the choices as one line each. Answer here every
   idea and open question that was left for the stack, by name. Then
   teach the three rules that let someone judge a stack they could not
   have chosen: are the tools common, are there few parts, and was the
   most care taken over what is hardest to change. Ask in a dialog
   whether they approve, want a choice explained, or want to change
   something they are agreeing to.
7. **Approve.** Set the status line, commit the file the way
   docs/WORKFLOW.md, "Branches", says, and say that the next step is the
   `doc-check` skill, then building.

## For a fluent reader

When `CLAUDE.md` says `Reader: fluent in software development terms.`,
the person chooses the tools:

- Step 2 stays, and may also ask what they already know and prefer.
- In step 3, ask architect for two to four real options for each choice,
  not one stack.
- In step 4, call `interview` to decide each choice, in the order they
  depend on each other, each option with its pros and cons. Recommend
  one and say what tips it for this project.
- Step 6 gives the choices as one line each and asks for approval. Skip
  the three rules.

The document keeps the same shape.

## Changing an approved stack

Ask only what the change needs, in terms of what the person will live
with. Edit that part, show only the changed part for approval, add
`changed <date>` to the status line, and commit. If the change affects
the spec, say so and make the matching change there in the same way.
