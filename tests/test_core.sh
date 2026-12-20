#!/usr/bin/env bash

# Test harness for core detection/config/modes
# Runs in both Bash 4+ and ZSH
#
# Usage:
#   bash tests/test_core.sh
#   zsh  tests/test_core.sh

# Note: no set -e - tests use functions that return nonzero intentionally

# Determine which shell we're running in
if [[ -n "$ZSH_VERSION" ]]; then
    LACY_SHELL_TYPE="zsh"
    _LACY_ARR_OFFSET=1
elif [[ -n "$BASH_VERSION" ]]; then
    LACY_SHELL_TYPE="bash"
    _LACY_ARR_OFFSET=0
else
    echo "FAIL: Unsupported shell"
    exit 1
fi

echo "Testing Lacy Shell core in: ${LACY_SHELL_TYPE} (${ZSH_VERSION:-}${BASH_VERSION:-})"
echo "================================================================"

# Find repo root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

# Source core modules
source "$REPO_DIR/lib/core/constants.sh"
source "$REPO_DIR/lib/core/detection.sh"
source "$REPO_DIR/lib/core/modes.sh"

# Test counter
PASS=0
FAIL=0

assert_eq() {
    local test_name="$1"
    local expected="$2"
    local actual="$3"

    if [[ "$expected" == "$actual" ]]; then
        PASS=$(( PASS + 1 ))
    else
        echo "  FAIL: $test_name"
        echo "    Expected: $expected"
        echo "    Actual:   $actual"
        FAIL=$(( FAIL + 1 ))
    fi
}

assert_true() {
    local test_name="$1"
    shift
    if "$@"; then
        PASS=$(( PASS + 1 ))
    else
        echo "  FAIL: $test_name (returned false)"
        FAIL=$(( FAIL + 1 ))
    fi
}

assert_false() {
    local test_name="$1"
    shift
    if "$@"; then
        echo "  FAIL: $test_name (returned true)"
        FAIL=$(( FAIL + 1 ))
    else
        PASS=$(( PASS + 1 ))
    fi
}

# ============================================================================
# Detection Tests
# ============================================================================

echo ""
echo "--- Detection: classify_input ---"

LACY_SHELL_CURRENT_MODE="auto"

# Basic commands → shell
assert_eq "ls -la → shell" "shell" "$(lacy_shell_classify_input 'ls -la')"
assert_eq "git status → shell" "shell" "$(lacy_shell_classify_input 'git status')"
assert_eq "cd /home → shell" "shell" "$(lacy_shell_classify_input 'cd /home')"
assert_eq "npm install → shell" "shell" "$(lacy_shell_classify_input 'npm install')"
assert_eq "pwd → shell" "shell" "$(lacy_shell_classify_input 'pwd')"

# Natural language → agent
assert_eq "what files → agent" "agent" "$(lacy_shell_classify_input 'what files')"
assert_eq "fix the bug → agent" "agent" "$(lacy_shell_classify_input 'fix the bug')"
assert_eq "hello there → agent" "agent" "$(lacy_shell_classify_input 'hello there')"

# Agent words - single-word conversational
assert_eq "perfect → agent" "agent" "$(lacy_shell_classify_input 'perfect')"
assert_eq "yes → agent" "agent" "$(lacy_shell_classify_input 'yes')"
assert_eq "sure → agent" "agent" "$(lacy_shell_classify_input 'sure')"
assert_eq "thanks → agent" "agent" "$(lacy_shell_classify_input 'thanks')"
assert_eq "ok → agent" "agent" "$(lacy_shell_classify_input 'ok')"
assert_eq "great → agent" "agent" "$(lacy_shell_classify_input 'great')"
assert_eq "cool → agent" "agent" "$(lacy_shell_classify_input 'cool')"
assert_eq "nice → agent" "agent" "$(lacy_shell_classify_input 'nice')"
assert_eq "awesome → agent" "agent" "$(lacy_shell_classify_input 'awesome')"
assert_eq "lgtm → agent" "agent" "$(lacy_shell_classify_input 'lgtm')"
assert_eq "help → shell (real builtin)" "shell" "$(lacy_shell_classify_input 'help')"
assert_eq "stop → agent" "agent" "$(lacy_shell_classify_input 'stop')"
assert_eq "why → agent" "agent" "$(lacy_shell_classify_input 'why')"
assert_eq "how → agent" "agent" "$(lacy_shell_classify_input 'how')"
assert_eq "no → agent" "agent" "$(lacy_shell_classify_input 'no')"
assert_eq "nope → agent" "agent" "$(lacy_shell_classify_input 'nope')"

# New agent words - affirmations/reactions
assert_eq "gotcha → agent" "agent" "$(lacy_shell_classify_input 'gotcha')"
assert_eq "roger → agent" "agent" "$(lacy_shell_classify_input 'roger')"
assert_eq "understood → agent" "agent" "$(lacy_shell_classify_input 'understood')"
assert_eq "kudos → agent" "agent" "$(lacy_shell_classify_input 'kudos')"
assert_eq "noice → agent" "agent" "$(lacy_shell_classify_input 'noice')"

