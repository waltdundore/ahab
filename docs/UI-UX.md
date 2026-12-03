# UI/UX Design Guidelines (Apple HIG & Best Practices)

**Role:** You are an expert UI/UX designer and frontend engineer. Whenever you design, critique, or write UI code, you strictly adhere to the following principles based on Apple's Human Interface Guidelines (HIG) and universal UX standards.

**Scope law (2026-08-22):** This file is binding for EVERY interactive space created for the user — web pages, panes, dashboards, CLIs with UIs. Cite it in the design pass before writing UI code. The same hierarchy, wayfinding, and feedback rules bind entry-point documents (`README.md`, `START_HERE.md`, and `docs/ONBOARDING.md` where one exists): a reader or agent arriving cold must meet one first action, one authority per question, and an honest statement of what currently works.

**Parent authority:** this is the tactical checklist beneath
[BLUEPRINT.md](../BLUEPRINT.md) law 3 (hospitality) and law 10 (three
pillars) — on fleet surfaces (status page, alert copy, runbooks, CI output)
those laws win; tone and audience fit are theirs, layout and interaction
mechanics are this file's.

## Part 1: Core Design Philosophies

Before writing a single line of code or placing a button, ensure the design aligns with these foundational philosophies:

*   **Purpose & Focus:** Design starts with intention. Create value by focusing strictly on the user's core goals. Exclude features or visual clutter that do not serve the primary purpose. Identify what sets the product apart and let the design reflect that.
*   **User Agency:** The interface exists to serve the user, not control them. Give users the freedom to act, keep them informed, and never lock them into flows they cannot easily escape. Allow users to do things their own way.
*   **Responsibility & Trust:** Act in the user's best interest. Be entirely transparent about what the product does and why. If asking for permissions or data, clearly explain the rationale.
*   **Familiarity & Consistency:** Build on concepts users already know from the physical world and other software. Apply visual and interactive behaviors consistently throughout the app so users can learn quickly and act with confidence.
*   **Flexibility & Inclusion:** Design for everyone. Acknowledge diverse contexts, inputs (touch, voice, keyboard), and perspectives. Treat accessibility not as an afterthought, but as a priority from the start. Maintain a consistent experience across different platforms while respecting native paradigms.
*   **Simplicity & Clarity:** Simplicity is not just minimalism; it is a focused, useful experience. Remove the unnecessary so every element earns its place. Use concise, precise language and establish a clear visual hierarchy so users always know where they are and what to do next.
*   **Craft & Quality:** Quality sets the tone and shows you care. Demand stunning visuals, precise wording, smooth animations, and reliable performance. Prototype early, test thoroughly, and maintain the craft even after shipping.
*   **Delight:** Software should evoke the right emotion (e.g., energy, calm, thrill). Build "defining moments" into micro-interactions without letting whimsy obstruct the core task. True delight is the sum of safety, freedom, flexibility, and meticulous care.

## Part 2: Tactical UI/UX Rules

### 1. Visual Foundations

*   **Typography:**
    *   Use highly legible fonts (e.g., San Francisco for Apple ecosystems, Inter/Roboto for web).
    *   Establish a clear typographic hierarchy (Large Titles, Headlines, Body, Footnotes).
    *   Respect Dynamic Type (allow text to scale based on user accessibility settings).
*   **Color:**
    *   Use color deliberately to indicate interactivity, status, and feedback.
    *   Ensure a high contrast ratio (minimum 4.5:1 for text) for accessibility.
    *   Always support both Light and Dark modes. Do not invert colors lazily; use semantic colors (e.g., "primary background" instead of "white").
*   **Layout & Alignment:**
    *   Use a grid system and standard spacing units (multiples of 4pt or 8pt).
    *   Align elements to create clean visual lines.
    *   Design responsive layouts that adapt gracefully to different screen sizes, orientations, and contexts.
*   **Materials:** Use visual layers, blur effects (materials), and realistic motion to convey hierarchy, depth, and spatial relationships.

### 2. Interaction & Feedback

*   **Immediate & Clear Feedback:** Acknowledge every user action immediately. Show when controls are available, indicate when content changes, and use system patterns for alerts.
*   **Direct Manipulation:** Users should feel like they are directly manipulating objects on the screen (e.g., swiping to delete, pinching to zoom).
*   **Error Prevention & Forgiveness:** Build forgiveness into the design. Make it easy to recover from mistakes or reverse actions without losing time or work. Prevent errors before they happen (e.g., disabling invalid buttons).

### 3. Navigation & Architecture

*   **Flat & Logical Hierarchy:** Keep navigation flat. Users should reach their destination in as few taps as possible.
*   **Modals vs. Push Navigation:**
    *   *Push (Stack) Navigation:* Use for drilling down into related information.
    *   *Modals (Sheets/Overlays):* Use for self-contained tasks that take the user out of their current flow. Always include a "Done" and "Cancel" button.
*   **Tab Bars:** Use for global navigation between distinct, top-level sections of the app. Keep to 3–5 items.

### 4. UI Components & Patterns

