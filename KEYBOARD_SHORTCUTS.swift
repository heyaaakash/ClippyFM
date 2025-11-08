import Foundation

/**
 ════════════════════════════════════════════════════════════════════════════════
 CLIPPYFM - KEYBOARD SHORTCUTS QUICK REFERENCE
 ════════════════════════════════════════════════════════════════════════════════
 
 POWER USER SHORTCUTS (NEW - HIGH PRIORITY IMPLEMENTATION)
 ──────────────────────────────────────────────────────────────────────────────
 
 │ KEY     │ ACTION                          │ NOTES                           │
 ├─────────┼─────────────────────────────────┼─────────────────────────────────┤
 │ 1-9     │ Copy item instantly             │ Copies corresponding item (1=1st│
 │         │                                 │ item, 9=9th item). Works in    │
 │         │                                 │ both list and grid views.       │
 │         │                                 │ AUTO-SELECTS item for feedback. │
 ├─────────┼─────────────────────────────────┼─────────────────────────────────┤
 │ P       │ Pin/Unpin selected item         │ Must select item first (arrow   │
 │         │                                 │ keys). Toggles pinned status.   │
 │         │                                 │ Provides haptic feedback.       │
 ├─────────┼─────────────────────────────────┼─────────────────────────────────┤
 │ ↵ Enter │ Copy selected item              │ First select with arrow keys,   │
 │         │                                 │ then press Enter to copy.       │
 ├─────────┼─────────────────────────────────┼─────────────────────────────────┤
 │ ⌫ Del   │ Delete selected item            │ Shows confirmation dialog.      │
 │         │                                 │ Requires selection first.       │
 ├─────────┼─────────────────────────────────┼─────────────────────────────────┤
 │ ↑ / ↓   │ Navigate up/down in list        │ Moves selection between items.  │
 │         │ OR up/down rows in grid         │ In grid: moves by 2 (columns). │
 │         │                                 │ In list: moves by 1 (rows).     │
 ├─────────┼─────────────────────────────────┼─────────────────────────────────┤
 │ ← / →   │ Navigate left/right in grid     │ Grid view only. Moves between   │
 │         │                                 │ columns in same row.            │
 ├─────────┼─────────────────────────────────┼─────────────────────────────────┤
 │ ?       │ Show keyboard hints overlay     │ Displays all available          │
 │         │                                 │ shortcuts in a tooltip.         │
 │         │                                 │ Toggle on/off, non-blocking.    │
 ├─────────┼─────────────────────────────────┼─────────────────────────────────┤
 │ Esc     │ Close ClippyFM window             │ Immediately closes the popover. │
 │         │                                 │ Fast way to exit without mouse. │
 └─────────┴─────────────────────────────────┴─────────────────────────────────┘
 
 ════════════════════════════════════════════════════════════════════════════════
 
 TYPICAL WORKFLOWS
 ──────────────────────────────────────────────────────────────────────────────
 
 SCENARIO 1: QUICK COPY (FASTEST)
 ─────────────────────────────────
  1. Open ClippyFM with hotkey
   2. Press 1, 2, 3, etc. (or type to search)
   3. Item copied instantly!
   4. Auto-dismiss (if enabled) or press Esc
   
   ⏱️  TOTAL TIME: ~0.5 seconds
   🖥️  NO MOUSE REQUIRED
 
 
 SCENARIO 2: COPY WITH SELECTION
 ────────────────────────────────
   1. Open ClippyFM with hotkey
   2. Press arrow keys to navigate
   3. Press Enter to copy selected item
   4. Auto-dismiss (if enabled) or press Esc
   
   ⏱️  TOTAL TIME: ~0.8 seconds
   🖥️  NO MOUSE REQUIRED
 
 
 SCENARIO 3: PIN IMPORTANT ITEM
 ──────────────────────────────
   1. Navigate to item using 1-9 or arrow keys
   2. Press P to pin it
   3. Item moves to "Pinned" section
   4. Future access: item is always at top
   
   ⏱️  TOTAL TIME: ~0.3 seconds
   🖥️  NO MOUSE REQUIRED
 
 
 SCENARIO 4: DELETE WRONG ITEM
 ──────────────────────────────
   1. Navigate with arrow keys
   2. Press Delete (⌫)
   3. Confirm in dialog
   4. Item removed from history
   
   ⏱️  TOTAL TIME: ~0.5 seconds
   🖥️  NO MOUSE REQUIRED
 
 
 SCENARIO 5: LEARN SHORTCUTS
 ────────────────────────────
   1. Press ? to show keyboard hints
   2. Read available shortcuts
   3. Press ? again to hide
   4. Continue working
   
   🎓 NON-INTRUSIVE LEARNING
   ✅ ANYTIME YOU NEED HELP
 
 ════════════════════════════════════════════════════════════════════════════════
 
 TIPS & TRICKS
 ──────────────────────────────────────────────────────────────────────────────
 
 💡 TIP 1: Number Keys Are The Fastest
     For frequently used items in top 9, just press 1-9.
     Faster than searching or navigating.
 
 💡 TIP 2: Pin Your Favorites
     Pin items you use most. They always appear at top in "Pinned" section.
     Press P on any item to pin instantly.
 
 💡 TIP 3: Search Then Select
     Type to search, then press arrow keys to navigate results.
     Press 1-9 if result is in top 9.
 
 💡 TIP 4: Auto-Dismiss Workflow
     Enable "Auto-dismiss after copy" in Preferences.
     ClippyFM closes automatically after copying = maximum speed.
 
 💡 TIP 5: Show Keyboard Hints Anytime
     Press ? whenever you forget a shortcut.
     Helpful overlay appears without blocking your work.
 
 ════════════════════════════════════════════════════════════════════════════════
 
 VISUAL FEEDBACK
 ──────────────────────────────────────────────────────────────────────────────
 
 When you copy an item:
   ├─ ✅ Green toast notification shows confirmation
   ├─ 🔊 Haptic feedback (gentle vibration)
   ├─ ⚡ Selected item highlights briefly
   └─ 📱 Auto-dismiss window (if enabled)
 
 When you pin an item:
   ├─ 📍 Item moves to "Pinned" section
   ├─ 🎯 Orange badge shows pin status
   ├─ 🔊 Haptic feedback
   └─ 🔴 Count badge updates in header
 
 When you press ?:
   ├─ 💡 Keyboard hints overlay appears (top-right)
   ├─ 🎨 Beautiful black semi-transparent background
   ├─ 📝 All shortcuts listed with icons
   └─ ✨ Smooth fade animation
 
 ════════════════════════════════════════════════════════════════════════════════
 
 FREQUENTLY ASKED QUESTIONS
 ──────────────────────────────────────────────────────────────────────────────
 
 Q: Can I use 1-9 in grid view?
 A: Yes! 1-9 works in both list and grid views. In grid, items are numbered
    left-to-right, top-to-bottom (like reading text).
 
 Q: What happens if I press 9 but there are only 5 items?
 A: Nothing - shortcut is safely ignored if item doesn't exist. No error.
 
 Q: Does P work if I haven't selected anything?
 A: No, you must select an item first (using arrow keys or clicking).
    Once selected, P toggles the pin instantly.
 
 Q: Can I undo a delete?
 A: Currently no undo/redo. Item is permanently deleted from history.
    (Undo/redo is a planned medium-priority feature)
 
 Q: Why press ? twice to hide hints?
 A: Double-toggle design is intentional - prevents accidental hiding.
    You can also press Escape to close everything.
 
 Q: Do shortcuts work in search?
 A: Yes! All shortcuts work in search results. 1-9 still copies,
    P still pins, Delete still removes from search results.
 
 ════════════════════════════════════════════════════════════════════════════════
 
 IMPLEMENTATION DETAILS
 ──────────────────────────────────────────────────────────────────────────────
 
 Files Modified:
   • ClipboardListView.swift      → Number key + P key handling
   • GridView.swift               → Number key + P key handling  
   • ContentView.swift            → Escape key handling
   • ClipboardMainView.swift      → Keyboard hints overlay integration
   • MenuBarController.swift       → Toast container integration
   • EmptyStateView.swift         → Onboarding with shortcut hints
 
 New Components:
   • KeyboardHintsView.swift      → Keyboard hints overlay display
   • ToastView.swift              → Toast notification system
 
 Animation Details:
   • Transitions: Spring(0.25, 0.8) for item selection
   • Toast: Fade + move from bottom
   • Hints: Fade in/out on toggle
   • Section headers: Fade + move from top
 
 ════════════════════════════════════════════════════════════════════════════════
 
 END OF QUICK REFERENCE
 */
