#!/usr/bin/env bash

# Lacy Shell Constants: shared across Bash 4+ and ZSH
# Sourced by lib/zsh/init.zsh and lib/bash/init.bash

# === Runtime State ===
LACY_SHELL_ENABLED=true
LACY_SHELL_DEFER_QUIT=false

# === Shell Type (set by entry point before sourcing) ===
# LACY_SHELL_TYPE: "zsh" or "bash"
# _LACY_ARR_OFFSET: 1 for ZSH (1-based), 0 for Bash (0-based)

# === Paths ===
: "${LACY_SHELL_HOME:="${HOME}/.lacy"}"

: "${LACY_SHELL_CONFIG_FILE:="${LACY_SHELL_HOME}/config.yaml"}"

: "${LACY_SHELL_MODE_FILE:="${LACY_SHELL_HOME}/current_mode"}"

: "${LACY_SHELL_CONVERSATION_FILE:="${LACY_SHELL_HOME}/conversation.log"}"

# === Defaults ===
: "${LACY_SHELL_DEFAULT_MODE:="auto"}"

# === Preheat ===
: "${LACY_PREHEAT_EAGER:="false"}"
: "${LACY_PREHEAT_SERVER_PORT:="4096"}"

# === Colors (256-color palette) ===
LACY_COLOR_SHELL=34        # Green - shell commands
LACY_COLOR_AGENT=200       # Magenta - agent queries
LACY_COLOR_AUTO=75         # Blue - auto mode
# Every dim thing Lacy draws uses this one gray: ghost text, hint lines, the
# neutral indicator, table rows, the quit line. 244 is #808080, the only point
# on the 256-colour gray ramp that clears 3:1 against both a light and a dark
# terminal (3.5:1 on One Dark, 5.3:1 on black, 4.0:1 on white). It used to be
# 238 (#444444), which is 1.4:1 on One Dark: drawn, but not readable.
LACY_COLOR_NEUTRAL=244     # Gray - neutral/dim
LACY_COLOR_SHIMMER=(255 219 213 200 141)  # Spinner shimmer gradient

# Most commands an answer lists before it collapses into "… N more". The list
# is there to be read at a glance, not to be a transcript.
LACY_SHOW_COMMANDS_MAX=10

# === Detection ===
# (LACY_HARD_AGENT_INDICATORS removed: replaced by LACY_AGENT_WORDS below)

# Shell reserved words: pass `command -v` but are never valid standalone commands.
# Used by Layer 1 of natural language detection (see docs/NATURAL_LANGUAGE_DETECTION.md).
# Not listed: `{`, `[[`, `function`, `coproc` start real one-liners
# (`{ ls; } > out`, `[[ -f x ]] && ...`, `function f() {...}`, `coproc cat`).
LACY_SHELL_RESERVED_WORDS=("do" "done" "then" "else" "elif" "fi" "esac" "in" "select" "}" "!")

# Agent words: common English words that always route to agent, even as
# single-word input. Some (yes, nice, cancel) exist as real commands but are
# almost never typed standalone intentionally.
# Kept in sync with lash plugin/shell-mode/command-check.ts AGENT_WORDS.
LACY_AGENT_WORDS=(
    # affirmations
    "yes" "yeah" "yep" "yup" "sure" "ok" "okay" "alright"
    "absolutely" "definitely" "certainly" "indeed" "correct" "right" "exactly"
    "perfect" "agreed" "affirmative" "totally" "clearly" "obviously" "lgtm"
    "roger" "understood" "acknowledged" "gotcha"
    # negations
    "no" "nope" "nah" "never" "wrong" "disagree" "nay" "meh"
    # gratitude
    "thanks" "thank" "thx" "ty" "cheers" "appreciated" "kudos" "congrats" "bravo"
    # reactions
    "great" "good" "nice" "cool" "awesome" "amazing" "wonderful" "brilliant"
    "excellent" "fantastic" "sweet" "neat" "beautiful" "gorgeous" "impressive"
    "incredible" "outstanding" "superb" "marvelous" "magnificent" "stellar"
    "phenomenal" "terrific" "splendid" "fine" "solid" "dope" "sick" "fire" "lit" "rad" "legit"
    "noice" "yay" "hooray" "woah"
    # greetings/closings
    "hey" "hi" "hello" "howdy" "sup" "yo" "bye" "goodbye" "cya" "later"
    # conversational
    "please" "sorry" "pardon" "hmm" "huh" "wow" "whoa" "oops" "ugh" "yikes"
    "damn" "dang" "shoot" "welp" "well" "anyway" "anyways" "regardless"
    "meanwhile" "honestly" "basically" "literally" "actually" "really"
    "seriously" "hopefully" "unfortunately" "apparently"
    "supposedly" "probably" "maybe" "perhaps" "possibly"
    "sheesh" "geez" "oof" "ouch" "bummer" "duh"
    # internet/chat shorthand
    "lol" "haha" "heh" "omg" "wtf" "idk" "fyi" "btw" "imho" "imo" "tbh" "pls" "plz"
    # action/intent
    "stop" "hold" "pause" "cancel" "abort" "skip" "continue" "proceed"
    "next" "again" "redo" "undo" "retry"
    "explain" "elaborate" "clarify" "summarize" "describe" "show" "tell"
    "suggest" "recommend" "consider" "imagine" "suppose"
    # question words
    "why" "how" "what" "when" "where" "who" "which" "whom" "whose"
    "can" "could" "would" "should" "will" "shall" "may" "might" "must"
    "does" "did" "is" "are" "was" "were" "has" "have" "had"
    # programming verbs used conversationally (not valid commands on common systems)
    "refactor" "optimize" "scaffold" "debug" "deploy" "implement"
    "migrate" "lint" "render" "integrate" "iterate"
    "diagnose" "troubleshoot" "hotfix" "rollback" "revert"
)

