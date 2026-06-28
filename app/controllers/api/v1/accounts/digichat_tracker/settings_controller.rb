class Api::V1::Accounts::DigichatTracker::SettingsController < Api::V1::Accounts::BaseController
  before_action :check_authorization

  rescue_from DigichatTracker::SettingsService::Error, with: :render_settings_error

  def show
    render json: DigichatTracker::SettingsService.show(Current.account)
  end

  def update
    render json: DigichatTracker::SettingsService.update!(Current.account, settings_params)
  end

  def provision
    result = DigichatTracker::AccountProvisioner.provision!(Current.account)
    render json: {
      provisioned: true,
      tracker_site_id: result.config.tracker_site_id,
      public_widget_key: result.config.public_widget_key,
      embed_snippet: result.embed_snippet
    }
  end

  private

  def check_authorization
    raise Pundit::NotAuthorizedError unless Current.account_user.administrator?
  end

  def settings_params
    params.permit(allowed_domains: [], widget_config: {})
  end

  def render_settings_error(exception)
    render json: { error: exception.message }, status: :bad_gateway
  end
end