# New agent words - conversational/reactions
assert_eq "sheesh → agent" "agent" "$(lacy_shell_classify_input 'sheesh')"
assert_eq "oof → agent" "agent" "$(lacy_shell_classify_input 'oof')"
assert_eq "meh → agent" "agent" "$(lacy_shell_classify_input 'meh')"
assert_eq "duh → agent" "agent" "$(lacy_shell_classify_input 'duh')"
assert_eq "bummer → agent" "agent" "$(lacy_shell_classify_input 'bummer')"

# New agent words - internet/chat shorthand
assert_eq "lol → agent" "agent" "$(lacy_shell_classify_input 'lol')"
assert_eq "omg → agent" "agent" "$(lacy_shell_classify_input 'omg')"
assert_eq "idk → agent" "agent" "$(lacy_shell_classify_input 'idk')"
assert_eq "btw → agent" "agent" "$(lacy_shell_classify_input 'btw')"
assert_eq "tbh → agent" "agent" "$(lacy_shell_classify_input 'tbh')"
assert_eq "fyi → agent" "agent" "$(lacy_shell_classify_input 'fyi')"

# New agent words - programming verbs
assert_eq "debug → agent" "agent" "$(lacy_shell_classify_input 'debug')"
assert_eq "deploy → agent" "agent" "$(lacy_shell_classify_input 'deploy')"
assert_eq "implement → agent" "agent" "$(lacy_shell_classify_input 'implement')"
assert_eq "diagnose → agent" "agent" "$(lacy_shell_classify_input 'diagnose')"
assert_eq "troubleshoot → agent" "agent" "$(lacy_shell_classify_input 'troubleshoot')"
assert_eq "rollback → agent" "agent" "$(lacy_shell_classify_input 'rollback')"

# New agent words - action/intent
assert_eq "suggest → agent" "agent" "$(lacy_shell_classify_input 'suggest')"
assert_eq "recommend → agent" "agent" "$(lacy_shell_classify_input 'recommend')"
assert_eq "imagine → agent" "agent" "$(lacy_shell_classify_input 'imagine')"

# Agent words - with trailing punctuation
assert_eq "why? → agent" "agent" "$(lacy_shell_classify_input 'why?')"
assert_eq "how? → agent" "agent" "$(lacy_shell_classify_input 'how?')"
assert_eq "no! → agent" "agent" "$(lacy_shell_classify_input 'no!')"
assert_eq "yes. → agent" "agent" "$(lacy_shell_classify_input 'yes.')"
assert_eq "sure! → agent" "agent" "$(lacy_shell_classify_input 'sure!')"
assert_eq "do? → agent" "agent" "$(lacy_shell_classify_input 'do?')"

# Agent words - multi-word
assert_eq "what is this → agent" "agent" "$(lacy_shell_classify_input 'what is this')"
assert_eq "yes lets go → agent" "agent" "$(lacy_shell_classify_input 'yes lets go')"
assert_eq "no I dont → agent" "agent" "$(lacy_shell_classify_input 'no I dont want that')"
assert_eq "perfect lets move on → agent" "agent" "$(lacy_shell_classify_input 'perfect lets move on')"
assert_eq "thanks for the help → agent" "agent" "$(lacy_shell_classify_input 'thanks for the help')"

# Inline env var assignments → shell
# Rule 8 routes `VAR=value cmd` to the shell only when `cmd` resolves, so the
# cargo probe needs a cargo on PATH. Stub it: otherwise the assertion tests
# whether the developer has Rust installed, not rule 8 (GH #85).
_assign_saved_PATH="$PATH"
_assign_stub_bin=$(mktemp -d "${TMPDIR:-/tmp}/lacy-test-assign.XXXXXX")
printf '#!/bin/sh\nexit 0\n' > "$_assign_stub_bin/cargo"
chmod +x "$_assign_stub_bin/cargo"
PATH="$_assign_stub_bin:$PATH"
[[ -n "${ZSH_VERSION:-}" ]] && rehash

assert_eq "RUST_LOG=debug cargo run → shell" "shell" "$(lacy_shell_classify_input 'RUST_LOG=debug cargo run')"
assert_eq "FOO=bar node index.js → shell" "shell" "$(lacy_shell_classify_input 'FOO=bar node index.js')"
assert_eq "FOO=bar BAZ=qux node index.js → shell" "shell" "$(lacy_shell_classify_input 'FOO=bar BAZ=qux node index.js')"
assert_eq "CC=gcc make -j4 → shell" "shell" "$(lacy_shell_classify_input 'CC=gcc make -j4')"
assert_eq "FOO=bar (bare assignment, no cmd) → shell" "shell" "$(lacy_shell_classify_input 'FOO=bar')"
assert_eq "FOO=bar nonexistent thing → agent" "agent" "$(lacy_shell_classify_input 'FOO=bar nonexistent_cmd thing')"

PATH="$_assign_saved_PATH"
[[ -n "${ZSH_VERSION:-}" ]] && rehash
command rm -rf "$_assign_stub_bin"

# Single word non-command → shell (typo)
assert_eq "asdfgh → shell" "shell" "$(lacy_shell_classify_input 'asdfgh')"

# Emergency bypass
assert_eq "!rm → shell" "shell" "$(lacy_shell_classify_input '!rm /tmp/test')"

# Leading whitespace
assert_eq "  ls -la → shell" "shell" "$(lacy_shell_classify_input '  ls -la')"
assert_eq "  what files → agent" "agent" "$(lacy_shell_classify_input '  what files')"

# Empty input in auto mode → neutral
assert_eq "empty → neutral" "neutral" "$(lacy_shell_classify_input '')"

