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

The game rejects input that is not numeric, out of range, or on a taken square, and asks again. After each game it shows the score and asks whether to play again.

## How the AI chooses a move

The AI takes the first rule that gives a move:

1. **Win:** complete a line of three O's.
2. **Block:** fill the last empty square of a line where X has two.
3. **Centre:** take the centre square.
4. **Corner:** take a free corner.
5. **Any:** take the first free square.

Rules 1 and 2 scan all eight lines: three rows, three columns and two diagonals.

## Known issues

These were found in a code review and are being fixed:

- The AI has no rule for forks (two threats at once), so it can be beaten. The moves `11`, `33`, `31`, `21` win for X.
- At the end of input (Ctrl-D, or a pipe that ends) the game keeps asking for a move and never stops.
- At the replay prompt, any answer other than `N` starts a new game.

## Layout

```
TIC_TAC_TOE.cob   the program
```
