# Preferences Window UI Guide

## Icon Tab Specifications

### Tab Bar Layout
```
┌─────────┬────────┬─────────┬──────┬──────┬──────┬──────┐
│   ⚙️    │   ⌨️   │   🚫    │  ☁️  │  🔧  │  🧪  │  ℹ️  │ 48px height
│ General │Shortcut│ Exclus. │ Sync │ Adv  │ Labs │ About│ 60px width each
│         │        │ Rules   │      │      │      │      │
├─────────┼────────┼─────────┼──────┼──────┼──────┼──────┤
│       Selected Tab (Blue background)        │       │
│       Unselected Tab (Transparent)                 │
└─────────┴────────┴─────────┴──────┴──────┴──────┴──────┘
```

### Individual Tab Details
```
┌─────────────────┐
│       ⚙️        │ ← Icon (16px semibold)
│               │
│    General    │ ← Label (9px regular)
│               │ ← 2px spacing
│  (46px height)│
└─────────────────┘
  60px width

Active state:
- Icon color: Accent color (blue)
- Label color: Accent color
- Background: Accent color @ 10% opacity

Inactive state:
- Icon color: Secondary (gray)
- Label color: Secondary
- Background: Transparent
```

## Content Area Layout

### General Tab
```
┌────────────────────────────────────────────┐
│ Compact Preference Rows (24px height each) │
├────────────────────────────────────────────┤
│ Launch:    [Toggle] Start at Login         │
├────────────────────────────────────────────┤
│ Sound:     [Toggle] Enable Sound Effect    │
│            [Toggle] Stop Playing Sound...  │
├────────────────────────────────────────────┤
│ Support:   [Button] Email: address         │
├────────────────────────────────────────────┤
│ Updates:   [Button] Version: 2.25.1 (630) │
├────────────────────────────────────────────┤
│ Quit:      [Button Quit ClippyFM]          │
└────────────────────────────────────────────┘

Spacing between rows: 12px
Padding all sides: 16px
Row height: 24px minimum
```

### Preference Row Structure
```
┌─────────────────────────────────────────────┐
│ Label       Content     ← Row 1             │ 24px
├─────────────────────────────────────────────┤ 12px gap
│ Label       Content     ← Row 2             │ 24px
├─────────────────────────────────────────────┤ 4px divider
│ Next Section                                │
└─────────────────────────────────────────────┘

Label width: 65px (right-aligned within column)
Control spacing: 10px between label and content
Dividers: 4px padding top/bottom
```

## Typography Hierarchy

### Font Sizes & Weights

| Element | Font Size | Weight | Color |
|---------|-----------|--------|-------|
| Tab Icon | 16px | Semibold | Accent/Secondary |
| Tab Label | 9px | Regular | Accent/Secondary |
| Section Header | 12px | Semibold | Secondary |
| Preference Label | 13px | Semibold | Primary |
| Control Value | 12px | Regular | Primary |
| Helper Text | 11px | Regular | Secondary |
| Button Text | 12px | Regular | Primary |

### Example: General Tab
```
Section Header (12px semibold):
"Launch:"

Preference Row:
[Lbl: "Launch:" (13px semibold)]
[Toggle Control]
[Text: "Start at Login" (12px regular)]

Helper Text (11px regular):
"Current Version: 2.25.1 (630)"
```

## Color Scheme

### Light Mode
```
- Primary Text: #000000 (black)
- Secondary Text: #666666 (gray)
- Accent Color: #007AFF (system blue)
- Background: White (#FFFFFF)
- Control Background: #F5F5F7 (light gray)
- Divider: #D1D1D6 (light gray)
```

### Dark Mode
```
- Primary Text: #FFFFFF (white)
- Secondary Text: #999999 (gray)
- Accent Color: #0A84FF (system blue)
- Background: #1C1C1E (dark gray)
- Control Background: #2C2C2E (medium gray)
- Divider: #424245 (medium gray)
```

## Control Sizing

### Button Sizes
```
Small Control Size (used):
- Height: 20-24px
- Font: 12px
- Padding: 6px horizontal

Example:
[Send Feedback] [Check for Updates] [Quit ClippyFM]
```

### Toggle Switch
```
Standard Size (maintained):
- Width: ~50px
- Height: ~22px
- Visual: macOS native appearance
```

### Hotkey Recorder
```
Dimensions: 280px wide × 24px height
Content:
[Keyboard Icon] "⌘ ⇧ V" or "Record..."
```

## Spacing Reference

