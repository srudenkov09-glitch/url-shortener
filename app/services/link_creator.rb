class LinkCreator
  Result = Struct.new(:success?, :link, :errors, keyword_init: true)

  def initialize(params:, user: nil)
    @params = params
    @user = user
  end

  def self.call(params:, user: nil)
    new(params: params, user: user).call
  end

  def call
    link = Link.new(@params.merge(user: @user, short_code: "pending"))

    Link.transaction do
      link.save!
      link.update!(short_code: ShortCodeGenerator.call(link.id))
    end

    Result.new(success?: true, link: link, errors: nil)
  rescue ActiveRecord::RecordInvalid => e
    Result.new(success?: false, link: nil, errors: e.record.errors)
  end
end
