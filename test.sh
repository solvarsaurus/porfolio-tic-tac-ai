#!/usr/bin/env bash
# Tests for TIC_TAC_TOE.cob. Needs GnuCOBOL 3.x (cobc) and coreutils timeout.
# Run: bash test.sh    Exit code 0 = all checks pass.
set -u
cd "$(dirname "$0")"
BIN=$(mktemp -d)/tictactoe
cobc -x -free TIC_TAC_TOE.cob -o "$BIN" || { echo "FAIL: compile"; exit 1; }

pass=0 fail=0
check() { if [ "$2" = yes ]; then pass=$((pass+1)); echo "PASS: $1"; else fail=$((fail+1)); echo "FAIL: $1"; fi; }
# Feed $1 (printf format) to the game. A game that loops is cut off after 5 s or 50000 lines.
play() { printf "$1" | timeout 5 "$BIN" 2>/dev/null | head -n 50000; }
has() { grep -qF -- "$2" <<<"$1" && echo yes || echo no; }
# The game 22,33,31 has exactly 3 move prompts. A 4th prompt means a second game started.
one_game() { [ "$(grep -o 'ENTER ROW' <<<"$1" | wc -l)" = 3 ] && echo yes || echo no; }
ends_clean() { [ "$(tail -n 1 <<<"$1")" = "THANKS FOR PLAYING TIC TAC TOE CAT. MEOW!" ] && echo yes || echo no; }

# 1. End of input in the middle of a game ends the program.
out=$(play '22\n')
check "EOF during a game stops the program" "$(ends_clean "$out")"

# 2. End of input at the replay prompt ends the program after one game.
out=$(play '22\n33\n31\n')
check "EOF at the replay prompt stops the program" "$(ends_clean "$out")"
check "EOF at the replay prompt does not start a second game" "$(one_game "$out")"

# 3. The replay prompt accepts only Y or N.
out=$(play '22\n33\n31\n21\nN\n')
check "replay prompt rejects '21'" "$(has "$out" 'PLEASE ENTER Y OR N.')"
check "replay prompt: '21' does not start a second game" "$(one_game "$out")"
check "replay prompt: N quits" "$(ends_clean "$out")"

# 4. A move with extra characters is rejected, not cut to two digits.
out=$(play '123\n')
check "input '123' leaves the board empty" "$(grep -qE '^[123]  .*X' <<<"$out" && echo no || echo yes)"

# 5. The score stops at 99 and does not wrap to 00. 22,33,31 is an AI win.
out=$(play "$(for i in $(seq 99); do printf '22\\n33\\n31\\nY\\n'; done)22\\n33\\n31\\nN\\n")
check "AI score after 100 wins shows 99" "$( [ "$(grep 'TIC TAC CAT (O)' <<<"$out" | tail -n 1)" = '| TIC TAC CAT (O) : 99' ] && echo yes || echo no)"

# 6. The AI never loses. Play every human move at every turn (the human moves first).
# Each run feeds the moves so far and ends the input. The last board printed is the
# board after the AI reply, so its empty squares are the next human choices.
games=0 wins=0 draws=0 losses=0
explore() {
    local out cells c
    out=$(printf '%s' "$1" | timeout 5 "$BIN" 2>/dev/null | head -n 50000)
    case $out in
        *"WINNER: X"*) games=$((games+1)); losses=$((losses+1)); echo "  AI LOST:" $1; return ;;
        *"WINNER: O"*) games=$((games+1)); wins=$((wins+1)); return ;;
        *"GAME DRAW"*) games=$((games+1)); draws=$((draws+1)); return ;;
    esac
    cells=$(awk '/^[123]  . \| . \| .$/ { r[++n] = $0 }
        END { for (i = 1; i <= 3; i++) for (j = 0; j < 3; j++)
                  if (substr(r[n - 3 + i], 4 + 4 * j, 1) == " ") printf "%d%d ", i, j + 1 }' <<<"$out")
    if [ -z "$cells" ]; then losses=$((losses+1)); echo "  NO RESULT AND NO FREE SQUARE:" $1; return; fi
    for c in $cells; do explore "$1$c"$'\n'; done
}
explore ""
echo "  never-lose: $games games, AI won $wins, draw $draws, AI lost $losses"
check "the AI never loses (all $games games)" "$( [ "$losses" = 0 ] && [ "$games" -gt 0 ] && echo yes || echo no)"

echo "$pass passed, $fail failed"
[ "$fail" = 0 ]
