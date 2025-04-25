class Card < ApplicationRecord
  belongs_to :user
  belongs_to :leitner_card_box
  has_many :card_views
  has_many :users, through: :card_views

  def word=(value)
    value = value.strip unless value.nil?
    super(value)
  end

  validates :word, presence: true, uniqueness: { scope: :user_id, case_sensitive: false }
  validates :definition, presence: true

  has_many :card_reviews, dependent: :destroy


  def increment_show_count
    self.show_count += 1
    save
  end
  
  def remember
    next_box = leitner_card_box.next_box
    puts "Next box in remember: #{next_box.inspect}"

    if next_box
      # Move to the next box
      update(
        leitner_card_box: next_box,
        last_reviewed_at: Time.current
      )
    else
      unless update(
        learned: true
      )
        puts errors.full_messages
      end

    end
  end

  def forget
    # Move back to the first box
    update(
      leitner_card_box: LeitnerCardBox.first_box(user),
      last_reviewed_at: Time.current
    )
  end
end