# Shell mode: everything → shell
LACY_SHELL_CURRENT_MODE="shell"
assert_eq "shell mode: what → shell" "shell" "$(lacy_shell_classify_input 'what files')"
assert_eq "shell mode: empty → shell" "shell" "$(lacy_shell_classify_input '')"

# Agent mode: everything → agent
LACY_SHELL_CURRENT_MODE="agent"
assert_eq "agent mode: ls → agent" "agent" "$(lacy_shell_classify_input 'ls -la')"
assert_eq "agent mode: empty → agent" "agent" "$(lacy_shell_classify_input '')"

LACY_SHELL_CURRENT_MODE="auto"

# ============================================================================
# Reserved Words Tests (Layer 1)
# ============================================================================

echo ""
echo "--- Detection: reserved words → agent ---"

LACY_SHELL_CURRENT_MODE="auto"

assert_eq "do question → agent" "agent" "$(lacy_shell_classify_input 'do We already have a way to uninstall?')"
assert_eq "done with this → agent" "agent" "$(lacy_shell_classify_input 'done with this task')"
assert_eq "then what → agent" "agent" "$(lacy_shell_classify_input 'then what happens next')"
assert_eq "else something → agent" "agent" "$(lacy_shell_classify_input 'else something')"
assert_eq "in the codebase → agent" "agent" "$(lacy_shell_classify_input 'in the codebase')"
assert_eq "select all users → agent" "agent" "$(lacy_shell_classify_input 'select all users')"
# `function` is no longer reserved: it opens a real definition one-liner
assert_eq "function of module → shell (function not reserved)" "shell" "$(lacy_shell_classify_input 'function of this module')"

# ============================================================================
# Shell-syntax misroute fixes (audit 2026-09)
# ============================================================================

echo ""
echo "--- Detection: shell syntax first tokens → shell ---"

LACY_SHELL_CURRENT_MODE="auto"

# a) path-shaped or redirect-first tokens
assert_eq "./nonexistent.sh --flag → shell" "shell" "$(lacy_shell_classify_input './nonexistent.sh --flag')"
assert_eq "~/bin/nonexistent arg → shell" "shell" "$(lacy_shell_classify_input '~/bin/nonexistent arg')"
assert_eq "/usr/bin/nonexistent arg → shell" "shell" "$(lacy_shell_classify_input '/usr/bin/nonexistent arg')"
assert_eq "\\ls -la → shell" "shell" "$(lacy_shell_classify_input '\ls -la')"
assert_eq "< file cat → shell" "shell" "$(lacy_shell_classify_input '< file cat')"
assert_eq "<<< here cat → shell" "shell" "$(lacy_shell_classify_input '<<< "here" cat')"
assert_eq "> out ls → shell" "shell" "$(lacy_shell_classify_input '> out ls')"
assert_eq "2>/dev/null ls → shell" "shell" "$(lacy_shell_classify_input '2>/dev/null ls')"
assert_eq "&>log ls → shell" "shell" "$(lacy_shell_classify_input '&>log ls')"
assert_eq "(cd /tmp && ls) → shell" "shell" "$(lacy_shell_classify_input '(cd /tmp && ls)')"

# b) compound keywords that open real one-liners
assert_eq "[[ -f x ]] && echo yes → shell" "shell" "$(lacy_shell_classify_input '[[ -f x ]] && echo yes')"
assert_eq "{ ls; } > out → shell" "shell" "$(lacy_shell_classify_input '{ ls; } > out')"
assert_eq "function foo() { :; } → shell" "shell" "$(lacy_shell_classify_input 'function foo() { :; }')"
assert_eq "coproc cat → shell" "shell" "$(lacy_shell_classify_input 'coproc cat')"

# c) env-prefix parsing
assert_eq "FOO=\"a b\" ls → shell" "shell" "$(lacy_shell_classify_input 'FOO="a b" ls')"
assert_eq "x=\$(ls) && echo hi → shell" "shell" "$(lacy_shell_classify_input 'x=$(ls) && echo hi')"
assert_eq "FOO=1 && ls → shell" "shell" "$(lacy_shell_classify_input 'FOO=1 && ls')"

# d) multi-line buffer: first line decides, whitespace split
assert_eq "ls<nl>echo hi → shell" "shell" "$(lacy_shell_classify_input $'ls\necho hi')"
assert_eq "what is this<nl>ls → agent" "agent" "$(lacy_shell_classify_input $'what is this\nls')"
assert_eq "ls<tab>-la → shell" "shell" "$(lacy_shell_classify_input $'ls\t-la')"

# e) single agent word that the user aliased or defined as a function
alias stop='kill -STOP' 2>/dev/null
alias lint='npm run lint' 2>/dev/null
alias cancel='echo cancel' 2>/dev/null
alias continue='echo continue' 2>/dev/null
render() { :; }
deploy() { :; }
assert_eq "stop (alias) → shell" "shell" "$(lacy_shell_classify_input 'stop')"
assert_eq "lint (alias) → shell" "shell" "$(lacy_shell_classify_input 'lint')"
assert_eq "cancel (alias) → shell" "shell" "$(lacy_shell_classify_input 'cancel')"
assert_eq "continue (alias) → shell" "shell" "$(lacy_shell_classify_input 'continue')"
assert_eq "render (function) → shell" "shell" "$(lacy_shell_classify_input 'render')"
assert_eq "deploy (function) → shell" "shell" "$(lacy_shell_classify_input 'deploy')"
assert_eq "stop it please (alias, NL args) → agent" "agent" "$(lacy_shell_classify_input 'stop it please')"
unalias stop lint cancel continue 2>/dev/null
unset -f render deploy
assert_eq "stop (no alias) → agent" "agent" "$(lacy_shell_classify_input 'stop')"

