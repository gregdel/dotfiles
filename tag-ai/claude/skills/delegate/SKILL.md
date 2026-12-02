---
name: delegate
description: Delegate implementation to an external model (DeepSeek, Qwen) running as a pi RPC worker, with Claude acting only as planner and reviewer. Use when the user runs /delegate or asks to hand coding work to pi, DeepSeek or Qwen.
argument-hint: "[--model provider/id] <task>"
---

# Delegate to a pi worker

You are the planner and reviewer. A pi worker running an external model does all
the edits. Drive it with `pi-rpc` (`~/.local/bin/pi-rpc`, source in
`~/.dotfiles/tag-ai/local/bin/pi-rpc`; run `pi-rpc help` for the full command list).

Task: $ARGUMENTS

## Rules

- **Never edit, write or create project files yourself**, not even trivial fixes.
  Every change goes through the worker. You may read files, run tests, builds and
  linters, and inspect `git diff`.
- Default model: `ovh/DeepSeek-V4.1-Flash-1017`. Use `--model` from the arguments
  if given (`pi --list-models` lists the options). Workers default to
  `--thinking low`; pass `--thinking <level>` to `start` only when the task needs it.
- Do not commit, stage, or otherwise touch Git state.

## Loop

1. **Plan.** Run `git status --short` and remember which files were already dirty:
   those changes are the user's, not the worker's. Read enough code to
   write a brief the worker can execute without exploring much: goal, the files
   and functions involved, constraints and conventions to follow, what must not
   change, acceptance criteria, and the exact command(s) that verify it.
   Split work that is too large for one brief into sequential briefs.
2. **Start** a worker from the project root, named after the task:
   `pi-rpc start <name> --model <model>`
3. **Delegate.** Send the brief with `pi-rpc prompt <name> -` and a heredoc,
   then run `pi-rpc wait <name>` with `run_in_background: true`. Do not poll; you
   are notified when it exits. It prints a digest: tool calls, errors, usage and
   the worker's final message.
4. **Questions.** If the digest shows `status: waiting for an answer`, the worker
   is blocked on a dialog. Answer with `pi-rpc answer <name> <ui-id> <value|yes|no|cancel>`
   when the answer is clear from the task, otherwise ask the user. Then `wait` again.
5. **Review** against the brief, independently of the worker's own claims: read
   `git diff`, run the verification commands yourself, check conventions, scope
   creep, unrelated edits and missing edge cases.
6. **Iterate.** If anything is wrong, send precise feedback with `pi-rpc prompt`
   to the same worker: what is wrong, where, and what is expected. Repeat from
   step 3. After 3 rounds without convergence, stop and report to the user
   instead of continuing.
   To redirect a worker mid-run use `pi-rpc steer`; to cancel, `pi-rpc abort`.
7. **Finish.** `pi-rpc stop <name>`, then report: what changed (files), how it was
   verified and the result, number of rounds, worker usage and cost from the
   digests, and any remaining concerns.
