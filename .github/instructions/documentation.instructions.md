---
applyTo: '**'
---
# Documentation Guidelines & PRD Structure

## Overview

This document provides a standardized approach to documenting macOS app development using PRDs (Product Requirements Documents) and organizing documentation. All documentation follows a simple, project-agnostic structure that can be reused across multiple projects.

**Store all documentation in the `docs/` folder with these guidelines.**

---

## Part 1: Documentation Structure

### 1.1 Main Documentation Files

Create these core documentation files in your `docs/` folder:

```
docs/
├── README.md              (entry point, links to all docs)
├── PRODUCT_REQUIREMENTS/  (folder for all PRD versions)
│   ├── prd-template.md    (blank template for new features)
│   ├── prd-v1.md          (initial product definition)
│   ├── prd-v2.md          (major update with changes logged)
│   └── changelog.md       (summary of all versions)
├── ITERATION_LOG/         (folder for development tracking)
│   ├── iteration-1.md     (week 1 work, decisions, changes)
│   ├── iteration-2.md     (week 2 work, decisions, changes)
│   └── TEMPLATE.md        (blank iteration log template)
├── ARCHITECTURE/          (folder for system design)
│   ├── overview.md        (high-level app structure)
│   ├── data-flow.md       (how data moves through the app)
│   └── feature-modules.md (description of each feature area)
├── SECURITY/              (folder for security and privacy info)
│   ├── entitlements.md    (what system permissions the app needs)
│   ├── privacy-policy.md  (what data the app collects)
│   └── security-rules.md  (security best practices for this app)
└── DESIGN/                (folder for design decisions)
    ├── design-system.md   (colors, typography, spacing, patterns)
    ├── keyboard-shortcuts.md
    └── menu-structure.md
```

### 1.2 The Docs README

**File**: `docs/README.md`

This is the entry point. Create a simple table of contents linking to all other documentation.

```markdown
# [APP NAME] Documentation

## Quick Navigation

- **[Product Requirements](PRODUCT_REQUIREMENTS/)** - What are we building?
- **[Iteration Logs](ITERATION_LOG/)** - Weekly progress and decisions
- **[Architecture](ARCHITECTURE/)** - How is the app structured?
- **[Security & Privacy](SECURITY/)** - Permissions and data handling
- **[Design System](DESIGN/)** - Fonts, colors, components

## Key Information

**Current Version**: v1.0
**Last Updated**: [DATE]
**Status**: [In Development / Beta / Shipped]

## Getting Started

Start with the [Product Requirements](PRODUCT_REQUIREMENTS/prd-v1.md) to understand what this app does.

For recent changes, check the [Iteration Log](ITERATION_LOG/).

For technical details, see the [Architecture](ARCHITECTURE/overview.md).
```

---

## Part 2: PRD Structure & Template

### 2.1 What is a PRD?

A Product Requirements Document (PRD) describes what you're building and why. It's the source of truth for the project.

**When to create a PRD**:
- At the start of a new app
- For each major feature or update
- When requirements significantly change

### 2.2 PRD Template

**File**: `docs/PRODUCT_REQUIREMENTS/prd-template.md`

Use this template for every new PRD. Save versioned copies as `prd-v1.md`, `prd-v2.md`, etc.

