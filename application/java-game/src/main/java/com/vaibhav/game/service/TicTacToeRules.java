package com.vaibhav.game.service;

import com.vaibhav.game.model.GameStatus;

public final class TicTacToeRules {
    private static final int[][] WINNING_LINES = {
            {0, 1, 2}, {3, 4, 5}, {6, 7, 8},
            {0, 3, 6}, {1, 4, 7}, {2, 5, 8},
            {0, 4, 8}, {2, 4, 6}
    };

    private TicTacToeRules() {}

    public static GameStatus evaluate(String board) {
        for (int[] line : WINNING_LINES) {
            char first = board.charAt(line[0]);
            if (first != '-' && first == board.charAt(line[1]) && first == board.charAt(line[2])) {
                return first == 'X' ? GameStatus.X_WON : GameStatus.O_WON;
            }
        }
        return board.indexOf('-') < 0 ? GameStatus.DRAW : GameStatus.IN_PROGRESS;
    }
}
