class GameError < StandardError; end

class InvalidCoordinateError < GameError; end

class AlreadyShotError < GameError; end