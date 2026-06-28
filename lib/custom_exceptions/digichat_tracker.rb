module CustomExceptions
  class DigichatTracker < CustomExceptions::Base
    def initialize(message = 'DigiChat tracker request failed')
      super(message)
    end
  end
end
