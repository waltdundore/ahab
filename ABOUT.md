<!-- STATUS: active · REWRITTEN: 2026-12-01 (estate doc audit: cut stale technical duplication; mission and story kept) -->

# About Ahab

![Ahab Logo](docs/images/ahab-logo.png)

**Ahab — Automated Host Administration & Build** — is infrastructure automation for schools and
non-profits. Simple commands. Radical transparency. Teaching baked into everything.

**Our mission**: make infrastructure automation accessible to everyone.

**Our commitment**: nothing is claimed without evidence. What works, what doesn't, and what is
still only intent is written down — in [BLUEPRINT.md](BLUEPRINT.md), with receipts. (An earlier
version of this page promised "every build produces a working docker-compose.yml"; the module
system that would deliver that is still intent, and pretending otherwise would break the deeper
promise of transparency.)

## The problem

Schools and non-profits face impossible choices:

- **Cloud services** — expensive monthly fees, data on someone else's servers, vendor lock-in.
- **IT consultants** — expensive hourly rates, knowledge that leaves when they leave, black boxes.
- **DIY with complex tools** — steep learning curves, cryptic docs, easy to break things.

**We're building option 4**: simple, transparent, self-hosted infrastructure automation — a 3-tier
system where this repo holds the program's laws and templates, a site repo runs each fleet, and
application repos carry only code. How it fits together: [README.md](README.md) ·
[START_HERE.md](START_HERE.md).

## How this code is built

**This project is a demonstration of AI-assisted development.** The vast majority of the code is
written by AI from requirements and direction set by a human manager, who provides the vision,
the design decisions, the testing feedback, and the quality control. We are transparent about
this because it is a feature, not a bug: schools can see exactly what one person with clear
direction and AI assistance can build, and the whole process — including the failures — is in
the open.

## What I actually do (and why it's hard to explain)

**"So what do you do?"** I never have a good answer. The short version: I build infrastructure
automation for schools using AI. The real version: I'm doing something that doesn't have a job
title yet.

I'm not a traditional developer — I write very little code myself. I'm not a project manager —
I'm deeply technical. I'm not a consultant — I'm building a product. I'm not a teacher — though
teaching is baked into everything. The closest analogy: a film director. I don't act, run the
camera, or edit — but I hold the vision for the final product and coordinate the AI to make it
happen. What I actually do: requirements architecture, AI direction, quality control,
documentation, standards enforcement, systems thinking.

**What I'm really building**:

1. **A new development model** — showing what's possible when humans direct AI
2. **A teaching platform** — every line of code explains why, not just what
3. **A transparency experiment** — releasing everything, including the specs that show how it's built
4. **A knowledge transfer system** — documented so others can learn and continue

**The meta-goal**: prove that one person with clear vision and AI assistance can build
production-grade infrastructure automation that would traditionally require a team. I'm figuring
this out as I go — there's no playbook for this role yet. If I can document it clearly enough for
others to understand, maybe I'll finally have an answer to "what do you do?"

## Why this matters: the teaching mission

**We're not here forever.** This project isn't just about infrastructure automation. It's about
documenting what we know to be true and passing it on. Life teaches you: document now or lose it
forever — knowledge walks out the door with consultants, disappears when people leave, fades
because nobody wrote it down. We refuse to let that happen here.

**Baked into everything**:

- **Teaching mindset** — every piece of code explains WHY, not just WHAT
- **Radical transparency** — show the failures, not just the successes
- **Knowledge transfer** — document so others can learn and carry it forward
- **No black boxes** — if you can't understand it, we failed

For the introverts: you don't have to be loud to make an impact. Document what you know, share
what you've learned, build something that outlasts you. **Intelligence without communication is
knowledge that dies with you.** When we're gone, this project remains — someone else picks it up,
learns from it, passes it forward. That's the point.

## Acknowledgments

**This project exists because of [Kris Lamoureux](https://github.com/krislamo).**
One conversation. One brilliant mind. One spark that lit this entire journey. Thank you, friend.

## Where the technical detail lives

This page owns the mission and the story — nothing else. One fact, one owner:

| Topic | Owner |
|---|---|
| Architecture, tier split, what's true today | [README.md](README.md) · [BLUEPRINT.md](BLUEPRINT.md) |
| Commands and safety | [README.md § Run it](README.md) |
| Testing and promotion | [TESTING.md](TESTING.md) |
| Releases | [docs/RELEASE_CHECKLIST.md](docs/RELEASE_CHECKLIST.md) · [CHANGELOG.md](CHANGELOG.md) |
| Which doc owns which fact | [docs/DOCUMENTATION_MAP.md](docs/DOCUMENTATION_MAP.md) |

Philosophy changes flow DOWN from this page to the rest of the documentation — never let code
changes drive philosophy changes.