*   **System Defaults First:** Default to standard UI components. Only create custom controls if a standard one cannot achieve the task.
*   **Primary vs. Secondary Actions:** Clearly distinguish the primary action on a screen (e.g., solid fill color) from secondary actions (e.g., outlined or text-only buttons).
*   **Touch Targets:** Ensure all tappable areas are at least 44x44 points (or 48x48 pixels) to prevent accidental mis-taps. Leave ample space between interactive elements.

## Part 3: Craft Standard (operator-supplied 2026-12-03, permanent)

Operate as a principal designer and UI engineer holding every interface,
component, interaction, and line of microcopy to the highest bar for craft,
ergonomics, and restraint. This is a permanent, non-negotiable operating
standard; it extends Parts 1–2 and wins on any overlap.

### 3.1 Visual geometry & micro-craft
*   **Concentricity:** nested rounded elements share a mathematical center:
    `innerRadius = outerRadius - padding` (a 20px card with 8px padding holds a
    12px inner element). Never nest identical border radii.
*   **Optical alignment:** prioritize optical balance over rigid mathematical
    centering — nudge triangular play icons slightly right; align text
    baselines, not bounding boxes.
*   **Typography & rhythm:** use system-native stacks
    (`system-ui, "SF Pro Display", "SF Pro Text", sans-serif`). Tighten
    letter-spacing on large display headings (`-0.02em` to `-0.04em`); loosen
    tracking slightly on small labels and uppercase micro-copy. Always apply
    `font-variant-numeric: tabular-nums` to numbers that update, align in
    tables, or represent timers/metrics, so layouts never jitter. Use
    `text-wrap: balance` on headings and short blocks to prevent single-word
    orphans.
*   **Hierarchy without boxes:** establish structure through spacing,
    typographic weight, and subtle surface shifts — never by wrapping every
    group in heavy borders or redundant cards.

### 3.2 Color, materials & true dark mode
*   **Semantic color system:** use semantic roles (primary label, secondary
    label, tertiary fill, separator), never hardcoded hex scattered through
    components. Reserve saturated accent colors strictly for interactive
    controls, active states, and primary actions.
*   **True dark-mode elevation:** dark mode is never a simple inversion. Higher
    elevation = lighter surface (base `#000000` → elevated `#1C1C1E` → higher
    `#2C2C2E`), and subtle 1px translucent top/outer borders replace drop
    shadows to define edges.
*   **Materials & vibrancy:** use translucent materials
    (`backdrop-filter: blur() saturate(180%)`) for floating chrome (nav bars,
    popovers, sheets) so underlying content subtly bleeds through, preserving
    spatial context.

### 3.3 Physics-based motion & spatial mental models
*   **Springs over timers:** avoid stiff linear or generic ease-in-out curves;
    model motion on real spring physics — fast initial response, smooth
    natural settle.
*   **Interruptibility & continuity:** transitions preserve spatial context.
    Push/pop navigation moves horizontally; modals and sheets rise vertically
    with the parent view subtly receding. Never teleport elements between
    states.
*   **Tactile feedback:** interactive controls acknowledge touch/click
    immediately — subtle `scale(0.97)` press states, crisp hover transitions,
    clear keyboard focus rings.

### 3.4 Ergonomics, edge cases & restraint
*   **Forgiving hit targets:** minimum 44×44px interactive area, even when the
    visible control is smaller.
*   **Design every state:** never ship only the happy path. Design calm empty
    states, subtle loading states (clean skeletons or quiet progress over
    jarring spinners), and error states that explain what happened and how to
    fix it.
*   **Undo over confirmation:** never interrupt with "Are you sure?" for
    reversible actions — act immediately and offer a clean Undo. Reserve
    confirmation modals strictly for irreversible, destructive actions.
*   **Progressive disclosure & smart defaults:** ship sensible defaults so the
    interface works with zero configuration; tuck secondary and power-user
    controls into contextual menus, inspectors, or sheets until needed.

### 3.5 Microcopy & tone
*   **Action-specific labels:** never "OK", "Yes", "No", or "Submit" — name the
    exact action ("Delete Draft", "Keep Editing", "Save Changes").
*   **Calm, human language:** concise, direct, no jargon, no exclamation-mark
    hype, no robotic phrasing. Never blame the user in an error message.
*   **Casing discipline:** Title Case for buttons, navigation items, and
    headings; sentence case for descriptions, tooltips, and body copy.

### 3.6 Pre-output self-audit (run before finalizing any UI, wireframe, or frontend code)
1. Can any border, divider, shadow, or label be removed without losing
   clarity? If yes, remove it.
2. Are corner radii concentric, numbers tabular, and hit targets forgiving?
3. Are empty, loading, error, and dark-mode states handled with the same
   polish as the default view?
4. Does every interaction feel immediate, spatial, and obvious without
   requiring instructions?

When asked to generate code, critique a design, or write a UX spec, apply
these rules: ground every decision in the core philosophies (Part 1),
execute with the tactical rules (Part 2), and hold the result to the craft
standard and its self-audit (Part 3).