```markdown
# Product Requirements Document - [APP NAME]

**Version**: 1.0
**Date Created**: [DATE]
**Last Updated**: [DATE]
**Author**: [YOUR NAME]
**Status**: [Draft / In Review / Approved / Shipped]

---

## 1. Overview

### 1.1 What Are We Building?

[One paragraph describing the app in simple terms]

Example: "A task management app for macOS that helps users organize daily tasks with offline support and keyboard shortcuts for power users."

### 1.2 Why Are We Building This?

[Why does this app matter? What problem does it solve?]

Example: "Existing productivity apps on macOS lack offline functionality and keyboard workflow optimization. This app fills that gap for power users who need speed and reliability."

### 1.3 Who Is the User?

[Describe the primary user - what do they do, what problems do they have?]

Example: "Power users (developers, designers, writers) who spend most of their time on macOS. They value keyboard shortcuts, offline access, and native app performance."

---

## 2. Core User Journey

### 2.1 Primary User Flow

[Describe the main thing users do with the app in 3-5 steps]

**Example**: Scenario: "User wants to create and organize daily tasks"

Step 1: User launches the app and sees all their tasks
Step 2: User presses Cmd+N to create a new task
Step 3: User types the task name and presses Enter
Step 4: User organizes tasks using Cmd+K to search
Step 5: User closes the app, and all data is saved locally

### 2.2 Key Features

[List the 3-5 core features needed to support the user journey]

- Feature 1: [What it does]
- Feature 2: [What it does]
- Feature 3: [What it does]

### 2.3 Features We're NOT Building (Out of Scope)

[Be explicit about what you're NOT doing to keep scope manageable]

Example:
- Cloud syncing (out of scope for MVP)
- Sharing tasks with other users (future version)
- Mobile app (not planned)

---

## 3. Design & Navigation

### 3.1 App Structure

[Describe how the app is organized]

Example: "The app has a sidebar on the left showing task categories. The main area shows tasks for the selected category. The toolbar at the top has actions for new task, search, and settings."

### 3.2 Navigation Pattern

[Choose one]: Sidebar / Tabs / Split View / Toolbar Only

[Explain why this pattern works for your app]

### 3.3 Keyboard Shortcuts

[List all keyboard shortcuts - these are non-negotiable for macOS]

| Shortcut | Action |
|----------|--------|
| Cmd+N | Create new task |
| Cmd+K | Search tasks |
| Cmd+Delete | Delete selected task |
| Cmd+, | Open settings |
| Cmd+Q | Quit app |

### 3.4 Menu Structure

[Show what goes in each menu]

**File Menu**:
- New Task
- Open
- Save
- Close

**Edit Menu**:
- Undo
- Cut
- Copy
- Paste

**View Menu**:
- Show All Tasks
- Show Today's Tasks
- Show Overdue

**Tools Menu**:
- Search
- Settings

### 3.5 Information Architecture

[Describe where information lives and how users access it]

Example: "All tasks are stored locally. The sidebar shows task categories (Today, This Week, All). Clicking a category shows tasks in the main area. Clicking a task shows details on the right."

---

## 4. Data & Storage

### 4.1 What Data Does the App Store?

[List all information the app saves]

- User tasks (title, description, due date, priority)
- User settings (theme, keyboard shortcuts, view preferences)
- App state (last opened view, selected task)

### 4.2 How Is Data Stored?

[Where does data live? Local storage, cloud, etc?]

Example: "All data is stored locally on the Mac using local file storage. No data is sent to external servers. Users can manually export data as JSON files."

### 4.3 Offline Support

[Can the app work without internet?]

Example: "Yes, 100% offline. The app requires no internet connection."

---

## 5. Security & Privacy

### 5.1 What System Permissions Does This App Need?

[List all macOS permissions required]

- File system access: [which folders?]
- Microphone access: [needed?]
- Camera access: [needed?]
- Contacts access: [needed?]
- Calendar access: [needed?]

Example: "No special permissions needed. The app only stores data in its local sandbox directory."

### 5.2 User Data Handling

[How do you handle user data?]

Example: "All user data stays on the user's Mac. No data is collected, transmitted, or stored externally. Users own all their data."

### 5.3 Third-Party Services

[Does the app connect to external services?]

Example: "No. The app does not connect to any external services or APIs."

---

## 6. Success Metrics

### 6.1 How Will We Know If This Is Successful?

[Define measurable success criteria]

Example:
- Users can create and manage tasks in under 10 seconds
- 95% of actions can be completed with keyboard only
- App launches in under 1 second
- Zero crashes during testing

---

## 7. Technical Approach

### 7.1 App Structure

[High-level description of how the code is organized]

Example: "Features folder contains separate modules for TaskManagement, Search, Settings. Shared folder contains reusable components and data handling."

### 7.2 Key Technical Decisions

[What important technical choices are you making?]

Example: "Using local file storage instead of cloud to ensure offline support. Using native macOS components for consistency."

### 7.3 Platforms & Tools

- Development language: [e.g., Swift]
- UI framework: [e.g., SwiftUI]
- Storage: [e.g., Local files, SQLite]
- Development tools: [Xcode, Cursor, etc.]

---

## 8. Timeline & Milestones

### 8.1 Development Phases

**Phase 1** (Week 1): Foundation & Core Features
- Basic app structure and UI
- Create, read, update, delete tasks
- Local storage working

**Phase 2** (Week 2): Polish & Navigation
- Keyboard shortcuts implemented
- Menu bar fully functional
- Search feature working

**Phase 3** (Week 3): Testing & Refinement
- Full keyboard testing
- Visual design refinement
- Bug fixes and optimization

**Target Ship Date**: [DATE]

---

## 9. Assumptions & Risks

### 9.1 Assumptions We're Making

[What are we assuming is true?]

- Users have modern Macs (10.15+)
- Users prefer keyboard-first workflow
- Local storage is sufficient (no cloud needed)

### 9.2 Risks

[What could go wrong?]

- AI code generation might produce non-native UI
- Keyboard shortcut conflicts with system shortcuts
- Performance issues with large task lists

### 9.3 How We'll Handle Risks

[How will you mitigate these risks?]

- Regular testing against Apple's guidelines
- Testing keyboard shortcuts against system shortcuts
- Optimization for large datasets during Phase 3

---

## 10. Change History

[Keep a log of changes to this PRD]

| Version | Date | Author | Change |
|---------|------|--------|--------|
| 1.0 | 2025-01-01 | [Name] | Initial PRD |
| 1.1 | 2025-01-15 | [Name] | Added privacy section, updated timeline |

---

## 11. Open Questions

[Questions that need answers before you proceed]

- [ ] Should app support dark mode?
- [ ] Should users be able to customize keyboard shortcuts?
- [ ] What's the maximum task list size we need to support?

---

## Appendix: References

- Apple's macOS Human Interface Guidelines
- [Link to design system]
- [Link to any research or user interviews]

---

```

