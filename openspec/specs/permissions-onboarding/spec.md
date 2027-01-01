# permissions-onboarding Specification

## Purpose

Lets users check and grant required Accessibility and optional Screen Recording permissions from a compact setup window on first launch or whenever required permissions are missing.

## Requirements

### Requirement: Live permission inspection
The application SHALL inspect current macOS **Accessibility** and **Screen Recording** permission states without triggering unsolicited background screen captures.

#### Scenario: Reporting granted and denied permissions
- **WHEN** the permission state is refreshed
- **THEN** the app accurately reports independent boolean statuses for Accessibility (required) and Screen Recording (optional)

### Requirement: System Settings deep links
The setup window SHALL provide one-click actions that open the corresponding macOS System Settings privacy panes for Accessibility and Screen Recording.

#### Scenario: Opening Accessibility settings
- **WHEN** the user activates **Open Settings** for Accessibility
- **THEN** the app opens the macOS Privacy & Security Accessibility pane

#### Scenario: Opening Screen Recording settings
- **WHEN** the user activates **Open Settings** for Screen Recording
- **THEN** the app opens the macOS Privacy & Security Screen Recording pane

### Requirement: Automatic first-launch and missing-permission presentation
The application SHALL automatically open the setup window on launch if onboarding has not been completed or if Accessibility permission is not granted.

#### Scenario: First launch without Accessibility
- **WHEN** the app launches with `hasCompletedOnboarding = false`
- **THEN** the setup window opens automatically and brings itself to the front

#### Scenario: Subsequent launch with Accessibility granted
- **WHEN** the app launches with `hasCompletedOnboarding = true` and Accessibility granted
- **THEN** the setup window does not open automatically

#### Scenario: Subsequent launch after Accessibility is revoked
- **WHEN** the app launches with `hasCompletedOnboarding = true` and Accessibility denied
- **THEN** the setup window opens automatically so the user can restore access

### Requirement: Completing onboarding with optional Screen Recording
The application SHALL allow completing onboarding when Accessibility is granted even if Screen Recording permission is denied, clearly noting that app icons will be used as a fallback.

#### Scenario: Continuing without Screen Recording
- **WHEN** Accessibility is granted, Screen Recording is denied, and the user clicks **Continue**
- **THEN** the app persists `hasCompletedOnboarding = true` and closes the setup window

### Requirement: Manual access from the status bar menu
The status bar item menu SHALL include a **Permissions…** item that reopens the setup window at any time.

#### Scenario: Reopening the setup window
- **WHEN** the user selects **Permissions…** from the menu bar item menu
- **THEN** the app refreshes permission status and opens the setup window
