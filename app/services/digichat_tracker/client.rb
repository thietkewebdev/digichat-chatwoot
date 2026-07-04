module DigichatTracker
  class Client
    class Error < StandardError
      attr_reader :status, :body

      def initialize(message, status: nil, body: nil)
        super(message)
        @status = status
        @body = body
      end
    end

    def self.for_account(account)
      new(account: account)
    end

    def self.embed_snippet(public_widget_key)
      base_url = ENV.fetch('DIGICHAT_TRACKER_BASE_URL', nil)&.chomp('/')
      return nil if base_url.blank? || public_widget_key.blank?

      "<script async src=\"#{base_url}/widget.js?key=#{ERB::Util.url_encode(public_widget_key)}\"></script>"
    end

    def initialize(account: nil)
      @account = account
    end

    def configured?
      base_url.present? && api_key.present? && default_site_id.present?
    end

    def online_visitors(params = {})
      get('/api/visitors/online', query: params)
    end

    def today_stats
      get('/api/stats/today', query: site_query)
    end

    def visitor_profile(visitor_id, site_id: nil)
      get("/api/visitors/#{visitor_id}", query: { site_id: resolved_site_id(site_id) })
    end

    def journey(visitor_id, site_id: nil)
      get("/api/visitors/#{visitor_id}/journey", query: { site_id: resolved_site_id(site_id) })
    end

    def timeline(visitor_id, site_id: nil)
      get("/api/visitors/#{visitor_id}/timeline", query: { site_id: resolved_site_id(site_id) })
    end

    def summary(visitor_id, site_id: nil)
      get("/api/visitors/#{visitor_id}/summary", query: { site_id: resolved_site_id(site_id) })
    end

    def chatwoot_link(visitor_id, site_id: nil)
      get("/api/chatwoot/visitor/#{visitor_id}/link", query: { site_id: resolved_site_id(site_id) })
    end

    def set_favorite(visitor_id, site_id:, favorite: true)
      patch(
        "/api/visitors/#{visitor_id}/favorite",
        body: { site_id: resolved_site_id(site_id), favorite: favorite }
      )
    end

    def set_tags(visitor_id, site_id:, tags:)
      patch(
        "/api/visitors/#{visitor_id}/tags",
        body: { site_id: resolved_site_id(site_id), tags: tags }
      )
    end

    def set_notes(visitor_id, site_id:, notes:)
      patch(
        "/api/visitors/#{visitor_id}/notes",
        body: { site_id: resolved_site_id(site_id), notes: notes }
      )
    end

    def send_to_chatwoot(visitor_id, site_id:)
      post(
        '/api/chatwoot/send-visitor',
        body: { site_id: resolved_site_id(site_id), visitor_id: visitor_id }
      )
    end

    def realtime_token(site_id: nil)
      post('/api/admin/socket-token', body: { site_id: resolved_site_id(site_id) })
    end

    private

    def base_url
      ENV.fetch('DIGICHAT_TRACKER_BASE_URL', nil)&.chomp('/')
    end

    def api_key
      ENV.fetch('DIGICHAT_TRACKER_API_KEY', nil).presence
    end

    def default_site_id
      @account&.digichat_config&.tracker_site_id || ENV.fetch('DIGICHAT_TRACKER_SITE_ID', nil).presence
    end

    def site_query
      default_site_id ? { site_id: default_site_id } : {}
    end

    def resolved_site_id(site_id)
      (site_id.presence || default_site_id).tap do |value|
        raise Error, 'site_id is required' if value.blank?
      end
    end

    def get(path, query: {})
      merged_query = query.compact
      merged_query = merged_query.merge(site_id: default_site_id) if default_site_id.present? && merged_query[:site_id].blank?

      response = HTTParty.get(
        "#{base_url}#{path}",
        headers: { 'Authorization' => "Bearer #{api_key}", 'Accept' => 'application/json' },
        query: merged_query,
        timeout: 15
      )

      parse_response(response)
    end

    def patch(path, body: {})
      response = HTTParty.patch(
        "#{base_url}#{path}",
        headers: {
          'Authorization' => "Bearer #{api_key}",
          'Accept' => 'application/json',
          'Content-Type' => 'application/json'
        },
        body: body.to_json,
        timeout: 15
      )

      parse_response(response)
    end

    def post(path, body: {})
      response = HTTParty.post(
        "#{base_url}#{path}",
        headers: {
          'Authorization' => "Bearer #{api_key}",
          'Accept' => 'application/json',
          'Content-Type' => 'application/json'
        },
        body: body.to_json,
        timeout: 15
      )

      parse_response(response)
    end

    def parse_response(response)
      body = response.parsed_response
      body = JSON.parse(body) if body.is_a?(String)

      unless response.success?
        message = body.is_a?(Hash) ? (body['error'] || body['message']) : response.message
        raise Error.new(message || 'DigiChat tracker request failed', status: response.code, body: body)
      end

      body
    end
  end
end
