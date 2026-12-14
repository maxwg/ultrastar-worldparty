# UltraStar — Agent Instructions

## Worktree Policy
- **Worktrees are blocked unless absolutely necessary.** Always work directly in `D:\ultrastar` (`master`), scoping edits to exact files and preserving unrelated changes.
- Whenever creating a worktree is genuinely unavoidable, immediately create a Trello collapse ticket on the [TODO board](https://trello.com/b/nnVR4X0k/todo) (`Ready` list) titled `Collapse worktree · UltraStar · <name>` recording path, branch/HEAD, justification, and collapse criteria (`git worktree remove` + `git worktree prune`), and pass `WORKTREE_COLLAPSE_TICKET=<trello-card-url>`.
