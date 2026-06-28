module DigichatTracker
  class AccountProvisioner
    class Error < StandardError; end

    Result = Struct.new(:config, :embed_snippet, keyword_init: true)

    def self.provision!(account, website_url: nil, allowed_domains: [])
      new(account).provision!(website_url: website_url, allowed_domains: allowed_domains)
    end

    def initialize(account)
      @account = account
    end

    def provision!(website_url: nil, allowed_domains: [])
      if @account.digichat_config.present?
        config = @account.digichat_config
        return Result.new(
          config: config,
          embed_snippet: build_embed_snippet(config.public_widget_key)
        )
      end

      channel = nil
      inbox = nil
      tracker_site = nil

      ActiveRecord::Base.transaction do
        channel, inbox = find_or_create_widget_channel!(website_url)
        tracker_site = create_tracker_site!(channel, inbox, allowed_domains)

        @account.create_digichat_config!(
          tracker_site_id: tracker_site.fetch('site_id'),
          public_widget_key: tracker_site['public_widget_key'],
          chatwoot_inbox_id: inbox.id,
          chatwoot_website_token: channel.website_token,
          provisioned_at: Time.current
        )
      end

      Result.new(
        config: @account.digichat_config,
        embed_snippet: tracker_site['embed_snippet'] || build_embed_snippet(@account.digichat_config.public_widget_key)
      )
    end

    private

    def find_or_create_widget_channel!(website_url)
      existing_inbox = @account.inboxes.joins(:channel)
                               .find_by(channel_type: 'Channel::WebWidget')
      return [existing_inbox.channel, existing_inbox] if existing_inbox

      channel = @account.web_widgets.create!(
        website_url: website_url.presence || default_website_url,
        widget_color: '#1f93ff',
        welcome_title: 'Chat with us'
      )
      inbox = @account.inboxes.create!(name: 'Website Chat', channel: channel)
      [channel, inbox]
    end

    def default_website_url
      domain = @account.domain.presence
      return "https://#{domain}" if domain.present?

      "https://account-#{@account.id}.example.com"
    end

    def create_tracker_site!(channel, inbox, allowed_domains)
      base_url = ENV.fetch('DIGICHAT_TRACKER_BASE_URL', nil)&.chomp('/')
      api_key = ENV.fetch('DIGICHAT_TRACKER_API_KEY', nil).presence
      raise Error, 'DIGICHAT_TRACKER_BASE_URL is not configured' if base_url.blank?
      raise Error, 'DIGICHAT_TRACKER_API_KEY is not configured' if api_key.blank?

      site_id = "account_#{@account.id}"
      response = HTTParty.post(
        "#{base_url}/api/admin/sites",
        headers: {
          'Authorization' => "Bearer #{api_key}",
          'Accept' => 'application/json',
          'Content-Type' => 'application/json'
        },
        body: {
          site_id: site_id,
          name: @account.name,
          chatwoot_account_id: @account.id,
          chatwoot_inbox_id: inbox.id,
          chatwoot_website_token: channel.website_token,
          allowed_domains: Array(allowed_domains)
        }.to_json,
        timeout: 30
      )

      body = response.parsed_response
      body = JSON.parse(body) if body.is_a?(String)

      unless response.success? && body.is_a?(Hash) && body['ok']
        message = body.is_a?(Hash) ? (body['error'] || body['message']) : response.message
        raise Error, message || 'Failed to provision tracker site'
      end

      body.fetch('site')
    end

    def build_embed_snippet(public_widget_key)
      base_url = ENV.fetch('DIGICHAT_TRACKER_BASE_URL', nil)&.chomp('/')
      return nil if base_url.blank? || public_widget_key.blank?

      "<script async src=\"#{base_url}/widget.js?key=#{ERB::Util.url_encode(public_widget_key)}\"></script>"
    end
  end
end