# Contractions: a lone word with an unbalanced quote is speech, and the shell
# would only open a continuation prompt for it
assert_eq "what's → agent" "agent" "$(lacy_shell_classify_input "what's")"
assert_eq "don't → agent" "agent" "$(lacy_shell_classify_input "don't")"
assert_eq "let's → agent" "agent" "$(lacy_shell_classify_input "let's")"
assert_eq "who's → agent" "agent" "$(lacy_shell_classify_input "who's")"
assert_eq "unterminated double quote stays shell" "shell" "$(lacy_shell_classify_input '"hello')"
assert_eq "whats (no quote) → shell" "shell" "$(lacy_shell_classify_input 'whats')"
assert_eq "balanced quotes stay shell" "shell" "$(lacy_shell_classify_input "'ls'")"
assert_eq "what's this → agent" "agent" "$(lacy_shell_classify_input "what's this")"
assert_eq "deploy (no function) → agent" "agent" "$(lacy_shell_classify_input 'deploy')"
# builtins and external commands keep the agent-word behaviour
assert_eq "yes (external cmd) → agent" "agent" "$(lacy_shell_classify_input 'yes')"
assert_eq "what → agent" "agent" "$(lacy_shell_classify_input 'what')"

# f) negation, unterminated quote, comment
assert_eq "! true → shell" "shell" "$(lacy_shell_classify_input '! true')"
assert_eq "\"unterminated → shell" "shell" "$(lacy_shell_classify_input '"unterminated')"
assert_eq "# note → shell" "shell" "$(lacy_shell_classify_input '# note')"

# must still go to agent
assert_eq "what is this → agent (still)" "agent" "$(lacy_shell_classify_input 'what is this')"
assert_eq "yes → agent (still)" "agent" "$(lacy_shell_classify_input 'yes')"
assert_eq "fix the bug → agent (still)" "agent" "$(lacy_shell_classify_input 'fix the bug')"
assert_eq "do we have tests → agent (still)" "agent" "$(lacy_shell_classify_input 'do we have tests')"
assert_eq "in the codebase where is auth → agent (still)" "agent" "$(lacy_shell_classify_input 'in the codebase where is auth')"

# _LACY_CLASSIFY_RESULT mirrors stdout (hot paths read the variable, no fork)
echo ""
echo "--- Detection: _LACY_CLASSIFY_RESULT matches stdout ---"
for _ci in 'ls -la' 'what is this' 'yes' '' '! true' 'FOO=1 && ls'; do
    _cout="$(lacy_shell_classify_input "$_ci")"
    lacy_shell_classify_input "$_ci" >/dev/null
    assert_eq "result var == stdout for '$_ci'" "$_cout" "$_LACY_CLASSIFY_RESULT"
done
LACY_SHELL_CURRENT_MODE="shell"
_cout="$(lacy_shell_classify_input 'what is this')"
lacy_shell_classify_input 'what is this' >/dev/null
assert_eq "result var == stdout (shell mode)" "$_cout" "$_LACY_CLASSIFY_RESULT"
LACY_SHELL_CURRENT_MODE="auto"

# ============================================================================
# NL Markers Tests
# ============================================================================

echo ""
echo "--- Detection: has_nl_markers ---"

assert_true "kill the process on localhost" lacy_shell_has_nl_markers "kill the process on localhost:3000"
assert_true "make the tests pass" lacy_shell_has_nl_markers "make the tests pass"
assert_true "go ahead and fix it" lacy_shell_has_nl_markers "go ahead and fix it"
assert_true "find out how auth works" lacy_shell_has_nl_markers "find out how auth works"
assert_true "find the file" lacy_shell_has_nl_markers "find the file"
assert_true "go ahead" lacy_shell_has_nl_markers "go ahead"
assert_true "kill -9 my baby (my is NL)" lacy_shell_has_nl_markers "kill -9 my baby"
assert_false "kill -9 (no bare words)" lacy_shell_has_nl_markers "kill -9"
assert_false "git push origin main (no NL marker)" lacy_shell_has_nl_markers "git push origin main"
assert_false "echo hello | grep the (has pipe)" lacy_shell_has_nl_markers "echo hello | grep the"

# ============================================================================
# Natural Language Detection Tests (Layer 2)
# ============================================================================

echo ""
echo "--- Detection: detect_natural_language ---"

# Successful commands - no detection
lacy_shell_detect_natural_language "ls -la" "file1" 0
assert_eq "exit 0 → no detect" "1" "$?"

# Non-NL second word - no detection
lacy_shell_detect_natural_language "ls foo" "no such file or directory" 1
assert_eq "non-NL second word → no detect" "1" "$?"

# Parse error with NL second word
lacy_shell_detect_natural_language "do We already have a way to uninstall?" "(eval):1: parse error near do" 1
assert_eq "parse error + NL word → detect" "0" "$?"

# go ahead - unknown command
lacy_shell_detect_natural_language "go ahead and fix it" "go ahead: unknown command" 2
assert_eq "go ahead → detect" "0" "$?"

