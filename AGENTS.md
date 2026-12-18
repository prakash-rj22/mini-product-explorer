\# Project Rules: Mini Product Explorer (Flutter)



\## Goal

Build a clean, readable Flutter app that fetches products from the FakeStore API, supports search and category filtering, displays product details, and persists favorite items locally across app restarts.



\## Architecture \& Tech Stack

\- \*\*State Management:\*\* Use `provider` (`ChangeNotifier`) only. Do NOT introduce BLoC, Riverpod, GetX, Freezed, or code generation (`build\_runner`).

\- \*\*Networking:\*\* Use the `http` package.

\- \*\*Local Persistence:\*\* Use `shared\_preferences` to save favorite product IDs locally.

\- \*\*Images:\*\* Use `cached\_network\_image` with explicit loading placeholders and broken-image fallback widgets.

\- \*\*Folder Structure:\*\* Strictly separate layers inside `lib/`:

&nbsp; - `lib/models/` — Plain Dart data models (`Product`, `Rating`) with `fromJson`.

&nbsp; - `lib/data/` — `api\_service.dart`, `favorites\_storage.dart`, and `product\_repository.dart`.

&nbsp; - `lib/providers/` — `product\_provider.dart` (holds UI state, search/filter/sort logic, and favorite toggling).

&nbsp; - `lib/ui/screens/` — `product\_list\_screen.dart` and `product\_detail\_screen.dart`.

&nbsp; - `lib/ui/widgets/` — Reusable UI components (`product\_card.dart`, `category\_filter\_bar.dart`, `state\_views.dart`).



\## Code Quality \& Simplicity Rules

\- Keep code idiomatic, beginner-readable, and cleanly formatted—avoid over-engineering or unnecessary abstract classes.

\- Never put HTTP calls, JSON parsing, or `SharedPreferences` reads directly inside UI widgets.

\- Handle Loading, Empty, and Error states explicitly, always including a working Retry button on errors.

\- Always run `flutter analyze` after edits and fix any warnings before finishing a task.



\## Learning \& Collaboration Rules

\- \*\*Build one milestone at a time.\*\* Do NOT implement future milestones until asked.

\- Before writing code, briefly list which files you will create or edit and why.

\- After completing each milestone, write a short 3–5 bullet plain-English walkthrough explaining how data flows through the files you just added so I can understand and explain every layer.

\- Do NOT run `git commit` or `git push` automatically—suggest a clean commit message so I can review and commit myself.

