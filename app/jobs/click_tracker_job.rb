class ClickTrackerJob < ApplicationJob
  queue_as :clicks

  def perform(link_id:, ip_address:, user_agent:, referer:)
    return unless Link.exists?(link_id)

    Click.create!(
      link_id: link_id,
      ip_address: ip_address,
      user_agent: user_agent,
      referer: referer,
      created_at: Time.current
    )

    Link.increment_counter(:clicks_count, link_id)
  end
end
