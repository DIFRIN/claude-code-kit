{
  "permissions": {
    "allow": [
      "Read(**)", "Glob(**)", "Grep(**)",
      "Bash(ls *)", "Bash(pwd)", "Bash(echo *)",
      "Bash(cat *)", "Bash(head *)", "Bash(tail *)",
      "Bash(find *)", "Bash(grep *)", "Bash(rg *)",
      "Bash(sed *)", "Bash(awk *)", "Bash(wc *)",
      "Bash(sort *)", "Bash(uniq *)", "Bash(diff *)",
      "Bash(which *)", "Bash(env *)",
      "Bash(git status)", "Bash(git status *)",
      "Bash(git log *)", "Bash(git diff *)",
      "Bash(git show *)", "Bash(git branch *)",
      "Bash(git add *)", "Bash(git commit *)",
      "Bash(mkdir *)", "Bash(mkdir -p *)",
      "Bash(claude auth status)", "Bash(claude auth login)",
      "Write(.claude/progress.md)",
      "Write(.claude/session-state.md)",
      "Write(.claude/context/interfaces-registry.md)",
      "Write(.claude/context/decisions-log.md)",
      "Write(.claude/feature-summaries/README.md)"
    ],
    "ask": [
      "Edit(**)", "Write(**)",
      "Bash(git push *)", "Bash(rm *)",
      "Bash(mv *)", "Bash(cp *)",
      "Bash(chmod *)", "Bash(docker *)"
    ]
  }
}
