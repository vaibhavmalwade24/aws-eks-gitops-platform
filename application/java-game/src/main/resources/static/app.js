const cells = [...document.querySelectorAll(".cell")];
const statusText = document.querySelector("#status");
const turnText = document.querySelector("#turn");
const message = document.querySelector("#message");
const newGameButton = document.querySelector("#newGame");

let game = null;
let busy = false;

async function api(path, options = {}) {
  const response = await fetch(path, {
    headers: { "Content-Type": "application/json", ...(options.headers || {}) },
    ...options
  });
  if (!response.ok) {
    const body = await response.json().catch(() => ({}));
    throw new Error(body.detail || body.message || `Request failed (${response.status})`);
  }
  return response.json();
}

function render() {
  if (!game) return;
  const finished = game.status !== "IN_PROGRESS";
  cells.forEach((cell, index) => {
    const value = game.board[index] === "-" ? "" : game.board[index];
    cell.textContent = value;
    cell.disabled = busy || finished || value !== "";
    cell.classList.toggle("x", value === "X");
    cell.classList.toggle("o", value === "O");
  });
  turnText.textContent = finished ? "Game over" : `${game.currentPlayer}'s turn`;
  if (game.status === "X_WON") statusText.textContent = "X wins!";
  else if (game.status === "O_WON") statusText.textContent = "O wins!";
  else if (game.status === "DRAW") statusText.textContent = "It's a draw!";
  else statusText.textContent = "Game in progress";
}

async function startGame() {
  busy = true;
  message.textContent = "";
  try {
    game = await api("/api/games", { method: "POST" });
    render();
  } catch (error) {
    message.textContent = error.message;
  } finally {
    busy = false;
    render();
  }
}

async function play(index) {
  if (!game || busy) return;
  busy = true;
  render();
  try {
    game = await api(`/api/games/${game.id}/moves`, {
      method: "POST",
      body: JSON.stringify({ row: Math.floor(index / 3), column: index % 3 })
    });
    message.textContent = "";
  } catch (error) {
    message.textContent = error.message;
  } finally {
    busy = false;
    render();
  }
}

cells.forEach((cell, index) => cell.addEventListener("click", () => play(index)));
newGameButton.addEventListener("click", startGame);
startGame();
