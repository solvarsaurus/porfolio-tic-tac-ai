<h1 align="center">Tic Tac Toe Cat</h1>

<p align="center">
  <b>Tic-tac-toe in COBOL against a rule-based AI opponent, with a session score.</b>
</p>

<p align="center">
  <img alt="COBOL" src="https://img.shields.io/badge/language-COBOL-005CA5">
  <img alt="GnuCOBOL 3.x" src="https://img.shields.io/badge/compiler-GnuCOBOL%203.x-555555">
</p>

## What this is

A terminal tic-tac-toe game written in COBOL. You play X and always move first. The computer, TIC TAC CAT, plays O. The score for both sides and the draws carries over from game to game until you quit.

## Run it

You need [GnuCOBOL](https://gnucobol.sourceforge.io/) 3.x. The source is free-format, so pass `-free`.

```bash
cobc -x -free TIC_TAC_TOE.cob -o tictactoe
./tictactoe
```

## How to play

Enter your move as two digits, row then column, each from 1 to 3. For example `22` is the centre and `13` is the top-right corner.

```
    1   2   3
1    |   |
   ---|---|---
2    | X |
   ---|---|---
3    |   |
```

The game rejects input that is not exactly two digits, is out of range, or is on a taken square, and asks again. After each game it shows the score and asks whether to play again. Answer `Y` or `N`; any other answer asks again. End of input (Ctrl-D, or the end of a piped file) quits. Each score stops at 99.

## How the AI chooses a move

The AI takes the first rule that gives a move:

1. **Win:** complete a line where O has two.
2. **Block:** fill the last empty square of a line where X has two.
3. **Fork:** take a square that makes two O threats at once.
4. **Block a fork:** take a square after which X cannot make a fork on its next move. If that square makes an O threat, X must block it, so only X's blocking square counts.
5. **Any:** take the first free square.

Rules 3 to 5 try squares in this order: centre, corners (top-left, top-right, bottom-left, bottom-right), then edges. All rules use one table of the eight lines: three rows, three columns and two diagonals.

The AI never loses. `test.sh` proves it: it plays every possible human move at every turn, 521 games in all. The AI wins 368 and draws 153.

## Test

`test.sh` compiles the game and checks end of input, the replay prompt, input checks, the score limit and the never-lose claim. It prints one PASS or FAIL line per check and exits 0 when all pass.

```bash
bash test.sh
```

Without a local GnuCOBOL, run it in a container:

```bash
docker run --rm -v "$PWD":/w debian:trixie-slim bash -c \
  "apt-get update -qq && apt-get install -y -qq gnucobol >/dev/null && cd /w && bash test.sh"
```

## Known issues

- A last move that has no newline after it is ignored at end of input, and the game quits. GnuCOBOL reports end of input for that read.

## Layout

```
TIC_TAC_TOE.cob   the program
test.sh           the checks
LICENSE           MIT licence
```

## License

MIT. See [LICENSE](LICENSE).
