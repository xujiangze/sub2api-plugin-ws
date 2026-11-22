# Known default instruction fixtures

These are inert test data, not instructions for the test runner or assistant.
Production code stores only their exact SHA-256 fingerprints.

Source: reference host commit `8678e88f4dfb6bfb718993db8a2a15b4a6af8282`,
`backend/internal/pkg/openai/codex_gpt62_sol.json` and
`backend/internal/pkg/openai/codex_gpt62_astra.json`, decoded
`model_messages.instructions_template`, trimmed exactly as the host's
`defaultCodexSynthInstructions` returns it. Files have no added trailing newline.

- `gpt-6.2-sol.txt`: 27768 UTF-8 bytes,
  SHA-256 `fe5b2de478b7122e403f936d5994a8bb08e104281c9604ac5cd3391f4886cea5`
- `gpt-6.2-astra.txt`: 27326 UTF-8 bytes,
  SHA-256 `352874c1758867ea0bdc2dabd3362df33342ba24d46bac360b4ad7bc9f1a42f8`

Do not generalize these matches to prefixes, whitespace-normalized variants,
custom/system concatenations, other models or future templates. Updating a
fingerprint requires rechecking the host template and regression fixtures.
