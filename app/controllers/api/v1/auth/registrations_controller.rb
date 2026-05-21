module Api
  module V1
    module Auth
      class RegistrationsController < Devise::RegistrationsController
        respond_to :json
        skip_before_action :verify_authenticity_token, raise: false

        def create
          user = User.new(sign_up_params)
          if user.save
            render json: { user: { id: user.id, email: user.email } }, status: :created
          else
            render json: { errors: user.errors }, status: :unprocessable_entity
          end
        end

        private

        def sign_up_params
          params.require(:user).permit(:email, :password)
        end
      end
    end
  end
end
