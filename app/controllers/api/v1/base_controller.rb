module Api
  module V1
    class BaseController < ApplicationController
      private

      def serialize_link(link)
        {
          id: link.id,
          short_code: link.short_code,
          short_url: short_link_url(link.short_code, host: request.host_with_port),
          original_url: link.original_url,
          expires_at: link.expires_at,
          clicks_count: link.clicks_count,
          created_at: link.created_at
        }
      end

      def short_link_url(code, host:)
        scheme = request.ssl? ? "https" : "http"
        "#{scheme}://#{host}/#{code}"
      end
    end
  end
end