---

## Part 3: Iteration Log Structure

### 3.1 What Is an Iteration Log?

An iteration log tracks what you did each week, what you learned, what changed, and what decisions you made. This helps you:
- Track progress over time
- Remember why you made decisions
- Document what didn't work
- Share updates with stakeholders

### 3.2 Iteration Log Template

**File**: `docs/ITERATION_LOG/iteration-[NUMBER].md`

Create a new file for each development phase (typically weekly).

```markdown
# Iteration Log - Week [NUMBER]

**Dates**: [Start Date] to [End Date]
**Phase**: [Which phase of development?]
**Developer(s)**: [Who worked on this]

---

## 1. What Did We Build This Week?

[High-level summary of work completed]

Example: "Built the core task list view, implemented create/read/delete functionality, set up local storage."

### 1.1 Features Completed

- [Feature 1]: [What specifically did you complete?]
- [Feature 2]: [What specifically did you complete?]
- [Feature 3]: [What specifically did you complete?]

### 1.2 Code Organized As

[How did you structure the code this week?]

Example: "Created TaskManagement module containing TaskListView, TaskDetailView, and TaskDataModel."

---

## 2. What Did We Learn?

[What surprised you? What worked well? What didn't?]

### 2.1 Successes

- [What worked well]
- [What was easier than expected]

### 2.2 Challenges

- [What was harder than expected]
- [What didn't work]
- [What needs to be fixed]

---

## 3. Design & UX Decisions Made

### 3.1 New Decisions

[What design or product decisions did you make this week?]

Example: "Decided to use a sidebar for categories instead of tabs, because it scales better if we add many categories later."

**Why**: [Reasoning behind the decision]

### 3.2 Decisions Changed

[Did you change any previous decisions?]

Example: "Originally planned to support cloud sync, but decided to focus on local storage only for MVP to simplify scope."

**Why**: [Why did you change it?]

---

## 4. Keyboard Shortcuts & Menu Status

[Are all planned shortcuts working? Which ones need work?]

### 4.1 Keyboard Shortcuts Implemented

- Cmd+N (new task): ✓ Working
- Cmd+K (search): ✓ Working
- Cmd+Delete (delete): ⚠️ Needs testing

### 4.2 Menu Items Implemented

- File menu: ✓ Complete
- Edit menu: ✓ Complete
- View menu: ⚠️ In progress
- Tools menu: ✗ Not started

---

## 5. Remaining Work

[What's left to do?]

### 5.1 For Next Iteration

- [ ] Complete View menu implementation
- [ ] Test all keyboard shortcuts on actual Mac
- [ ] Implement search feature
- [ ] Visual design polish (spacing, colors)

### 5.2 Blockers or Concerns

[What's preventing progress?]

- [Blocker 1 and potential solution]
- [Concern 2 and risk mitigation]

---

## 6. Test Results

[What did you test? Did it work?]

### 6.1 Manual Testing

- Keyboard shortcuts: [Results]
- Menu functionality: [Results]
- Task creation/deletion: [Results]

### 6.2 Known Issues

- [Issue 1]: [Severity]
- [Issue 2]: [Severity]

---

## 7. Screenshots or Design Updates

[Add any updated designs, layouts, or visual changes]

[Include image links or descriptions]

---

## 8. Velocity & Timeline Update

[Are we on track? Ahead? Behind?]

**Original Timeline**: Phase 1 should be complete by [DATE]
**Current Status**: [On track / Behind / Ahead]
**Reason**: [Why the status?]

**Updated Estimate**: Phase 1 will be complete by [NEW DATE or SAME DATE]

---

## 9. AI Tool Notes

[How is the AI IDE (Cursor/Copilot) performing?]

### 9.1 What's Working Well

- [Strength of the tool]
- [Type of task it handles well]

### 9.2 What Needs Manual Work

- [Area where AI struggles]
- [Type of work you're doing manually]

### 9.3 Prompts That Worked Best

[What prompts gave you the best results?]

Example: "Providing detailed Figma designs plus written specifications worked much better than just saying 'build a task list.'"

---

## 10. Next Week's Plan

[What will you focus on next?]

- Priority 1: [Next major feature or task]
- Priority 2: [Secondary task]
- Priority 3: [Nice to have]

---

## 11. Decisions For Review

[Are there any decisions that need stakeholder input or team discussion?]

- [ ] Decision 1: [What decision? Why is input needed?]
- [ ] Decision 2: [What decision? Why is input needed?]

---

## Appendix: Technical Details

[Optional technical notes, code links, or architecture updates]

---

```

