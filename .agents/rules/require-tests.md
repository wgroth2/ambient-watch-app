---
trigger: always_on
description: Require automated unit tests alongside all new or modified logic in ambient-watch-app.
---

# Automated Testing Rule (ambient-watch-app only)

Whenever adding new functionality, fixing a bug, or refactoring logic in `:common`, `:wear`, or `:mobile`, **write or update automated tests in the same change** before finishing:

1. **Pure logic, models, parsing & formatting (`:common`):** Add JVM JUnit tests under `common/src/test/...` covering normal inputs, edge cases, and error paths.
2. **ViewModels & state management (`:wear`, `:mobile`):** Add JVM unit tests under `wear/src/test/...` and `mobile/src/test/...` verifying state transitions, cooldown/deduplication rules, and error handling (injecting lightweight fakes/interfaces rather than hitting live network or Play Services).
3. **Bug fixes:** Add a regression test that would have failed before the fix.
4. **Verification before completion:** Run `./gradlew :common:testDebugUnitTest :wear:testDebugUnitTest :mobile:testDebugUnitTest` (or the relevant module test tasks) and confirm all tests pass before committing or reporting done.
5. **Keep CI & Run Configs in sync:** Ensure `.run/Unit Tests.run.xml` and `.github/workflows/release.yml` execute all unit test tasks as new module test suites are added.
