package com.vaibhav.game.service;

import com.vaibhav.game.model.GameStatus;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

class TicTacToeRulesTest {
    @Test
    void detectsTopRowXWin() {
        assertEquals(GameStatus.X_WON, TicTacToeRules.evaluate("XXXOO----"));
    }

    @Test
    void detectsDiagonalOWin() {
        assertEquals(GameStatus.O_WON, TicTacToeRules.evaluate("O-X-O-X-O"));
    }

    @Test
    void detectsVerticalWin() {
        assertEquals(GameStatus.X_WON, TicTacToeRules.evaluate("X-OX-OX--"));
    }

    @Test
    void detectsDraw() {
        assertEquals(GameStatus.DRAW, TicTacToeRules.evaluate("XOXXOOOXX"));
    }

    @Test
    void gameContinuesWhenThereIsNoWinnerAndEmptyCell() {
        assertEquals(GameStatus.IN_PROGRESS, TicTacToeRules.evaluate("XO-XO----"));
    }
}
