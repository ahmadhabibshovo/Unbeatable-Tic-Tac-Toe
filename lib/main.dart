import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const MyApp());
}

// GameBoard class definition
class GameBoard {
  late List<int> _board;
  late int _currentPlayer; // 0 for Player X, 1 for Player O

  GameBoard() {
    reset();
  }

  List<int> getBoard() {
    return List.from(_board); // Return a copy
  }

  int getCell(int index) {
    return _board[index];
  }

  int get currentPlayer => _currentPlayer;

  void reset() {
    _board = List.filled(9, 2); // 2 represents an empty cell
    _currentPlayer = 0; // Player X starts
  }

  bool makeMove(int index) {
    if (index < 0 || index >= 9 || _board[index] != 2) {
      return false; // Invalid move
    }
    _board[index] = _currentPlayer;
    _currentPlayer = 1 - _currentPlayer; // Switch player
    return true;
  }

  // Returns: 0 for Player X win, 1 for Player O win, -1 for no winner, 2 for draw
  int checkWin() {
    const List<List<int>> winPatterns = [
      [0, 1, 2], [3, 4, 5], [6, 7, 8], // Rows
      [0, 3, 6], [1, 4, 7], [2, 5, 8], // Columns
      [0, 4, 8], [2, 4, 6] // Diagonals
    ];

    for (var pattern in winPatterns) {
      int p0 = _board[pattern[0]];
      int p1 = _board[pattern[1]];
      int p2 = _board[pattern[2]];

      if (p0 != 2 && p0 == p1 && p1 == p2) {
        return p0; // Returns the player (0 or 1) who won
      }
    }

    if (isDraw()) {
      return 2; // Draw
    }

    return -1; // No winner yet
  }

  bool isDraw() {
    return _board.every((cell) => cell != 2);
  }
}
// End of GameBoard class

// BotPlayer class definition with Minimax
class BotPlayer {
  // Bot is Player O (1), Human is Player X (0)
  int makeMove(GameBoard board) {
    List<int> currentBoard = board.getBoard();
    int bestScore = -1000;
    int bestMove = -1;

    // Iterate through all empty cells
    for (int i = 0; i < currentBoard.length; i++) {
      if (currentBoard[i] == 2) { // Empty cell
        currentBoard[i] = 1; // Bot's move
        int score = _minimax(currentBoard, 0, false);
        currentBoard[i] = 2; // Undo move
        if (score > bestScore) {
          bestScore = score;
          bestMove = i;
        }
      }
    }

    return bestMove;
  }

  int _minimax(List<int> board, int depth, bool isMaximizing) {
    // Check for terminal states
    int result = _checkWin(board);
    if (result != -1) {
      if (result == 1) return 10 - depth; // Bot wins
      if (result == 0) return depth - 10; // Human wins
      if (result == 2) return 0; // Draw
    }

    if (isMaximizing) {
      int bestScore = -1000;
      for (int i = 0; i < board.length; i++) {
        if (board[i] == 2) {
          board[i] = 1; // Bot's move
          int score = _minimax(board, depth + 1, false);
          board[i] = 2; // Undo
          bestScore = max(score, bestScore);
        }
      }
      return bestScore;
    } else {
      int bestScore = 1000;
      for (int i = 0; i < board.length; i++) {
        if (board[i] == 2) {
          board[i] = 0; // Human's move
          int score = _minimax(board, depth + 1, true);
          board[i] = 2; // Undo
          bestScore = min(score, bestScore);
        }
      }
      return bestScore;
    }
  }

  // Helper function to check win condition
  int _checkWin(List<int> board) {
    const List<List<int>> winPatterns = [
      [0, 1, 2], [3, 4, 5], [6, 7, 8], // Rows
      [0, 3, 6], [1, 4, 7], [2, 5, 8], // Columns
      [0, 4, 8], [2, 4, 6] // Diagonals
    ];

    for (var pattern in winPatterns) {
      int p0 = board[pattern[0]];
      int p1 = board[pattern[1]];
      int p2 = board[pattern[2]];

      if (p0 != 2 && p0 == p1 && p1 == p2) {
        return p0; // Returns the player (0 or 1) who won
      }
    }

    if (board.every((cell) => cell != 2)) {
      return 2; // Draw
    }

    return -1; // No winner yet
  }
}
// End of BotPlayer class

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Center(child: Text('TicTacToe')),
        ),
        body: const TicTacToe(),
      ),
    );
  }
}

class TicTacToe extends StatefulWidget {
  const TicTacToe({Key? key}) : super(key: key);

  @override
  _TicTacToeState createState() => _TicTacToeState();
}

enum GameMode { humanVsHuman, humanVsBot }

class _TicTacToeState extends State<TicTacToe> {
  late GameBoard _gameBoard;
  late List<int> _displayBoard; // For UI rendering
  bool _gameOver = false;
  GameMode _gameMode = GameMode.humanVsHuman; // Default game mode
  final BotPlayer _botPlayer = BotPlayer();
  bool _isProcessingBotTurn = false;

  @override
  void initState() {
    super.initState();
    _gameBoard = GameBoard();
    _displayBoard = _gameBoard.getBoard();
  }

