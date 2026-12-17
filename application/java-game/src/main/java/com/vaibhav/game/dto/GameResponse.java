package com.vaibhav.game.dto;

import com.vaibhav.game.model.Game;
import com.vaibhav.game.model.GameStatus;
import java.time.LocalDateTime;
import java.util.UUID;

public record GameResponse(
        UUID id,
        String board,
        String currentPlayer,
        GameStatus status,
        String winner,
        LocalDateTime createdAt,
        LocalDateTime updatedAt
) {
    public static GameResponse from(Game game) {
        return new GameResponse(
                game.getId(), game.getBoard(), game.getCurrentPlayer(),
                game.getStatus(), game.getWinner(), game.getCreatedAt(), game.getUpdatedAt()
        );
    }
}
