require 'csv'
include RussianPluralization
class CardsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_card, only: %i[show edit update destroy]
  before_action :require_owner, only: %i[show edit update destroy]
  after_action :assign_first_box, only: %i[create]

  # GET /cards or /cards.json
  def index
    @cards = current_user.cards.where.not(learned: true)
  end

  # GET /cards/1 or /cards/1.json
  def show; end

  # GET /cards/new
  def new
    @card = Card.new
  end

  # GET /cards/1/edit
  def edit; end

  # POST /cards or /cards.json
  def create
    # Find or initialize the first Leitner card box for the current user
    first_box = LeitnerCardBox.find_or_initialize_by(user: current_user, repeat_period: 1)

    # Initialize the new card
    @card = Card.new(card_params)

    # Assign the first box to the card
    @card.leitner_card_box = first_box

    # Assign the current user to the card
    @card.user = current_user

    respond_to do |format|
      if @card.save
        format.html { redirect_to :new_card, notice: "#{@card.word}. Карточка была успешно создана" }
        format.json { render :show, status: :created, location: @card }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @card.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /cards/1 or /cards/1.json
  def update
    respond_to do |format|
      if @card.update(card_params)
        format.html { redirect_to card_url(@card), notice: 'Карточка была успешно обновлена' }
        format.json { render :show, status: :ok, location: @card }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @card.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /cards/1 or /cards/1.json
  def destroy
    @card.destroy
    respond_to do |format|
      format.html { redirect_to cards_url, notice: 'Карточка была успешно удалена' }
      format.json { head :no_content }
    end
  end

  def learn
    begin 
    current_date = Time.current
    return if current_user.cards.empty?
    @cards = current_user.cards.where.not(learned: true)
                          .joins(:leitner_card_box)
                          .where('cards.last_reviewed_at IS NULL OR (strftime("%s", ?) - strftime("%s", cards.last_reviewed_at)) / 86400 >= leitner_card_boxes.repeat_period', current_date)

    @card = @cards.sample
    return unless @card

    @current_memory_box_period = @card.leitner_card_box.repeat_period

    time_zone = current_user.setting.time_zone || Rails.application.config.time_zone
    @today_statistics = CardStatisticsService.new(current_user).todays_statistics(time_zone)
    @settings = current_user.setting
    @card.increment_show_count
    rescue => e
    end
  end

  def remember
    @card = current_user.cards.find(params[:id])
    @card.remember
    @card.card_reviews.create(success: true)
    redirect_to learn_cards_path
  end

  def forget
    @card = current_user.cards.find(params[:id])
    @card.forget
    @card.card_reviews.create(success: false)
    # flash[:alert] = "#{@card.word}: #{ @card.definition }"
    redirect_to learn_cards_path
  end

  def import
    file = params[:file]
    if file.nil?
      flash[:error] = 'Вы должны выбрать файл для импорта.'
    else
      new_cards_count = 0
      updated_cards_count = 0
      error_count = 0

      begin
        ActiveRecord::Base.transaction do
          CSV.foreach(file.path, headers: true) do |row|
            card = Card.find_or_initialize_by(
              word: row[2].strip,
              user: current_user,
              leitner_card_box: current_user.leitner_card_boxes.find_by(repeat_period: 1)
            )
            card.definition = row[3]
            if card.new_record?
              new_cards_count += 1 if card.save
            elsif card.save
              updated_cards_count += 1
            end
          end # This 'end' closes the CSV.foreach block
        end # This 'end' closes the ActiveRecord::Base.transaction block
      rescue StandardError => e
        error_count += 1 # Increment the error_count if there's a StandardError
        Rails.logger.error "Ошибка при импорте карточки. #{e.message}"
      end

      flash[:notice] =
        'Вы успешно ' +
        (if new_cards_count != 0
           "импортировали #{new_cards_count} новых #{pluralize_russian(new_cards_count,
                                                                       'карточку', 'карточки', 'карточек')} и "
         else
           ''
         end) +
        (if updated_cards_count != 0
           "обновили #{updated_cards_count} #{pluralize_russian(updated_cards_count,
                                                                'карточку', 'карточки', 'карточек')}. "
         else
           ''
         end) +
        (if error_count != 0
           "#{error_count} #{pluralize_russian(error_count, 'карточка', 'карточки',
                                               'карточек')} не #{pluralize_russian(error_count, 'была', 'были',
                                                                                   'было')} #{pluralize_russian(
                                                                                     error_count, 'импортирована', 'импортированы', 'импортированы'
                                                                                   )}."
         else
           ''
         end)

    end
    redirect_back(fallback_location: cards_path)
  end

  def learned_cards
    @cards = current_user.cards.where(learned: true)
  end

  private

  # Use callbacks to share common setup or constraints between actions.
  def set_card
    @card = Card.find(params[:id])
  end

  # Assign the first box to the card
  def assign_first_box
    @card.leitner_card_box = LeitnerCardBox.where(repeat_period: LeitnerCardBox.minimum(:repeat_period)).first
  end

  # Only allow a list of trusted parameters through.
  def card_params
    params.require(:card).permit(:word, :definition, :learned)
  end

  def require_owner
    return if current_user == @card.user

    redirect_to cards_url, notice: 'Вы не авторизованы для просмотра этой карточки'
  end
end