# make sure - no rule to make target
lacy_shell_detect_natural_language "make sure the tests pass" "make: *** No rule to make target 'sure'.  Stop." 2
assert_eq "make sure → detect" "0" "$?"

# git me - not a git command
lacy_shell_detect_natural_language "git me the latest changes" "git: 'me' is not a git command." 1
assert_eq "git me → detect" "0" "$?"

# find out - unknown primary
lacy_shell_detect_natural_language "find out how the auth works" "find: out: unknown primary or operator" 1
assert_eq "find out → detect" "0" "$?"

# find the file - no such file or directory
lacy_shell_detect_natural_language "find the file" "find: the: No such file or directory" 1
assert_eq "find the file → detect" "0" "$?"

# go ahead - unknown command (2 words)
lacy_shell_detect_natural_language "go ahead" "go ahead: unknown command" 2
assert_eq "go ahead (2 words) → detect" "0" "$?"

# Real command error - no detection
lacy_shell_detect_natural_language "grep -r foo" "grep: warning: recursive search" 1
assert_eq "real grep error → no detect" "1" "$?"

# ============================================================================
# Mode Tests
# ============================================================================

echo ""
echo "--- Modes ---"

LACY_SHELL_MODE_FILE="/tmp/lacy_test_mode_$$"
LACY_SHELL_DEFAULT_MODE="auto"

lacy_shell_set_mode "shell"
assert_eq "set shell" "shell" "$LACY_SHELL_CURRENT_MODE"

lacy_shell_set_mode "agent"
assert_eq "set agent" "agent" "$LACY_SHELL_CURRENT_MODE"

lacy_shell_set_mode "auto"
assert_eq "set auto" "auto" "$LACY_SHELL_CURRENT_MODE"

# Toggle: auto → shell → agent → auto
lacy_shell_toggle_mode
assert_eq "toggle auto→shell" "shell" "$LACY_SHELL_CURRENT_MODE"
lacy_shell_toggle_mode
assert_eq "toggle shell→agent" "agent" "$LACY_SHELL_CURRENT_MODE"
lacy_shell_toggle_mode
assert_eq "toggle agent→auto" "auto" "$LACY_SHELL_CURRENT_MODE"

# Mode description
assert_eq "desc shell" "Normal shell execution" "$(lacy_mode_description 'shell')"
assert_eq "desc agent" "All input goes to the AI agent" "$(lacy_mode_description 'agent')"

# Cleanup
rm -f "$LACY_SHELL_MODE_FILE"

# ============================================================================
# Helpers Tests
# ============================================================================

echo ""
echo "--- Helpers ---"

# _lacy_lowercase
assert_eq "lowercase HELLO" "hello" "$(_lacy_lowercase 'HELLO')"
assert_eq "lowercase MiXeD" "mixed" "$(_lacy_lowercase 'MiXeD')"

# _lacy_in_list
assert_true "in_list found" _lacy_in_list "b" "a" "b" "c"
assert_false "in_list not found" _lacy_in_list "d" "a" "b" "c"

# Tool cmd lookup
source "$REPO_DIR/lib/core/mcp.sh"
assert_eq "tool cmd lash" "lash run -c" "$(lacy_tool_cmd 'lash')"
assert_eq "tool cmd claude" "claude -p" "$(lacy_tool_cmd 'claude')"
assert_eq "tool cmd hermes" "hermes chat -q" "$(lacy_tool_cmd 'hermes')"
assert_eq "tool cmd unknown" "" "$(lacy_tool_cmd 'unknown')"

# Hermes in LACY_TOOL_LIST
assert_true "hermes in tool list" _lacy_in_list "hermes" "${LACY_TOOL_LIST[@]}"

# Hermes resume command
source "$REPO_DIR/lib/core/preheat.sh"
assert_eq "hermes resume cmd" "hermes --continue" "$(lacy_resume_cmd 'hermes')"

# ============================================================================
# Telemetry JSON Escaping Tests
# ============================================================================

echo ""
echo "--- Telemetry: JSON escape ---"

source "$REPO_DIR/lib/core/telemetry.sh" 2>/dev/null || true

assert_eq "escape plain" "hello" "$(_lacy_json_escape_str 'hello')"
assert_eq "escape double quote" 'say \"hi\"' "$(_lacy_json_escape_str 'say "hi"')"
assert_eq "escape backslash" 'a\\b' "$(_lacy_json_escape_str 'a\b')"
assert_eq "escape newline" 'line1\nline2' "$(_lacy_json_escape_str $'line1\nline2')"
assert_eq "escape tab" 'a\tb' "$(_lacy_json_escape_str $'a\tb')"
assert_eq "escape combo" 'q\"\\n' "$(_lacy_json_escape_str 'q"\n')"

# ============================================================================
# Context Tests
# ============================================================================

echo ""
echo "--- Context: delta-based query context ---"

source "$REPO_DIR/lib/core/context.sh"

# Helper: check if string contains substring
_str_contains() { [[ "$1" == *"$2"* ]]; }
_str_not_contains() { [[ "$1" != *"$2"* ]]; }

# Reset to known state
_lacy_ctx_reset

# First query - should include cwd (differs from empty string)
_lacy_build_query_context "hello"
result="$_LACY_CTX_RESULT"
assert_true "first query includes cwd" _str_contains "$result" "[cwd: "
assert_true "first query includes query" _str_contains "$result" "hello"

