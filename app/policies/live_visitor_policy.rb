class LiveVisitorPolicy < ApplicationPolicy
  def index?
    true
  end

  def show?
    true
  end

  def stats?
    true
  end

  def journey?
    true
  end

  def timeline?
    true
  end

  def summary?
    true
  end

  def chatwoot_link?
    true
  end

  def favorite?
    true
  end

  def tags?
    true
  end

  def notes?
    true
  end

  def send_to_chatwoot?
    true
  end

  def realtime_token?
    true
  end
end
