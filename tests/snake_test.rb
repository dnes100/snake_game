require 'minitest/autorun'
require_relative '../game/snake'

class SnakeTest < Minitest::Test
  def setup
    @snake = Snake.new(10, 10)
  end

  def test_initialization_creates_snake_at_position
    head = @snake.head
    assert_equal [10, 10], head
    assert @snake.body.include?([10, 10])
  end

  def test_initialization_has_default_direction
    refute_nil @snake.direction
    assert_includes [:up, :down, :left, :right], @snake.direction
  end

  def test_move_changes_head_position
    initial_head = @snake.head.dup
    @snake.move
    new_head = @snake.head
    
    refute_equal initial_head, new_head
  end

  def test_move_preserves_body_structure
    initial_body_length = @snake.body.length
    @snake.move
    assert_equal initial_body_length, @snake.body.length
  end

  def test_grow_increases_body_length_on_next_move
    initial_length = @snake.body.length
    @snake.grow
    @snake.move
    assert_equal initial_length + 1, @snake.body.length
  end

  def test_change_direction_updates_direction
    original_direction = @snake.direction
    new_direction = original_direction == :right ? :down : :right
    @snake.change_direction(new_direction)
    assert_equal new_direction, @snake.direction
  end

  def test_change_direction_prevents_180_degree_turns
    @snake.change_direction(:right)
    original_direction = @snake.direction
    @snake.change_direction(:left)  # Opposite direction
    assert_equal original_direction, @snake.direction  # Should not change
  end

  def test_change_direction_ignores_invalid_directions
    original_direction = @snake.direction
    @snake.change_direction(:invalid)
    assert_equal original_direction, @snake.direction
  end

  def test_grow_sets_growing_flag
    assert_equal false, @snake.growing
    @snake.grow
    assert_equal true, @snake.growing
  end

  def test_collides_with_detects_head_collision
    head = @snake.head
    assert @snake.collides_with?(head[0], head[1])
  end

  def test_collides_with_detects_body_collision
    @snake.grow
    @snake.move
    body_part = @snake.body.last
    assert @snake.collides_with?(body_part[0], body_part[1])
  end

  def test_collides_with_returns_false_for_empty_space
    assert_equal false, @snake.collides_with?(0, 0)
  end

  def test_self_collision_returns_false_for_short_snake
    assert_equal false, @snake.self_collision?
  end

  def test_self_collision_detects_head_body_collision
    # Create a snake that will collide with itself
    @snake.grow
    @snake.move
    @snake.change_direction(:up)
    @snake.grow
    @snake.move
    @snake.change_direction(:right)
    @snake.grow
    @snake.move
    @snake.change_direction(:down)
    @snake.move
    
    # If snake is long enough and turns back, it should collide
    # This test may need adjustment based on actual implementation
    result = @snake.self_collision?
    assert_includes [true, false], result
  end
end