# Second query, nothing changed - bare query
_lacy_build_query_context "hello again"
result="$_LACY_CTX_RESULT"
assert_eq "no-change → bare query" "hello again" "$result"

# Mark a command and trigger precmd
_lacy_ctx_mark_command "npm test"
_lacy_ctx_on_precmd 1

# Query should include exit code and recent command
_lacy_build_query_context "why did that fail"
result="$_LACY_CTX_RESULT"
assert_true "exit code included" _str_contains "$result" "[exit: 1]"
assert_true "recent cmd included" _str_contains "$result" "[recent: npm test]"
assert_true "query at end" _str_contains "$result" "why did that fail"

# After building context, counters reset - next query should be bare
_lacy_build_query_context "explain more"
result="$_LACY_CTX_RESULT"
assert_eq "after reset → bare query" "explain more" "$result"

# Multiple commands between queries
_lacy_ctx_mark_command "ls -la"
_lacy_ctx_on_precmd 0
_lacy_ctx_mark_command "cd /tmp"
_lacy_ctx_on_precmd 0
_lacy_ctx_mark_command "git status"
_lacy_ctx_on_precmd 0

_lacy_build_query_context "what happened"
result="$_LACY_CTX_RESULT"
assert_true "multiple cmds use pipe separator" _str_contains "$result" "ls -la | cd /tmp | git status"
# Exit code 0 should NOT be included
assert_true "exit 0 not included" _str_not_contains "$result" "[exit:"

# Reset clears state - forces full context on next query
_lacy_ctx_reset
_lacy_build_query_context "hello after reset"
result="$_LACY_CTX_RESULT"
assert_true "after reset includes cwd" _str_contains "$result" "[cwd: "

# Exit code only included when commands ran
_lacy_ctx_reset
# Simulate: no commands ran, but _LACY_CTX_LAST_EXIT_CODE might be stale
_LACY_CTX_LAST_EXIT_CODE=1
_LACY_CTX_CMDS_SINCE_QUERY=0
_lacy_build_query_context "test stale exit"
result="$_LACY_CTX_RESULT"
# Should NOT include exit code since no commands ran
assert_true "stale exit code not included" _str_not_contains "$result" "[exit:"

# Command buffer cap at max
_lacy_ctx_reset
# Burn through the first-query cwd delta
_lacy_build_query_context "burn"
for i in $(seq 1 15); do
    _lacy_ctx_mark_command "cmd$i"
    _lacy_ctx_on_precmd 0
done
_lacy_build_query_context "check buffer cap"
result="$_LACY_CTX_RESULT"
# Should contain cmd6 through cmd15 (last 10), not cmd1-cmd5
assert_true "old cmds trimmed (cmd5)" _str_not_contains "$result" "cmd5 |"
assert_true "recent cmds kept" _str_contains "$result" "cmd15"

# Detached HEAD - should show short hash, not literal "HEAD"
_lacy_ctx_reset
# Burn first-query delta
_lacy_build_query_context "burn"
# Simulate detached HEAD by checking the function handles it
# (Can't easily detach HEAD in test, but verify the branch name is never "HEAD")
_current_branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null)
if [[ "$_current_branch" != "HEAD" ]]; then
    # Normal branch - git context should contain branch name
    _lacy_ctx_reset
    _lacy_build_query_context "test git"
    result="$_LACY_CTX_RESULT"
    assert_true "git branch in context" _str_contains "$result" "[git: $_current_branch]"
fi

# ============================================================================
# Terminal Output Context Tests
# ============================================================================

echo ""
echo "--- Context: terminal output capture ---"

# Save original state
_saved_capture_cmd="$_LACY_CTX_TERMINAL_CAPTURE_CMD"
_saved_output_enabled="$_LACY_CTX_OUTPUT_ENABLED"

# In test environment, no terminal emulator API is available
assert_eq "no capture cmd in test env" "" "$_saved_capture_cmd"

# Without capture cmd, no output block in context
_LACY_CTX_TERMINAL_CAPTURE_CMD=""
_LACY_CTX_OUTPUT_ENABLED=true
_lacy_ctx_reset
_lacy_ctx_mark_command "npm test"
_lacy_ctx_on_precmd 1
_lacy_build_query_context "why fail"
result="$_LACY_CTX_RESULT"
assert_true "no output block without capture" _str_not_contains "$result" "[terminal-output]"

# Simulate capture by setting the variable to echo
_LACY_CTX_TERMINAL_CAPTURE_CMD="echo 'Error: test failed'"
_LACY_CTX_OUTPUT_ENABLED=true
_lacy_ctx_reset
# Burn cwd delta
_lacy_build_query_context "burn"
_lacy_ctx_mark_command "npm test"
_lacy_ctx_on_precmd 1
_lacy_build_query_context "why fail"
result="$_LACY_CTX_RESULT"
assert_true "output block present with capture" _str_contains "$result" "[terminal-output]"
assert_true "output content present" _str_contains "$result" "Error: test failed"
assert_true "output block closed" _str_contains "$result" "[/terminal-output]"

# Disabled via config
_LACY_CTX_OUTPUT_ENABLED=false
_lacy_ctx_mark_command "npm test"
_lacy_ctx_on_precmd 1
_lacy_build_query_context "why fail disabled"
result="$_LACY_CTX_RESULT"
assert_true "no output when disabled" _str_not_contains "$result" "[terminal-output]"

