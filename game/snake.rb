class Snake
  attr_reader :body, :direction, :growing

  def initialize(start_x, start_y)
    # Initialize snake with starting position
  end

  def move
    # Move snake in current direction
  end

  def change_direction(new_direction)
    # Change direction (prevent 180 degree turns)
  end

  def grow
    # Mark snake to grow on next move
  end

  def head
    # Return head position [x, y]
  end

  def collides_with?(x, y)
    # Check if snake collides with given position
  end

  def self_collision?
    # Check if head collides with body
  end
end
