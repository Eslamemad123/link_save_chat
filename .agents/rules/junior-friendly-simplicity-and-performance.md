---
description: Prefer simple, junior-friendly code when performance is equivalent; when using a more advanced approach for better performance, explain what was used instead of the simpler alternative and why.
trigger: always_on
---

# Junior-Friendly Simplicity & Performance Explanations

Apply this rule whenever writing, editing, or refactoring code in this project:

## 1. Prefer Simple, Readable Solutions First
- Always choose the simplest, cleanest, and easiest-to-understand implementation suitable for a Junior Flutter developer whenever a simpler approach achieves the same goal without hurting performance or correctness.
- Avoid unnecessary abstractions, complex generics, deeply nested functional chains, or clever tricks when straightforward, explicit Dart/Flutter code works cleanly.

## 2. Choose Performance When It Matters — and Explain It
- If a more advanced or less obvious pattern/API/technique provides a meaningful performance improvement (e.g., avoiding unnecessary widget rebuilds, reducing I/O or memory usage, faster list rendering, or preventing race conditions/duplicate work), use the better-performing solution.
- Whenever you choose a more advanced/performance-oriented approach over a simpler alternative, you MUST clearly explain it to the user in your response:
  1. **What was used:** Name the approach, pattern, or API you implemented.
  2. **Instead of what:** State the simpler alternative you avoided.
  3. **Why:** Explain clearly how it improves performance (or prevents a real bottleneck/issue) in this specific case.
