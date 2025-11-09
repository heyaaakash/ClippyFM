---
applyTo: '**'
---
# macOS App Design & Code Guidelines

## Overview

This document provides universal guidelines for building macOS applications using AI tools like GitHub Copilot and Cursor. These guidelines focus on product design principles, user experience best practices, and code organization that apply to any macOS project, regardless of scope.

**These guidelines are project-agnostic and should be adapted to your specific needs.**

---

## Part 1: Design Principles for macOS

### 1.1 Follow Apple's Design System

**Why**: macOS users expect apps to feel native and integrated with the operating system. Following Apple's design language makes your app feel professional and trustworthy.

**What to do**:
- Use Apple's official design colors, typography, and spacing rules
- Adopt macOS-native components (sidebars, toolbars, menus, split views)
- Respect the macOS visual hierarchy and depth system
- Never copy iOS or web app design patterns directly onto macOS
- Access Apple's design resources from their official design toolkit

**In your AI IDE prompt**:
```
Build the [FEATURE] using macOS-native components. 
Use Apple's standard design patterns for navigation.
Ensure the layout matches a typical macOS app structure.
```

### 1.2 Prioritize Information Architecture

**Why**: Before any code is written, clarity on how users navigate your app determines success.

**What to do**:
- Define the main content area (where users focus)
- Choose a navigation pattern that matches your feature set:
  - **Sidebar navigation**: For apps with multiple sections (mail, notes)
  - **Tab navigation**: For independent features at the same level
  - **Split view**: For comparison or detail viewing
  - **Toolbar**: For quick access to frequent actions
- Document your chosen pattern clearly for the AI tool
- Create a flow showing how users move between screens

**In your AI IDE prompt**:
```
The main navigation is a sidebar on the left showing [ITEMS].
Clicking an item shows its details on the right side using a split view.
The toolbar at the top has these actions: [ACTION1], [ACTION2], [ACTION3].
```

### 1.3 Design for Keyboard-First Workflow

**Why**: macOS users are power users who rely on keyboard shortcuts for productivity.

**What to do**:
- Assign keyboard shortcuts to every major action
- Use standard macOS shortcuts: Cmd+N (New), Cmd+S (Save), Cmd+K (Search), Cmd+Delete (Remove)
- Make keyboard shortcuts visible in menu items
- Ensure all functions are accessible both via mouse and keyboard
- Test that users can complete tasks without touching a mouse

**In your AI IDE prompt**:
```
Add these keyboard shortcuts:
- Cmd+N to create a new [ITEM]
- Cmd+K to search for [ITEM]
- Cmd+Delete to remove selected [ITEM]
Each menu item should display the shortcut next to it.
```

### 1.4 Respect the Menu Bar

**Why**: In macOS, the menu bar at the top is where users expect to find all available functions.

**What to do**:
- Place all major features in the menu bar (File, Edit, View, Tools, Help)
- Organize functions logically within menus
- Don't hide important features only in the app UI
- Include menu items for preferences/settings

**Standard menu structure**:
- **File**: New, Open, Save, Close
- **Edit**: Undo, Cut, Copy, Paste, Delete
- **View**: Display options, zoom, layout preferences
- **Tools/Actions**: Your app-specific main features
- **Help**: Documentation and support

**In your AI IDE prompt**:
```
Create a menu bar with File, Edit, View, and Tools menus.
File menu should have New, Open, Save, Close options.
Edit menu should have Undo, Cut, Copy, Paste, Delete.
View menu should have display options.
Tools menu should have [YOUR SPECIFIC ACTIONS].
```

### 1.5 Embrace Native Platform Features

**Why**: macOS offers unique capabilities that differentiate apps from web or mobile versions.

**What to do**:
- Use the menu bar for quick access or status indicators
- Support notifications for important events
- Enable offline functionality where possible
- Use drag-and-drop for file handling
- Support integration with system services (files, contacts, calendar)
- Plan for background processing if needed

**Question to ask yourself**:
- Does this app need to run in the background?
- Should it show a menu bar icon?
- What notifications would be valuable to users?
- Should users be able to work offline?

**In your AI IDE prompt**:
```
This app needs [FEATURE - e.g., "menu bar integration" or "offline support"].
When [TRIGGER], send a notification to the user.
Users should be able to [ACTION] even without internet connection.
```

