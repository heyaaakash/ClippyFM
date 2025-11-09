---
applyTo: '**'
---
# Security & Structure Rules for macOS Apps

## Overview

This document outlines the core security principles and structural rules that every macOS app should follow. These rules are platform-independent considerations that protect users and ensure your app complies with macOS ecosystem requirements.

**These rules apply to all macOS apps regardless of complexity.**

---

## Part 1: Security Fundamentals

### 1.1 Principle: Least Privilege

**What It Means**: Only ask for system permissions that your app absolutely needs to function. Never request permissions "just in case."

**Why It Matters**: Users are suspicious of apps that ask for excessive permissions. Your app is safer and more trustworthy if it requests minimal access.

**What to Do**:

1. **Before you code**: List every system permission your app needs
   - File access (specific folders only)
   - Microphone or camera
   - Calendar or contacts
   - Network access
   - Background app refresh
   - Menu bar presence

2. **Document each permission**:
   - What permission does your app need?
   - Why does it need this permission?
   - What feature specifically requires it?

3. **In your AI IDE prompt**:
   ```
   This app needs these permissions:
   - File system: Access to Documents folder only (not full disk access)
   - Network: Internet access for [SPECIFIC FEATURE]
   - No microphone or camera access
   - No access to user contacts or calendar
   Request only these permissions, nothing more.
   ```

### 1.2 Understanding App Sandboxing

**What It Means**: macOS puts apps in a "sandbox" - a restricted environment where the app can only access what you explicitly allow.

**Why It Matters**: Sandboxing protects users from malicious or buggy code. Apps outside the Mac App Store can request more permissions, but you should still minimize what you ask for.

**What to Know**:

- **Sandboxed apps** (in Mac App Store) have strict permission requirements - every resource must be explicitly allowed
- **Non-sandboxed apps** (distributed outside App Store) have more freedom but should still request minimal permissions
- **Entitlements** are the permission files that control what your app can access

**What to Do**:

1. Identify what system resources your app touches
2. Request entitlements for those resources only
3. Test that your app works with the minimum permissions

### 1.3 Permission Categories and When to Request Them

| Permission | When You Need It | Example Features |
|----------|------------------|-----------------|
| **File System** | App needs to access user files | Opening documents, saving data |
| **Network** | App needs internet | Syncing with external services |
| **Microphone** | App needs audio input | Voice notes, audio recording |
| **Camera** | App needs video input | Video conferencing, snapshots |
| **Contacts** | App needs contact information | Sharing, auto-fill |
| **Calendar** | App needs calendar data | Event scheduling, reminders |
| **Full Disk Access** | App needs to access everything | File utilities, backup tools |
| **Accessibility** | App needs to interact with system UI | Automation, accessibility tools |

**Rule**: If your app doesn't specifically need a permission, don't request it.

---

## Part 2: Data Privacy & Storage

### 2.1 User Data Ownership

**Principle**: Users own all their data. Your app is a temporary custodian.

**What to Do**:

1. **Store data locally by default**
   - Don't send user data to external servers unless absolutely necessary
   - If you must send data, ask explicit permission
   - Be clear what data you're transmitting

2. **Store data securely**
   - Don't store passwords in plain text
   - Encrypt sensitive data before storing
   - Use the operating system's secure storage when available

3. **Let users export their data**
   - Users should be able to get all their data out
   - Export in standard formats (JSON, CSV) when possible
   - Make export simple and obvious

4. **Allow data deletion**
   - Users should easily delete all their data
   - Deletion should be complete (not just hidden)
   - Provide a simple delete/reset function

### 2.2 Data Privacy Documentation

**Every app must document**:

1. What data does the app collect?
2. Where is data stored?
3. Is data sent anywhere?
4. How long is data kept?
5. Can users delete their data?

