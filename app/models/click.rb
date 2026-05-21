class Click < ApplicationRecord
  self.record_timestamps = false

  belongs_to :link
end
