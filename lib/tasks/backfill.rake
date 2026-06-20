namespace :backfill do
  desc "Enqueue AI cache generation for existing cards"
  task card_ai_cache: :environment do
    user_id = ENV["USER_ID"].presence&.to_i
    batch_size = ENV.fetch("BATCH_SIZE", BackfillCardAiCacheJob::DEFAULT_BATCH_SIZE).to_i
    limit = ENV["LIMIT"].presence&.to_i

    enqueued = BackfillCardAiCacheJob.perform_now(
      user_id: user_id,
      batch_size: batch_size,
      limit: limit
    )

    puts "Enqueued #{enqueued} cards for AI cache generation"
  end
end
