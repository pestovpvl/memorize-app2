class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
  has_many :leitner_card_boxes, dependent: :destroy
  has_many :cards, dependent: :destroy
  has_many :card_reviews, through: :cards
  has_one :user_preference, dependent: :destroy
  has_one :setting, dependent: :destroy

  after_create :create_leitner_card_boxes,
                :create_user_preference,
                :assign_setting

  private

  def create_leitner_card_boxes
    LeitnerCardBox::DEFAULT_REPEAT_PERIODS.each do |repeat_period|
      leitner_card_boxes.create!(repeat_period: repeat_period)
    end
  end

  def create_user_preference
    UserPreference.create!(user: self)
  end

  def assign_setting
    Setting.create!(user: self)
  end
end
