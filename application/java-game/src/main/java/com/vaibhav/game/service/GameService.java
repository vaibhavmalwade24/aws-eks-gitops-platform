package com.vaibhav.game.service;

import com.vaibhav.game.dto.GameResponse;
import com.vaibhav.game.dto.MoveRequest;
import com.vaibhav.game.model.Game;
import com.vaibhav.game.model.GameStatus;
import com.vaibhav.game.repository.GameRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;
import java.util.UUID;

@Service
public class GameService {
    private final GameRepository repository;

    public GameService(GameRepository repository) {
        this.repository = repository;
    }

    @Transactional
    public GameResponse createGame() {
        return GameResponse.from(repository.save(new Game()));
    }

    @Transactional(readOnly = true)
    public GameResponse getGame(UUID id) {
        return GameResponse.from(findGame(id));
    }

    @Transactional(readOnly = true)
    public List<GameResponse> getGames() {
        return repository.findAll().stream().map(GameResponse::from).toList();
    }

    @Transactional
    public GameResponse makeMove(UUID id, MoveRequest request) {
        Game game = findGame(id);
        if (game.getStatus() != GameStatus.IN_PROGRESS) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "This game has already finished");
        }

        int index = request.row() * 3 + request.column();
        StringBuilder board = new StringBuilder(game.getBoard());
        if (board.charAt(index) != '-') {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "That cell is already occupied");
        }

        String player = game.getCurrentPlayer();
        board.setCharAt(index, player.charAt(0));
        game.setBoard(board.toString());

        GameStatus status = TicTacToeRules.evaluate(board.toString());
        game.setStatus(status);

        if (status == GameStatus.X_WON) {
            game.setWinner("X");
        } else if (status == GameStatus.O_WON) {
            game.setWinner("O");
        } else if (status == GameStatus.IN_PROGRESS) {
            game.setCurrentPlayer(player.equals("X") ? "O" : "X");
        }

        return GameResponse.from(repository.save(game));
    }

    private Game findGame(UUID id) {
        return repository.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Game not found"));
    }
}
