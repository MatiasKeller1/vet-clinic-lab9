class ApplicationController < ActionController::Base
  include Pundit::Authorization
  allow_browser versions: :modern
  before_action :configure_permitted_parameters, if: :devise_controller?
  after_action :verify_authorized,     unless: :skip_authorize?
  after_action :verify_policy_scoped,  if:     :index_action?, unless: :skip_pundit?
  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up,        keys: [:first_name, :last_name])
    devise_parameter_sanitizer.permit(:account_update, keys: [:first_name, :last_name])
  end

  private

  def skip_pundit?
    devise_controller? || is_a?(HomeController)
  end

  def skip_authorize?
    skip_pundit? || index_action?
  end

  def index_action?
    action_name == "index"
  end

  def user_not_authorized
    flash[:alert] = "You are not authorized to perform this action."
    redirect_back(fallback_location: root_path)
  end
end