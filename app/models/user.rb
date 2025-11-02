class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
  has_many :leitner_card_boxes, dependent: :destroy
  has_many :cards, dependent: :destroy
  has_one :setting, dependent: :destroy
  has_many :card_views
  has_many :viewed_cards, through: :card_views, source: :card

  before_validation :set_default_locale, on: :create
  after_create :create_leitner_card_boxes,
               :assign_setting

  def cards_viewed_today
    viewed_cards
      .joins(:card_views)
      .where(card_views: { viewed_at: Time.zone.today.all_day })
      .distinct
  end

  def cards_viewed_this_week
    viewed_cards
      .joins(:card_views)
      .where(card_views: { viewed_at: 1.week.ago.beginning_of_day..Time.zone.now.end_of_day })
      .distinct
  end

  def cards_viewed_this_month
    viewed_cards
      .joins(:card_views)
      .where(card_views: { viewed_at: 1.month.ago.beginning_of_day..Time.zone.now.end_of_day })
      .distinct
  end

  private

  def set_default_locale
    self.locale ||= I18n.default_locale.to_s
  end

  def create_leitner_card_boxes
    LeitnerCardBox::DEFAULT_REPEAT_PERIODS.each do |repeat_period|
      leitner_card_boxes.create!(repeat_period:)
    end
  end

  def assign_setting
    Setting.create!(user: self)
  end
end