---

## Part 2: Code Organization Principles

### 2.1 Organize Code by Feature, Not by Type

**Why**: When code is organized by feature, all related logic for one feature lives together, making it easier to find, maintain, and update.

**What to do**:
- Create folders for each major feature of your app
- Each feature folder contains all related code (logic, data models, user interface)
- Separate only truly shared, reusable code into a "Common" or "Shared" folder
- Use a "Components" folder only for truly reusable UI building blocks

**Example structure**:
```
TaskManager/
├── Features/
│   ├── TaskList/
│   │   └── [All task list related code]
│   ├── TaskDetail/
│   │   └── [All task detail related code]
│   ├── Search/
│   │   └── [All search related code]
│   ├── Settings/
│   │   └── [All settings related code]
├── Shared/
│   ├── Components/
│   │   └── [Reusable UI elements]
│   ├── Data/
│   │   └── [Shared data models]
│   ├── Utilities/
│   │   └── [Helper functions]
```

**In your AI IDE prompt**:
```
Organize the code structure with each feature in its own folder.
Create a Features folder with subfolders for TaskList, TaskDetail, and Search.
Move truly shared code to a Shared folder.
```

### 2.2 Separate Data from Display

**Why**: This separation makes code testable, reusable, and easier to maintain.

**What to do**:
- Create a data layer that handles storage, retrieval, and updates
- Keep the user interface layer separate from data logic
- The UI should only display what the data layer provides
- When data changes, the UI updates automatically

**What NOT to do**:
- Don't put database queries inside user interface code
- Don't mix business logic with button click handlers

**In your AI IDE prompt**:
```
Create a data model that handles storage and retrieval of [ITEMS].
The UI should display data provided by this model.
When the data changes, the UI should update automatically.
Keep data logic separate from interface logic.
```

### 2.3 Use Modular Architecture

**Why**: Modular code allows team members to work on different features independently without conflicts.

**What to do**:
- Break your app into logical modules
- Each module should have a single, clear responsibility
- Create dependencies that flow in one direction (avoid circular dependencies)
- Use standard interfaces so modules can communicate clearly

**Example modules**:
- Authentication module (handles login, permissions)
- Data persistence module (local storage, file handling)
- Networking module (API calls, data sync)
- UI components module (reusable visual elements)

**In your AI IDE prompt**:
```
Create a modular structure with separate modules for:
- Authentication (login and user management)
- Data storage (saving and loading data)
- Networking (connecting to external services)
- UI components (reusable visual elements)
Each module should be independent and testable.
```

### 2.4 Name Everything Clearly

**Why**: Clear names make code self-documenting and easier to understand.

**What to do**:
- Use descriptive names for folders, files, functions, and variables
- Names should explain what something does, not how it does it
- Avoid abbreviations unless they are universal (HTTP, API, ID)
- Use consistent naming patterns throughout your code

**Good naming examples**:
- Folder: `TaskManagement` not `tm` or `mod`
- File: `UserAuthenticator` not `auth` or `helper`
- Function: `validateEmailAddress()` not `check()` or `val()`
- Variable: `isUserLoggedIn` not `flag` or `x`

**In your AI IDE prompt**:
```
Use clear, descriptive names for all folders, files, and functions.
Names should explain what something does without abbreviations.
Follow this naming pattern: [Descriptive][Action][Object].
Example: FetchUserPreferences, SaveTaskData, ValidateInput.
```

---

## Part 3: Workflow for Building with AI Tools

### 3.1 Pre-Development: Design Phase

**Before you open your AI IDE, complete these steps**:

1. **Document your user journey**
   - What do users want to accomplish?
   - What are the 3-5 main steps to complete a task?
   - What information does the user need to see?

2. **Choose your app structure**
   - How will users navigate between features?
   - What goes in menus vs. UI?
   - What keyboard shortcuts matter most?

3. **Create a design specification**
   - Sketch your layout (even on paper)
   - List all keyboard shortcuts
   - Define your information hierarchy
   - Document any offline or background features

4. **Document your information architecture**
   - What data does the app store?
   - How does data flow between screens?
   - What is the primary user action?

### 3.2 Development: Phase-Based Implementation

