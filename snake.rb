require_relative 'game/game'

# Main entry point
def main
  game = Game.new(10, 10)
  game.start
end

main if __FILE__ == $0
