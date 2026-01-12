class Snake
  attr_reader :body, :direction, :growing

  def initialize(start_x, start_y)
    @body = [[start_x, start_y]]
    @direction = :right
    @growing = false
  end

  def move
    new_head = calculate_new_head
    @body.unshift(new_head)
    
    unless @growing
      @body.pop
    else
      @growing = false
    end
  end

  def change_direction(new_direction)
    # Prevent 180 degree turns
    opposite_directions = {
      up: :down,
      down: :up,
      left: :right,
      right: :left
    }
    
    return if opposite_directions[@direction] == new_direction
    return unless [:up, :down, :left, :right].include?(new_direction)
    
    @direction = new_direction
  end

  def grow
    @growing = true
  end

  def head
    @body.first
  end

  def collides_with?(x, y)
    @body.any? { |segment| segment == [x, y] }
  end

  def self_collision?
    return false if @body.length <= 2  # Head and one body segment can't collide
    
    head_pos = head
    body_without_head = @body[1..-1]
    body_without_head.any? { |segment| segment == head_pos }
  end

  private

  def calculate_new_head
    current_head = head
    x, y = current_head
    
    case @direction
    when :up
      [x, y - 1]
    when :down
      [x, y + 1]
    when :left
      [x - 1, y]
    when :right
      [x + 1, y]
    else
      current_head
    end
  end
end
