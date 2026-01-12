require 'minitest/autorun'
require 'stringio'
require_relative '../game/board'
require_relative '../game/snake'

class BoardTest < Minitest::Test
  def setup
    @board = Board.new(20, 20)
  end

  def test_initialization_sets_dimensions
    assert_equal 20, @board.width
    assert_equal 20, @board.height
  end

  def test_valid_position_accepts_positive_coordinates
    assert @board.valid_position?(0, 0)
    assert @board.valid_position?(10, 10)
    assert @board.valid_position?(19, 19)
  end

  def test_valid_position_rejects_negative_coordinates
    assert_equal false, @board.valid_position?(-1, 0)
    assert_equal false, @board.valid_position?(0, -1)
    assert_equal false, @board.valid_position?(-1, -1)
  end

  def test_valid_position_rejects_coordinates_outside_bounds
    assert_equal false, @board.valid_position?(20, 10)
    assert_equal false, @board.valid_position?(10, 20)
    assert_equal false, @board.valid_position?(25, 25)
  end

  def test_random_empty_position_returns_valid_position
    snake = Snake.new(10, 10)
    position = @board.random_empty_position(snake)
    
    refute_nil position
    assert_equal 2, position.length
    x, y = position
    assert @board.valid_position?(x, y)
  end

  def test_random_empty_position_avoids_snake
    snake = Snake.new(10, 10)
    position = @board.random_empty_position(snake)
    
    x, y = position
    refute snake.collides_with?(x, y)
  end

  def test_render_accepts_snake_food_and_score
    snake = Snake.new(10, 10)
    food = [5, 5]
    score = 0
    
    # Capture output to avoid cluttering test output
    output = StringIO.new
    original_stdout = $stdout
    $stdout = output
    
    begin
      @board.render(snake, food, score)
    ensure
      $stdout = original_stdout
    end
    
    # Should not raise an error
    assert true  # If we get here, no error was raised
  end

  def test_render_small_board_matches_expected_output
    # Use a small 5x5 board for easy verification
    small_board = Board.new(5, 5)
    snake = Snake.new(2, 2)  # Snake head at (x=2, y=2) - center
    food = [1, 1]  # Food at (x=1, y=1)
    score = 10
    
    # Define expected output as static string
    # Row y=0: all empty
    # Row y=1: food at x=1
    # Row y=2: snake head at x=2
    # Row y=3: all empty
    # Row y=4: all empty
    expected = "\033[2J\033[H" +  # ANSI clear screen
               "Score: 10\r\n" +
               "+-----+\r\n" +
               "|     |\r\n" +  # Row 0 (y=0): all empty
               "| *   |\r\n" +  # Row 1 (y=1): food at x=1
               "|  O  |\r\n" +  # Row 2 (y=2): snake head at x=2
               "|     |\r\n" +  # Row 3 (y=3): all empty
               "|     |\r\n" +  # Row 4 (y=4): all empty
               "+-----+\r\n"
    
    # Capture actual output
    output = StringIO.new
    original_stdout = $stdout
    $stdout = output
    
    begin
      small_board.render(snake, food, score)
    ensure
      $stdout = original_stdout
    end
    
    actual = output.string
    
    # Compare entire output
    assert_equal expected, actual
  end

  def test_render_small_board_with_snake_body_matches_expected
    # Test with snake that has body segments
    small_board = Board.new(5, 5)
    snake = Snake.new(2, 2)  # Starts at (2,2), facing right
    snake.grow
    snake.move  # Snake now has head at (3,2) and body at (2,2)
    food = [0, 0]  # Food at top-left
    score = 20
    
    # Define expected output
    # Row y=0: food at x=0
    # Row y=1: all empty
    # Row y=2: body at x=2, head at x=3
    # Row y=3: all empty
    # Row y=4: all empty
    expected = "\033[2J\033[H" +
               "Score: 20\r\n" +
               "+-----+\r\n" +
               "|*    |\r\n" +  # Row 0 (y=0): food at x=0
               "|     |\r\n" +  # Row 1 (y=1): all empty
               "|  oO |\r\n" +  # Row 2 (y=2): body at x=2, head at x=3
               "|     |\r\n" +  # Row 3 (y=3): all empty
               "|     |\r\n" +  # Row 4 (y=4): all empty
               "+-----+\r\n"
    
    # Capture actual output
    output = StringIO.new
    original_stdout = $stdout
    $stdout = output
    
    begin
      small_board.render(snake, food, score)
    ensure
      $stdout = original_stdout
    end
    
    actual = output.string
    
    # Compare entire output
    assert_equal expected, actual
  end

  def test_render_in_raw_mode_matches_expected
    # Test that rendering works correctly in raw mode with small board
    original_state = `stty -g`.chomp rescue nil
    
    begin
      system("stty raw -echo") rescue nil
      
      small_board = Board.new(5, 5)
      snake = Snake.new(2, 2)  # Snake head at center
      food = [4, 4]  # Food at bottom-right
      score = 0
      
      # Define expected output
      # Row y=0: all empty
      # Row y=1: all empty
      # Row y=2: snake head at x=2
      # Row y=3: all empty
      # Row y=4: food at x=4
      expected = "\033[2J\033[H" +
                 "Score: 0\r\n" +
                 "+-----+\r\n" +
                 "|     |\r\n" +  # Row 0 (y=0): all empty
                 "|     |\r\n" +  # Row 1 (y=1): all empty
                 "|  O  |\r\n" +  # Row 2 (y=2): snake head at x=2
                 "|     |\r\n" +  # Row 3 (y=3): all empty
                 "|    *|\r\n" +  # Row 4 (y=4): food at x=4
                 "+-----+\r\n"
      
      # Capture actual output
      output = StringIO.new
      original_stdout = $stdout
      $stdout = output
      
      begin
        small_board.render(snake, food, score)
      ensure
        $stdout = original_stdout
      end
      
      actual = output.string
      
      # Compare entire output
      assert_equal expected, actual
      
    ensure
      system("stty #{original_state}") if original_state rescue nil
      system("stty sane") rescue nil
    end
  end

  def test_clear_screen_executes_without_error
    # Capture output to avoid cluttering test output
    output = StringIO.new
    original_stdout = $stdout
    $stdout = output
    
    begin
      @board.clear_screen
    ensure
      $stdout = original_stdout
    end
    
    assert true  # If we get here, no error was raised
  end
end
