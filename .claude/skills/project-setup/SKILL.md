---
name: project-setup
description: Use when the user wants to set up or plan a new project from the beginning, or asks what to do next before any code exists. Runs the vision, spec, stack and doc-check skills in order, stopping for the user's approval after each, and picks up where an earlier session stopped.
---

# Setting up a project

A project starts with three short documents, each built on the one
before:

1. **Vision** (`docs/VISION.md`): what the product is for and what it
   will never be.
2. **Spec** (`docs/SPEC.md`): what it must do.
3. **Stack** (`docs/STACK.md`): the tools it is built with.

Then a check that the three agree, and then building, one slice at a
time.

## Steps

1. **Find the place.** Read the status line of each document that
   exists. The next step is the first document that is missing or still
   `draft`. If `git config core.hooksPath` is not set and `.githooks/`
   exists, set it to `.githooks`.
2. **Say where things stand**, in four sentences at most: the three
   documents, which one is next, and that a decision made in the wrong
   order gets made twice. This is the only introduction; the skills you
   call next add one sentence each at most.
3. **Run the next skill.** Call the Skill tool with `vision`, `spec` or
   `stack`, whichever is next. That skill interviews the person, writes
   its document and gets it approved.
4. **Stop between documents.** When a document is approved, ask in a
   dialog whether to go on to the next one now or stop here. These
   documents need thought, and a break often improves the next one. If
   they stop, tell them how to come back: start Claude in this folder
   and say "set up the project", and it will carry on from the next
   document.
5. **Check.** When all three are approved, call the Skill tool with
   `doc-check` and settle what it finds that needs a decision.
6. **Get the project ready to build.**
   - Fill in the parts in angle brackets in `CLAUDE.md` and
     `docs/WORKFLOW.md` from the three documents. Replace the example
     project rules with this product's own, drawn from the vision's
     principles, its limits and what it will not do. Leave "Where the
     project stands" in place; it goes when the code exists. Show the
     person the project rules for approval, then commit.
   - Do not create the `Makefile` or a `verify` target. The first epic
     does, because a check that cannot pass yet would stop every agent
     that edits code.
   - Building needs the project on GitHub, where each piece of work is
     reviewed before it is accepted. If `git remote` shows none, explain
     that in a sentence and ask in a dialog whether to create a private
     repository now. Create it only on a yes.
7. **Hand over.** Tell the person the project is ready for its first
   build step, and that saying "run epic 1" starts it.

Never write two documents in one step, and never start a document
before the one before it is approved.