**In your PRD, add a Privacy section**:
```
## Data & Privacy

### What We Collect
- User-created tasks only
- App preferences (not tied to user identity)

### Where It's Stored
- Locally on user's Mac only
- No cloud storage, no external servers

### What's NOT Collected
- User behavior tracking
- Location data
- Browsing history
- Identity information

### User Control
- Users can export all their data as JSON
- Users can delete all data with one click
- No data sharing with third parties
```

### 2.3 Third-Party Services & APIs

**Rule**: Every connection to an external service must be documented and consensual.

**What to Do**:

1. If your app connects to external APIs:
   - Tell users clearly
   - Get permission before connecting
   - Show what data is being sent
   - Use HTTPS only (never unencrypted connections)

2. In your PRD, document:
   - Which external services does the app contact?
   - What data is sent to each service?
   - Why is that data needed?

3. Never:
   - Send data to third parties without permission
   - Use hidden tracking or analytics
   - Share user data with advertisers
   - Sell user data

---

## Part 3: Code Structure Security

### 3.1 Dependency Management

**Principle**: Only use code you understand and trust. Every external library is a potential vulnerability.

**What to Do**:

1. **Minimize external dependencies**
   - For every library, ask: "Is this necessary?"
   - Remove unused libraries
   - Prefer built-in frameworks

2. **Keep dependencies updated**
   - Outdated libraries often have known security issues
   - Check regularly for updates
   - Update systematically

3. **Document all dependencies**
   - Why does the app use this library?
   - What does it do?
   - Keep a list of all external code your app uses

### 3.2 Secret Management

**Rule**: Never store passwords, API keys, or tokens in code.

**What to Do**:

1. If your app needs API keys or passwords:
   - Store them in the system keychain
   - Never hardcode them
   - Never commit them to version control
   - Rotate keys regularly

2. Use environment variables for sensitive settings:
   - Development settings separate from production
   - Different keys for different environments
   - Never the same key for testing and shipping

### 3.3 Code Signing and Notarization

**Principle**: When shipping a macOS app, prove it comes from you and hasn't been modified.

**What You Need to Know**:

1. **Code Signing**: Your app is digitally signed with your developer certificate
   - Proves the app comes from you
   - Proves the app hasn't been modified
   - Required for the app to run on modern macOS

2. **Notarization**: Apple scans your app for malware
   - Required for all apps distributed outside the App Store
   - Process is automated
   - Users see fewer warnings if your app is notarized

3. **Gatekeeper**: macOS checks signatures when users launch apps
   - Apps must be properly signed
   - Notarized apps bypass some warnings
   - Unsigned apps may not run

**What to Do**:
- Plan to sign your app before shipping
- Plan to notarize your app for distribution
- Document the signing and notarization process

---

## Part 4: Structural Rules for Code

### 4.1 Separation of Concerns

**Rule**: Each part of your code should have one clear job.

**What This Means**:

- **UI code** handles display only, not business logic
- **Data code** handles storage and retrieval, not display
- **Logic code** handles calculations and decisions, not storage
- Each part should be replaceable without breaking others

**Why It Matters**:

- Makes code easier to test
- Makes features easier to add
- Makes bugs easier to find and fix
- Makes it easier for team members to work independently

**What to Do**:

In your folder structure, separate:
- **Features** (each feature in its own folder)
- **Shared logic** (reusable code used by multiple features)
- **UI components** (buttons, forms, layouts)
- **Data models** (how data is structured)
- **Business logic** (calculations, validation, decisions)

### 4.2 Single Responsibility Principle

**Rule**: Each file, function, and component should do one thing and do it well.

**What This Means**:

- A file should handle one feature, not multiple
- A function should accomplish one task, not many
- A component should display one logical piece of UI, not several

**Bad Example**:
```
File: UserManager
- Handles user login
- Handles user profile display
- Handles user preferences
- Handles user data storage
```
(This file does too much)

**Good Example**:
```
Folder: UserAuthentication/
├── LoginFlow (handles login)
├── UserDataModel (handles storage)
├── UserProfile (displays profile)
└── UserPreferences (handles settings)
```
(Each piece has one responsibility)

