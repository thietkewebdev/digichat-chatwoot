module DigichatTracker
  class DashboardAppProvisioner
    APP_TITLE = 'DigiChat Intelligence'.freeze

    class << self
      def chatwoot_app_url
        explicit = ENV.fetch('DIGICHAT_TRACKER_CHATWOOT_APP_URL', nil).presence
        return explicit if explicit

        base = ENV.fetch('DIGICHAT_TRACKER_BASE_URL', nil)&.chomp('/')
        return nil if base.blank?

        "#{base}/chatwoot-app/"
      end

      def ensure_all!
        return unless chatwoot_app_url.present?

        Account.where(id: AccountDigichatConfig.select(:account_id)).find_each do |account|
          ensure_for_account!(account)
        end
      end

      def ensure_for_account!(account)
        url = chatwoot_app_url
        return if url.blank?

        existing = account.dashboard_apps.find_by(title: APP_TITLE)
        content = [{ 'type' => 'frame', 'url' => url }]

        if existing
          existing.update!(content: content) if existing.content != content
          return existing
        end

        owner = account.administrators.first
        return unless owner

        account.dashboard_apps.create!(
          title: APP_TITLE,
          content: content,
          user: owner
        )
      end
    end
  end
end
