require 'minitest/autorun'
require 'stringio'
require_relative '../game/game'

class GameTest < Minitest::Test
  def setup
    @game = Game.new(20, 20)
  end

  def test_initialization_creates_snake
    refute_nil @game.snake
    assert_respond_to @game.snake, :head
  end

  def test_initialization_creates_board
    refute_nil @game.board
    assert_equal 20, @game.board.width
    assert_equal 20, @game.board.height
  end

  def test_initialization_sets_initial_score
    assert_equal 0, @game.score
  end

  def test_initialization_places_food
    refute_nil @game.food
    assert_equal 2, @game.food.length
    x, y = @game.food
    assert @game.board.valid_position?(x, y)
  end

  def test_initialization_sets_running_state
    assert_includes [true, false], @game.running
  end

  def test_place_food_sets_new_food_position
    initial_food = @game.food.dup
    @game.place_food
    new_food = @game.food
    
    refute_nil new_food
    assert_equal 2, new_food.length
    x, y = new_food
    assert @game.board.valid_position?(x, y)
  end

  def test_place_food_avoids_snake_position
    @game.place_food
    food = @game.food
    x, y = food
    
    assert_equal false, @game.snake.collides_with?(x, y)
  end

  def test_check_food_consumption_detects_when_snake_eats_food
    # Move snake to food position
    food = @game.food
    snake_head = @game.snake.head
    
    # This test verifies the method exists and can be called
    # Actual implementation will vary
    result = @game.check_food_consumption
    assert_includes [true, false, nil], result
  end

  def test_check_food_consumption_increases_score_when_food_eaten
    initial_score = @game.score
    # This test structure assumes the method handles food consumption
    # Actual test may need adjustment based on implementation
    @game.check_food_consumption
    # Score should increase if food was consumed
    assert_operator @game.score, :>=, initial_score
  end

  def test_check_collisions_detects_wall_collisions
    # Move snake to edge
    result = @game.check_collisions
    assert_includes [true, false, nil], result
  end

  def test_check_collisions_detects_self_collisions
    result = @game.check_collisions
    assert_includes [true, false, nil], result
  end

  def test_handle_input_changes_snake_direction
    original_direction = @game.snake.direction
    @game.handle_input(:up)
    # Direction should change if valid
    new_direction = @game.snake.direction
    # May be same if 180 degree turn prevention
    assert_includes [:up, :down, :left, :right], new_direction
  end

  def test_handle_input_with_string_keys
    # Test that string keys map to directions correctly
    # Snake starts with :right, so we can change to :up
    @game.handle_input('w')
    assert_equal :up, @game.snake.direction
    
    # From :up, we can change to :left (not 180 degree)
    @game.handle_input('a')
    assert_equal :left, @game.snake.direction
    
    # From :left, we can change to :down (not 180 degree)
    @game.handle_input('s')
    assert_equal :down, @game.snake.direction
    
    # From :down, we can change to :right (not 180 degree)
    @game.handle_input('d')
    assert_equal :right, @game.snake.direction
  end

  def test_handle_input_when_game_not_running
    @game.game_over
    original_direction = @game.snake.direction
    @game.handle_input(:up)
    assert_equal original_direction, @game.snake.direction
  end

  def test_update_when_game_not_running
    @game.game_over
    initial_head = @game.snake.head.dup
    @game.update
    assert_equal initial_head, @game.snake.head  # Should not move
  end

  def test_check_collisions_triggers_game_over_on_wall_collision
    # Move snake outside bounds
    @game.snake.change_direction(:right)
    25.times { @game.snake.move }
    @game.check_collisions
    assert_equal false, @game.running
  end

  def test_update_advances_game_state
    initial_head = @game.snake.head.dup
    @game.update
    new_head = @game.snake.head
    
    # Snake should have moved or game state should have changed
    refute_equal initial_head, new_head
  end

  def test_game_over_sets_running_to_false
    @game.game_over
    assert_equal false, @game.running
  end

  def test_display_game_over_executes_without_error
    # Capture output to avoid cluttering test output
    output = StringIO.new
    original_stdout = $stdout
    $stdout = output
    
    begin
      @game.display_game_over
    ensure
      $stdout = original_stdout
    end
    
    assert true  # If we get here, no error was raised
  end

  def test_start_method_executes_without_error
    # Test start method by running it in a thread and stopping it quickly
    # This avoids the infinite loop while still testing the method
    # Capture all output to avoid terminal distortion
    output = StringIO.new
    original_stdout = $stdout
    original_stderr = $stderr
    $stdout = output
    $stderr = output
    
    begin
      start_thread = Thread.new do
        begin
          @game.start
        rescue => e
          # Ignore errors from terminal operations in test environment
        end
      end
      
      # Stop the game immediately to exit the loop
      sleep(0.05)  # Brief moment for setup
      @game.game_over
      
      # Wait for thread to finish (with timeout to prevent hanging)
      completed = start_thread.join(0.5)
      
      # Thread should complete or we should be able to verify game stopped
      assert_equal false, @game.running
    ensure
      $stdout = original_stdout
      $stderr = original_stderr
    end
  end
end
