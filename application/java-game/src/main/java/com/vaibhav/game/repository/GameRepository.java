package com.vaibhav.game.repository;

import com.vaibhav.game.model.Game;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.UUID;

public interface GameRepository extends JpaRepository<Game, UUID> {
}
