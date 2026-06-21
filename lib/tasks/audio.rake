require "aws-sdk-s3"

namespace :audio do
  desc "Move Card word_audio ActiveStorage objects to S3_AUDIO_PREFIX. Use APPLY=true to copy, update DB, and delete old objects."
  task move_word_audio_to_prefix: :environment do
    prefix = ENV.fetch("S3_AUDIO_PREFIX", "/memorize-app2/audio").to_s.strip.delete_prefix("/").delete_suffix("/")
    dry_run = ENV["APPLY"] != "true"
    target_service_name = ENV["TARGET_SERVICE_NAME"].presence

    if prefix.blank?
      abort "S3_AUDIO_PREFIX is blank. Refusing to move audio objects without a target prefix."
    end

    configs = Rails.configuration.active_storage.service_configurations
    clients = {}

    s3_config = lambda do |service_name|
      config = configs.fetch(service_name.to_s)
      unless config.fetch("service").to_s == "S3"
        raise ArgumentError, "ActiveStorage service #{service_name.inspect} is not S3"
      end

      config
    end

    s3_client = lambda do |service_name|
      clients[service_name.to_s] ||= begin
        config = s3_config.call(service_name)

        Aws::S3::Client.new(
          access_key_id: config["access_key_id"],
          secret_access_key: config["secret_access_key"],
          region: config["region"],
          endpoint: config["endpoint"],
          force_path_style: config["force_path_style"]
        )
      end
    end

    blobs = ActiveStorage::Blob
      .joins(:attachments)
      .where(active_storage_attachments: { record_type: "Card", name: "word_audio" })
      .distinct
      .order(:id)

    puts "Mode: #{dry_run ? "dry-run" : "apply"}"
    puts "Target prefix: #{prefix}/"
    puts "Target service: #{target_service_name.presence || "same as current blob service"}"
    puts "Candidate blobs: #{blobs.count}"

    moved = 0
    skipped = 0
    failed = 0

    blobs.find_each do |blob|
      if blob.key.start_with?("#{prefix}/")
        skipped += 1
        puts "SKIP blob=#{blob.id} already under prefix key=#{blob.key}"
        next
      end

      old_key = blob.key
      source_service_name = blob.service_name
      destination_service_name = target_service_name || source_service_name
      destination_key = "#{prefix}/#{old_key}"

      begin
        source_config = s3_config.call(source_service_name)
        destination_config = s3_config.call(destination_service_name)
        destination_client = s3_client.call(destination_service_name)

        puts "MOVE blob=#{blob.id} service=#{source_service_name}->#{destination_service_name} key=#{old_key}->#{destination_key}"

        if dry_run
          moved += 1
          next
        end

        destination_client.copy_object(
          bucket: destination_config.fetch("bucket"),
          key: destination_key,
          copy_source: "#{source_config.fetch("bucket")}/#{old_key}"
        )

        blob.update_columns(
          key: destination_key,
          service_name: destination_service_name,
          updated_at: Time.current
        )

        s3_client.call(source_service_name).delete_object(
          bucket: source_config.fetch("bucket"),
          key: old_key
        )

        moved += 1
      rescue => error
        failed += 1
        warn "FAILED blob=#{blob.id} key=#{blob.key}: #{error.class}: #{error.message}"
      end
    end

    puts "Done. moved=#{moved} skipped=#{skipped} failed=#{failed}"
    puts "Dry-run only. Re-run with APPLY=true to modify S3 and DB." if dry_run
  end
end
