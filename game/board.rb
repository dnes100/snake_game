class Board
  attr_reader :width, :height

  def initialize(width, height)
    @width = width
    @height = height
  end

  def render(snake, food, score)
    clear_screen
    puts "Score: #{score}"
    puts "+" + "-" * @width + "+"
    
    @height.times do |y|
      print "|"
      @width.times do |x|
        if snake.collides_with?(x, y)
          if snake.head == [x, y]
            print "O"  # Snake head
          else
            print "o"  # Snake body
          end
        elsif food == [x, y]
          print "*"  # Food
        else
          print " "  # Empty space
        end
      end
      puts "|"
    end
    
    puts "+" + "-" * @width + "+"
  end

  def clear_screen
    print "\033[2J\033[H"  # ANSI escape codes: clear screen and move cursor to top-left
  end

  def valid_position?(x, y)
    x >= 0 && x < @width && y >= 0 && y < @height
  end

  def random_empty_position(snake)
    max_attempts = @width * @height * 2
    attempts = 0
    
    loop do
      x = rand(@width)
      y = rand(@height)
      
      return [x, y] unless snake.collides_with?(x, y)
      
      attempts += 1
      if attempts >= max_attempts
        # Fallback: find first empty position by brute force
        @height.times do |y|
          @width.times do |x|
            return [x, y] unless snake.collides_with?(x, y)
          end
        end
        # If board is completely full, return a default position
        return [0, 0]
      end
    end
  end
end