### Vertical Spacing
```
Between Tab Bar and Content: 0px (divider line is boundary)
Between content sections: 12px
Between preference rows: 0px (consecutive rows)
Between section and divider: 4px top
Between divider and next section: 4px bottom
Top/bottom content padding: 16px
```

### Horizontal Spacing
```
Left/right content padding: 16px
Label width (fixed): 65px
Label to content spacing: 10px
Icon to text spacing (tabs): 0px (vertically stacked)
Tab spacing: 0px (seamless)
```

## Window Specifications

### Main Window
```
┌─────────────────────────────────┐
│  [x] [–] [+]                    │ 22px (macOS titlebar)
├─────────────────────────────────┤
│ ⚙️ ⌨️ 🚫 ☁️ 🔧 🧪 ℹ️           │ 48px (tab bar)
├─────────────────────────────────┤
│                                 │
│      Content Area               │ Scrollable
│      (min. 434px available)     │
│                                 │
└─────────────────────────────────┘

Total Window:
- Minimum Width: 600px
- Minimum Height: 500px
- Resizable: Yes
- Content scrolls if height too small
```

### Tab Bar Detail
```
Width:  Each tab 60px (7 tabs = 420px minimum)
Height: 48px total
  - Icon: 20px from top
  - Label: 26px from top
  - Divider: 1px at bottom

Divider: Full-width, 1px, system gray color
```

## States & Interactions

### Tab Selection
```
INACTIVE (Default):
- Icon: Gray, 16px semibold
- Label: Gray, 9px regular
- Background: Transparent
- Cursor: Pointer

HOVER (Mouse over):
- Slight background highlight appears
- Same colors as inactive

ACTIVE (Selected):
- Icon: Accent blue, 16px semibold
- Label: Accent blue, 9px regular
- Background: Accent color @ 10% opacity
- Border: None

ANIMATION:
- Duration: 0.15s ease-in-out
- Transition: Tab background color
- Selection: Immediate
```

### Control States

#### Enabled Toggle
```
[•——] "Enabled feature" ← Toggle ON (blue)
 ON
```

#### Disabled Toggle
```
[——•] "Disabled feature" ← Toggle OFF (gray)
 OFF
```

#### Button States
```
Normal:    [Button Text] ← Primary action
Hover:     [Button Text] ← Slightly darker
Pressed:   [Button Text] ← Highlighted
Disabled:  [Button Text] ← Grayed out

Destructive (Quit):
Normal:    [Button Text] ← Red background
Hover:     [Button Text] ← Darker red
Pressed:   [Button Text] ← Even darker red
```

## Responsive Behavior

### Window Resizing
```
Minimum Size: 600 × 500px
Maximum Size: None (unlimited)

When shrinking vertically:
- Tab bar: Fixed 48px
- Content: Becomes scrollable
- Horizontal scrollbar: Never appears

When shrinking horizontally:
- Tab labels: May truncate (rare)
- Content: Wraps normally
```

## Accessibility

### Focus Indicators
```
- Tab focus: Keyboard outline appears
- Control focus: macOS native focus ring
- High contrast: All colors meet WCAG AA standards
```

### Keyboard Navigation
```
Tab Key: Cycles through controls
Space: Activates buttons/toggles
Return: Confirms selections
Escape: Closes preferences (optional)

Tab bar navigation (future):
Cmd+1: General
Cmd+2: Shortcuts
Cmd+3: Exclusion Rules
Cmd+4: Sync
Cmd+5: Advanced
Cmd+6: Labs
Cmd+7: About
```

## Dark Mode Appearance

```
┌─────────────────────────────────────────────┐
│ [x] [–] [+]    General                      │ Dark background
├─────────────────────────────────────────────┤
│ ⚙️ ⌨️ 🚫 ☁️ 🔧  🧪 ℹ️                       │ All icons blue (selected)
├─────────────────────────────────────────────┤
│ Launch:    [Toggle] Start at Login          │ White text
│            ─────────────────────────────    │ Subtle divider
│ Sound:     [Toggle] Enable Sound Effect     │ Light gray text for labels
│            [Toggle] Stop Playing Sound...   │ Dark background
│            ─────────────────────────────    │
│ Support:   [Send Feedback] Email: ...       │ Blue button
└─────────────────────────────────────────────┘

Color adjustments automatic based on @Environment colorScheme
```

## Animation Timing

```
Tab switch animation:
- Duration: 0.15s
- Curve: easeInOut
- Properties: backgroundColor opacity

Smooth transitions without jarring changes
```

---

**Design System Version**: 1.0  
**Compatible macOS**: 12.0+  
**SwiftUI Version**: 3.0+  
**Last Updated**: November 9, 2025
