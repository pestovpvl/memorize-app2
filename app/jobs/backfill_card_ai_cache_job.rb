class BackfillCardAiCacheJob < ApplicationJob
  queue_as :default

  DEFAULT_BATCH_SIZE = 200

  def perform(user_id: nil, batch_size: DEFAULT_BATCH_SIZE, limit: nil)
    scope = user_id.present? ? Card.where(user_id: user_id) : Card.all
    enqueued = 0

    scope.in_batches(of: batch_size) do |batch|
      batch.includes(word_audio_attachment: :blob).each do |card|
        next unless card.ai_cache_missing?

        GenerateCardAiCacheJob.perform_later(card.id)
        enqueued += 1

        return enqueued if limit.present? && enqueued >= limit
      end
    end

    enqueued
  end
end