# Natural language markers: common English words unusual as shell arguments.
# Used by has_nl_markers (reroute candidates) and Layer 2 detection.
# Kept in sync with lash plugin/shell-mode/natural-language.ts.
LACY_NL_MARKERS=(
    # articles/determiners
    "a" "an" "the" "this" "that" "these" "those" "my" "our" "your" "its" "their" "his" "her"
    # pronouns
    "i" "we" "you" "it" "they" "me" "us" "him" "them"
    "myself" "yourself" "itself" "ourselves" "themselves"
    # prepositions
    "to" "of" "about" "with" "from" "for" "into" "through" "between" "after" "before"
    "during" "without" "within" "against" "above" "below" "under" "upon" "across"
    "toward" "towards" "beside" "besides" "beyond" "except" "inside" "outside"
    "behind" "near" "among" "along" "around"
    # conjunctions
    "and" "but" "or" "so" "because" "since" "although" "though" "unless" "while"
    "whereas" "whether" "however" "therefore" "moreover" "furthermore"
    "nevertheless" "otherwise" "instead"
    # verbs
    "is" "are" "was" "were" "be" "been" "being" "have" "has" "had" "having"
    "can" "could" "would" "should" "will" "shall" "may" "might" "must" "need" "want"
    "know" "think" "believe" "understand" "remember" "forget" "seem" "appear"
    "look" "feel" "sound" "mean" "try" "keep" "let" "begin" "start" "stop"
    "continue" "happen" "work" "run" "give" "take" "bring" "send" "put" "get"
    "got" "went" "going" "done" "doing" "made" "making"
    # adverbs
    "not" "already" "also" "just" "still" "even" "really" "actually" "probably" "maybe"
    "perhaps" "always" "never" "sometimes" "often" "usually" "only" "very" "too"
    "enough" "quite" "rather" "pretty" "almost" "nearly" "completely" "entirely"
    "definitely" "certainly" "obviously" "clearly" "honestly" "basically" "literally"
    "seriously" "hopefully" "unfortunately" "apparently" "absolutely" "simply" "merely"
    "exactly" "roughly"
    # question words
    "how" "what" "when" "where" "why" "who" "which" "whom" "whose"
    # other common sentence words
    "if" "there" "here" "all" "any" "some" "every" "no" "each"
    "does" "do" "did" "sure" "out" "up" "down" "ahead" "back" "over" "away" "off"
    "on" "now" "then" "again" "once" "twice" "first" "last" "next"
    "new" "old" "same" "other" "another" "both" "either" "neither"
    "much" "many" "more" "most" "less" "least" "few" "several" "own" "such" "whole" "entire"
    # conversational/reactions
    "please" "thanks" "thank" "sorry" "yes" "yeah" "yep" "ok" "okay" "alright"
    "right" "correct" "wrong" "perfect" "great" "good" "nice" "cool" "awesome"
    "amazing" "wonderful" "excellent" "fantastic" "brilliant" "fine"
    "terrible" "horrible" "awful" "bad" "worse" "worst" "better" "best"
    # indefinite pronouns
    "anyone" "someone" "everyone" "anything" "something" "everything"
    "nobody" "nothing" "nowhere" "wherever" "whatever" "whoever" "whenever"
    # common nouns used in conversation
    "way" "thing" "things" "stuff" "part" "place" "point" "fact"
    "issue" "problem" "question" "answer" "idea" "reason" "example"
    "change" "error" "bug" "fix" "feature" "code" "file" "files" "repo" "project" "app" "test" "tests"
)

