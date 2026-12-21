---
trigger: always_on
description: Require concise inline comments for non-obvious Kotlin runtime/compiler behaviors in this project.
---

# Kotlin Inline Commenting Rule (ambient-watch-app only)

When writing or modifying Kotlin code in this project, add a concise inline comment (`// ...`) whenever you use a Kotlin feature whose runtime or compiler-generated behavior is not obvious from the syntax alone. Explain **what actually happens under the hood or what caveat applies**—do not restate the syntax.

## Always document these constructs when used

1. **Non-local `return` in `inline` lambdas:** Note which enclosing function the `return` exits (or why a labeled `return@label` is used).
2. **`data class` body properties:** Explicitly note that properties declared outside the primary constructor are excluded from generated `equals()`, `hashCode()`, `toString()`, and `copy()`.
3. **Positional destructuring (`val (a, b) = ...`):** Note that destructuring binds by `componentN()` position (not property name), especially on non-Pair/Map types.
4. **Extension functions:** Note static dispatch when defined on a class hierarchy (runtime subtype will not override it), or when defined on a nullable receiver (`T?.foo()`).
5. **Computed `val` (custom `get()`):** Note that the value is recomputed on every access rather than cached in a backing field.
6. **Property & class delegation (`by`):** Briefly note the hidden delegate behavior (e.g., thread-safety mode for `by lazy`, or forwarded interface methods for `: Interface by delegate`).
7. **Initialization order (`init` blocks & open properties):** Flag when property/initializer ordering matters or when a superclass/subclass initialization order could see default/null values.
8. **`inline` + `reified` and `value class`:** Note where type erasure is bypassed via inlining, or where a `value class` will silently box (nullable, generic, or interface usage).
9. **Operator & convention desugaring:** Document custom `invoke()`, `get`/`set`, `iterator()`, and non-obvious `+=` usage (whether it mutates in place via `plusAssign` or allocates and reassigns via `plus`).
10. **`lateinit var` & Java platform types (`T!`):** Note the lifecycle guarantee that ensures initialization before access, or where runtime null assertions are injected at a Java boundary.
11. **`companion object` (when Java interop applies):** Note whether members are instance methods on the companion singleton vs. true static members (`@JvmStatic`).

## Formatting guidelines

- Keep comments to **1 short line** right above or beside the construct.
- **Do not** comment obvious, idiomatic basics (standard `val`/`var` getters/setters, normal `?.` / `?:` null checks, or standard `==` equality) unless a specific gotcha applies.
