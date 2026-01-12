require_relative 'snake'
require_relative 'board'
require 'io/console'

class Game
  attr_reader :snake, :board, :food, :score, :running

  def initialize(width = 20, height = 20)
    @board = Board.new(width, height)
    @snake = Snake.new(width / 2, height / 2)
    @score = 0
    @running = true
    @food = place_food
  end

  def start
    # Save original terminal settings
    original_state = `stty -g`.chomp rescue nil
    
    begin
      # Set terminal to raw mode for better input handling
      # onlcr ensures newlines are converted to \r\n for proper display
      system("stty raw -echo onlcr") rescue nil
      
      puts "Snake Game - Use arrow keys or WASD to control"
      puts "\r\nPress 'q' to quit"
      sleep(2)
      
      # Thread for reading input
      input_thread = Thread.new do
        loop do
          break unless @running
          char = STDIN.getch rescue nil
          break if char.nil?
          
          case char
          when "\e"  # Escape sequence for arrow keys
            char2 = STDIN.getch rescue nil
            if char2 == "["
              char3 = STDIN.getch rescue nil
              case char3
              when "A" then handle_input(:up)
              when "B" then handle_input(:down)
              when "C" then handle_input(:right)
              when "D" then handle_input(:left)
              end
            end
          when "w", "W" then handle_input(:up)
          when "s", "S" then handle_input(:down)
          when "a", "A" then handle_input(:left)
          when "d", "D" then handle_input(:right)
          when "q", "Q", "\u0003"  # q or Ctrl+C
            game_over
            break
          end
        end
      end
      
      # Main game loop
      while @running
        @board.render(@snake, @food, @score)
        update
        sleep(0.3)  # Control game speed
      end
      
      @board.render(@snake, @food, @score)
      display_game_over
      
    ensure
      # Cleanup
      input_thread.kill if defined?(input_thread) && input_thread.alive?
      # Restore terminal settings
      system("stty #{original_state}") if original_state rescue nil
      system("stty sane") rescue nil
      puts "\r\n"
    end
  end

  def update
    return unless @running
    
    @snake.move
    check_food_consumption
    check_collisions
  end

  def handle_input(input)
    return unless @running
    
    # Map common input symbols to directions
    direction_map = {
      :up => :up,
      :down => :down,
      :left => :left,
      :right => :right,
      'w' => :up,
      's' => :down,
      'a' => :left,
      'd' => :right
    }
    
    direction = direction_map[input] || input
    @snake.change_direction(direction) if direction.is_a?(Symbol)
  end

  def place_food
    @food = @board.random_empty_position(@snake)
    @food
  end

  def check_collisions
    head = @snake.head
    x, y = head
    
    # Check wall collisions
    unless @board.valid_position?(x, y)
      game_over
      return true
    end
    
    # Check self collisions
    if @snake.self_collision?
      game_over
      return true
    end
    
    false
  end

  def check_food_consumption
    head = @snake.head
    
    if head == @food
      @score += 10
      @snake.grow
      place_food
      return true
    end
    
    false
  end

  def game_over
    @running = false
  end

  def display_game_over
    puts "\r\nGame Over!"
    puts "\r\nFinal Score: #{@score}"
  end
end
