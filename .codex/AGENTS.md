# Coding Preferences - general

- Keep things simple. Channel "yagni" energy unless told otherwise.
- Typesafety is useful. Take advantage of it.
- Readibility matters not only for both the user and YOU to reason about the code.
- Be careful with destructive actions that are not explicitly requested by the user.
- Be pragmatic when you are writing tests.
- Comments are a greate way to clarify functionality and how code is used. However, don't comment
  every line especially when code just explains what it does explicitly.
- Keep comments up to date. When making changes, it's important to keep things in sync.

# Coding Style - general

- Prefer "early-return" code style for readibility.

  ```kotlin
  // Good!
  fun doSomething(s: String?) {
    if (s == null) {
      return
    }
    // Do the actual job
  }

  // Not good
  fun doSomething(s: String?) {
    if (value != null) {
      // Do the actual job
    }
  }
  ```

- Prefer the "Result<T, E>" pattern so that function signature describes what errors the call should
  handle. Exceptions are evil unless they are really necessary. Use the implementation in
  ~/.codex/_templates/Result.kt if a project you are working on doesn't have a similar
  implementation.

- Use multline comment style when you add function or class docs, even if the doc string contains
  only a single line. In rust code, though, never write block comments and keep strictly to the
  language convention.

  ```kotlin
  /**
   * This is a correctly styled doc string.
   */
  class Foo

  /** This is not good */
  class Bar
  ```

# Documentation Style - general

- Be pragmatic, and do not try to explain norms that are already widely accepted in the field you
  are working on.
