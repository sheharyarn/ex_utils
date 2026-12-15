Changelog
=========



Unreleased
----------

- [New] Add `ExUtils.Ecto.Changesets.validate_email/3`.
- [New] Add `ExUtils.Strings.uppercase?/2` and `lowercase?/2`.
- [New] Add `ExUtils.Modules.short_name/2`.




[v3.1.0] - 2026-12-13
---------------------

- [Breaking] `deep: true` now converts keys in maps inside lists in `Maps.atomize_keys/3` and `stringify_keys/3`.
  Use `deep: :maps` to keep the previous behavior.
- [Fix] Link forwarded macros and guards to their source docs, just like delegated functions.
- [Fix] Use the default blank values when the consuming app leaves `:blanks` unset.
- [New] Add new `ExUtils.Emails` module.
- [New] Add new `ExUtils.Names` module.
- [New] Preserve guard and macro metadata when extending modules.
- [Docs] Group guards and macros separately in the docs.



[v3.0.0] - 2026-12-05
---------------------

- [Breaking] Make blank values configurable per function and globally.
- [Breaking] Default blank values are now changed to [this](https://github.com/sheharyarn/ex_utils/blob/v3.0.0/mix.exs#L34). Terms now treat `false` and `0` as present. Maps now treat empty maps and whitespace-only strings as blank.
- [New] Add `ExUtils.Terms.presence/2` and `ExUtils.Terms.coalesce/2` for working with blank values.
- [New] Add `ExUtils.Strings` for blank checks, trimming, and truncation.



[v2.2.0] - 2026-12-04
---------------------

- [New] Add support for macros and guards in `use ExUtils` and `ExUtils.Modules.Extend`.
- [New] Publish the usage rules in HexDocs and link them from `llms.txt`.
- [Docs] Link docs to the exact release tag on GitHub.



[v2.1.0] - 2026-12-04
---------------------

- [New] Add `:only` and `:except` to `use ExUtils` and `ExUtils.Modules.Extend` to select delegated functions.
- [New] Add `ExUtils.Maps.pure?/1` to check whether a map is plain.
- [New] Add `usage-rules.md` to help coding agents find and reuse ExUtils helpers.



[v2.0.0] - 2026-12-01
---------------------

- [Breaking] Remove `ExUtils.methods/1`, `ExUtils.functions/1`, and
  `ExUtils.Modules.methods/1`. Use `ExUtils.Modules.functions/1`.
- [Breaking] Remove `ExUtils.has_method?/2` and `ExUtils.Modules.has_method?/2`.
  Use `ExUtils.Modules.has_function?/2`.
- [Breaking] Remove `ExUtils.Maps.atomize_keys/1` and `ExUtils.Maps.symbolize_keys/1,2`.
  Use `ExUtils.Maps.atomize_keys/2,3` with an explicit list of allowed keys or `:all`.
- [New] Add `use ExUtils, for: ...` to extend ExUtils modules with your own helpers.
- [Fix] Correct the return typespec for `ExUtils.Keywords.to_map/1`.
- [Fix] Include both bounds in `ExUtils.Random.integer/2` and allow equal bounds.



[v1.0.1] - 2026-11-15
---------------------

- [Update] Support Decimal 2.x and 3.x.



[v1.0.0] - 2026-11-03
---------------------

- [Breaking] Require Elixir 1.14 or newer.
- [Breaking] Rename `ExUtils.Keyword`, `ExUtils.Map`, and `ExUtils.Module` to
  `ExUtils.Keywords`, `ExUtils.Maps`, and `ExUtils.Modules`.
- [Breaking] Replace `ExUtils.Integer.to_filesize/2` with `ExUtils.Files.format_size/2`.
  Use `B` as the byte suffix.
- [Breaking] Move `is_struct?/1` and `is_pure_map?/1` from `ExUtils` to `ExUtils.Terms`.
- [New] Add `ExUtils.Configs` to read application config and load files from `priv`.
- [New] Add changeset and PostgreSQL fragment helpers for Ecto.
- [New] Add `ExUtils.Lists.compact/1` and `replace/3`.
- [New] Add map helpers for converting structs and keys, flattening nested maps,
  dropping blank values, and conditionally inserting values.
- [New] Add module inspection helpers and `ExUtils.Modules.Extend`.
- [New] Add numeric guards and conversion helpers in `ExUtils.Numbers`.
- [New] Add `ExUtils.Random` helpers for booleans, bounded integers, and strings.
- [New] Add `ExUtils.Runner` for background and parallel tasks.
- [New] Add `ExUtils.Terms.blank?/1` and `present?/1`.
- [New] Add `ExUtils.Typespecs.from_list/1` to build union types from literals.
- [New] Add `ExUtils.URLs` helpers for merging queries, normalizing encoding,
  extracting URLs, and validating them.
- [New] Add the `:otp_app` config option.
- [Update] Deprecate the old module inspection functions. Use
  `ExUtils.Modules.functions/1` and `has_function?/2`.
- [Update] Deprecate `ExUtils.Maps.atomize_keys/1` and `symbolize_keys/1,2`.
  Pass allowed keys or `:all` to `atomize_keys/2,3`.



[v0.1.7] - 2017-06-02
---------------------

- [Breaking] Convert only top-level keys by default in `ExUtils.Map.atomize_keys/1,2` and its alias `symbolize_keys/1,2`.
  Use `deep: true` to convert nested keys. This replaces the `:recursive` option.



[v0.1.6] - 2017-04-15
---------------------

- [Breaking] Require Elixir 1.3 or newer.
- [New] Add `ExUtils.Integer.to_filesize/1,2` to format byte sizes with an optional `:precision` setting.



[v0.1.5] - 2016-12-26
---------------------

- [New] Add `ExUtils.Module.name/1` to return a module name without the `Elixir` prefix.



[v0.1.4] - 2016-10-25
---------------------

- [New] Add `ExUtils.Keyword.to_map/1`.



[v0.1.3] - 2016-10-23
---------------------

- [New] Add `ExUtils.Module.methods/1` and its alias `functions/1` to list a module's functions and arities.
- [Fix] Make `has_method?/2` handle functions with multiple arities.
- [Change] Move `has_method?/2` to `ExUtils.Module` and keep it available through `ExUtils`.



[v0.1.2] - 2016-10-13
---------------------

- [New] Add `ExUtils.has_method?/2` to check if a module exports a function.



[v0.1.1] - 2016-10-12
---------------------

- [New] Add `ExUtils.is_struct?/1` and `is_pure_map?/1`.
- [Fix] Preserve non-string map keys in `ExUtils.Map.atomize_keys/1,2`.



[v0.1.0] - 2016-10-10
---------------------

- First release of ExUtils. Convert string map keys to atoms with `ExUtils.Map.atomize_keys/1,2` or `symbolize_keys/1,2`.



[v3.0.0]: https://github.com/sheharyarn/ex_utils/compare/v2.2.0...v3.0.0
[v2.2.0]: https://github.com/sheharyarn/ex_utils/compare/v2.1.0...v2.2.0
[v2.1.0]: https://github.com/sheharyarn/ex_utils/compare/v2.0.0...v2.1.0
[v2.0.0]: https://github.com/sheharyarn/ex_utils/compare/v1.0.1...v2.0.0
[v1.0.1]: https://github.com/sheharyarn/ex_utils/compare/v1.0.0...v1.0.1
[v1.0.0]: https://github.com/sheharyarn/ex_utils/compare/v0.1.7...v1.0.0
[v0.1.7]: https://github.com/sheharyarn/ex_utils/compare/v0.1.6...v0.1.7
[v0.1.6]: https://github.com/sheharyarn/ex_utils/compare/v0.1.5...v0.1.6
[v0.1.5]: https://github.com/sheharyarn/ex_utils/compare/v0.1.4...v0.1.5
[v0.1.4]: https://github.com/sheharyarn/ex_utils/compare/v0.1.3...v0.1.4
[v0.1.3]: https://github.com/sheharyarn/ex_utils/compare/v0.1.2...v0.1.3
[v0.1.2]: https://github.com/sheharyarn/ex_utils/compare/v0.1.1...v0.1.2
[v0.1.1]: https://github.com/sheharyarn/ex_utils/compare/v0.1.0...v0.1.1
[v0.1.0]: https://github.com/sheharyarn/ex_utils/releases/tag/v0.1.0
