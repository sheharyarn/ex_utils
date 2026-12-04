# ExUtils

## Helpers

- Check `usage-rules.md` and the existing module docs before adding a helper.
- Put helpers in the module for their domain. Use plural names for new core utility modules to avoid clashes with Elixir modules such as `Map` and `List`. Put Ecto helpers under `ExUtils.Ecto`.
- Use functions for behavior and macros for work that needs compile-time expansion. Prefer guards or pattern matching to express input contracts.
- Preserve existing behavior unless the task calls for an API change. Keep optional integrations usable only when their dependencies are installed.

## Docs and changelog

- Give new public functions a typespec, a short description, and useful `iex>` examples. Use a dedicated `## Options` section when documenting options.
- Mark new public APIs with `@doc since: "Unreleased"` or `@moduledoc since: "Unreleased"`, as appropriate.
- For each new module or public helper, add a short Unreleased entry in `CHANGELOG.md` and a concise entry in `usage-rules.md`. Keep options and parameter details in the API docs.
- List new modules in the README under the same grouping used by ExDoc.
- Write short changelog bullets with tags such as `[New]`, `[Fix]`, or `[Breaking]`. Focus on user-facing changes and omit internal tooling.

## Tests

- Set `async: true` explicitly by default. Use `async: false` for tests with shared side effects.
- Import the module under test. Group cases by function name and arity, such as `describe "integer/2"`, and make test names describe the expected behavior.
- Group related arities under the highest arity unless they need separate coverage.
- Enable doctests for deterministic, self-contained examples. Keep examples and use regular tests when they depend on randomness, application config, or complex fixtures.
- Run `mix test` and `mix format --check-formatted`. Run `mix quality` when checking a release or a broader change.

## Releases

- Choose the version using SemVer. Update `@version` in `mix.exs` and the README install constraint as appropriate.
- Turn Unreleased into an underlined `[vX.Y.Z] - YYYY-MM-DD` heading and add a comparison link to the previous tag. Replace each `since: "Unreleased"` with the version that first ships the API.
- Run the tests and quality checks. Build the Hex package locally and verify it includes `usage-rules.md`.
- Tag the release as `vX.Y.Z`. Only push tags or run `mix hex.publish` when the user asks to publish.
