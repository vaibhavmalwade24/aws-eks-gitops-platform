package com.vaibhav.game.controller;

import com.vaibhav.game.dto.GameResponse;
import com.vaibhav.game.dto.MoveRequest;
import com.vaibhav.game.service.GameService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/games")
public class GameController {
    private final GameService gameService;

    public GameController(GameService gameService) {
        this.gameService = gameService;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public GameResponse createGame() {
        return gameService.createGame();
    }

    @GetMapping("/{id}")
    public GameResponse getGame(@PathVariable UUID id) {
        return gameService.getGame(id);
    }

    @GetMapping
    public List<GameResponse> getGames() {
        return gameService.getGames();
    }

    @PostMapping("/{id}/moves")
    public GameResponse makeMove(@PathVariable UUID id, @Valid @RequestBody MoveRequest request) {
        return gameService.makeMove(id, request);
    }
}
