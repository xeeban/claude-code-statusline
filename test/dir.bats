#!/usr/bin/env bats

load 'helpers'

# Run with the working directory set to $1 (it needn't exist)
run_dir() {
  run_sl "Opus 4.6" 25 "$TEST_SID" 60000 5000 3000 "$1"
}

@test "dir: off by default" {
  run run_dir /work/my-project
  [ "$(plain)" = "✦ Opus 4.6  █░░░░ 25%" ]
}

@test "dir: shows the working directory's folder name" {
  CLAUDE_STATUSLINE_SHOW=dir run run_dir /work/my-project
  [ "$(plain)" = "▸ my-project  ✦ Opus 4.6  █░░░░ 25%" ]
  CLAUDE_STATUSLINE_SHOW=dir run run_dir /work/my-project/
  [ "$(plain)" = "▸ my-project  ✦ Opus 4.6  █░░░░ 25%" ]
}

@test "dir: shows ~ at home, and the folder name below it" {
  HOME=/home/someone CLAUDE_STATUSLINE_SHOW=dir run run_dir /home/someone
  [ "$(plain)" = "▸ ~  ✦ Opus 4.6  █░░░░ 25%" ]
  HOME=/home/someone CLAUDE_STATUSLINE_SHOW=dir run run_dir /home/someone/code
  [ "$(plain)" = "▸ code  ✦ Opus 4.6  █░░░░ 25%" ]
}

@test "dir: the root directory and an empty cwd show nothing" {
  CLAUDE_STATUSLINE_SHOW=dir run run_dir /
  [ "$status" -eq 0 ]
  [ "$(plain)" = "✦ Opus 4.6  █░░░░ 25%" ]
  CLAUDE_STATUSLINE_SHOW=dir run run_dir ""
  [ "$(plain)" = "✦ Opus 4.6  █░░░░ 25%" ]
}

@test "dir: follows the session name and leads the branch" {
  make_registry "$TEST_SID" extension-69
  make_git_repo
  CLAUDE_STATUSLINE_SHOW=session,dir run run_dir "$TEST_GIT_REPO"
  [ "$(plain)" = "⌂ extension-69  ▸ $(basename "$TEST_GIT_REPO")  ⌥ main  ✦ Opus 4.6  █░░░░ 25%" ]
}

@test "dir: a long name is middle-truncated" {
  CLAUDE_STATUSLINE_SHOW=dir run run_dir /work/abcdefghijklmnopqrstuvwxyz
  [ "$(plain)" = "▸ abcdefghi…rstuvwxyz  ✦ Opus 4.6  █░░░░ 25%" ]
}

@test "dir: control characters in the name are dropped" {
  CLAUDE_STATUSLINE_SHOW=dir run run_dir "$(printf '/work/a\033[31mb')"
  [[ "$output" != *$'\033[31m'b* ]] || false
  [ "$(plain)" = "▸ a[31mb  ✦ Opus 4.6  █░░░░ 25%" ]
}

@test "dir: hidden when also listed in CLAUDE_STATUSLINE_HIDE" {
  CLAUDE_STATUSLINE_SHOW=dir CLAUDE_STATUSLINE_HIDE=dir run run_dir /work/my-project
  [ "$(plain)" = "✦ Opus 4.6  █░░░░ 25%" ]
}