# No capture when no commands ran
_LACY_CTX_OUTPUT_ENABLED=true
_LACY_CTX_TERMINAL_CAPTURE_CMD="echo 'should not appear'"
_lacy_ctx_reset
_lacy_build_query_context "burn"
_lacy_build_query_context "no commands ran"
result="$_LACY_CTX_RESULT"
assert_true "no output when no commands ran" _str_not_contains "$result" "[terminal-output]"

# Off switches (GH #97). Drive them through a real config file.
source "$REPO_DIR/lib/core/config.sh"
_lacy_test_ctx_with_config() {
    local saved_cfg="$LACY_SHELL_CONFIG_FILE" tmp
    tmp=$(mktemp "${TMPDIR:-/tmp}/lacy-test-ctx.XXXXXX")
    printf 'context:\n' > "$tmp"
    local kv
    for kv in "$@"; do printf '  %s\n' "$kv" >> "$tmp"; done
    LACY_SHELL_CONFIG_FILE="$tmp"
    lacy_shell_load_config >/dev/null 2>&1
    LACY_SHELL_CONFIG_FILE="$saved_cfg"
    command rm -f "$tmp"
    _LACY_CTX_TERMINAL_CAPTURE_CMD="echo 'SCREEN-TEXT'"
    _lacy_ctx_reset
    _lacy_ctx_mark_command "false --flag"
    _lacy_ctx_on_precmd 3
    # Run inside the repo so there is always a branch to report
    local saved_pwd="$PWD"
    cd "$_lacy_test_ctx_repo" || return
    _lacy_build_query_context "q"
    cd "$saved_pwd" || return
    result="$_LACY_CTX_RESULT"
}
_lacy_test_ctx_repo=$(mktemp -d "${TMPDIR:-/tmp}/lacy-test-repo.XXXXXX")
git -C "$_lacy_test_ctx_repo" init -q
git -C "$_lacy_test_ctx_repo" -c user.name=t -c user.email=t@example.invalid \
    -c commit.gpgsign=false -c core.hooksPath=/dev/null commit -q --allow-empty -m init

_lacy_test_ctx_with_config
for _item in "[cwd: " "[git: " "[exit: 3]" "[recent: false --flag]" "SCREEN-TEXT"; do
    assert_true "default sends ${_item}" _str_contains "$result" "$_item"
done

for _pair in "cwd|[cwd: " "git|[git: " "exit_code|[exit: " "commands|[recent: " "output|[terminal-output]"; do
    _off="${_pair%%|*}"
    _lacy_test_ctx_with_config "${_off}: false"
    for _other in "cwd|[cwd: " "git|[git: " "exit_code|[exit: " "commands|[recent: " "output|[terminal-output]"; do
        if [[ "${_other%%|*}" == "$_off" ]]; then
            assert_true "context.${_off}: false drops it" _str_not_contains "$result" "${_other#*|}"
        else
            assert_true "context.${_off}: false keeps ${_other%%|*}" _str_contains "$result" "${_other#*|}"
        fi
    done
done

_lacy_test_ctx_with_config "enabled: false"
assert_eq "context.enabled: false sends the bare question" "q" "$result"
_lacy_test_ctx_with_config "enabled: off" "cwd: true" "output: true"
assert_eq "context.enabled overrides item switches" "q" "$result"

_lacy_test_ctx_with_config
assert_true "reload restores defaults" _str_contains "$result" "[cwd: "

command rm -rf "$_lacy_test_ctx_repo"
unset -f _lacy_test_ctx_with_config

# JSON escape helper
assert_eq "json escape newlines" 'hello\nworld' "$(_lacy_json_escape_str $'hello\nworld')"
assert_eq "json escape quotes" 'say \"hi\"' "$(_lacy_json_escape_str 'say "hi"')"
assert_eq "json escape backslash" 'path\\to' "$(_lacy_json_escape_str 'path\to')"

# --- Terminal detection priority tests ---
echo ""
echo "--- Context: terminal detection ---"

# Save env vars we'll be modifying
_saved_TMUX="${TMUX:-}"
_saved_STY="${STY:-}"
_saved_TERM_PROGRAM="${TERM_PROGRAM:-}"

# Clean slate for detection tests
unset TMUX STY TERM_PROGRAM 2>/dev/null

# Detection requires the tmux and screen binaries; CI runners may lack them.
_saved_PATH="$PATH"
_stub_bin=$(mktemp -d "${TMPDIR:-/tmp}/lacy-test-stubs.XXXXXX")
printf '#!/bin/sh\nexit 0\n' > "$_stub_bin/tmux"
printf '#!/bin/sh\nexit 0\n' > "$_stub_bin/screen"
chmod +x "$_stub_bin/tmux" "$_stub_bin/screen"
PATH="$_stub_bin:$PATH"
[[ -n "${ZSH_VERSION:-}" ]] && rehash

# tmux detection: set TMUX, verify capture command
TMUX="/tmp/tmux-test/default,12345,0"
_lacy_ctx_detect_terminal
assert_eq "tmux detected" "tmux capture-pane -p" "$_LACY_CTX_TERMINAL_CAPTURE_CMD"
unset TMUX