  void _setGameMode(GameMode mode) {
    if (_gameMode != mode) {
      setState(() {
        _gameMode = mode;
        _resetGame();
      });
    }
  }

  void _handleTap(int index) {
    if (_gameOver || _gameBoard.getCell(index) != 2 || _isProcessingBotTurn) {
      return;
    }
    if (_gameMode == GameMode.humanVsBot && _gameBoard.currentPlayer == 1) {
      return; // Not human's turn
    }

    if (_gameBoard.makeMove(index)) {
      setState(() {
        _displayBoard = _gameBoard.getBoard();
        int winner = _gameBoard.checkWin();
        if (winner == 0 || winner == 1) {
          _gameOver = true;
          _showGameResultDialog(winner == 0 ? 'Player X Wins!' : 'Player O Wins!');
        } else if (winner == 2) {
          _gameOver = true;
          _showGameResultDialog('Draw!');
        }
      });

      if (!_gameOver && _gameMode == GameMode.humanVsBot && _gameBoard.currentPlayer == 1) {
        _isProcessingBotTurn = true;
        Future.delayed(const Duration(milliseconds: 750), () {
          if (_gameOver) {
            _isProcessingBotTurn = false;
            return;
          }
          int botMoveIndex = _botPlayer.makeMove(_gameBoard);
          if (botMoveIndex != -1) {
            _gameBoard.makeMove(botMoveIndex);
            setState(() {
              _displayBoard = _gameBoard.getBoard();
              int botWinner = _gameBoard.checkWin();
              if (botWinner == 0 || botWinner == 1) {
                _gameOver = true;
                _showGameResultDialog(botWinner == 0 ? 'Player X Wins!' : 'Player O Wins!');
              } else if (botWinner == 2) {
                _gameOver = true;
                _showGameResultDialog('Draw!');
              }
            });
          }
          _isProcessingBotTurn = false;
        });
      }
    }
  }

  void _showGameResultDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Game Over'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _resetGame();
              },
              child: const Text('Play Again'),
            ),
          ],
        );
      },
    );
  }

  void _resetGame() {
    setState(() {
      _gameBoard.reset();
      _displayBoard = _gameBoard.getBoard();
      _gameOver = false;
      _isProcessingBotTurn = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Game Mode Selection Buttons
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _gameMode == GameMode.humanVsHuman ? Colors.blue : Colors.grey,
                ),
                onPressed: () => _setGameMode(GameMode.humanVsHuman),
                child: const Text('Human vs Human'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _gameMode == GameMode.humanVsBot ? Colors.blue : Colors.grey,
                ),
                onPressed: () => _setGameMode(GameMode.humanVsBot),
                child: const Text('Human vs Bot'),
              ),
            ],
          ),
        ),
        Center(
          child: Container(
            width: 400.0,
            height: 400.0,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('images/t.png'),
                fit: BoxFit.cover,
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: 130,
                      height: 130,
                      child: MaterialButton(
                        onPressed: () => _handleTap(0),
                        child: Image.asset('images/${_displayBoard[0]}.png'),
                      ),
                    ),
                    SizedBox(
                      width: 130,
                      height: 130,
                      child: MaterialButton(
                        onPressed: () => _handleTap(1),
                        child: Image.asset('images/${_displayBoard[1]}.png'),
                      ),
                    ),
                    SizedBox(
                      width: 130,
                      height: 130,
                      child: MaterialButton(
                        onPressed: () => _handleTap(2),
                        child: Image.asset('images/${_displayBoard[2]}.png'),
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    SizedBox(
                      width: 130,
                      height: 130,
                      child: MaterialButton(
                        onPressed: () => _handleTap(3),
                        child: Image.asset('images/${_displayBoard[3]}.png'),
                      ),
                    ),
                    SizedBox(
                      width: 130,
                      height: 130,
                      child: MaterialButton(
                        onPressed: () => _handleTap(4),
                        child: Image.asset('images/${_displayBoard[4]}.png'),
                      ),
                    ),
                    SizedBox(
                      width: 130,
                      height: 130,
                      child: MaterialButton(
                        onPressed: () => _handleTap(5),
                        child: Image.asset('images/${_displayBoard[5]}.png'),
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    SizedBox(
                      width: 130,
                      height: 130,
                      child: MaterialButton(
                        onPressed: () => _handleTap(6),
                        child: Image.asset('images/${_displayBoard[6]}.png'),
                      ),
                    ),
                    SizedBox(
                      width: 130,
                      height: 130,
                      child: MaterialButton(
                        onPressed: () => _handleTap(7),
                        child: Image.asset('images/${_displayBoard[7]}.png'),
                      ),
                    ),
                    SizedBox(
                      width: 130,
                      height: 130,
                      child: MaterialButton(
                        onPressed: () => _handleTap(8),
                        child: Image.asset('images/${_displayBoard[8]}.png'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        SizedBox(
          height: 100,
          width: 100,
          child: MaterialButton(
            onPressed: _resetGame,
            child: Image.asset('images/reset.png'),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            'Mode: ${_gameMode == GameMode.humanVsHuman ? "Human vs Human" : "Human vs Bot"}',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}