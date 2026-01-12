require 'minitest/autorun'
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
    
    # Should not raise an error
    @board.render(snake, food, score)
    assert true  # If we get here, no error was raised
  end

  def test_clear_screen_executes_without_error
    @board.clear_screen
    assert true  # If we get here, no error was raised
  end
end
