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

  private

  def authorize_live_visitors
    authorize :live_visitor, "#{action_name}?"
  end

  def ensure_tracker_configured!
    return if tracker_client.configured?

    render json: { error: 'DigiChat tracker is not configured' }, status: :service_unavailable
  end

  def tracker_client
    DigichatTracker::Client.instance
  end

  def list_params
    params.permit(
      :search, :q, :limit, :offset, :device, :device_type, :browser, :os,
      :country, :city, :intent, :returning, :new, :favorite, :tag,
      :score_min, :score_max, :session_min, :current_page, :page, :site_id
    ).to_h.compact
  end

  def site_id_param
    params[:site_id].presence
  end

  def render_tracker_error(exception)
    status = exception.status.present? ? exception.status.to_i : :bad_gateway
    render json: { error: exception.message }, status: status
  end
end
