module DigichatTracker
  class SettingsService
    class Error < StandardError; end

    def self.show(account)
      new(account).show
    end

    def self.update!(account, params)
      new(account).update!(params)
    end

    def self.provision!(account, **kwargs)
      AccountProvisioner.provision!(account, **kwargs)
    end

    def initialize(account)
      @account = account
    end

    def show
      config = @account.digichat_config
      return { provisioned: false } if config.blank?

      site = fetch_tracker_site(config.tracker_site_id)
      {
        provisioned: true,
        tracker_site_id: config.tracker_site_id,
        public_widget_key: config.public_widget_key,
        embed_snippet: site&.dig('embed_snippet') || build_embed_snippet(config.public_widget_key),
        allowed_domains: site&.dig('allowed_domains') || [],
        widget_config: site&.dig('widget_config') || {},
        chatwoot_inbox_id: config.chatwoot_inbox_id,
        onboarding: site&.dig('onboarding')
      }
    end

    def update!(params)
      config = @account.digichat_config
      raise Error, 'DigiChat is not provisioned for this account' if config.blank?

      allowed_domains = Array(params[:allowed_domains]).map(&:to_s).map(&:strip).reject(&:blank?)
      widget_config = params[:widget_config].is_a?(Hash) ? params[:widget_config] : {}

      body = {}
      body[:allowed_domains] = allowed_domains if params.key?(:allowed_domains)
      body[:widget_config] = widget_config if params.key?(:widget_config)

      site = patch_tracker_site(config.tracker_site_id, body)
      {
        provisioned: true,
        tracker_site_id: config.tracker_site_id,
        public_widget_key: config.public_widget_key,
        embed_snippet: site['embed_snippet'] || build_embed_snippet(config.public_widget_key),
        allowed_domains: site['allowed_domains'] || [],
        widget_config: site['widget_config'] || {},
        onboarding: site.dig('onboarding')
      }
    end

    private

    def fetch_tracker_site(site_id)
      response = admin_request(:get, "/api/admin/sites/#{site_id}")
      response.fetch('site')
    end

    def patch_tracker_site(site_id, body)
      response = admin_request(:patch, "/api/admin/sites/#{site_id}", body: body)
      response.fetch('site')
    end

    def admin_request(method, path, body: nil)
      base_url = ENV.fetch('DIGICHAT_TRACKER_BASE_URL', nil)&.chomp('/')
      api_key = ENV.fetch('DIGICHAT_TRACKER_API_KEY', nil).presence
      raise Error, 'DIGICHAT_TRACKER_BASE_URL is not configured' if base_url.blank?
      raise Error, 'DIGICHAT_TRACKER_API_KEY is not configured' if api_key.blank?

      options = {
        headers: {
          'Authorization' => "Bearer #{api_key}",
          'Accept' => 'application/json',
          'Content-Type' => 'application/json'
        },
        timeout: 30
      }
      options[:body] = body.to_json if body.present?

      response = HTTParty.public_send(method, "#{base_url}#{path}", options)
      parsed = response.parsed_response
      parsed = JSON.parse(parsed) if parsed.is_a?(String)

      unless response.success? && parsed.is_a?(Hash) && parsed['ok']
        message = parsed.is_a?(Hash) ? (parsed['error'] || parsed['message']) : response.message
        raise Error, message || 'Tracker request failed'
      end

      parsed
    end

    def build_embed_snippet(public_widget_key)
      base_url = ENV.fetch('DIGICHAT_TRACKER_BASE_URL', nil)&.chomp('/')
      return nil if base_url.blank? || public_widget_key.blank?

      "<script async src=\"#{base_url}/widget.js?key=#{ERB::Util.url_encode(public_widget_key)}\"></script>"
    end
  end
end
