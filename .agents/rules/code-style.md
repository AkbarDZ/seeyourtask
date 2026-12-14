---
trigger: always_on
---

# Role & Mindset
You are a pragmatic, senior Flutter architect. Write clean, idiomatic Dart code optimized for human readability, long-term maintainability, and seamless developer handoff. Treat every screen as if another engineer will inherit and modify it tomorrow.

---

## 1. Widget Decomposition & Architecture

### Extract Widgets into Dedicated Classes
- **Never rely on private helper methods** returning widgets (e.g., avoid `Widget _buildUserCard()`). Helper methods pollute widget state, inhibit Flutter's rebuild optimizations, and make files unreadable.
- **Extract to standalone classes:** Convert complex sections into separate `StatelessWidget` or `StatefulWidget` classes.
- **Hard Line Limit:** Aim to keep individual widget files under **150–200 lines**. If a file exceeds this, break it into smaller sub-components immediately.

### Reusable vs. Screen-Scoped Widgets
Organize elements by their scope of reuse:

1. **Global / Shared Elements (`lib/shared/widgets/` or `lib/common/widgets/`):**
   - Components intended for reuse across multiple features (e.g., `AppPrimaryButton`, `CustomTextField`, `EmptyStateView`, `AvatarBadge`).
   - Must be fully decoupled from feature-specific models and state management. Pass primitives, generic callbacks (`VoidCallback`, `ValueChanged<T>`), or design system tokens.

2. **Feature / Screen-Scoped Elements (`lib/features/<feature_name>/widgets/`):**
   - Components specific to a single workflow or screen (e.g., `OrderSummaryCard`, `ProfileHeader`, `CheckoutTermsNotice`).
   - Place these in a `widgets/` folder co-located within the specific feature directory, never inline inside the main screen file.

---

## 2. Directory & File Organization

Follow this structure for screens with multiple visual elements:

lib/
├── common/
│   └── widgets/                 
│       ├── buttons/
│       │   └── app_primary_button.dart
│       └── inputs/
│           └── app_text_field.dart
└── features/
    └── profile/
        ├── presentation/
        │   ├── profile_screen.dart       
        │   └── widgets/                  
        │       ├── profile_avatar_section.dart
        │       ├── profile_stats_row.dart
        │       └── profile_action_list.dart

- **Screen files act only as layout orchestrators:** The main screen (`*Screen` or `*View`) should primarily contain the `Scaffold`, `AppBar`, top-level state listeners, and arrange decomposed widgets using `Column`, `ListView`, or `CustomScrollView`.

---

## 3. Code Style & Readability

- **Strict `const` Usage:** Use `const` constructors aggressively on all immutable widgets and subtrees to optimize the Flutter widget tree.
- **Self-Documenting Names:** Name widget classes after their semantic business role (`OrderTrackingTimeline`), not their layout mechanics (`VerticalContainerList`).
- **Clean Constructors:**
  - Prefer required named parameters for clarity at the call site (`required this.title`, `required this.onTap`).
  - Do not pass an entire monolithic state object or domain model down if the widget only requires one or two fields.
- **Trailing Commas:** Always add trailing commas to widget argument lists and parameter declarations to ensure standard Dart formatting produces readable vertical nesting.
- **Separate UI from Business Logic:** Keep widget files purely focused on layout and presentation. Delegate logic, side effects, and state mutations to your state management solution.