# Error patterns that suggest the shell tried to interpret natural language.
# Case-insensitive matching. Used by Layer 2 detection.
# Kept in sync with lash plugin/shell-mode/natural-language.ts.
LACY_SHELL_ERROR_PATTERNS=(
    "parse error"
    "syntax error"
    "unexpected token"
    "unexpected end of file"
    "command not found"
    "no such file or directory"
    "invalid option"
    "unrecognized option"
    "illegal option"
    "unknown option"
    "no rule to make target"
    "unknown primary or operator"
    "missing argument to"
    "invalid regular expression"
    "is not a git command"
    "unknown command"
    "no such command"
)

LACY_SHELL_OPERATORS=('|' '&&' '||' ';' '>')

# === Interrupt State (shared by ZSH + Bash keybindings) ===
LACY_SHELL_LAST_INTERRUPT_TIME=0
LACY_SHELL_QUITTING=false
LACY_SHELL_INPUT_TYPE=""

# === UI ===
LACY_INDICATOR_CHAR="▌"
: "${LACY_SPINNER_STYLE:="braille"}"   # braille or ascii
LACY_SPINNER_TEXT='Thinking'

# === Tool List (canonical order for detection and display) ===
LACY_TOOL_LIST=(claude lash opencode gemini codex hermes copilot goose aider)

# === URLs ===
LACY_DOCS_URL="https://lacy.sh/docs"

# === User-Facing Messages ===
LACY_MSG_QUIT="Exiting Lacy Shell..."
LACY_MSG_RECOVERY_TOOL="  Try: tool set <name>    Switch to a different tool"
LACY_MSG_RECOVERY_ASK='       ask "your query"   Send directly to agent'
LACY_MSG_RECOVERY_DOCTOR="       lacy doctor        Diagnose issues"
LACY_MSG_CONVERSATION_CLEARED="Conversation history cleared"
LACY_MSG_NO_CONVERSATION="No conversation history found"

# Mode descriptions
LACY_MSG_MODE_SHELL="SHELL mode - all commands execute directly"
LACY_MSG_MODE_AGENT="AGENT mode - all input goes to AI"
LACY_MSG_MODE_AUTO="AUTO mode - smart detection"
LACY_MSG_MODE_SHELL_SHORT="SHELL mode"
LACY_MSG_MODE_AGENT_SHORT="AGENT mode"
LACY_MSG_MODE_AUTO_SHORT="AUTO mode"

# === Gemini ===
LACY_GEMINI_CONTEXT="[Context: headless mode (-p). Available tools: grep_search, cli_help, read_file. Shell execution (run_shell_command) is NOT available; answer from context instead. cwd: {cwd}]"

# === timing (seconds) ===
LACY_HEALTH_CHECK_TIMEOUT_SYNC=1

LACY_SPINNER_FRAME_DELAY=0.05
LACY_TERMINAL_FLUSH_DELAY=0.02
LACY_HEALTH_CHECK_ATTEMPTS=150  # x LACY_HEALTH_CHECK_INTERVAL = 15s; lash serve needs 2.5-3.5s
LACY_HEALTH_CHECK_INTERVAL=0.1
LACY_SESSION_CREATE_TIMEOUT=10
LACY_SESSION_MESSAGE_TIMEOUT=600
LACY_CTX_CAPTURE_TIMEOUT_TICKS=20  # x 0.1s: budget for an AppleScript screen capture

# === Thresholds ===
LACY_SIGNAL_EXIT_THRESHOLD=128  # Exit codes >= this are signal-based

# === Portable Helpers ===

# A dumb terminal renders escapes as garbage: treat it like NO_COLOR.
# Not exported, so child processes are unaffected.
if [[ "${TERM:-}" == "dumb" && -z "${NO_COLOR:-}" ]]; then NO_COLOR=1; fi

# Print colored text (256-color code). The text is printed as-is: no prompt
# or backslash expansion. With $NO_COLOR set (https://no-color.org) no escape
# sequences are written at all.
# Usage: lacy_print_color <color_code> <text>
lacy_print_color() {
    local color="$1"
    shift
    if [[ -n "${NO_COLOR:-}" ]]; then
        printf '%s\n' "$*"
    else
        printf '\e[38;5;%sm%s\e[0m\n' "$color" "$*"
    fi
}