# screen detection: set STY, verify helper function
STY="12345.pts-0.host"
_lacy_ctx_detect_terminal
assert_eq "screen detected" "_lacy_ctx_screen_capture" "$_LACY_CTX_TERMINAL_CAPTURE_CMD"
unset STY

# tmux takes priority over screen
TMUX="/tmp/tmux-test/default,12345,0"
STY="12345.pts-0.host"
_lacy_ctx_detect_terminal
assert_eq "tmux beats screen" "tmux capture-pane -p" "$_LACY_CTX_TERMINAL_CAPTURE_CMD"
unset TMUX STY

PATH="$_saved_PATH"
[[ -n "${ZSH_VERSION:-}" ]] && rehash
command rm -rf "$_stub_bin"

# No env vars set -> no capture (in test env without real terminals)
_lacy_ctx_detect_terminal
assert_eq "no terminal no capture" "" "$_LACY_CTX_TERMINAL_CAPTURE_CMD"

# macOS iTerm2 detection (only runs on Darwin)
if [[ "$(uname -s 2>/dev/null)" == "Darwin" ]]; then
    TERM_PROGRAM="iTerm.app"
    _lacy_ctx_detect_terminal
    assert_eq "iterm2 detected" "_lacy_ctx_iterm2_capture" "$_LACY_CTX_TERMINAL_CAPTURE_CMD"
    unset TERM_PROGRAM

    TERM_PROGRAM="Apple_Terminal"
    _lacy_ctx_detect_terminal
    assert_eq "terminal.app detected" "_lacy_ctx_terminal_app_capture" "$_LACY_CTX_TERMINAL_CAPTURE_CMD"
    unset TERM_PROGRAM
fi

# Capture via helper function works (simulate with a test function)
_lacy_test_capture_func() { echo "captured via function"; }
_LACY_CTX_TERMINAL_CAPTURE_CMD="_lacy_test_capture_func"
_LACY_CTX_OUTPUT_ENABLED=true
_lacy_ctx_reset
_lacy_build_query_context "burn"
_lacy_ctx_mark_command "make build"
_lacy_ctx_on_precmd 1
_lacy_build_query_context "what happened"
result="$_LACY_CTX_RESULT"
assert_true "function-based capture works" _str_contains "$result" "captured via function"
assert_true "function capture has block" _str_contains "$result" "[terminal-output]"
unset -f _lacy_test_capture_func

# Restore env vars
TMUX="$_saved_TMUX"; [[ -z "$TMUX" ]] && unset TMUX 2>/dev/null
STY="$_saved_STY"; [[ -z "$STY" ]] && unset STY 2>/dev/null
TERM_PROGRAM="$_saved_TERM_PROGRAM"; [[ -z "$TERM_PROGRAM" ]] && unset TERM_PROGRAM 2>/dev/null

# Restore original state
_LACY_CTX_TERMINAL_CAPTURE_CMD="$_saved_capture_cmd"
_LACY_CTX_OUTPUT_ENABLED="$_saved_output_enabled"

# ============================================================================
# Palette legibility
# ============================================================================
# LAC-4795: the dim gray was 238 (#444444), which is 1.4:1 against a One Dark
# background. Everything Lacy dims was drawn correctly and could not be read.
# Guard the floor rather than the value, so the palette can still be tuned.

echo ""
echo "--- Colors: dim gray stays readable ---"

# WCAG contrast of LACY_COLOR_NEUTRAL against a background, x100.
# Indices 232-255 are the gray ramp: level = 8 + 10 * (index - 232).
_contrast_x100() {
    awk -v idx="$1" -v bg="$2" 'BEGIN {
        lev = (idx >= 232 && idx <= 255) ? 8 + 10 * (idx - 232) : -1
        if (lev < 0) { print -1; exit }
        split(lev " " bg, v)
        for (i = 1; i <= 2; i++) {
            c = v[i] / 255
            l[i] = (c <= 0.04045) ? c / 12.92 : exp(2.4 * log((c + 0.055) / 1.055))
        }
        hi = (l[1] > l[2]) ? l[1] : l[2]
        lo = (l[1] > l[2]) ? l[2] : l[1]
        printf "%d", ((hi + 0.05) / (lo + 0.05)) * 100
    }'
}

assert_eq "dim gray is on the 256-colour gray ramp" "yes" \
    "$( [[ "$LACY_COLOR_NEUTRAL" -ge 232 && "$LACY_COLOR_NEUTRAL" -le 255 ]] && echo yes || echo no )"

# 3:1 is the WCAG floor for text that is deliberately de-emphasised. Checked
# against the darkest and lightest backgrounds a terminal realistically uses.
for _bg_name in "black:0" "one-dark:40" "white:255"; do
    _bg_level="${_bg_name##*:}"
    _cr=$(_contrast_x100 "$LACY_COLOR_NEUTRAL" "$_bg_level")
    assert_eq "dim gray clears 3:1 on ${_bg_name%%:*} (got ${_cr}/100)" "yes" \
        "$( [[ "$_cr" -ge 300 ]] && echo yes || echo no )"
done
unset _bg_name _bg_level _cr

# ============================================================================
# Results
# ============================================================================

echo ""
echo "================================================================"
echo "Results: ${PASS} passed, ${FAIL} failed"

if [[ $FAIL -gt 0 ]]; then
    echo "FAILED"
    exit 1
else
    echo "ALL TESTS PASSED"
    exit 0
fi
