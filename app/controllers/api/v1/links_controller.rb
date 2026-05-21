module Api
  module V1
    class LinksController < BaseController
      before_action :authenticate_user!, except: [ :create ]
      before_action :set_link, only: %i[show update destroy stats]

      def index
        page = (params[:page] || 1).to_i
        per_page = [ (params[:per_page] || 25).to_i, 100 ].min
        links = current_user.links.order(created_at: :desc).page(page).per(per_page)

        render json: {
          links: links.map { |l| serialize_link(l) },
          meta: {
            current_page: links.current_page,
            total_pages: links.total_pages,
            total_count: links.total_count
          }
        }
      end

      def show
        render json: serialize_link(@link)
      end

      def create
        result = LinkCreator.call(params: link_params, user: current_user)
        if result.success?
          render json: serialize_link(result.link), status: :created
        else
          render json: { errors: result.errors }, status: :unprocessable_entity
        end
      end

      def update
        if @link.update(link_update_params)
          render json: serialize_link(@link)
        else
          render json: { errors: @link.errors }, status: :unprocessable_entity
        end
      end

      def destroy
        @link.destroy
        head :no_content
      end

      def stats
        by_day = @link.clicks
                      .group("DATE(created_at)")
                      .order("DATE(created_at)")
                      .count

        top_referers = @link.clicks
                            .where.not(referer: [ nil, "" ])
                            .group(:referer)
                            .order(Arel.sql("COUNT(*) DESC"))
                            .limit(5)
                            .count

        render json: {
          link_id: @link.id,
          short_code: @link.short_code,
          total_clicks: @link.clicks_count,
          clicks_by_day: by_day.transform_keys(&:to_s),
          top_referers: top_referers
        }
      end

      private

      def set_link
        @link = current_user.links.find(params[:id])
      end

      def link_params
        params.require(:link).permit(:original_url, :expires_at)
      end

      def link_update_params
        params.require(:link).permit(:expires_at, :original_url)
      end
    end
  end
end