# Print colored text without trailing newline
# Usage: lacy_print_color_n <color_code> <text>
lacy_print_color_n() {
    local color="$1"
    shift
    if [[ -n "${NO_COLOR:-}" ]]; then
        printf '%s' "$*"
    else
        printf '\e[38;5;%sm%s\e[0m' "$color" "$*"
    fi
}

# Terminal width in columns, for output that has to fit the screen.
#
# $COLUMNS is the width the shell itself tracks and the only source that is
# right here. `tput cols` is not: inside $(...) stdout is a pipe, ncurses then
# reads the window size from stderr, and `2>/dev/null` hides that too, so it
# falls back to terminfo's 80 on every terminal (LAC-8752). stty is asked
# against the terminal directly, for a shell that keeps no COLUMNS.
# Usage: cols=$(lacy_term_cols)
lacy_term_cols() {
    local cols="${COLUMNS:-}"
    if [[ ! "$cols" =~ ^[1-9][0-9]*$ ]]; then
        cols=$(stty size </dev/tty 2>/dev/null | cut -d' ' -f2)
    fi
    [[ "$cols" =~ ^[1-9][0-9]*$ ]] || cols=80
    printf '%s\n' "$cols"
}

# Check if a value is in a list (portable array membership)
# Usage: _lacy_in_list "value" "item1" "item2" ...
_lacy_in_list() {
    local needle="$1"
    shift
    local item
    for item in "$@"; do
        [[ "$item" == "$needle" ]] && return 0
    done
    return 1
}

# Portable lowercase: works in Bash 4+, ZSH, and falls back to tr
# Usage: result=$(_lacy_lowercase "STRING")
_lacy_lowercase() {
    if [[ "$LACY_SHELL_TYPE" == "zsh" ]]; then
        echo "${1:l}"
    elif (( BASH_VERSINFO[0] >= 4 )) 2>/dev/null; then
        echo "${1,,}"
    else
        # Bash 3 fallback (macOS default): only used in test/core contexts
        echo "$1" | tr '[:upper:]' '[:lower:]'
    fi
}

# Portable pipe status: get exit code of first command in pipeline
# Must be called immediately after a pipeline
# Usage: local exit_code=$(_lacy_pipe_status)
_lacy_pipe_status() {
    if [[ "$LACY_SHELL_TYPE" == "zsh" ]]; then
        echo "${pipestatus[1]}"
    else
        echo "${PIPESTATUS[0]}"
    fi
}

# Portable job control off/on
_lacy_jobctl_off() {
    if [[ "$LACY_SHELL_TYPE" == "zsh" ]]; then
        [[ -o monitor ]] && LACY_JOBCTL_WAS_SET=1 || LACY_JOBCTL_WAS_SET=""
        setopt NO_MONITOR 2>/dev/null
    else
        LACY_JOBCTL_WAS_SET=""
        case "$-" in *m*) LACY_JOBCTL_WAS_SET=1 ;; esac
        set +m 2>/dev/null
    fi
}

_lacy_jobctl_on() {
    if [[ -n "$LACY_JOBCTL_WAS_SET" ]]; then
        if [[ "$LACY_SHELL_TYPE" == "zsh" ]]; then
            setopt MONITOR 2>/dev/null
        else
            set -m 2>/dev/null
        fi
        LACY_JOBCTL_WAS_SET=""
    fi
}

# Control bytes JSON strings cannot carry raw: 0x01-0x1f except tab, newline,
# and carriage return (those are escaped below), plus DEL. Includes ESC and BEL,
# which is what screen captures with colors or OSC 8 hyperlinks contain.
_LACY_JSON_STRIP_CHARS=$'\001\002\003\004\005\006\007\010\013\014\016\017\020\021\022\023\024\025\026\027\030\031\032\033\034\035\036\037\177'

# Escape a string for safe JSON embedding: drops stray control bytes, then
# escapes \, ", newline, carriage return, and tab.
# Usage: escaped=$(_lacy_json_escape_str "$value")
_lacy_json_escape_str() {
    local s="$1"
    s="${s//[$_LACY_JSON_STRIP_CHARS]/}"
    s="${s//\\/\\\\}"   # \ → \\
    s="${s//\"/\\\"}"   # " → \"
    s="${s//$'\n'/\\n}" # newline → \n
    s="${s//$'\r'/\\r}" # carriage return → \r
    s="${s//$'\t'/\\t}" # tab → \t
    printf '%s' "$s"
}
