class RedirectsController < ApplicationController
  def show
    result = RedirectResolver.call(params[:code])

    case result.status
    when :not_found
      head :not_found
    when :gone
      head :gone
    when :ok
      ClickTrackerJob.perform_later(
        link_id: result.link.id,
        ip_address: request.remote_ip,
        user_agent: request.user_agent,
        referer: request.referer
      )
      redirect_to result.url, allow_other_host: true, status: :moved_permanently
    end
  end
end