**Phase 1: Foundation (Week 1)**
- Give AI IDE a clear product brief
- Ask for the basic app structure and main window layout
- Focus on getting the overall architecture right
- Test that the main navigation works

**Phase 2: Core Features (Week 2)**
- Build one major feature at a time
- Provide reference to your design specification
- Ask for both data layer and UI layer
- Test keyboard shortcuts and menu items

**Phase 3: Polish (Week 3)**
- Manually refine visual design (colors, spacing, alignment)
- Verify all keyboard shortcuts work
- Test menu functionality
- Check offline functionality (if applicable)
- Test accessibility features

### 3.3 Testing for macOS-Specific Concerns

**What to test**:
- Can users complete the primary task entirely with a keyboard?
- Do all menu bar items work as expected?
- Do keyboard shortcuts display correctly in the menu?
- Does the app follow macOS visual guidelines?
- Does the app work when disconnected from the internet (if applicable)?
- Can users access all features they need from the menu bar?
- Is the layout responsive to window resizing?

---

## Part 4: Common Pitfalls to Avoid

### 4.1 Copying Web or iOS Design Patterns

**Problem**: Building a macOS app but using web or iOS design patterns.

**Why it fails**: macOS users expect desktop-native experiences.

**Solution**:
- Always use macOS-native navigation patterns
- Refer to Apple's design guidelines before asking your AI IDE to build
- Test your app against Apple's Human Interface Guidelines

### 4.2 Hiding Features in the UI Only

**Problem**: Important features are only in the app interface, not accessible from the menu bar.

**Why it fails**: Power users expect everything in the menu bar.

**Solution**:
- Document all features in your specification
- Ask your AI IDE to add them to both the menu bar and the UI
- Verify that every feature is accessible from the menu

### 4.3 Ignoring Keyboard Shortcuts

**Problem**: Users can only interact via mouse.

**Why it fails**: macOS users are keyboard-focused and expect shortcuts for every action.

**Solution**:
- Define keyboard shortcuts upfront
- Ask your AI IDE to implement them with menu visibility
- Test that shortcuts work before shipping

### 4.4 Treating Code Organization as Secondary

**Problem**: Building features without a clear code structure.

**Why it fails**: Later features become harder to add, and bugs multiply.

**Solution**:
- Spend time defining your code structure upfront
- Ask your AI IDE to follow your folder organization
- Review code organization before asking for features

### 4.5 Relying on AI for Visual Design

**Problem**: Letting the AI IDE make all visual design decisions.

**Why it fails**: AI is weak at nuanced visual design (spacing, colors, animations).

**Solution**:
- Make visual design decisions yourself or with a designer
- Provide the AI IDE with clear visual specifications
- Plan time for manual visual refinement

---

## Part 5: Quick Reference Prompts for Your AI IDE

### Building a Feature
```
Build the [FEATURE] following this specification:
- Primary user flow: [FLOW]
- UI pattern: [PATTERN: sidebar/tab/split-view/toolbar]
- Keyboard shortcuts: [LIST SHORTCUTS]
- Menu placement: [WHICH MENU AND LOCATION]
- Keyboard-accessible: All actions must work with keyboard only
- Data storage: [HOW DATA IS STORED]
```

### Organizing Code
```
Organize the code structure like this:
- Features folder with subfolders for [LIST FEATURES]
- Shared folder for truly reusable code
- Each feature folder contains all related code for that feature
- Use descriptive names for all files and folders
- Separate data logic from UI logic
```

### Adding Navigation
```
The app navigation should work like this:
- [PRIMARY NAVIGATION PATTERN]
- Menu bar items: [LIST ITEMS]
- Keyboard shortcuts: [LIST SHORTCUTS]
- Users should be able to navigate using only keyboard
- All features should be accessible from the menu bar
```

---

## Summary

Build macOS apps by:
1. **Starting with design**, not code
2. **Following macOS patterns**, not web or iOS patterns
3. **Organizing code by feature**, not by type
4. **Supporting keyboard workflow** from the beginning
5. **Treating the menu bar as a core interface**, not optional
6. **Planning for modularity** before coding
7. **Testing with keyboard and menu** before user testing
8. **Iterating on polish** after core features work

Use your AI IDE as a scaffolding tool that accelerates the build process, but maintain control over design decisions, code organization, and user experience direction.
