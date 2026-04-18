require 'csv'
include RussianPluralization

class CardsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_card, only: %i[show edit update destroy]
  before_action :require_owner, only: %i[show edit update destroy]

  def index
    @cards = current_user.cards.where.not(learned: true)
    respond_to do |format|
      format.html
      format.json do
        render json: @cards.map { |card| card.as_json(only: %i[id word definition]).merge(url: card_url(card, format: :json)) }
      end
    end
  end

  def show
    @card = Card.find(params[:id])
    @settings = current_user.setting
    @today_statistics = CardStatisticsService.new(current_user).todays_statistics(
      @settings&.time_zone || Rails.application.config.time_zone,
      daily_goal: @settings&.words_per_day_goal
    )
  end

  def new; @card = Card.new; end
  def edit; end

  def create
    @card = current_user.cards.build(card_params)
    @card.leitner_card_box = current_user.leitner_card_boxes.find_or_create_by!(repeat_period: 1)

    if @card.save
      redirect_to new_card_path, notice: {
        text: "Карточка успешно создана",
        link: card_path(@card),
        link_text: "Посмотреть"
      }
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @card.update(card_params)
      redirect_to card_url(@card), notice: {
        text: "Карточка успешно обновлена",
        link: card_path(@card),
        link_text: "Посмотреть"
      }
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @card.destroy
    redirect_to cards_url, notice: 'Карточка была успешно удалена'
  end

  def learn
    current_date = Time.current
    return if current_user.cards.empty?

    @settings = current_user.setting
    @today_statistics = CardStatisticsService.new(current_user).todays_statistics(
      @settings&.time_zone || Rails.application.config.time_zone,
      daily_goal: @settings&.words_per_day_goal
    )

    @cards = current_user.cards
      .where.not(learned: true)
      .joins(:leitner_card_box)
      .where(
        'cards.last_reviewed_at IS NULL OR (? - cards.last_reviewed_at) >= (leitner_card_boxes.repeat_period * interval \'1 day\')',
        current_date
      )

    if @cards.empty?
      @all_reviewed = true
      @cards = current_user.cards.where.not(learned: true)
    end

    goal = @today_statistics[:daily_goal].to_i
    total = @today_statistics[:total_reviews].to_i
    today = Time.zone.today.to_s
    if goal.positive? && total >= goal && session[:confetti_shown_on] != today
      @show_confetti = true
      session[:confetti_shown_on] = today
    end
  
    @card = @cards.sample
    return unless @card

    @current_memory_box_period = @card.leitner_card_box.repeat_period
    @card.increment_show_count

  rescue => e
    Rails.logger.error "Ошибка при изучении карточек: #{e.message}"
    redirect_to cards_path, alert: "Ошибка: #{e.message}"
  end

  def remember
    process_review(success: true)
  end

  def forget
    process_review(success: false)
  end

  def import
    file = params[:file]
    return redirect_back fallback_location: cards_path, alert: 'Вы должны выбрать файл для импорта.' unless file

    new_cards = 0
    updated_cards = 0
    errors = 0

    begin
      ActiveRecord::Base.transaction do
        CSV.foreach(file.path, headers: true) do |row|
          card = current_user.cards.find_or_initialize_by(
            word: row[2].strip,
            leitner_card_box: current_user.leitner_card_boxes.find_by(repeat_period: 1)
          )
          card.definition = row[3]
          if card.new_record?
            new_cards += 1 if card.save
          else
            updated_cards += 1 if card.save
          end
        end
      end
    rescue => e
      errors += 1
      Rails.logger.error "Импорт не удался: #{e.message}"
    end

    flash[:notice] = [
      new_cards > 0 ? "Импортировано #{new_cards} новых #{pluralize_russian(new_cards, 'карточку', 'карточки', 'карточек')}" : nil,
      updated_cards > 0 ? "Обновлено #{updated_cards} #{pluralize_russian(updated_cards, 'карточку', 'карточки', 'карточек')}" : nil,
      errors > 0 ? "#{errors} #{pluralize_russian(errors, 'карточка', 'карточки', 'карточек')} не #{pluralize_russian(errors, 'была', 'были', 'было')} импортирована" : nil
    ].compact.join(', ') + '.'

    redirect_back fallback_location: cards_path
  end

  def learned_cards
    @cards = current_user.cards.where(learned: true)
  end

  private

  def set_card
    @card = Card.find(params[:id])
  end

  def card_params
    params.require(:card).permit(:word, :definition, :learned)
  end

  def require_owner
    redirect_to cards_url, alert: 'Вы не авторизованы для этой карточки' unless current_user == @card.user
  end

  def process_review(success:)
    card = current_user.cards.find(params[:id])
    success ? card.remember : card.forget
    card.card_views.create(user: current_user, success: success, viewed_at: Time.zone.now)
    redirect_to learn_cards_path
  end
end
