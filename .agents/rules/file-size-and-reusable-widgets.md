---
description: Enforce a strict 100-line maximum per file and zero code duplication by consolidating similar widgets into single customizable reusable widgets.
trigger: always_on
---

# File Size Limit & Zero Code Duplication

Apply this rule whenever creating, editing, or refactoring any code in this project:

## 1. Strict 100-Line Maximum Per File
- Every Dart file under `lib/` MUST NOT exceed **100 lines** in total.
- If a new or modified file exceeds 100 lines, immediately refactor and split it into smaller, single-responsibility files (e.g., extract sub-widgets into dedicated files under `widgets/`, extract logic/helpers into dedicated files) while keeping each resulting file under 100 lines.
- Always verify the line count of created or edited files before finishing a task.

## 2. Zero Code Duplication (DRY)
- Never duplicate logic, styles, or UI widget structures across files or within the same file.
- Before creating any new widget or helper, search `lib/core/` and the target feature directory to check whether a similar component already exists.

## 3. Unify Similar Widgets into One Customizable Widget
- If two or more widgets share a similar layout, structure, or visual pattern and only differ in specific details (e.g., label, icon, color, badge, spacing, trailing/leading slot, or action callback), **NEVER** create separate duplicated widgets.
- Create **one unified, customizable widget** (or refactor the existing similar widgets into one) using clean, well-typed parameters (such as required/optional fields, callbacks, or nullable customization slots like `leading`, `trailing`, `color`, `padding`, `variant`).
- Place widgets shared across multiple features in `lib/core/widgets/` and feature-specific customizable widgets in `lib/features/<feature>/ui/widgets/`.
