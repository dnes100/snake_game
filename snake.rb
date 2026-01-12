require_relative 'game/game'

# Main entry point
def main
  game = Game.new(20, 20)
  game.start
end

main if __FILE__ == $0
