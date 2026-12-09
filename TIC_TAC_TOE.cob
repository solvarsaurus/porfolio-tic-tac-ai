IDENTIFICATION DIVISION.
       PROGRAM-ID. TIC-TAC-TOE-CAT.
       AUTHOR. ANDY - SOLVARSAURUS GITHUB.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

       *> ---------------------------------------------------
       *> GAME BOARD & STATE
       *> ---------------------------------------------------
       01  GAME-BOARD.
           05  BOARD-ROW OCCURS 3 TIMES.
               10  BOARD-COL PIC X(1) OCCURS 3 TIMES VALUE ' '.

       01  GAME-STATE.
           05  MOVES-COUNT        PIC 9(1) VALUE 0.
           05  TURN-STATUS        PIC X(1) VALUE ' '.
               88  GAME-IN-PROGRESS    VALUE 'P'.
               88  GAME-WON            VALUE 'W'.
               88  GAME-DRAW           VALUE 'D'.
           05  WINNER-TOKEN       PIC X(1) VALUE ' '.
           05  CURRENT-PLAYER     PIC X(1) VALUE 'X'.
               88  PLAYER-HUMAN        VALUE 'X'.
               88  PLAYER-AI           VALUE 'O'.

       *> ---------------------------------------------------
       *> SESSION SCORES
       *> ---------------------------------------------------
       01  SESSION-STATE.
           05  PLAY-AGAIN-FLAG    PIC X(1) VALUE 'Y'.
               88  PLAY-AGAIN-YES      VALUE 'Y', 'y'.
               88  PLAY-AGAIN-NO       VALUE 'N', 'n'.
           05  HUMAN-SCORE        PIC 9(2) VALUE 0.
           05  AI-SCORE           PIC 9(2) VALUE 0.
           05  DRAW-SCORE         PIC 9(2) VALUE 0.

       *> ---------------------------------------------------
       *> ROBUST INPUT HANDLING
       *> ---------------------------------------------------
       01  RAW-INPUT.
           05  RAW-ROW            PIC X(1).
           05  RAW-COL            PIC X(1).
           05  RAW-REST           PIC X(8).
       01  PARSED-INPUT.
           05  ROW-IDX            PIC 9(1).
           05  COL-IDX            PIC 9(1).
       01  INPUT-VALID-FLAG       PIC X(1).
           88  INPUT-IS-VALID      VALUE 'Y'.
           88  INPUT-IS-INVALID    VALUE 'N'.

       *> ---------------------------------------------------
       *> THE 8 LINES (3 ROWS, 3 COLUMNS, 2 DIAGONALS) AS ROW/COL
       *> PAIRS, AND THE AI'S CELL PREFERENCE ORDER: CENTRE,
       *> CORNERS, EDGES
       *> ---------------------------------------------------
       01  LINES-DATA PIC X(48) VALUE
           "111213212223313233112131122232132333112233132231".
       01  LINES-TABLE REDEFINES LINES-DATA.
           05  WIN-LINE OCCURS 8 TIMES.
               10  WIN-CELL OCCURS 3 TIMES.
                   15  CELL-R     PIC 9(1).
                   15  CELL-C     PIC 9(1).
       01  PREF-DATA PIC X(18) VALUE "221113313312212332".
       01  PREF-TABLE REDEFINES PREF-DATA.
           05  PREF-CELL OCCURS 9 TIMES.
               10  PREF-R         PIC 9(1).
               10  PREF-C         PIC 9(1).

       01  AI-VARS.
           05  BEST-ROW           PIC 9(1).
           05  BEST-COL           PIC 9(1).
           05  FOUND-MOVE-FLAG    PIC X(1).
               88  MOVE-FOUND          VALUE 'Y'.
               88  MOVE-NOT-FOUND      VALUE 'N'.
           05  SCAN-TOKEN         PIC X(1).
           05  THREATS            PIC 9(1).
           05  THREAT-R           PIC 9(1).
           05  THREAT-C           PIC 9(1).
           05  FORK-FLAG          PIC X(1).
               88  FORK-FOUND          VALUE 'Y'.
               88  FORK-NOT-FOUND      VALUE 'N'.
           05  FORK-R             PIC 9(1).
           05  FORK-C             PIC 9(1).

       01  COUNTERS.
           05  I                  PIC 9(1).
           05  L                  PIC 9(1).
           05  K                  PIC 9(1).
           05  P                  PIC 9(2).
           05  Q                  PIC 9(2).
           05  TOKEN-COUNT        PIC 9(1).
           05  EMPTY-COUNT        PIC 9(1).
           05  EMPTY-ROW          PIC 9(1).
           05  EMPTY-COL          PIC 9(1).

       PROCEDURE DIVISION.
       MAIN-PROCEDURE.
           PERFORM DISPLAY-TITLE.

           PERFORM UNTIL PLAY-AGAIN-NO
               PERFORM INITIALIZE-MATCH
               PERFORM PLAY-MATCH
               PERFORM FINALIZE-MATCH
               PERFORM ASK-REPLAY
           END-PERFORM.

           PERFORM SAY-GOODBYE.

       *> ---------------------------------------------------
       *> INITIALIZATION
       *> ---------------------------------------------------
       INITIALIZE-MATCH.
           MOVE 0 TO MOVES-COUNT.
           SET GAME-IN-PROGRESS TO TRUE.
           MOVE ' ' TO WINNER-TOKEN.
           SET PLAYER-HUMAN TO TRUE.
           
           MOVE SPACES TO GAME-BOARD.

       *> ---------------------------------------------------
       *> CORE GAME LOOP
       *> ---------------------------------------------------
       PLAY-MATCH.
           PERFORM UNTIL NOT GAME-IN-PROGRESS
               PERFORM DISPLAY-BOARD
               
               IF PLAYER-HUMAN
                   PERFORM GET-HUMAN-MOVE
               ELSE
                   PERFORM GET-AI-MOVE
               END-IF

               PERFORM CHECK-GAME-STATUS
               
               IF GAME-IN-PROGRESS
                   PERFORM SWITCH-TURN
               END-IF
           END-PERFORM.

       SWITCH-TURN.
           IF PLAYER-HUMAN
               SET PLAYER-AI TO TRUE
           ELSE
               SET PLAYER-HUMAN TO TRUE
           END-IF.

       *> ---------------------------------------------------
       *> HUMAN LOGIC (ROBUST INPUT)
       *> ---------------------------------------------------
       GET-HUMAN-MOVE.
           SET INPUT-IS-INVALID TO TRUE.
           PERFORM UNTIL INPUT-IS-VALID
               DISPLAY "HUMAN (X), ENTER ROW (1-3) AND COL (1-3): " 
                   WITH NO ADVANCING
               ACCEPT RAW-INPUT
                   ON EXCEPTION PERFORM END-OF-INPUT
               END-ACCEPT
               
               *> ENSURE NUMERIC BEFORE MOVING TO PIC 9
               IF RAW-ROW IS NUMERIC AND RAW-COL IS NUMERIC
                  AND RAW-REST = SPACES
                   MOVE RAW-ROW TO ROW-IDX
                   MOVE RAW-COL TO COL-IDX
                   
                   IF ROW-IDX >= 1 AND ROW-IDX <= 3 AND 
                      COL-IDX >= 1 AND COL-IDX <= 3
                       IF BOARD-COL(ROW-IDX, COL-IDX) = ' '
                           MOVE 'X' TO BOARD-COL(ROW-IDX, COL-IDX)
                           ADD 1 TO MOVES-COUNT
                           SET INPUT-IS-VALID TO TRUE
                       ELSE
                           DISPLAY "SPACE OCCUPIED. TRY AGAIN."
                       END-IF
                   ELSE
                       DISPLAY "COORDINATES OUT OF RANGE (1-3)."
                   END-IF
               ELSE
                   DISPLAY "INVALID INPUT. ENTER TWO DIGITS, E.G. 22."
               END-IF
           END-PERFORM.

       *> ---------------------------------------------------
       *> AI LOGIC
       *> ---------------------------------------------------
       *> 1. WIN  2. BLOCK  3. FORK  4. BLOCK FORK  5. FIRST FREE CELL.
       *> STEPS 3-5 TRY CELLS IN PREFERENCE ORDER: CENTRE, CORNERS, EDGES.
       GET-AI-MOVE.
           DISPLAY "THE CAT IS PLOTTING..."
           SET MOVE-NOT-FOUND TO TRUE
           MOVE 'O' TO SCAN-TOKEN
           PERFORM COUNT-THREATS
           IF THREATS = 0
               MOVE 'X' TO SCAN-TOKEN
               PERFORM COUNT-THREATS
           END-IF
           IF THREATS > 0
               MOVE THREAT-R TO BEST-ROW
               MOVE THREAT-C TO BEST-COL
               SET MOVE-FOUND TO TRUE
           END-IF

           IF MOVE-NOT-FOUND
               MOVE 'O' TO SCAN-TOKEN
               PERFORM FIND-FORK
               IF FORK-FOUND
                   MOVE FORK-R TO BEST-ROW
                   MOVE FORK-C TO BEST-COL
                   SET MOVE-FOUND TO TRUE
               END-IF
           END-IF

           PERFORM VARYING P FROM 1 BY 1 UNTIL P > 9 OR MOVE-FOUND
               IF BOARD-COL(PREF-R(P), PREF-C(P)) = ' '
                   PERFORM TRY-BLOCK-FORK
               END-IF
           END-PERFORM

           PERFORM VARYING P FROM 1 BY 1 UNTIL P > 9 OR MOVE-FOUND
               IF BOARD-COL(PREF-R(P), PREF-C(P)) = ' '
                   MOVE PREF-R(P) TO BEST-ROW
                   MOVE PREF-C(P) TO BEST-COL
                   SET MOVE-FOUND TO TRUE
               END-IF
           END-PERFORM
           MOVE 'O' TO BOARD-COL(BEST-ROW, BEST-COL)
           ADD 1 TO MOVES-COUNT.

       *> TAKE CELL P IF X CANNOT MAKE A FORK ON ITS NEXT MOVE. WHEN THE
       *> MOVE MAKES AN O THREAT, X MUST BLOCK IT, SO ONLY THAT CELL COUNTS.
       TRY-BLOCK-FORK.
           MOVE 'O' TO BOARD-COL(PREF-R(P), PREF-C(P))
           MOVE 'O' TO SCAN-TOKEN
           PERFORM COUNT-THREATS
           MOVE 'X' TO SCAN-TOKEN
           IF THREATS > 0
               MOVE THREAT-R TO FORK-R
               MOVE THREAT-C TO FORK-C
               MOVE 'X' TO BOARD-COL(FORK-R, FORK-C)
               PERFORM COUNT-THREATS
               MOVE ' ' TO BOARD-COL(FORK-R, FORK-C)
               IF THREATS < 2
                   SET MOVE-FOUND TO TRUE
               END-IF
           ELSE
               PERFORM FIND-FORK
               IF FORK-NOT-FOUND
                   SET MOVE-FOUND TO TRUE
               END-IF
           END-IF
           MOVE ' ' TO BOARD-COL(PREF-R(P), PREF-C(P))
           IF MOVE-FOUND
               MOVE PREF-R(P) TO BEST-ROW
               MOVE PREF-C(P) TO BEST-COL
           END-IF.

       *> FIRST FREE CELL (PREFERENCE ORDER) WHERE SCAN-TOKEN MAKES 2 THREATS
       FIND-FORK.
           SET FORK-NOT-FOUND TO TRUE
           PERFORM VARYING Q FROM 1 BY 1 UNTIL Q > 9 OR FORK-FOUND
               IF BOARD-COL(PREF-R(Q), PREF-C(Q)) = ' '
                   MOVE SCAN-TOKEN TO BOARD-COL(PREF-R(Q), PREF-C(Q))
                   PERFORM COUNT-THREATS
                   MOVE ' ' TO BOARD-COL(PREF-R(Q), PREF-C(Q))
                   IF THREATS >= 2
                       MOVE PREF-R(Q) TO FORK-R
                       MOVE PREF-C(Q) TO FORK-C
                       SET FORK-FOUND TO TRUE
                   END-IF
               END-IF
           END-PERFORM.

       *> THREAT = A LINE WITH TWO SCAN-TOKENS AND ONE EMPTY CELL.
       *> THREATS = HOW MANY. THREAT-R/C = THE EMPTY CELL OF THE LAST ONE.
       COUNT-THREATS.
           MOVE 0 TO THREATS
           PERFORM VARYING L FROM 1 BY 1 UNTIL L > 8
               PERFORM COUNT-LINE
               IF TOKEN-COUNT = 2 AND EMPTY-COUNT = 1
                   ADD 1 TO THREATS
                   MOVE EMPTY-ROW TO THREAT-R
                   MOVE EMPTY-COL TO THREAT-C
               END-IF
           END-PERFORM.

       *> COUNT SCAN-TOKEN AND EMPTY CELLS ON LINE L
       COUNT-LINE.
           MOVE 0 TO TOKEN-COUNT
           MOVE 0 TO EMPTY-COUNT
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 3
               EVALUATE BOARD-COL(CELL-R(L, K), CELL-C(L, K))
                   WHEN SCAN-TOKEN
                       ADD 1 TO TOKEN-COUNT
                   WHEN ' '
                       ADD 1 TO EMPTY-COUNT
                       MOVE CELL-R(L, K) TO EMPTY-ROW
                       MOVE CELL-C(L, K) TO EMPTY-COL
               END-EVALUATE
           END-PERFORM.

       *> ---------------------------------------------------
       *> WIN DETECTION: ONLY THE PLAYER WHO JUST MOVED CAN WIN
       *> ---------------------------------------------------
       CHECK-GAME-STATUS.
           MOVE CURRENT-PLAYER TO SCAN-TOKEN
           PERFORM VARYING L FROM 1 BY 1 UNTIL L > 8 OR GAME-WON
               PERFORM COUNT-LINE
               IF TOKEN-COUNT = 3
                   MOVE CURRENT-PLAYER TO WINNER-TOKEN
                   SET GAME-WON TO TRUE
               END-IF
           END-PERFORM
           IF GAME-IN-PROGRESS AND MOVES-COUNT = 9
               SET GAME-DRAW TO TRUE
           END-IF.

       *> ---------------------------------------------------
       *> END OF MATCH HANDLING
       *> ---------------------------------------------------
       FINALIZE-MATCH.
           PERFORM DISPLAY-BOARD.
           IF GAME-WON
               DISPLAY " "
               DISPLAY "   / \__"
               DISPLAY "  \    @\___"
               DISPLAY "  /         O"
               DISPLAY " /   (_____/  WINNER: " WINNER-TOKEN "!"
               DISPLAY "/_____/   U"
               DISPLAY " "
               IF WINNER-TOKEN = 'X'
                   ADD 1 TO HUMAN-SCORE ON SIZE ERROR CONTINUE END-ADD
               ELSE
                   ADD 1 TO AI-SCORE ON SIZE ERROR CONTINUE END-ADD
               END-IF
           ELSE
               DISPLAY "GAME DRAW! THE CAT IS UNIMPRESSED."
               ADD 1 TO DRAW-SCORE ON SIZE ERROR CONTINUE END-ADD
           END-IF.
           PERFORM DISPLAY-SCORE.

       DISPLAY-SCORE.
           DISPLAY "+-----------------------------+".
           DISPLAY "|        CURRENT SCORE        |".
           DISPLAY "+-----------------------------+".
           DISPLAY "| HUMAN (X)       : " HUMAN-SCORE.
           DISPLAY "| TIC TAC CAT (O) : " AI-SCORE.
           DISPLAY "| DRAWS           : " DRAW-SCORE.
           DISPLAY "+-----------------------------+".

       ASK-REPLAY.
           MOVE SPACE TO PLAY-AGAIN-FLAG
           PERFORM UNTIL PLAY-AGAIN-YES OR PLAY-AGAIN-NO
               DISPLAY "PLAY AGAIN? (Y/N): " WITH NO ADVANCING
               ACCEPT PLAY-AGAIN-FLAG
                   ON EXCEPTION PERFORM END-OF-INPUT
               END-ACCEPT
               IF NOT PLAY-AGAIN-YES AND NOT PLAY-AGAIN-NO
                   DISPLAY "PLEASE ENTER Y OR N."
               END-IF
           END-PERFORM.

       END-OF-INPUT.
           DISPLAY " "
           DISPLAY "END OF INPUT."
           PERFORM SAY-GOODBYE.

       SAY-GOODBYE.
           DISPLAY " "
           DISPLAY "THANKS FOR PLAYING TIC TAC TOE CAT. MEOW!"
           STOP RUN.

       *> ---------------------------------------------------
       *> VISUALS
       *> ---------------------------------------------------
       DISPLAY-TITLE.
           DISPLAY " ".
           DISPLAY "  _______ __   ______      ______          ______     ".
           DISPLAY " /_  __(_) /__/ ____/___ _/ ____/___ _____/ ____/___ _/ /_".
           DISPLAY "  / / / / //_/ /   / __ `/ /   / __ `/ __/ /   / __ `/ __/".
           DISPLAY " / / / / ,< / /___/ /_/ / /___/ /_/ / /_/ /___/ /_/ / /_  ".
           DISPLAY "/_/ /_/_/|_|\____/\__,_/\____/\__,_/\__/\____/\__,_/\__/  ".
           DISPLAY " ".
           DISPLAY "               |\__/,|   (`\ ".
           DISPLAY "             _.|o o  |_   ) )".
           DISPLAY "           -///---///--------".
           DISPLAY "          TIC TAC TOE CAT AI".
           DISPLAY " ".

       DISPLAY-BOARD.
           DISPLAY " "
           DISPLAY "    1   2   3"
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               DISPLAY I "  " BOARD-COL(I, 1) " | " 
                              BOARD-COL(I, 2) " | " 
                              BOARD-COL(I, 3)
               IF I < 3
                   DISPLAY "   ---|---|---"
               END-IF
           END-PERFORM.
           DISPLAY " ".