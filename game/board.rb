class Board
  attr_reader :width, :height

  def initialize(width, height)
    # Initialize board dimensions
  end

  def render(snake, food, score)
    # Render the game board with snake, food, and score
  end

  def clear_screen
    # Clear terminal screen
  end

  def valid_position?(x, y)
    # Check if position is within board bounds
  end

  def random_empty_position(snake)
    # Find a random empty position for food
  end
end
