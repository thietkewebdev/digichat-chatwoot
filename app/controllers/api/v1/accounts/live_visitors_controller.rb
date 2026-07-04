class Api::V1::Accounts::LiveVisitorsController < Api::V1::Accounts::BaseController
  before_action :authorize_live_visitors
  before_action :ensure_tracker_configured!

  rescue_from DigichatTracker::Client::Error, with: :render_tracker_error

  def index
    render json: tracker_client.online_visitors(list_params)
  end

  def stats
    render json: tracker_client.today_stats
  end

  def realtime_token
    result = tracker_client.realtime_token(site_id: site_id_param)
    render json: result.merge('url' => tracker_base_url)
  end

  def show
    render json: tracker_client.visitor_profile(params[:id], site_id: site_id_param)
  end

  def journey
    render json: tracker_client.journey(params[:id], site_id: site_id_param)
  end

  def timeline
    render json: tracker_client.timeline(params[:id], site_id: site_id_param)
  end

  def summary
    render json: tracker_client.summary(params[:id], site_id: site_id_param)
  end

  def chatwoot_link
    render json: tracker_client.chatwoot_link(params[:id], site_id: site_id_param)
  end

  def favorite
    render json: tracker_client.set_favorite(
      params[:id],
      site_id: site_id_param,
      favorite: ActiveModel::Type::Boolean.new.cast(favorite_param)
    )
  end

  def tags
    render json: tracker_client.set_tags(
      params[:id],
      site_id: site_id_param,
      tags: tag_params
    )
  end

  def notes
    render json: tracker_client.set_notes(
      params[:id],
      site_id: site_id_param,
      notes: params.require(:notes)
    )
  end

  def send_to_chatwoot
    render json: tracker_client.send_to_chatwoot(params[:id], site_id: site_id_param)
  end

  private

  def authorize_live_visitors
    authorize :live_visitor, "#{action_name}?"
  end

  def ensure_tracker_configured!
    return if tracker_client.configured?

    render json: { error: 'DigiChat tracker is not configured' }, status: :service_unavailable
  end

  def tracker_client
    DigichatTracker::Client.for_account(Current.account)
  end

  def tracker_base_url
    ENV.fetch('DIGICHAT_TRACKER_BASE_URL', nil)&.chomp('/')
  end

  def list_params
    params.permit(
      :search, :q, :limit, :offset, :device, :device_type, :browser, :os,
      :country, :city, :intent, :returning, :new, :favorite, :tag,
      :score_min, :score_max, :session_min, :current_page, :page, :site_id
    ).to_h.compact.tap do |query|
      query[:site_id] ||= Current.account.digichat_config&.tracker_site_id
    end
  end

  def site_id_param
    params[:site_id].presence || Current.account.digichat_config&.tracker_site_id
  end

  def favorite_param
    return params[:favorite] if params.key?(:favorite)

    params.dig(:live_visitor, :favorite)
  end

  def tag_params
    tags = params[:tags]
    tags = params.dig(:live_visitor, :tags) if tags.nil?
    Array(tags).map(&:to_s)
  end

  def render_tracker_error(exception)
    status = exception.status.present? ? exception.status.to_i : :bad_gateway
    render json: { error: exception.message }, status: status
  end
end