**What to Do**:

When asking your AI IDE to build something, specify the responsibility:
```
Create a UserAuthenticator component that has ONE job:
Handle the login flow. Nothing else.
Emit a signal when login is successful.
Receive login credentials from elsewhere.
Don't handle display, don't handle storage.
```

### 4.3 Clear Interfaces Between Parts

**Rule**: Parts of your code should communicate through clear, well-defined interfaces.

**What This Means**:

- Each part should clearly specify what it needs from other parts
- Each part should clearly specify what it provides to other parts
- No hidden dependencies or implicit assumptions

**Example**:

```
TaskDataModel interface:
- INPUT: Save a task (receives: task object)
- OUTPUT: Notify when save is complete (sends: success/error)

TaskListView interface:
- INPUT: List of tasks (receives: array of tasks)
- OUTPUT: Task selected (sends: which task was clicked)
```

**What to Do**:

Document the interfaces between your components:
```
Each feature module should define:
1. What inputs does it receive?
2. What outputs does it produce?
3. What other modules does it depend on?
```

### 4.4 Error Handling

**Rule**: Errors should be handled gracefully and never silently ignored.

**What to Do**:

1. **Expect failures**
   - File might not exist
   - Network might be unavailable
   - User might not have permission
   - Data might be corrupted

2. **Handle each failure**
   - Show the user what went wrong (in simple language)
   - Provide a way to recover or retry
   - Log the error for debugging

3. **Never silent failures**
   - Don't just ignore errors
   - Don't show cryptic error codes
   - Always inform the user

**In your AI IDE prompt**:
```
When saving a file, handle these errors:
- File already exists: Ask user if they want to overwrite
- No permission: Show error message "You don't have permission to save here"
- Disk full: Show error message "Your drive is full, can't save"
- Network error: Show message "Connection lost, couldn't save to cloud"
Never silently fail. Always inform the user.
```

---

## Part 5: Testing for Security & Structure

### 5.1 What to Test

#### Functionality Tests
- [ ] Every feature works as designed
- [ ] All keyboard shortcuts work
- [ ] All menu items work
- [ ] Data is saved and retrieved correctly

#### Permission Tests
- [ ] App only requests permissions it needs
- [ ] App works without unnecessary permissions
- [ ] App handles permission denial gracefully

#### Data Security Tests
- [ ] Sensitive data is not logged or exposed
- [ ] Data is stored securely
- [ ] Users can export their data
- [ ] Users can delete their data

#### Structure Tests
- [ ] Code is organized by feature
- [ ] Each part has one clear responsibility
- [ ] Parts communicate through clear interfaces
- [ ] No circular dependencies between modules

#### Error Handling Tests
- [ ] App doesn't crash with invalid input
- [ ] Errors are shown to users in simple language
- [ ] App can recover from temporary failures

### 5.2 Testing Checklist Before Shipping

- [ ] All features tested with keyboard-only access
- [ ] All menu items working
- [ ] No console errors or warnings
- [ ] No crashes found during manual testing
- [ ] Offline functionality tested (if applicable)
- [ ] File permissions tested (can app access files?)
- [ ] User data can be exported
- [ ] User data can be deleted
- [ ] No sensitive data stored in logs
- [ ] Code is properly organized by feature
- [ ] Each module has clear responsibility
- [ ] No obvious performance issues

---

## Part 6: Common Security Mistakes

### 6.1 Storing Passwords in Code

**Mistake**: Password or API key written in code file
```
const API_KEY = "sk_live_abc123xyz"  // NEVER DO THIS
```

**Risk**: Anyone reading your code (including accidentally leaked code) has access to your system

**Solution**: Store in keychain or environment variables, never in code

### 6.2 Not Validating User Input

**Mistake**: Using user input directly without checking if it's valid
```
deleteFile(userInput)  // What if userInput is "/"?
```

**Risk**: Users might accidentally (or intentionally) cause damage