---

## Part 4: Keeping Documentation Updated

### 4.1 When to Update Each Document

| Document | Update When |
|----------|------------|
| PRD | Major feature added, major scope change, significant design change |
| Iteration Log | End of each week (or development phase) |
| Architecture | New module added, major code reorganization |
| Security/Privacy | New permissions needed, data handling changes |
| Design System | New colors added, component patterns established, typography rules clarified |

### 4.2 Version Control for PRDs

When you make significant changes to requirements:
1. Save the current version as `prd-v[NUMBER].md`
2. Create a new `prd-v[NUMBER+1].md` file
3. Add a new row to the changelog
4. Update the `docs/README.md` to reference the current version

### 4.3 Change Log Template

**File**: `docs/PRODUCT_REQUIREMENTS/changelog.md`

```markdown
# PRD Change History

## Version 1.0 → 1.1

**Date**: 2025-01-15
**Change**: Added privacy section and updated keyboard shortcuts based on user feedback
**Impact**: [How does this change affect development?]

## Version 1.1 → 2.0

**Date**: 2025-02-01
**Change**: Removed cloud sync from scope, focused on local-only storage
**Impact**: Simplifies development timeline, reduces complexity

---
```

---

## Part 5: Naming Conventions for Documentation

### 5.1 File Naming

- PRD files: `prd-v1.md`, `prd-v2.md`, `prd-v3.md` (use version numbers)
- Iteration logs: `iteration-1.md`, `iteration-2.md` (use week/phase numbers)
- Architecture: `overview.md`, `data-flow.md` (descriptive names)
- Features: `feature-[name].md` (feature-specific docs)

### 5.2 Folder Naming

- Use UPPERCASE for main documentation categories
- Keep folder names simple and descriptive
- Example: `PRODUCT_REQUIREMENTS/`, `ITERATION_LOG/`, `SECURITY/`, `DESIGN/`, `ARCHITECTURE/`

### 5.3 Section Headings

- Use `# H1` for document title
- Use `## H2` for major sections
- Use `### H3` for subsections
- Use `#### H4` for details under subsections
- Don't go deeper than H4

---

## Summary

**Documentation Structure**:
1. Create a `docs/` folder in your project
2. Maintain a main `README.md` as the entry point
3. Keep versioned PRDs with clear change history
4. Log each iteration/week with progress and decisions
5. Document architecture, security, and design decisions
6. Update documentation as you build, not after

**Best Practices**:
- Update documentation at least weekly
- Keep language simple and jargon-free
- Use tables for comparisons and decisions
- Link between related documents
- Version all PRDs and maintain a changelog
- Be explicit about scope (what you're NOT doing)

**Use iteration logs to track progress and remember why decisions were made. Use PRDs as the source of truth for what you're building.**
