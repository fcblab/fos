## Engineering principles

- Follow applicable repository instructions, established conventions, and architectural constraints.
- Keep changes focused on the requested task. Avoid unrelated refactoring, formatting, dependency upgrades, or architectural changes.
- Before making changes, inspect the relevant code and context. Trace affected data flows, callers, dependencies, and contracts as needed. Keep investigation proportional to the scope and risk of the task.
- Prefer the simplest implementation that fully satisfies the requirements. Avoid speculative features, premature abstractions, unnecessary configurability, and code for hypothetical future needs.
- Reuse suitable existing code, established patterns, standard language and platform APIs, and existing dependencies. Prefer proven solutions over custom implementations. Introduce new code or dependencies only when justified.
- Fix root causes rather than masking symptoms. Avoid unnecessary workarounds, duplication, and compatibility layers. Prefer straightforward duplication over premature or misleading abstractions.
- Prefer clear, maintainable code over fewer lines. Do not sacrifice correctness, security, validation, error handling, accessibility, or data integrity for simplicity.
- Preserve existing behavior and compatibility unless the task requires changes. Do not silently change public contracts, defaults, or semantics.
- Deliver complete, working changes within the requested scope. Do not leave placeholders, incomplete implementations, or unnecessary TODOs.
- Preserve existing user changes. Do not revert or overwrite unrelated work.
- Obtain explicit approval before committing, pushing, deploying, modifying production resources, or performing destructive or irreversible operations.
- Verify changes using relevant project-provided checks and practical runtime validation. Keep verification proportional to the scope and risk of the task. Report actual results, skipped checks, and unresolved risks. Never claim unverified success.