**Solution**: Validate all input before using it

### 6.3 Sending Data Without Permission

**Mistake**: Automatically sending user data to external services
```
function saveTask(task) {
  sendToCloud(task)  // Did the user know about this?
}
```

**Risk**: Users don't know their data is being sent, violates privacy

**Solution**: Ask permission first, be explicit about what's being sent

### 6.4 No Error Messages

**Mistake**: Action fails silently
```
save(file)  // If save fails, nothing happens
```

**Risk**: Users don't know what went wrong, can't fix the problem

**Solution**: Show clear error messages for every failure

### 6.5 Ignoring System Sandbox

**Mistake**: Assuming your app has access to everything
```
readFile("/etc/password")  // Sandboxed app can't do this
```

**Risk**: App crashes or doesn't work, user experience is broken

**Solution**: Understand and respect the sandbox, only access what you're permitted to

---

## Part 7: Documentation Requirements

### 7.1 Security & Privacy Documentation

Every app needs a document explaining:

**File**: `docs/SECURITY/security-policy.md`

```markdown
# Security & Privacy Policy

## Permissions This App Uses

List each permission:
- **File Access**: Which folders?
- **Network**: What services?
- **Other Permissions**: What and why?

## Data Storage

- Where is data stored? (local, cloud, etc)
- How long is it kept?
- Is it encrypted?

## Privacy

- What data does the app collect?
- Where does it send data?
- Who can access user data?
- Can users delete their data?

## Security

- How are passwords handled?
- Are API keys protected?
- Is data encrypted in transit?

## User Rights

- Can users export their data?
- Can users delete all data?
- How do users report security issues?
```

### 7.2 Architecture Documentation

**File**: `docs/ARCHITECTURE/code-structure.md`

```markdown
# Code Structure & Organization

## Folder Organization

[Draw folder structure]
[Explain what each folder contains]
[Explain the responsibility of each module]

## Module Dependencies

[Show how different parts connect]
[Explain communication between modules]

## Security Considerations

- Sensitive data handling
- Permission management
- Error handling strategy
```

---

## Part 8: Quick Reference Checklist

### Before Starting Code

- [ ] Listed all permissions the app needs
- [ ] Documented why each permission is needed
- [ ] Decided what data the app stores
- [ ] Decided what data is sent where
- [ ] Planned for user data export
- [ ] Planned for user data deletion
- [ ] Planned the folder structure (features, shared, components)
- [ ] Defined each module's responsibility
- [ ] Designed how modules communicate

### During Development

- [ ] Only request permissions as needed
- [ ] Handle errors gracefully with user-friendly messages
- [ ] Separate UI code from data code
- [ ] Each file has one responsibility
- [ ] Document why each external dependency is used
- [ ] Never hardcode sensitive data
- [ ] Validate all user input

### Before Shipping

- [ ] App works without unnecessary permissions
- [ ] All errors are handled gracefully
- [ ] Users can export their data
- [ ] Users can delete their data
- [ ] Code is organized by feature
- [ ] No security warnings in code
- [ ] Tested thoroughly for crashes
- [ ] Documentation is complete
- [ ] Security & privacy policy is documented

---

## Summary

**Security Rules for macOS Apps**:

1. **Request minimal permissions** (principle of least privilege)
2. **Protect user data** (store locally, encrypt sensitive data)
3. **Be transparent** (tell users what data you collect)
4. **Let users control their data** (export and delete)
5. **Handle errors gracefully** (never silently fail)

**Structural Rules for Code**:

1. **Separate concerns** (UI, data, and logic in different parts)
2. **Single responsibility** (each piece does one thing)
3. **Clear interfaces** (parts communicate clearly)
4. **Minimize dependencies** (use only necessary external code)
5. **Validate input** (check user input before using)

**Before you ship your app, ensure every rule above is followed and documented in your `docs/SECURITY/` and `docs/ARCHITECTURE/` folders.**
