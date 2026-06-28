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
end
